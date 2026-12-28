import 'package:flutter/material.dart';

import 'l10n.dart';
import 'trip_dates.dart';

/// Seyahat takvimi: ay görünümünde gezilerin günleri işaretlenir, altında
/// seçilen günün ve yaklaşan gezilerin listesi yer alır.
class TripCalendarPage extends StatefulWidget {
  /// /api/trips özet listesi (startDate/endDate alanlarıyla).
  final List<dynamic> trips;
  final void Function(dynamic tripId) onOpenTrip;

  const TripCalendarPage({super.key, required this.trips, required this.onOpenTrip});

  @override
  State<TripCalendarPage> createState() => _TripCalendarPageState();
}

class _DatedTrip {
  final Map<String, dynamic> raw;
  final DateTime start;
  final DateTime end;
  final Color color;
  _DatedTrip(this.raw, this.start, this.end, this.color);

  bool covers(DateTime day) => !day.isBefore(start) && !day.isAfter(end);
}

class _TripCalendarPageState extends State<TripCalendarPage> {
  static const _palette = [
    Color(0xFF00897B), Color(0xFF5E35B1), Color(0xFFF4511E), Color(0xFF1E88E5),
    Color(0xFFC0CA33), Color(0xFFD81B60), Color(0xFF6D4C41), Color(0xFF00ACC1),
  ];

  late final List<_DatedTrip> _dated;
  late int _undated;
  late DateTime _month;
  late DateTime _selected;

  @override
  void initState() {
    super.initState();
    _dated = [];
    _undated = 0;
    for (final tr in widget.trips) {
      final m = tr as Map<String, dynamic>;
      final start = parseDay(m['startDate']);
      if (start == null) {
        _undated++;
        continue;
      }
      final end = parseDay(m['endDate']) ?? start;
      _dated.add(_DatedTrip(m, start, end, _palette[(m['id'] as num? ?? 0).toInt() % _palette.length]));
    }
    _dated.sort((a, b) => a.start.compareTo(b.start));
    final today = dayOnly(DateTime.now());
    _selected = today;
    // Bu ay gezi yoksa ilk yaklaşan gezinin ayını göster.
    final next = _dated.where((d) => !d.end.isBefore(today)).firstOrNull;
    final anchor = _dated.any((d) => d.start.year == today.year && d.start.month == today.month) || next == null
        ? today
        : next.start;
    _month = DateTime(anchor.year, anchor.month);
  }

  List<_DatedTrip> _on(DateTime day) => _dated.where((d) => d.covers(day)).toList();

  void _shiftMonth(int delta) => setState(() => _month = DateTime(_month.year, _month.month + delta));

  @override
  Widget build(BuildContext context) {
    final today = dayOnly(DateTime.now());
    final upcoming = _dated.where((d) => !d.end.isBefore(today)).toList();
    final selectedTrips = _on(_selected);
    return Scaffold(
      appBar: AppBar(
        title: Text(t('Seyahat takvimi', 'Trip calendar')),
        actions: [
          IconButton(
            tooltip: t('Bugün', 'Today'),
            icon: const Icon(Icons.today),
            onPressed: () => setState(() {
              _selected = today;
              _month = DateTime(today.year, today.month);
            }),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
        children: [
          _header(),
          _weekdayRow(),
          _grid(today),
          const SizedBox(height: 12),
          if (selectedTrips.isNotEmpty) ...[
            _sectionTitle(dayLabel(_selected)),
            for (final d in selectedTrips) _tripTile(d, highlightDay: _selected),
            const SizedBox(height: 8),
          ],
          _sectionTitle(t('Yaklaşan geziler', 'Upcoming trips')),
          if (upcoming.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
              child: Text(t('Şimdilik tarihi belli bir gezin yok.', 'No dated trips ahead for now.')),
            ),
          for (final d in upcoming) _tripTile(d),
          if (_undated > 0)
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 12, 4, 0),
              child: Text(
                t('$_undated gezinin tarihi yok. Gezi sayfasından tarih seçince takvimde görünür.',
                    '$_undated trip(s) have no date. Pick a date on the trip page to see them here.'),
                style: TextStyle(color: Theme.of(context).colorScheme.outline),
              ),
            ),
        ],
      ),
    );
  }

  Widget _header() {
    final title = appLang.value == 'en'
        ? '${const ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'][_month.month - 1]} ${_month.year}'
        : '${const ['Ocak', 'Şubat', 'Mart', 'Nisan', 'Mayıs', 'Haziran', 'Temmuz', 'Ağustos', 'Eylül', 'Ekim', 'Kasım', 'Aralık'][_month.month - 1]} ${_month.year}';
    return Row(
      children: [
        IconButton(
          tooltip: t('Önceki ay', 'Previous month'),
          icon: const Icon(Icons.chevron_left),
          onPressed: () => _shiftMonth(-1),
        ),
        Expanded(
          child: Text(title,
              textAlign: TextAlign.center, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
        ),
        IconButton(
          tooltip: t('Sonraki ay', 'Next month'),
          icon: const Icon(Icons.chevron_right),
          onPressed: () => _shiftMonth(1),
        ),
      ],
    );
  }

  Widget _weekdayRow() {
    final style = TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.outline);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          for (var w = 1; w <= 7; w++)
            Expanded(child: Center(child: Text(weekdayShort(w), style: style))),
        ],
      ),
    );
  }

  Widget _grid(DateTime today) {
    final cs = Theme.of(context).colorScheme;
    final first = DateTime(_month.year, _month.month, 1);
    final daysInMonth = DateTime(_month.year, _month.month + 1, 0).day;
    final leading = first.weekday - 1; // Pazartesi ile başlayan hafta
    final cells = ((leading + daysInMonth) / 7).ceil() * 7;
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: cells,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 7, childAspectRatio: 0.95),
      itemBuilder: (context, i) {
        final dayNum = i - leading + 1;
        if (dayNum < 1 || dayNum > daysInMonth) return const SizedBox.shrink();
        final day = DateTime(_month.year, _month.month, dayNum);
        final trips = _on(day);
        final isSelected = day == _selected;
        final isToday = day == today;
        return InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: () => setState(() => _selected = day),
          child: Container(
            margin: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              color: isSelected
                  ? cs.primaryContainer
                  : trips.isNotEmpty
                      ? trips.first.color.withValues(alpha: 0.14)
                      : null,
              borderRadius: BorderRadius.circular(10),
              border: isToday ? Border.all(color: cs.primary, width: 1.5) : null,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('$dayNum',
                    style: TextStyle(
                      fontWeight: trips.isNotEmpty || isToday ? FontWeight.w700 : FontWeight.w400,
                      color: isSelected ? cs.onPrimaryContainer : null,
                    )),
                const SizedBox(height: 3),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (final d in trips.take(3))
                      Container(
                        width: 6,
                        height: 6,
                        margin: const EdgeInsets.symmetric(horizontal: 1),
                        decoration: BoxDecoration(color: d.color, shape: BoxShape.circle),
                      ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _sectionTitle(String text) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 8, 4, 4),
        child: Text(text, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
      );

  Widget _tripTile(_DatedTrip d, {DateTime? highlightDay}) {
    final dayIndex = highlightDay == null ? null : highlightDay.difference(d.start).inDays + 1;
    final where = '${d.raw['city'] ?? ''}, ${d.raw['country'] ?? ''}';
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: ListTile(
        leading: CircleAvatar(backgroundColor: d.color, child: const Icon(Icons.luggage, color: Colors.white)),
        title: Text('${d.raw['title'] ?? ''}', style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(dayIndex != null
            ? '$where · ${t('$dayIndex. gün', 'Day $dayIndex')}'
            : '$where · ${rangeLabel(d.start, d.end)}'),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => widget.onOpenTrip(d.raw['id']),
      ),
    );
  }
}
