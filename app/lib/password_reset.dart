import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'l10n.dart';
import 'main.dart';

/// "Şifremi unuttum": önce e-postaya kod gönderir, sonra kodla yeni şifre koyup giriş yapar.
class PasswordResetPage extends StatefulWidget {
  final String email;
  const PasswordResetPage({super.key, this.email = ''});

  @override
  State<PasswordResetPage> createState() => _PasswordResetPageState();
}

class _PasswordResetPageState extends State<PasswordResetPage> {
  late final _email = TextEditingController(text: widget.email);
  final _code = TextEditingController();
  final _password = TextEditingController();
  bool _sent = false;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _code.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<http.Response> _post(String path, Map<String, String> body) => http
      .post(Uri.parse('$baseUrl/api/auth/$path'),
          headers: {'Content-Type': 'application/json'}, body: jsonEncode(body))
      .timeout(const Duration(seconds: 90));

  /// Aynı anda tek istek; ağ hatasını tek yerde gösterir.
  Future<void> _run(Future<String?> Function() action) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    String? error;
    try {
      error = await action();
    } catch (_) {
      error = t("Zaino'ya ulaşılamadı. Bağlantını kontrol edip tekrar dene.",
          'Could not reach Zaino. Check your connection and try again.');
    }
    if (mounted) {
      setState(() {
        _busy = false;
        _error = error;
      });
    }
  }

  String _tooMany() => t('Çok fazla deneme yapıldı. Biraz sonra tekrar dene.', 'Too many attempts. Try again in a while.');

  Future<void> _sendCode() => _run(() async {
        final email = _email.text.trim();
        if (!email.contains('@')) return t('Geçerli bir e-posta adresi gir.', 'Enter a valid email address.');
        final res = await _post('forgot-password', {'email': email, 'lang': appLang.value});
        if (res.statusCode == 204) {
          if (mounted) setState(() => _sent = true);
          return null;
        }
        if (res.statusCode == 429) return _tooMany();
        return t('Şu an e-posta gönderemiyoruz. zainodestek@gmail.com adresine yazarsan yardımcı oluruz.',
            'We cannot send emails right now. Write to zainodestek@gmail.com and we will help.');
      });

  Future<void> _save() => _run(() async {
        if (_code.text.trim().isEmpty) return t('E-postandaki kodu yaz.', 'Enter the code from your email.');
        if (_password.text.length < 8) {
          return t('Yeni şifre en az 8 karakter olmalı.', 'The new password must be at least 8 characters.');
        }
        final res = await _post('reset-password', {
          'email': _email.text.trim(),
          'code': _code.text.trim(),
          'newPassword': _password.text,
        });
        if (res.statusCode == 200) {
          await saveSession(jsonDecode(res.body)['token'] as String);
          if (mounted) {
            Navigator.of(context)
                .pushAndRemoveUntil(MaterialPageRoute(builder: (_) => const MainShell()), (_) => false);
          }
          return null;
        }
        if (res.statusCode == 429) return _tooMany();
        if (res.statusCode == 400) {
          return t('Kod yanlış ya da süresi dolmuş. E-postadaki kodu kontrol et ya da yeni kod iste.',
              'The code is wrong or has expired. Check the email or ask for a new code.');
        }
        return t('Şifren değiştirilemedi. Biraz sonra tekrar dene.',
            'Your password could not be changed. Try again in a moment.');
      });

  @override
  Widget build(BuildContext context) {
    const input = TextStyle(fontFamily: kBodyFont, color: Colors.white, fontSize: 17);
    return withBodyFont(
      context,
      Scaffold(
        backgroundColor: kSpaceNavy,
        appBar: AppBar(backgroundColor: kSpaceNavy, foregroundColor: Colors.white),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(32, 16, 32, 32),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 416),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(_sent ? t('Yeni şifreni koy', 'Set a new password') : t('Şifreni mi unuttun?', 'Forgot your password?'),
                        style: const TextStyle(
                            fontFamily: kBrandFont,
                            color: Colors.white,
                            fontSize: 36,
                            fontWeight: FontWeight.w500,
                            height: 1.1)),
                    const SizedBox(height: 12),
                    Text(
                      _sent
                          ? t('Bu e-postayla bir hesap varsa kod birazdan gelir. Gelmezse spam klasörüne de bak. Kod 30 dakika geçerli.',
                              'If there is an account with this email, the code will arrive shortly. Check your spam folder too. The code works for 30 minutes.')
                          : t('E-postana bir kod gönderelim, onunla yeni şifre koy.',
                              'We will email you a code to set a new password.'),
                      style: const TextStyle(color: kLoginLabel, fontSize: 15, height: 1.45),
                    ),
                    const SizedBox(height: 20),
                    TextField(
                      controller: _email,
                      style: input,
                      cursorColor: Colors.white,
                      enabled: !_sent,
                      keyboardType: TextInputType.emailAddress,
                      autofillHints: const [AutofillHints.email],
                      onSubmitted: (_) => _busy ? null : _sendCode(),
                      decoration: loginField(t('E-posta', 'Email')),
                    ),
                    if (_sent) ...[
                      const SizedBox(height: 8),
                      TextField(
                        controller: _code,
                        style: input,
                        cursorColor: Colors.white,
                        autocorrect: false,
                        textCapitalization: TextCapitalization.characters,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.oneTimeCode],
                        decoration: loginField(t('Koddaki 8 karakter', 'The 8-character code')),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _password,
                        style: input,
                        cursorColor: Colors.white,
                        obscureText: true,
                        autofillHints: const [AutofillHints.newPassword],
                        onSubmitted: (_) => _busy ? null : _save(),
                        decoration: loginField(t('Yeni şifre (en az 8)', 'New password (min 8)')),
                      ),
                    ],
                    if (_error != null) ...[
                      const SizedBox(height: 12),
                      Text(_error!, style: const TextStyle(color: kLoginError)),
                    ],
                    const SizedBox(height: 28),
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: FilledButton(
                        style: loginButton(),
                        onPressed: _busy ? null : (_sent ? _save : _sendCode),
                        child: Text(_busy
                            ? t('Bir saniye...', 'One moment...')
                            : _sent
                                ? t('Şifreyi değiştir', 'Change password')
                                : t('Kod gönder', 'Send code')),
                      ),
                    ),
                    if (_sent)
                      Center(
                        child: TextButton(
                          style: TextButton.styleFrom(foregroundColor: Colors.white),
                          onPressed: _busy ? null : () => setState(() => _sent = false),
                          child: Text(t('Kod gelmedi, yeniden gönder', 'No code? Send again')),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
