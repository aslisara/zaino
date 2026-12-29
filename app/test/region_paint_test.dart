import 'package:exploreworld_app/explore.dart';
import 'package:exploreworld_app/l10n.dart';
import 'package:exploreworld_app/names_en.dart';
import 'package:exploreworld_app/region_paint.dart';
import 'package:exploreworld_app/stickers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> sticker(String country, [String? city]) => {'country': country, 'city': city};

/// Bölgenin ilk halkasının sınırları: güney, kuzey, batı, doğu.
(double, double, double, double) bounds(VisitedRegion r) {
  final lat = [for (var i = 0; i < r.rings.first.length; i += 2) r.rings.first[i]]..sort();
  final lon = [for (var i = 1; i < r.rings.first.length; i += 2) r.rings.first[i]]..sort();
  return (lat.first, lat.last, lon.first, lon.last);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('yazım farkı şehri değiştirmez', () {
    expect(foldPlace('İSTANBUL'), 'istanbul');
    expect(foldPlace('Český Krumlov'), foldPlace('cesky krumlov'));
    expect(foldPlace('Nukuʻalofa'), isNotEmpty);
  });

  test("Berlin, Brandenburg'la birlikte boyanır", () async {
    final (south, north, west, east) = bounds((await visitedRegions([sticker('Almanya', 'berlin')])).single);
    expect([south, west], everyElement(greaterThan(11)));
    expect(north - south, inInclusiveRange(1.5, 3));
    expect(east - west, inInclusiveRange(2.5, 4));
  });

  test('aynı bölgedeki şehirler tek kez boyanır, şehirsiz sticker boyanmaz', () async {
    final list = await visitedRegions([
      sticker('Almanya', 'Köln'),
      sticker('Almanya', 'Düsseldorf'),
      sticker('Almanya'),
      sticker('İtalya', ''),
    ]);
    expect(list.single.cities, ['Köln', 'Düsseldorf']);
  });

  test('uygulamadaki her şehrin bölgesi var (Türkçe ve İngilizce adıyla)', () async {
    for (final c in kCountries) {
      for (final city in c.cities) {
        appLang.value = 'en';
        final english = cityn(city);
        appLang.value = 'tr';
        for (final name in {city, english}) {
          expect(await visitedRegions([sticker(c.name, name)]), hasLength(1), reason: '${c.name}/$name');
        }
      }
    }
  });

  testWidgets('küre, boyanan bölgelerle hatasız çizilir', (tester) async {
    myStickers.value = [sticker('Almanya', 'Berlin'), sticker('Yeni Zelanda', 'Auckland'), sticker('Rusya', 'Moskova')];
    addTearDown(() => myStickers.value = []);
    await tester.runAsync(() async {
      await tester.pumpWidget(const MaterialApp(home: ExplorePage()));
      await visitedRegions(myStickers.value);
    });
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });
}
