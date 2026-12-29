import 'package:http/http.dart' as http;

/// Sunucu oturumu reddedince (şifre başka cihazda değişti, hesap silindi) [onExpired] çağırır.
/// Böylece her ekran 401'i ayrı ayrı yorumlamak zorunda kalmaz.
class SessionClient extends http.BaseClient {
  SessionClient({required this.isCurrentSession, required this.onExpired, http.Client? inner})
      : _inner = inner ?? http.Client();

  final http.Client _inner;

  /// İstek, şu an açık olan oturumla mı gönderildi?
  final bool Function(http.BaseRequest request) isCurrentSession;
  final void Function() onExpired;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final res = await _inner.send(request);
    if (res.statusCode == 401 && isCurrentSession(request)) onExpired();
    return res;
  }

  @override
  void close() => _inner.close();
}
