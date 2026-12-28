import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:http/http.dart' as http;
import 'names_en.dart';

/// Gidilen şehrin bölgesinin kürede boyandığı renk.
const regionColor = Color(0xFFFF6F5E);

/// Kürede boyanan bölge ve orada gidilen şehirler.
class VisitedRegion {
  const VisitedRegion(this.rings, this.cities);

  /// Her halka [enlem, boylam, enlem, boylam, ...].
  final List<List<double>> rings;

  /// Şehirlerin sticker'daki adları.
  final List<String> cities;

  String get label {
    final names = cities.take(2).map(cityn).join(', ');
    return cities.length > 2 ? '$names +${cities.length - 2}' : names;
  }
}

const _folds = {
  'a': 'áàâäãåāăą', 'c': 'çćč', 'd': 'ďđ', 'e': 'éèêëēęěə', 'g': 'ğ', 'i': 'ıíìîïī', 'l': 'łľ', 'n': 'ñńňņ', //
  'o': 'öóòôõøōőơ', 'r': 'řŕ', 's': 'şśšșß', 't': 'ťţț', 'u': 'üúùûūůűư', 'y': 'ýÿ', 'z': 'źżž',
};
final Map<String, String> _foldOf = {
  for (final e in _folds.entries)
    for (final ch in e.value.split('')) ch: e.key,
};

/// Yer adını yazım farklarından arındırır: "İzmir", "izmir" ve "IZMIR" aynı olur.
/// tool/build_regions.py içindeki fold ile aynı olmalı.
String foldPlace(String s) => s
    .replaceAll('İ', 'i')
    .replaceAll('I', 'i')
    .toLowerCase()
    .split('')
    .map((ch) => _foldOf[ch] ?? ch)
    .join()
    .replaceAll(RegExp(r"[\s\-.'’]"), '');

Future<Map<String, dynamic>>? _data;

Future<Map<String, dynamic>> _load() async =>
    jsonDecode(await rootBundle.loadString('assets/data/regions.json')) as Map<String, dynamic>;

List<List<double>> _decode(List<dynamic> rings) => [
      for (final ring in rings.cast<List<dynamic>>()) _decodeRing(ring),
    ];

// İlk nokta tam, sonrakiler fark olarak, derecenin yüzde biri biriminde yazılıdır.
List<double> _decodeRing(List<dynamic> ring) {
  var lat = 0, lon = 0;
  final out = <double>[];
  for (var i = 0; i < ring.length; i += 2) {
    lat += ring[i] as int;
    lon += ring[i + 1] as int;
    out
      ..add(lat / 100)
      ..add(lon / 100);
  }
  return out;
}

bool _inside(List<double> ring, double lat, double lon) {
  var inside = false;
  for (var i = 0, j = ring.length - 2; i < ring.length; j = i, i += 2) {
    if ((ring[i] > lat) != (ring[j] > lat) &&
        lon < (ring[j + 1] - ring[i + 1]) * (lat - ring[i]) / (ring[j] - ring[i]) + ring[i + 1]) {
      inside = !inside;
    }
  }
  return inside;
}

final Map<String, int> _searched = {}; // "ülke|şehir" -> bölge, -1: bulunamadı

/// Listede olmayan şehrin yerini arar ve hangi bölgeye düştüğünü bulur.
Future<int?> _search(String country, String city, List<dynamic> regions) async {
  final key = '$country|${foldPlace(city)}';
  final known = _searched[key];
  if (known != null) return known < 0 ? null : known;
  try {
    final res = await http
        .get(Uri.parse('https://geocoding-api.open-meteo.com/v1/search'
            '?name=${Uri.encodeQueryComponent(city)}&count=10&language=tr&format=json'))
        .timeout(const Duration(seconds: 12));
    if (res.statusCode != 200) return null;
    final json = jsonDecode(utf8.decode(res.bodyBytes));
    final found = json is Map && json['results'] is List ? json['results'] as List : const [];
    // Aynı adda başka ülkedeki yerler, bu ülkenin hiçbir bölgesine düşmediği için elenir.
    for (final place in found.whereType<Map>()) {
      final lat = (place['latitude'] as num).toDouble();
      final lon = (place['longitude'] as num).toDouble();
      for (var i = 0; i < regions.length; i++) {
        if (_decode(regions[i] as List).any((ring) => _inside(ring, lat, lon))) return _searched[key] = i;
      }
    }
    _searched[key] = -1;
  } catch (_) {
    // Bağlantı yoksa bölge boyanmaz; sonraki açılışta yeniden aranır.
  }
  return null;
}

/// Şehri yazılmış sticker'ların bölgeleri. Aynı bölgedeki şehirler tek kayıtta toplanır.
Future<List<VisitedRegion>> visitedRegions(List<Map<String, dynamic>> stickers) async {
  final withCity = [
    for (final s in stickers)
      if ('${s['city'] ?? ''}'.trim().isNotEmpty) ('${s['country']}', '${s['city']}'.trim()),
  ];
  if (withCity.isEmpty) return const [];
  final data = await (_data ??= _load());
  final cities = <(String, int), List<String>>{};
  for (final (country, city) in withCity) {
    final entry = data[country] as Map<String, dynamic>?;
    if (entry == null) continue;
    final regions = entry['r'] as List<dynamic>;
    final region = (entry['c'] as Map)[foldPlace(city)] as int? ?? await _search(country, city, regions);
    if (region != null) cities.putIfAbsent((country, region), () => []).add(city);
  }
  return [
    for (final e in cities.entries)
      VisitedRegion(_decode((data[e.key.$1]['r'] as List)[e.key.$2] as List), e.value),
  ];
}
