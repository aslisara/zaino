import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'l10n.dart';
import 'main.dart' show baseUrl, authHeaders;
import 'trip_dates.dart';

/// Gezilerin telefondaki kopyası: internet yokken plan yine açılır.
/// Yazmanın tek yeri sunucudur; burası yalnız son görülen hâli saklar.
class TripStore {
  static const _list = 'saved_trips';
  static const _trip = 'saved_trip_';
  static const _done = 'done_stops_';

  /// Akıllı çantanın listeleri (smart_bag.dart) bu önekle saklanır.
  static const bag = 'bag:';

  static Future<List<dynamic>> trips() async {
    try {
      final raw = (await SharedPreferences.getInstance()).getString(_list);
      return raw == null ? const [] : jsonDecode(raw) as List<dynamic>;
    } catch (_) {
      return const [];
    }
  }

  static Future<Map<String, dynamic>?> trip(dynamic id) async {
    try {
      final raw = (await SharedPreferences.getInstance()).getString('$_trip$id');
      return raw == null ? null : jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  /// Listeyi saklar; artık listede olmayan gezilerin kopyasını da siler.
  static Future<void> saveTrips(List<dynamic> trips) async {
    final p = await SharedPreferences.getInstance();
    await p.setString(_list, jsonEncode(trips));
    final ids = {for (final t in trips) '${t['id']}'};
    for (final k in p.getKeys().toList()) {
      for (final prefix in [_trip, _done]) {
        if (k.startsWith(prefix) && !ids.contains(k.substring(prefix.length))) await p.remove(k);
      }
    }
  }

  static Future<void> saveTrip(Map<String, dynamic> trip) async =>
      (await SharedPreferences.getInstance()).setString('$_trip${trip['id']}', jsonEncode(trip));

  /// Bitmemiş gezilerin duraklarını da indirir: gezi hiç açılmamış olsa bile yolda elinin altında olsun.
  static Future<void> syncDetails(List<dynamic> trips) async {
    final today = dayOnly(DateTime.now());
    final open = trips.where((t) {
      final end = parseDay(t['endDate']);
      return end == null || !end.isBefore(today);
    }).take(10);
    for (final t in open) {
      final res = await http.get(Uri.parse('$baseUrl/api/trips/${t['id']}'), headers: authHeaders());
      if (res.statusCode == 200) await saveTrip(jsonDecode(utf8.decode(res.bodyBytes)));
    }
  }

  /// "Bugün" ekranında gezildi diye işaretlenen durakların numaraları. Yalnız bu telefonda durur.
  static Future<Set<String>> done(dynamic tripId) async =>
      ((await SharedPreferences.getInstance()).getStringList('$_done$tripId') ?? const []).toSet();

  static Future<void> saveDone(dynamic tripId, Set<String> ids) async =>
      (await SharedPreferences.getInstance()).setStringList('$_done$tripId', ids.toList());

  /// Çıkışta çağrılır: başka hesapla girilince eski geziler ve çanta listeleri görünmesin.
  static Future<void> clear() async {
    try {
      final p = await SharedPreferences.getInstance();
      for (final k in p.getKeys().toList()) {
        if (k == _list || k.startsWith(_trip) || k.startsWith(_done) || k.startsWith(bag)) await p.remove(k);
      }
    } catch (_) {}
  }
}

/// Bugünü içine alan gezi (yoksa null). Çakışan geziler varsa en son başlayan.
Map<String, dynamic>? activeTrip(List<dynamic> trips, DateTime now) {
  final today = dayOnly(now);
  Map<String, dynamic>? best;
  for (final trip in trips) {
    final start = parseDay(trip['startDate']);
    if (start == null || start.isAfter(today)) continue;
    if ((parseDay(trip['endDate']) ?? start).isBefore(today)) continue;
    if (best == null || start.isAfter(parseDay(best['startDate'])!)) best = trip as Map<String, dynamic>;
  }
  return best;
}

/// Sunucuya ulaşılamayınca kayıtlı planın üstünde görünen not.
class OfflineNote extends StatelessWidget {
  const OfflineNote({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(color: cs.surfaceContainerHigh, borderRadius: BorderRadius.circular(16)),
      child: Row(children: [
        Icon(Icons.cloud_off_outlined, size: 20, color: cs.onSurfaceVariant),
        const SizedBox(width: 12),
        Expanded(
          child: Text(t("Zaino'ya ulaşılamadı. Telefonundaki kayıtlı planı görüyorsun.",
              'Could not reach Zaino. You are seeing the plan saved on your phone.')),
        ),
      ]),
    );
  }
}
