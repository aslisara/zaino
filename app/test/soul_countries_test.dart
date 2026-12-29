import 'package:exploreworld_app/country_soul.dart';
import 'package:exploreworld_app/main.dart' show authToken;
import 'package:exploreworld_app/retry.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _italy = '[{"code":"IT","nameTr":"İtalya","nameEn":"Italy"}]';
const _greece = '[{"code":"GR","nameTr":"Yunanistan","nameEn":"Greece"}]';

void main() {
  testWidgets('sunucu uyurken kayıtlı liste görünür, uyanınca yenilenir ve saklanır', (tester) async {
    SharedPreferences.setMockInitialValues({'soul_countries': _italy});
    var calls = 0;
    final client = MockClient((_) async => ++calls < 3
        ? http.Response('', 503)
        : http.Response(_greece, 200, headers: {'content-type': 'application/json; charset=utf-8'}));

    await http.runWithClient(() async {
      loadSoulCountries();
      loadSoulCountries(); // süren deneme varken ikincisi başlamaz
      await tester.pump();
      expect(soulCountries.value, {'İtalya': 'IT'});
      expect(calls, 1);

      await tester.pump(kWakeWaits[0]);
      expect(calls, 2);
      await tester.pump(kWakeWaits[1]);
      await tester.pump();
      expect(soulCountries.value, {'Yunanistan': 'GR'});
      expect((await SharedPreferences.getInstance()).getString('soul_countries'), _greece);

      await loadSoulCountries();
      expect(calls, 3);
    }, () => client);
  });

  test('retryUntilLoaded: denemeler bitince ya da hesap değişince durur', () async {
    const waits = [Duration.zero, Duration.zero];
    var calls = 0;
    await retryUntilLoaded(() async => ++calls > 9, waits: waits);
    expect(calls, 3);

    calls = 0;
    authToken = 'a';
    final run = retryUntilLoaded(() async => ++calls > 9, waits: waits);
    authToken = null;
    await run;
    expect(calls, 1);
  });
}
