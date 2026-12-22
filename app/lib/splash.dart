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
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _fade = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..forward();
    // Ücretsiz sunucu uyuyorsa açılış animasyonu sırasında uyandırmaya başla;
    // kullanıcı giriş yapana kadar çoğu zaman hazır olur. Sonucu önemsiz.
    http.get(Uri.parse('$baseUrl/actuator/health')).ignore();
    _timer = Timer(const Duration(milliseconds: 3200), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 600),
        pageBuilder: (_, __, ___) => const LoginPage(),
        transitionsBuilder: (_, a, __, child) => FadeTransition(opacity: a, child: child),
      ));
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _fade.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF060B20),
      body: Center(
        child: FadeTransition(
          opacity: _fade,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const MiniGlobe(size: 240, seconds: 8),
                const SizedBox(height: 36),
                const Text('zaino',
                    style: TextStyle(color: Colors.white, fontSize: 56, fontWeight: FontWeight.w800, height: 1)),
                const SizedBox(height: 16),
                Text(t('Kaybolmaya değer yerler var', 'Some places are worth getting lost in'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Color(0xFFD9E4FF), fontSize: 22, fontWeight: FontWeight.w600, height: 1.25)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
