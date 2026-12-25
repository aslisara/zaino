import 'dart:async';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'explore.dart';
import 'l10n.dart';
import 'main.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});
  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> with SingleTickerProviderStateMixin {
  late final AnimationController _fade;

  /// Kayıtlı oturum açılışta kontrol edilmeye başlar; düğmeye basılınca sonucu beklenir.
  late final Future<bool> _session;
  bool _waiting = false;

  @override
  void initState() {
    super.initState();
    _fade = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..forward();
    // Ücretsiz sunucu uyuyorsa açılış animasyonu sırasında uyandırmaya başla;
    // kullanıcı giriş yapana kadar çoğu zaman hazır olur. Sonucu önemsiz.
    http.get(Uri.parse('$baseUrl/actuator/health')).ignore();
    _session = restoreSession();
  }

  /// Açılış kendiliğinden geçmez; kullanıcı "Keşfetmeye başla" ile ilerler.
  /// Oturum hâlâ geçerliyse şifre sorulmadan doğrudan uygulamaya girilir.
  Future<void> _start() async {
    setState(() => _waiting = true);
    final loggedIn = await _session;
    if (!mounted) return;
    Navigator.of(context).pushReplacement(PageRouteBuilder(
      transitionDuration: const Duration(milliseconds: 600),
      pageBuilder: (_, __, ___) => loggedIn ? const MainShell() : const LoginPage(),
      transitionsBuilder: (_, a, __, child) => FadeTransition(opacity: a, child: child),
    ));
  }

  @override
  void dispose() {
    _fade.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF060B20),
      body: SafeArea(
        child: FadeTransition(
          opacity: _fade,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 28),
            child: Column(
              children: [
                // Küre üstteki boşluğun ortasında durur; kısa ekranda küçülür.
                Expanded(
                  child: LayoutBuilder(
                    builder: (_, box) => Center(
                      child: MiniGlobe(size: (box.maxHeight * 0.72).clamp(0.0, 300.0), seconds: 8),
                    ),
                  ),
                ),
                const ZainoWordmark(size: 76),
                const SizedBox(height: 16),
                Text(t('Kaybolmaya değer yerler var.', 'Some places are worth getting lost in.'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        fontFamily: kBodyFont,
                        color: Color(0xFFD9E4FF),
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                        height: 1.3)),
                const SizedBox(height: 36),
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.white,
                      disabledBackgroundColor: Colors.white,
                      foregroundColor: const Color(0xFF0C1535),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
                      textStyle: const TextStyle(fontFamily: kBodyFont, fontSize: 16, fontWeight: FontWeight.w700),
                    ),
                    onPressed: _waiting ? null : _start,
                    child: _waiting
                        ? const SizedBox(
                            width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5, color: kInk))
                        : Text(t('Keşfetmeye başla', 'Start exploring')),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
