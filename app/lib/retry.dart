import 'main.dart' show authToken;

/// Ücretsiz sunucu uyanana kadar bekleme araları (toplam ~2,5 dakika).
const kWakeWaits = [
  Duration(seconds: 3),
  Duration(seconds: 7),
  Duration(seconds: 15),
  Duration(seconds: 25),
  Duration(seconds: 40),
  Duration(seconds: 60),
];

/// Açılışta bir kez istenen veriler için: [load] true dönene kadar aralıklarla yeniden dener.
/// Uygulama sunucu uyanmadan da açılabildiğinden tek deneme yetmez. Hesap değişince durur.
Future<void> retryUntilLoaded(Future<bool> Function() load, {List<Duration> waits = kWakeWaits}) async {
  final token = authToken;
  if (await load()) return;
  for (final wait in waits) {
    await Future<void>.delayed(wait);
    if (authToken != token || await load()) return;
  }
}
