import 'dart:convert';

import 'package:exploreworld_app/open_now.dart';
import 'package:exploreworld_app/today.dart';
import 'package:exploreworld_app/trip_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Map<String, dynamic> _summary(int id, String? start, String? end) =>
    {'id': id, 'city': 'Viyana', 'startDate': start, 'endDate': end};

Map<String, dynamic> _stop(int id, String name, [double? lat, double? lon]) =>
    {'id': id, 'name': name, 'latitude': lat, 'longitude': lon, 'note': null};

final _trip = {
  ..._summary(1, '2027-05-14', '2027-05-15'),
  'title': 'Viyana',
  'days': [
    {
      'dayNumber': 1,
      'stops': [_stop(11, 'Stephansdom', 48.2085, 16.3731), _stop(12, 'Hofburg', 48.2065, 16.3655)],
    },
    {
      'dayNumber': 2,
      'stops': [_stop(21, 'Belvedere')],
    },
  ],
};

void main() {
  test('placeUrl: Türkçe harfli ve & içeren adı bozmaz', () {
    final url = placeUrl('Café & Müze', 'İzmir');
    expect(url.toString(), startsWith('https://www.google.com/maps/search/?api=1&query='));
    expect(url.queryParameters['query'], 'Café & Müze, İzmir');
  });

  test('activeTrip: ilk ve son gün dahil, tarihsiz gezi hariç', () {
    final trips = [_summary(1, null, null), _summary(2, '2027-05-14', '2027-05-16')];
    expect(activeTrip(trips, DateTime(2027, 5, 13, 23)), isNull);
    expect(activeTrip(trips, DateTime(2027, 5, 14, 0, 5))?['id'], 2);
    expect(activeTrip(trips, DateTime(2027, 5, 16, 23, 59))?['id'], 2);
    expect(activeTrip(trips, DateTime(2027, 5, 17)), isNull);
  });

  test('tripDayNumber: yaz saatine geçişte de doğru sayar', () {
    expect(tripDayNumber(DateTime(2027, 3, 27), DateTime(2027, 3, 29, 0, 30)), 3);
  });

  test('distanceLabel: yakını metre, uzağı km yazar, yeri bilinmeyende boş', () {
    expect(distanceLabel(_stop(1, 'a', 48.2085, 16.3731), _stop(2, 'b', 48.2065, 16.3655)), '650 m');
    expect(distanceLabel(_stop(1, 'a', 48.1845, 16.3122), _stop(2, 'b', 48.1985, 16.3633)), '4,1 km');
    expect(distanceLabel(_stop(1, 'a'), _stop(2, 'b', 48.2, 16.3)), isNull);
  });

  test('saveTrips: silinen gezinin kopyası kalmaz, çıkışta hepsi gider', () async {
    SharedPreferences.setMockInitialValues({'lang': 'tr'});
    await TripStore.saveTrip({'id': 1});
    await TripStore.saveTrip({'id': 2});
    await TripStore.saveTrips([_summary(2, null, null)]);
    expect(await TripStore.trip(1), isNull);
    expect(await TripStore.trip(2), isNotNull);
    await TripStore.clear();
    expect(await TripStore.trips(), isEmpty);
    expect(await TripStore.trip(2), isNull);
    expect((await SharedPreferences.getInstance()).getString('lang'), 'tr');
  });

  // Testte sunucu yok: ekran internetsizmiş gibi telefondaki kopyayla çalışır.
  testWidgets('Bugün internetsiz açılır, durak işaretlenince sıradakine geçer', (tester) async {
    SharedPreferences.setMockInitialValues({'saved_trip_1': jsonEncode(_trip)});
    await tester.pumpWidget(MaterialApp(home: TodayPage(tripId: 1, now: DateTime(2027, 5, 14, 10))));
    await tester.pumpAndSettle();

    expect(find.byType(OfflineNote), findsOneWidget);
    expect(find.text('İlk durak'), findsOneWidget);
    expect(find.text('Açık mı?'), findsOneWidget);
    await tester.tap(find.text('Gezdim'));
    await tester.pumpAndSettle();
    expect(find.text('Sıradaki durak'), findsOneWidget);
    expect(find.textContaining('650 m'), findsOneWidget);
    await tester.tap(find.text('Gezdim'));
    await tester.pumpAndSettle();
    expect(find.text('Bugünlük bu kadar'), findsOneWidget);
    expect(find.text('Yarın ilk durak: Belvedere'), findsOneWidget);
    expect(await TripStore.done(1), {'11', '12'});
  });
}
