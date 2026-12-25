import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'main.dart' show kBrandFont;

// ---------------- Ülkenin rengi ----------------
// Ruhu yazılmış her ülkenin kendi rengi ve deseni vardır. Renk ve desen
// uygulamada durur, sunucu uyurken de görünür.

enum TonePattern {
  arches,
  brick,
  chevron,
  fans,
  lattice,
  lozenge,
  meander,
  rings,
  ripple,
  scales,
  seigaiha,
  squares,
  star,
  steps,
  tartan,
  tile,
  timber,
  triangles,
}

class CountryTone {
  final String code;

  /// Üstüne beyaz yazı gelir; karşıtlık en az 4,5 olmalı (test bunu denetler).
  final Color color;
  final TonePattern pattern;
  const CountryTone(this.code, this.color, this.pattern);

  /// Kürenin arkasındaki gökyüzü: ortada ülkenin rengi, kenarda karanlığı.
  Color get skyCenter => Color.lerp(color, Colors.black, 0.15)!;
  Color get skyEdge => Color.lerp(color, Colors.black, 0.62)!;
}

/// Türkçe ülke adı -> renk ve desen.
const Map<String, CountryTone> kCountryTones = {
  'Almanya': CountryTone('DE', Color(0xFF3F4F57), TonePattern.timber),
  'Avusturya': CountryTone('AT', Color(0xFF6B5B2E), TonePattern.squares),
  'Azerbaycan': CountryTone('AZ', Color(0xFFAD3A1C), TonePattern.lozenge),
  'Birleşik Krallık': CountryTone('GB', Color(0xFF1E4B3C), TonePattern.tartan),
  'Bosna Hersek': CountryTone('BA', Color(0xFF5E4132), TonePattern.rings),
  'Çekya': CountryTone('CZ', Color(0xFF753D70), TonePattern.triangles),
  'Fas': CountryTone('MA', Color(0xFF9C4427), TonePattern.star),
  'Fransa': CountryTone('FR', Color(0xFF4A5482), TonePattern.chevron),
  'Güney Kore': CountryTone('KR', Color(0xFF2F6B5E), TonePattern.lattice),
  'Gürcistan': CountryTone('GE', Color(0xFF6E1F3A), TonePattern.lozenge),
  'Hırvatistan': CountryTone('HR', Color(0xFF0F6A80), TonePattern.ripple),
  'Hollanda': CountryTone('NL', Color(0xFFB04E18), TonePattern.brick),
  'İspanya': CountryTone('ES', Color(0xFFA32A35), TonePattern.fans),
  'İtalya': CountryTone('IT', Color(0xFF8C5A2B), TonePattern.arches),
  'Japonya': CountryTone('JP', Color(0xFF27406B), TonePattern.seigaiha),
  'Macaristan': CountryTone('HU', Color(0xFF1F6F72), TonePattern.scales),
  'Meksika': CountryTone('MX', Color(0xFFAE1F69), TonePattern.steps),
  'Mısır': CountryTone('EG', Color(0xFF86641C), TonePattern.triangles),
  'Portekiz': CountryTone('PT', Color(0xFF1F5A9E), TonePattern.tile),
  'Tayland': CountryTone('TH', Color(0xFF643A8A), TonePattern.scales),
  'Yunanistan': CountryTone('GR', Color(0xFF1B68A0), TonePattern.meander),
};

CountryTone? toneForCode(Object? code) {
  for (final tone in kCountryTones.values) {
    if (tone.code == code) return tone;
  }
  return null;
}

/// Ülkenin renginde zemin ve ince çizgili desen. Desen yazının geldiği tarafta söner.
class TonePainter extends CustomPainter {
  final CountryTone tone;

  /// true: yazı altta (sayfa kapağı), false: yazı solda (kart başlığı).
  final bool textBelow;
  const TonePainter(this.tone, {this.textBelow = false});

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.save();
    canvas.clipRect(rect);
    canvas.drawRect(rect, Paint()..color = tone.color);
    final line = Paint()
      ..color = Colors.white.withValues(alpha: 0.30)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;
    _drawPattern(canvas, size, line);
    final c = tone.color;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: textBelow ? Alignment.bottomCenter : Alignment.centerLeft,
          end: textBelow ? Alignment.topCenter : Alignment.centerRight,
          colors: [c.withValues(alpha: 0.96), c.withValues(alpha: 0.80), c.withValues(alpha: 0)],
          stops: textBelow ? const [0, 0.42, 0.85] : const [0, 0.5, 1],
        ).createShader(rect),
    );
    canvas.restore();
  }

  /// Deseni [w] x [h] karelere böler; [draw] her karenin sol üst köşesini alır.
  void _grid(Size s, double w, double h, void Function(Offset origin, int row, int col) draw) {
    for (var row = -1; row * h < s.height + h; row++) {
      for (var col = -1; col * w < s.width + w; col++) {
        draw(Offset(col * w, row * h), row, col);
      }
    }
  }

  Path _poly(Offset o, List<double> xy, {bool close = false}) {
    final p = Path()..moveTo(o.dx + xy[0], o.dy + xy[1]);
    for (var i = 2; i < xy.length; i += 2) {
      p.lineTo(o.dx + xy[i], o.dy + xy[i + 1]);
    }
    if (close) p.close();
    return p;
  }

  void _drawPattern(Canvas canvas, Size s, Paint line) {
    final fill = Paint()..color = tone.color;
    void poly(Offset o, List<double> xy, {bool close = false}) => canvas.drawPath(_poly(o, xy, close: close), line);

    switch (tone.pattern) {
      case TonePattern.arches:
        // Revaklar: iç içe kemerler.
        _grid(s, 36, 52, (o, _, _) {
          for (final inset in const [3.0, 9.0]) {
            final r = 18 - inset;
            canvas.drawPath(
              Path()
                ..moveTo(o.dx + inset, o.dy + 50)
                ..lineTo(o.dx + inset, o.dy + 22)
                ..arcTo(Rect.fromCircle(center: o + const Offset(18, 22), radius: r), math.pi, math.pi, false)
                ..lineTo(o.dx + 36 - inset, o.dy + 50),
              line,
            );
          }
          poly(o, const [0, 50, 36, 50]);
        });
      case TonePattern.brick:
        _grid(s, 40, 16, (o, row, _) {
          final x = row.isOdd ? 20.0 : 0.0;
          poly(o, [0, 0, 40, 0]);
          poly(o, [x, 0, x, 16]);
        });
      case TonePattern.chevron:
        // Balıksırtı parke.
        _grid(s, 48, 14, (o, _, _) => poly(o, const [0, 0, 24, 18, 48, 0]));
        _grid(s, 24, 14, (o, _, _) => poly(o, const [0, 0, 0, 14]));
      case TonePattern.fans:
        // Yelpazeler.
        _grid(s, 48, 30, (o, row, _) {
          final c = o + Offset(row.isOdd ? 24 : 0, 30);
          canvas.drawArc(Rect.fromCircle(center: c, radius: 24), math.pi, math.pi, false, line);
          for (var i = 1; i < 8; i++) {
            final a = math.pi + i * math.pi / 8;
            canvas.drawLine(c + Offset(math.cos(a), math.sin(a)) * 6, c + Offset(math.cos(a), math.sin(a)) * 24, line);
          }
        });
      case TonePattern.lattice:
        // Kâğıt kapıların ahşap kafesi.
        _grid(s, 44, 44, (o, _, _) {
          canvas.drawRect(o & const Size(44, 44), line);
          canvas.drawRect((o + const Offset(12, 12)) & const Size(20, 20), line);
          poly(o, const [22, 0, 22, 12]);
          poly(o, const [22, 32, 22, 44]);
          poly(o, const [0, 22, 12, 22]);
          poly(o, const [32, 22, 44, 22]);
        });
      case TonePattern.lozenge:
        // Halı baklavaları.
        _grid(s, 40, 52, (o, _, _) {
          for (final k in const [1.0, 0.66, 0.3]) {
            poly(o, [20, 26 - 26 * k, 20 + 20 * k, 26, 20, 26 + 26 * k, 20 - 20 * k, 26], close: true);
          }
        });
      case TonePattern.meander:
        _grid(s, 36, 44, (o, _, _) {
          poly(o, const [0, 34, 0, 6, 28, 6, 28, 26, 12, 26, 12, 16, 20, 16]);
          poly(o, const [0, 34, 36, 34]);
        });
      case TonePattern.rings:
        // Dövme bakır tepsi.
        _grid(s, 48, 48, (o, _, _) {
          for (final r in const [23.0, 16.0, 9.0, 3.0]) {
            canvas.drawCircle(o + const Offset(24, 24), r, line);
          }
        });
      case TonePattern.ripple:
        _grid(s, 48, 13, (o, row, _) {
          final x = o.dx + (row.isOdd ? 12 : 0);
          canvas.drawPath(
            Path()
              ..moveTo(x, o.dy)
              ..cubicTo(x + 12, o.dy - 8, x + 12, o.dy - 8, x + 24, o.dy)
              ..cubicTo(x + 36, o.dy + 8, x + 36, o.dy + 8, x + 48, o.dy),
            line,
          );
        });
      case TonePattern.scales:
        // Sırlı çatı kiremitleri.
        for (var row = (s.height / 16).ceil(); row >= -1; row--) {
          for (var x = row.isOdd ? 0.0 : -14.0; x < s.width + 28; x += 28) {
            final tile = Path()
              ..moveTo(x, row * 16)
              ..lineTo(x, row * 16 + 14)
              ..quadraticBezierTo(x + 2, row * 16 + 24, x + 14, row * 16 + 32)
              ..quadraticBezierTo(x + 26, row * 16 + 24, x + 28, row * 16 + 14)
              ..lineTo(x + 28, row * 16);
            canvas.drawPath(tile, fill);
            canvas.drawPath(tile, line);
          }
        }
      case TonePattern.seigaiha:
        const r = 22.0;
        for (var row = 0; row * r / 2 < s.height + r; row++) {
          for (var x = row.isOdd ? 0.0 : -r; x < s.width + r; x += 2 * r) {
            final c = Offset(x, row * r / 2);
            canvas.drawCircle(c, r, fill);
            for (final k in const [1.0, 0.72, 0.44]) {
              canvas.drawCircle(c, r * k, line);
            }
          }
        }
      case TonePattern.squares:
        _grid(s, 40, 40, (o, row, col) {
          for (final inset in (row + col).isEven ? const [4.0, 9.0, 14.0] : const [4.0]) {
            canvas.drawRect(Rect.fromLTWH(o.dx + inset, o.dy + inset, 40 - 2 * inset, 40 - 2 * inset), line);
          }
        });
      case TonePattern.star:
        // Sekiz köşeli zellij yıldızı.
        _grid(s, 46, 46, (o, _, _) {
          final c = o + const Offset(23, 23);
          for (final turn in const [0.0, math.pi / 4]) {
            final p = Path();
            for (var i = 0; i < 4; i++) {
              final a = turn + i * math.pi / 2;
              final q = c + Offset(math.cos(a), math.sin(a)) * 23;
              i == 0 ? p.moveTo(q.dx, q.dy) : p.lineTo(q.dx, q.dy);
            }
            canvas.drawPath(p..close(), line);
          }
          canvas.drawCircle(c, 7, line);
        });
      case TonePattern.steps:
        _grid(s, 48, 30, (o, _, _) {
          poly(o, const [0, 24, 8, 24, 8, 16, 16, 16, 16, 8, 32, 8, 32, 16, 40, 16, 40, 24, 48, 24]);
          canvas.drawRect((o + const Offset(20, 16)) & const Size(8, 8), line);
        });
      case TonePattern.tartan:
        for (final (at, width) in const [(0.0, 9.0), (18.0, 1.1), (23.0, 1.1), (41.0, 4.0)]) {
          final band = Paint()
            ..color = Colors.white.withValues(alpha: width > 2 ? 0.10 : 0.30)
            ..strokeWidth = width;
          for (var v = at; v < math.max(s.width, s.height) + 60; v += 60) {
            canvas.drawLine(Offset(v, 0), Offset(v, s.height), band);
            canvas.drawLine(Offset(0, v), Offset(s.width, v), band);
          }
        }
      case TonePattern.tile:
        // Azulejo karoları.
        _grid(s, 46, 46, (o, _, _) {
          canvas.drawRect(o & const Size(46, 46), line);
          canvas.drawCircle(o, 15.6, line);
          canvas.drawCircle(o + const Offset(23, 23), 6.4, line);
        });
      case TonePattern.timber:
        // Ahşap hatıllı evler.
        _grid(s, 44, 40, (o, row, col) {
          canvas.drawRect(o & const Size(44, 40), line);
          canvas.drawRect((o + const Offset(4, 4)) & const Size(36, 32), line);
          if ((row + col).isEven) {
            poly(o, const [4, 4, 40, 36]);
            poly(o, const [40, 4, 4, 36]);
          }
        });
      case TonePattern.triangles:
        _grid(s, 44, 36, (o, row, _) {
          final x = row.isOdd ? 22.0 : 0.0;
          poly(o, [x, 36, x + 22, 0, x + 44, 36], close: true);
          poly(o, [x + 22, 0, x + 22, 36]);
        });
    }
  }

  @override
  bool shouldRepaint(covariant TonePainter old) => old.tone != tone || old.textBelow != textBelow;
}

/// Ülke kartının başı: rengi, deseni, adı ve varsa ülkeyi anlatan cümle.
class CountryToneHeader extends StatelessWidget {
  final CountryTone tone;
  final String name;
  final Future<String?>? tagline;
  const CountryToneHeader({super.key, required this.tone, required this.name, this.tagline});

  @override
  Widget build(BuildContext context) => SizedBox(
        width: double.infinity,
        child: CustomPaint(
          painter: TonePainter(tone),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 48, 18),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(name,
                  style: const TextStyle(
                      fontFamily: kBrandFont, fontWeight: FontWeight.w500, fontSize: 34, height: 1.15, color: Colors.white)),
              FutureBuilder<String?>(
                future: tagline,
                builder: (_, snap) {
                  final text = snap.data ?? '';
                  return AnimatedSize(
                    duration: const Duration(milliseconds: 250),
                    alignment: Alignment.topLeft,
                    child: text.isEmpty
                        ? const SizedBox.shrink()
                        : Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(text, style: const TextStyle(color: Colors.white, fontSize: 16, height: 1.35)),
                          ),
                  );
                },
              ),
            ]),
          ),
        ),
      );
}
