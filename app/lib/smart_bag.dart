import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'explore.dart' show kCountries;
import 'l10n.dart';
import 'main.dart' show baseUrl, authHeaders, kDisplayFont, kCardNavy, kCoral, kIce, kInk;
import 'names_en.dart';
import 'packing_rules.dart';
import 'trip_dates.dart';
import 'trip_store.dart';

// ---------------- Akıllı çanta ----------------

double _latitudeOf(String country) {
  for (final c in kCountries) {
    if (c.name == country) return c.lat;
  }
  return 40;
}

/// Gezinin bir günü önümüzdeki 16 günün içinde mi (tahmin ancak o kadar ileriyi görür)?
bool inForecastWindow(DateTime start, int days) {
  final today = dayOnly(DateTime.now());
  final from = dayOnly(start);
  final to = from.add(Duration(days: days - 1));
  return !to.isBefore(today) && !from.isAfter(today.add(const Duration(days: 15)));
}

/// Gezi 16 gün içindeyse Open-Meteo'dan o günlerin tahminini alır; değilse ya da alınamazsa null.
Future<TripForecast?> fetchTripForecast(String city, String country, DateTime start, int days) async {
  if (!inForecastWindow(start, days)) return null;
  final today = dayOnly(DateTime.now());
  final last = today.add(const Duration(days: 15));
  var from = dayOnly(start);
  var to = from.add(Duration(days: days - 1));
  if (from.isBefore(today)) from = today;
  if (to.isAfter(last)) to = last;
  try {
    final g = await http
        .get(Uri.parse('https://geocoding-api.open-meteo.com/v1/search'
            '?name=${Uri.encodeQueryComponent(city)}&count=1&language=tr&format=json'))
        .timeout(const Duration(seconds: 12));
    final results = (jsonDecode(utf8.decode(g.bodyBytes))['results'] as List?) ?? const [];
    if (results.isEmpty) return null;
    final p = results.first as Map;
    final w = await http
        .get(Uri.parse('https://api.open-meteo.com/v1/forecast'
            '?latitude=${p['latitude']}&longitude=${p['longitude']}'
            '&daily=temperature_2m_max,temperature_2m_min,precipitation_probability_max'
            '&timezone=auto&start_date=${isoDay(from)}&end_date=${isoDay(to)}'))
        .timeout(const Duration(seconds: 12));
    if (w.statusCode != 200) return null;
    final d = jsonDecode(utf8.decode(w.bodyBytes))['daily'] as Map<String, dynamic>;
    double pick(String k, bool max) => (d[k] as List)
        .whereType<num>()
        .map((e) => e.toDouble())
        .reduce((a, b) => max ? (a > b ? a : b) : (a < b ? a : b));
    final rainy = (d['precipitation_probability_max'] as List).whereType<num>().where((v) => v >= 50).length;
    return TripForecast(
      minTemp: pick('temperature_2m_min', false),
      maxTemp: pick('temperature_2m_max', true),
      rainyDays: rainy,
    );
  } catch (_) {
    return null;
  }
}

/// Gezinin çantası. Bir geziden ya da (gezi yoksa) yalnızca ülkeden açılır.
class SmartBagPage extends StatefulWidget {
  final String country;
  final String? city;
  final int? days;
  final DateTime? start;
  final String storageKey;

  const SmartBagPage({super.key, required this.country, this.city, this.days, this.start, required this.storageKey});

  factory SmartBagPage.forTrip(Map<String, dynamic> trip) {
    final days = (trip['days'] is List) ? (trip['days'] as List).length : (trip['dayCount'] as num?)?.toInt();
    return SmartBagPage(
      country: '${trip['country'] ?? ''}',
      city: trip['city'] as String?,
      days: days,
      start: parseDay(trip['startDate']),
      storageKey: 'trip-${trip['id']}',
    );
  }

  /// Ülke sayfasından: o ülkeye yaklaşan bir gezin varsa onun çantası, yoksa ülkenin genel çantası.
  static Future<void> openForCountry(BuildContext context, String country) async {
    final nav = Navigator.of(context);
    Map<String, dynamic>? trip;
    try {
      final res = await http.get(Uri.parse('$baseUrl/api/trips'), headers: authHeaders());
      if (res.statusCode == 200) {
        final today = dayOnly(DateTime.now());
        final candidates = (jsonDecode(utf8.decode(res.bodyBytes)) as List)
            .cast<Map<String, dynamic>>()
            .where((t) => t['country'] == country)
            .toList();
        // Önce tarihi gelmemiş en yakın gezi, sonra tarihsiz gezi.
        candidates.sort((a, b) {
          final da = parseDay(a['startDate']), db = parseDay(b['startDate']);
          if (da == null && db == null) return 0;
          if (da == null) return 1;
          if (db == null) return -1;
          return da.compareTo(db);
        });
        trip = candidates.where((t) {
          final end = parseDay(t['endDate']);
          return end == null || !end.isBefore(today);
        }).firstOrNull;
      }
    } catch (_) {}
    nav.push(MaterialPageRoute(
      builder: (_) => trip != null
          ? SmartBagPage.forTrip(trip)
          : SmartBagPage(country: country, storageKey: 'country-$country'),
    ));
  }

  @override
  State<SmartBagPage> createState() => _SmartBagPageState();
}

class _SmartBagPageState extends State<SmartBagPage> {
  TripForecast? _forecast;
  bool _forecastTried = false;
  Set<String> _checked = {};
  List<Map<String, String>> _custom = [];

  String get _prefKey => '${TripStore.bag}${widget.storageKey}';

  @override
  void initState() {
    super.initState();
    _restore();
    if (widget.start != null && widget.city != null) {
      fetchTripForecast(widget.city!, widget.country, widget.start!, widget.days ?? 1).then((f) {
        if (mounted) setState(() {
          _forecast = f;
          _forecastTried = true;
        });
      });
    } else {
      _forecastTried = true;
    }
  }

  Future<void> _restore() async {
    try {
      final p = await SharedPreferences.getInstance();
      final raw = p.getString(_prefKey);
      if (raw == null || !mounted) return;
      final j = jsonDecode(raw) as Map<String, dynamic>;
      setState(() {
        _checked = ((j['checked'] as List?) ?? const []).map((e) => '$e').toSet();
        _custom = ((j['custom'] as List?) ?? const [])
            .map((e) => {'id': '${e['id']}', 'title': '${e['title']}'})
            .toList();
      });
    } catch (_) {}
  }

  Future<void> _save() async {
    try {
      final p = await SharedPreferences.getInstance();
      await p.setString(_prefKey, jsonEncode({'checked': _checked.toList(), 'custom': _custom}));
    } catch (_) {}
  }

  void _toggle(String id) {
    setState(() => _checked.contains(id) ? _checked.remove(id) : _checked.add(id));
    _save();
  }

  Future<void> _addCustom() async {
    final ctrl = TextEditingController();
    final title = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(t('Eşya ekle', 'Add an item')),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          decoration: InputDecoration(hintText: t('Örneğin: Kulaklık', 'For example: Headphones')),
          onSubmitted: (v) => Navigator.pop(ctx, v),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(t('Vazgeç', 'Cancel'))),
          FilledButton(onPressed: () => Navigator.pop(ctx, ctrl.text), child: Text(t('Ekle', 'Add'))),
        ],
      ),
    );
    final v = title?.trim() ?? '';
    if (v.isEmpty) return;
    setState(() => _custom.add({'id': 'custom-${DateTime.now().microsecondsSinceEpoch}', 'title': v}));
    _save();
  }

  void _removeCustom(String id) {
    setState(() {
      _custom.removeWhere((c) => c['id'] == id);
      _checked.remove(id);
    });
    _save();
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final ink = dark ? Colors.white : kInk;
    final soft = dark ? const Color(0xFFB4BDD3) : const Color(0xFF4A5578);
    final ctx = BagContext(
      country: widget.country,
      city: widget.city,
      days: widget.days,
      start: widget.start,
      latitude: _latitudeOf(widget.country),
      forecast: _forecast,
      today: dayOnly(DateTime.now()),
    );
    final suggested = buildPackingList(ctx);
    final all = [
      ...suggested.map((i) => (id: i.id, title: i.title, note: i.note, custom: false)),
      ..._custom.map((c) => (id: c['id']!, title: c['title']!, note: '', custom: true)),
    ];
    final done = all.where((i) => _checked.contains(i.id)).length;
    final ratio = all.isEmpty ? 0.0 : done / all.length;

    final parts = <String>[
      if (widget.city != null) cityn(widget.city!),
      if (widget.days != null) t('${widget.days} gün', '${widget.days} days'),
      seasonName(ctx.season),
    ];
    final f = _forecast;
    final weather = f != null
        ? t('Tahmin: ${f.minTemp.round()}–${f.maxTemp.round()}°${f.rainyDays > 0 ? ', ${f.rainyDays} gün yağmur' : ', yağmur yok'}',
            'Forecast: ${f.minTemp.round()}–${f.maxTemp.round()}°${f.rainyDays > 0 ? ', rain on ${f.rainyDays} day(s)' : ', no rain'}')
        : widget.start == null
            ? t('Gezine tarih eklersen liste mevsime göre ayarlanır.', 'Add a date to your trip and the list follows the season.')
            : !_forecastTried
                ? t('Gökyüzüne bakıyorum...', 'Checking the sky...')
                : inForecastWindow(widget.start!, widget.days ?? 1)
                    ? t('Hava tahminine ulaşılamadı, listeni mevsime göre hazırladım.', 'The forecast is unavailable, so your list follows the season.')
                    : t('Hava tahmini, geziye 16 gün kala listeye eklenir.', 'The forecast is used once the trip is 16 days away.');

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addCustom,
        icon: const Icon(Icons.add),
        label: Text(t('Eşya ekle', 'Add item')),
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 96),
        children: [
          Container(
            color: dark ? kCardNavy : kIce,
            padding: const EdgeInsets.fromLTRB(8, 0, 20, 24),
            child: SafeArea(
              bottom: false,
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                IconButton(
                  tooltip: t('Geri', 'Back'),
                  icon: const Icon(Icons.arrow_back),
                  onPressed: () => Navigator.maybePop(context),
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 16),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(t('${widget.country} çantam', 'My ${cn(widget.country)} bag'),
                            style: TextStyle(fontFamily: kDisplayFont, fontSize: 36, fontWeight: FontWeight.w800, height: 1.1, color: ink, letterSpacing: -0.5)),
                        const SizedBox(height: 10),
                        Text(parts.join(', '), style: TextStyle(color: ink, fontSize: 15)),
                        const SizedBox(height: 4),
                        Text(weather, style: TextStyle(color: soft, fontSize: 14)),
                      ]),
                    ),
                    const SizedBox(width: 12),
                    SizedBox(
                      width: 96,
                      height: 112,
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(end: ratio),
                        duration: const Duration(milliseconds: 400),
                        builder: (_, v, __) => CustomPaint(painter: _BackpackPainter(v, ink)),
                      ),
                    ),
                  ]),
                ),
              ]),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 4),
            child: Text(
                t('${all.length} eşyadan $done tanesi çantada', '$done of ${all.length} items packed'),
                style: TextStyle(color: ink, fontSize: 16, fontWeight: FontWeight.w800)),
          ),
          for (final i in all)
            Column(children: [
              CheckboxListTile(
                value: _checked.contains(i.id),
                onChanged: (_) => _toggle(i.id),
                controlAffinity: ListTileControlAffinity.leading,
                contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                title: Text(i.title, style: TextStyle(fontWeight: FontWeight.w800, color: ink)),
                subtitle: i.note.isEmpty ? null : Text(i.note, style: TextStyle(color: soft)),
                secondary: i.custom
                    ? IconButton(
                        tooltip: t('Kaldır', 'Remove'),
                        icon: const Icon(Icons.close),
                        onPressed: () => _removeCustom(i.id),
                      )
                    : null,
              ),
              const Divider(height: 1, indent: 20, endIndent: 20),
            ]),
        ],
      ),
    );
  }
}

/// Doldukça mercana boyanan sırt çantası.
class _BackpackPainter extends CustomPainter {
  final double fill;
  final Color line;
  _BackpackPainter(this.fill, this.line);

  @override
  void paint(Canvas canvas, Size s) {
    final w = s.width, h = s.height;
    final body = RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.08, h * 0.16, w * 0.84, h * 0.8), Radius.circular(w * 0.22));
    canvas.drawRRect(body, Paint()..color = Colors.white);
    canvas.save();
    canvas.clipRRect(body);
    final top = body.top + body.height * (1 - fill.clamp(0.0, 1.0));
    canvas.drawRect(Rect.fromLTRB(body.left, top, body.right, body.bottom), Paint()..color = kCoral);
    canvas.restore();
    final stroke = Paint()
      ..color = line
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.06;
    canvas.drawRRect(body, stroke);
    canvas.drawArc(Rect.fromLTWH(w * 0.32, 0, w * 0.36, h * 0.3), 3.14159, 3.14159, false, stroke);
    final pocket = RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.24, h * 0.56, w * 0.52, h * 0.24), Radius.circular(w * 0.06));
    canvas.drawRRect(pocket, stroke);
    canvas.drawLine(Offset(w * 0.24, h * 0.66), Offset(w * 0.76, h * 0.66), stroke);
  }

  @override
  bool shouldRepaint(covariant _BackpackPainter old) => old.fill != fill || old.line != line;
}
