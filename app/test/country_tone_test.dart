import 'package:exploreworld_app/country_tone.dart';
import 'package:exploreworld_app/explore.dart';
import 'package:exploreworld_app/retry.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('renk verilen her ülke listede var, kodlar tekrar etmiyor', () {
    final names = {for (final c in kCountries) c.name};
    expect(names, containsAll(kCountryTones.keys));
    expect({for (final t in kCountryTones.values) t.code}.length, kCountryTones.length);
    expect(toneForCode('PT'), same(kCountryTones['Portekiz']));
    expect(toneForCode('XX'), isNull);
  });

  test('beyaz yazı her ülkenin renginde okunur (karşıtlık en az 4,5)', () {
    for (final e in kCountryTones.entries) {
      final contrast = 1.05 / (e.value.color.computeLuminance() + 0.05);
      expect(contrast, greaterThanOrEqualTo(4.5), reason: e.key);
    }
  });

  Future<void> open(WidgetTester tester, Size size, String country) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(home: ExplorePage()));
    await tester.enterText(find.byType(TextField).last, country);
    await tester.pump();
    await tester.tap(find.widgetWithText(ChoiceChip, country));
    await tester.pump();
    await tester.pump(const Duration(seconds: 3));
  }

  /// Sayfayı kapatır, açılıştaki yeniden denemelerin bitmesini bekler (testte sunucu yok).
  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    for (final wait in kWakeWaits) {
      await tester.pump(wait);
    }
  }

  testWidgets('rengi olan ülkenin kartı kendi başlığıyla açılır', (tester) async {
    await open(tester, const Size(390, 760), 'Portekiz');
    expect(tester.widget<CountryToneHeader>(find.byType(CountryToneHeader)).tone.code, 'PT');
    await close(tester);
  });

  testWidgets('rengi olmayan ülkenin kartı eskisi gibi açılır', (tester) async {
    await open(tester, const Size(390, 760), 'Norveç');
    expect(find.byType(CountryToneHeader), findsNothing);
    expect(find.text('Oslo'), findsOneWidget);
    await close(tester);
  });

  testWidgets('klavye açıkken küçük telefonda taşma olmaz', (tester) async {
    await open(tester, const Size(360, 340), 'Portekiz');
    expect(tester.takeException(), isNull);
    await close(tester);
  });

  testWidgets('desenler çizilirken hata vermez', (tester) async {
    await tester.pumpWidget(Column(children: [
      for (final tone in kCountryTones.values)
        Expanded(child: CustomPaint(size: const Size(300, 20), painter: TonePainter(tone))),
    ]));
    expect(tester.takeException(), isNull);
  });
}
