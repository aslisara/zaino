import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

import 'l10n.dart';
import 'main.dart' show baseUrl, authHeaders, kCoral, kIce, kInk, kNavy;
import 'notes.dart';
import 'open_now.dart';
import 'trip_dates.dart';
import 'trip_store.dart';

/// Gezinin kaçıncı günündeyiz (1'den başlar).
int tripDayNumber(DateTime start, DateTime now) {
  // Saat farkı ve yaz saati günü kaydırmasın diye UTC gün olarak sayılır.
  int days(DateTime d) => DateTime.utc(d.year, d.month, d.day).millisecondsSinceEpoch ~/ Duration.millisecondsPerDay;
  return days(now) - days(start) + 1;
}

/// İki durak arası kuş uçuşu uzaklık; birinin yeri bilinmiyorsa null.
String? distanceLabel(Map a, Map b) {
  LatLng? pos(Map s) {
    final lat = (s['latitude'] as num?)?.toDouble(), lon = (s['longitude'] as num?)?.toDouble();
    return lat == null || lon == null ? null : LatLng(lat, lon);
  }

  final p = pos(a), q = pos(b);
  if (p == null || q == null) return null;
  final m = const Distance().as(LengthUnit.Meter, p, q);
  if (m < 1000) return '${(m / 50).ceil() * 50} m';
  final km = (m / 1000).toStringAsFixed(1);
  return '${appLang.value == 'en' ? km : km.replaceAll('.', ',')} km';
}

/// Seyahatlerim'in tepesindeki kart: bugün gezideysen günün planına götürür.
class TodayCard extends StatelessWidget {
  const TodayCard({super.key, required this.trip, required this.onTap});
  final Map<String, dynamic> trip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final n = tripDayNumber(parseDay(trip['startDate'])!, DateTime.now());
    return Card(
      color: kNavy,
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(t('Bugün, $n. gün', 'Today, day $n'), style: const TextStyle(color: kIce, fontSize: 15)),
                const SizedBox(height: 4),
                Text('${trip['city']}',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: Colors.white)),
              ]),
            ),
            const CircleAvatar(backgroundColor: kCoral, foregroundColor: kInk, child: Icon(Icons.arrow_forward)),
          ]),
        ),
      ),
    );
  }
}

/// Yoldayken açılan ekran: sıradaki durak, yolu ve günün geri kalanı. İnternetsiz de çalışır.
class TodayPage extends StatefulWidget {
  const TodayPage({super.key, required this.tripId, this.now});
  final dynamic tripId;

  /// Testler için; boşsa bugünün tarihi.
  final DateTime? now;

  @override
  State<TodayPage> createState() => _TodayPageState();
}

class _TodayPageState extends State<TodayPage> {
  Map<String, dynamic>? _trip;
  Set<String> _done = {};
  bool _offline = false;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _failed = false);
    final done = await TripStore.done(widget.tripId);
    final saved = await TripStore.trip(widget.tripId);
    if (!mounted) return;
    setState(() {
      _done = done;
      _trip = saved ?? _trip;
    });
    try {
      final res = await http.get(Uri.parse('$baseUrl/api/trips/${widget.tripId}'), headers: authHeaders());
      if (res.statusCode != 200) throw Exception(res.statusCode);
      final trip = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
      await TripStore.saveTrip(trip);
      if (mounted) {
        setState(() {
          _trip = trip;
          _offline = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _trip == null ? _failed = true : _offline = true);
    }
  }

  void _toggle(Map stop) {
    final id = '${stop['id']}';
    setState(() => _done = _done.contains(id) ? ({..._done}..remove(id)) : {..._done, id});
    TripStore.saveDone(widget.tripId, _done).ignore();
  }

  void _directions(Map stop) => launchUrl(
        Uri.parse('https://www.google.com/maps/dir/?api=1&destination='
            '${Uri.encodeComponent('${stop['name']}, ${_trip!['city']}')}'),
        mode: LaunchMode.externalApplication,
      );

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(t('Bugün', 'Today'))),
        body: _failed
            ? ErrorNote(
                t("Zaino'ya ulaşılamadı. Bağlantını kontrol edip tekrar dene.",
                    'Could not reach Zaino. Check your connection and try again.'),
                onRetry: _load)
            : _trip == null
                ? WaitingNote(t('Gününü açıyorum...', 'Opening your day...'))
                : _day(context, _trip!),
      );

  Widget _day(BuildContext context, Map<String, dynamic> trip) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final now = widget.now ?? DateTime.now();
    final start = parseDay(trip['startDate']);
    final n = start == null ? 1 : tripDayNumber(start, now);
    final days = (trip['days'] as List).cast<Map<String, dynamic>>();
    List<Map> stopsOf(int day) => [
          for (final d in days)
            if (d['dayNumber'] == day) ...(d['stops'] as List).cast<Map>(),
        ];
    final stops = stopsOf(n);
    final next = stops.indexWhere((s) => !_done.contains('${s['id']}'));
    final tomorrow = stopsOf(n + 1);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
      children: [
        if (_offline) const OfflineNote(),
        Text('${trip['city']}', style: tt.headlineMedium),
        const SizedBox(height: 2),
        Text(t('$n. gün, ${dayLabel(now)}', 'Day $n, ${dayLabel(now)}'),
            style: TextStyle(fontSize: 16, color: cs.onSurfaceVariant)),
        const SizedBox(height: 20),
        if (stops.isEmpty)
          _message(context, t('Bugün planın boş', 'Nothing planned today'),
              t('Canın nereye isterse. Durak eklemek için geziyi aç.', 'Go wherever you like. Open the trip to add stops.'))
        else if (next < 0)
          _message(
              context,
              t('Bugünlük bu kadar', "That's it for today"),
              tomorrow.isEmpty
                  ? t('Bütün durakları gezdin.', 'You visited every stop.')
                  : t('Yarın ilk durak: ${tomorrow.first['name']}', 'First stop tomorrow: ${tomorrow.first['name']}'))
        else
          _next(context, stops, next),
        const SizedBox(height: 24),
        for (var i = 0; i < stops.length; i++) _row(context, stops[i], i),
      ],
    );
  }

  Widget _panel(List<Widget> children) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(color: kNavy, borderRadius: BorderRadius.circular(24)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
      );

  Widget _message(BuildContext context, String title, String text) => _panel([
        Text(title, style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: Colors.white)),
        const SizedBox(height: 8),
        Text(text, style: const TextStyle(color: kIce, fontSize: 16, height: 1.45)),
      ]);

  Widget _next(BuildContext context, List<Map> stops, int i) {
    final s = stops[i];
    final note = '${s['note'] ?? ''}'.trim();
    final far = i == 0 ? null : distanceLabel(stops[i - 1], s);
    return _panel([
      Text(i == 0 ? t('İlk durak', 'First stop') : t('Sıradaki durak', 'Next stop'),
          style: const TextStyle(color: kIce, fontSize: 15)),
      const SizedBox(height: 6),
      Text('${s['name']}', style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: Colors.white)),
      if (note.isNotEmpty) ...[
        const SizedBox(height: 8),
        Text(note, style: const TextStyle(color: kIce, fontSize: 16, height: 1.45)),
      ],
      if (far != null) ...[
        const SizedBox(height: 12),
        Text(t('Önceki duraktan kuş uçuşu $far', '$far from the last stop, as the crow flies'),
            style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600)),
      ],
      const SizedBox(height: 20),
      Wrap(spacing: 10, runSpacing: 10, children: [
        FilledButton.icon(
          onPressed: () => _directions(s),
          icon: const Icon(Icons.directions_walk),
          label: Text(t('Yol tarifi', 'Directions')),
        ),
        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(foregroundColor: Colors.white, side: const BorderSide(color: kIce)),
          onPressed: () => _toggle(s),
          icon: const Icon(Icons.check),
          label: Text(t('Gezdim', 'Visited')),
        ),
        OpenNowButton(
          name: s['name'],
          city: _trip!['city'],
          style: TextButton.styleFrom(foregroundColor: Colors.white),
        ),
      ]),
    ]);
  }

  Widget _row(BuildContext context, Map s, int i) {
    final cs = Theme.of(context).colorScheme;
    final done = _done.contains('${s['id']}');
    return Material(
      type: MaterialType.transparency,
      child: CheckboxListTile(
        contentPadding: EdgeInsets.zero,
        value: done,
        onChanged: (_) => _toggle(s),
        secondary: CircleAvatar(
          radius: 16,
          backgroundColor: done ? cs.surfaceContainerHighest : kCoral,
          foregroundColor: done ? cs.onSurfaceVariant : kInk,
          child: Text('${i + 1}', style: const TextStyle(fontWeight: FontWeight.w600)),
        ),
        title: Text('${s['name']}',
            style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: done ? cs.onSurfaceVariant : null,
                decoration: done ? TextDecoration.lineThrough : null)),
      ),
    );
  }
}
