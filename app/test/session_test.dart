import 'dart:convert';

import 'package:exploreworld_app/main.dart';
import 'package:exploreworld_app/password_reset.dart';
import 'package:exploreworld_app/session_client.dart';
import 'package:exploreworld_app/trip_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('401 yalnız açık oturumun isteğinde oturumu kapatır', () async {
    var expired = 0;
    final client = SessionClient(
      inner: MockClient((_) async => http.Response('', 401)),
      isCurrentSession: (r) => r.headers['Authorization'] == 'Bearer yeni',
      onExpired: () => expired++,
    );
    await client.get(Uri.parse('https://a.test'), headers: {'Authorization': 'Bearer eski'});
    expect(expired, 0);
    await client.get(Uri.parse('https://a.test'), headers: {'Authorization': 'Bearer yeni'});
    expect(expired, 1);
  });

  test('runWithClient içinde istemci kendini çağırmaz', () {
    http.runWithClient(() => http.Client().close(),
        () => SessionClient(isCurrentSession: (_) => false, onExpired: () {}));
  });

  test('çıkışta geziler ve çanta silinir, tercihler kalır', () async {
    SharedPreferences.setMockInitialValues(
        {'bag:country-İtalya': '{}', 'saved_trips': '[]', 'auth_token': 'x', 'lang': 'tr'});
    await saveSession(null);
    expect((await SharedPreferences.getInstance()).getKeys(), {'lang'});
    expect(await TripStore.trips(), isEmpty);
  });

  testWidgets('şifre yenileme: kod gönderilir, yanlış kod anlatılır', (tester) async {
    final paths = <String>[];
    await http.runWithClient(() async {
      await tester.pumpWidget(const MaterialApp(home: PasswordResetPage(email: 'a@example.com')));
      await tester.tap(find.text('Kod gönder'));
      await tester.pumpAndSettle();
      await tester.enterText(find.widgetWithText(TextField, 'Koddaki 8 karakter'), 'ABCD2345');
      await tester.enterText(find.widgetWithText(TextField, 'Yeni şifre (en az 8)'), 'password3');
      await tester.tap(find.text('Şifreyi değiştir'));
      await tester.pumpAndSettle();
    }, () => MockClient((r) async {
          paths.add(r.url.path);
          if (r.url.path.endsWith('forgot-password')) return http.Response('', 204);
          expect(jsonDecode(r.body)['code'], 'ABCD2345');
          return http.Response('{}', 400);
        }));
    expect(paths, ['/api/auth/forgot-password', '/api/auth/reset-password']);
    expect(find.textContaining('Kod yanlış'), findsOneWidget);
  });
}
