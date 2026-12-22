import 'package:exploreworld_app/l10n.dart';
import 'package:exploreworld_app/packing_rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUp(() => appLang.value = 'tr');
  final today = DateTime(2027, 4, 10);
  List<String> ids(BagContext c) => buildPackingList(c).map((i) => i.id).toList();

  test('mevsim ay ve yarımküreye göre bulunur', () {
    expect(seasonFor(DateTime(2027, 1, 5), 41.9), Season.winter);
    expect(seasonFor(DateTime(2027, 4, 5), 41.9), Season.spring);
    expect(seasonFor(DateTime(2027, 7, 5), 41.9), Season.summer);
    expect(seasonFor(DateTime(2027, 7, 5), -33.9), Season.winter);
    expect(seasonFor(DateTime(2027, 12, 20), -25.0), Season.summer);
  });

  test('ilkbaharda İtalya: pasaport, şal, yağmurluk, L tipi priz; ayakkabı notu ülkeye özel', () {
    final list = buildPackingList(BagContext(
        country: 'İtalya', city: 'Roma', days: 4, start: DateTime(2027, 4, 20), latitude: 42.8, today: today));
    final byId = {for (final i in list) i.id: i};
    expect(byId.keys, containsAll(['passport', 'shawl', 'rain', 'layer', 'shoes', 'water', 'power', 'adapter']));
    expect(byId.keys, isNot(contains('laundry')));
    expect(byId['shoes']!.note, contains('Arnavut'));
    expect(byId['water']!.note, contains('Roma'));
    expect(byId['adapter']!.note, contains('L tipi'));
  });

  test('yurt içinde pasaport ve priz dönüştürücü önerilmez', () {
    final i = ids(BagContext(country: 'Türkiye', city: 'Göreme', days: 3, start: DateTime(2027, 1, 8), latitude: 39, today: today));
    expect(i, contains('id'));
    expect(i, isNot(contains('passport')));
    expect(i, isNot(contains('adapter')));
    expect(i, containsAll(['coat', 'hat', 'rain']));
  });

  test('hava tahmini varsa mevsimin önüne geçer', () {
    final list = buildPackingList(BagContext(
        country: 'İspanya', city: 'Sevilla', days: 3, start: DateTime(2027, 4, 12), latitude: 40,
        forecast: const TripForecast(minTemp: 14, maxTemp: 29, rainyDays: 0), today: today));
    final i = list.map((e) => e.id).toList();
    expect(i, contains('sun'));
    expect(i, isNot(contains('rain')));
    expect(i, isNot(contains('coat')));
    expect(list.firstWhere((e) => e.id == 'sun').note, contains('29'));
  });

  test('yağmurlu tahminde gün sayısı yazılır; uzun gezide deterjan eklenir', () {
    final list = buildPackingList(BagContext(
        country: 'Birleşik Krallık', city: 'Londra', days: 6, start: DateTime(2027, 7, 1), latitude: 54,
        forecast: const TripForecast(minTemp: 12, maxTemp: 21, rainyDays: 2), today: today));
    final byId = {for (final i in list) i.id: i};
    expect(byId['rain']!.note, contains('2 gün'));
    expect(byId['adapter']!.note, contains('G tipi'));
    expect(byId.keys, contains('laundry'));
  });

  test('tarih yoksa bugünün mevsimi kullanılır; güney yarımkürede ters', () {
    final i = ids(BagContext(country: 'Avustralya', latitude: -25, today: DateTime(2027, 1, 10)));
    expect(i, contains('sun')); // ocak = güneyde yaz
    expect(i, isNot(contains('coat')));
  });

  test('İngilizce metinler', () {
    appLang.value = 'en';
    final list = buildPackingList(BagContext(country: 'Japonya', latitude: 36, today: today));
    expect(list.first.title, 'Passport');
    expect(list.firstWhere((e) => e.id == 'adapter').note, contains('A/B'));
  });
}
