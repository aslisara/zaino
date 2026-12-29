import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

import 'country_soul.dart';
import 'l10n.dart';
import 'main.dart' show baseUrl, authHeaders, kDisplayFont, kCoral, kInk, kSpaceNavy, kCardNavy;
import 'names_en.dart';

// ---------------- Günün yeri: "Bugün burada kaybol" ----------------
// Her gün herkes aynı yeri görür (Türkiye saatine göre). Veritabanından okunur, AI kullanılmaz.

const _soft = Color(0xFFB4BDD3);

/// Bugünün yeri; Keşfet'teki etiket ve sayfa bunu paylaşır.
final ValueNotifier<Map<String, dynamic>?> dailyPlace = ValueNotifier(null);
DateTime? _loadedOn;

/// Yer hazırsa true.
Future<bool> loadDailyPlace() async {
  final today = DateTime.now();
  if (dailyPlace.value != null && _loadedOn != null && _loadedOn!.day == today.day) return true;
  try {
    final res = await http.get(Uri.parse('$baseUrl/api/daily-place'), headers: authHeaders());
    if (res.statusCode == 404) return true; // bugün için yer yok, yeniden sormaya gerek yok
    if (res.statusCode != 200) return false;
    dailyPlace.value = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
    _loadedOn = today;
    return true;
  } catch (_) {
    return false;
  }
}

/// Keşfet'te kürenin sol altında duran küçük etiket: "● Bugün: Matera".
class DailyPlaceChip extends StatelessWidget {
  const DailyPlaceChip({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Map<String, dynamic>?>(
      valueListenable: dailyPlace,
      builder: (context, place, _) {
        if (place == null) return const SizedBox.shrink();
        return Semantics(
          button: true,
          label: t('Bugün: ${place['name']}', 'Today: ${place['name']}'),
          child: Material(
            color: Colors.white,
            shape: const StadiumBorder(),
            elevation: 2,
            child: InkWell(
              customBorder: const StadiumBorder(),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => DailyPlacePage(place: place, isToday: true)),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Container(width: 9, height: 9, decoration: const BoxDecoration(color: kCoral, shape: BoxShape.circle)),
                  const SizedBox(width: 8),
                  Text(t('Bugün: ${place['name']}', 'Today: ${place['name']}'),
                      style: const TextStyle(color: kInk, fontWeight: FontWeight.w700)),
                ]),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Fotoğraf; yüklenirken ya da açılmazsa lacivert zemin görünür, sayfa boş kalmaz.
class _Photo extends StatelessWidget {
  final Map<String, dynamic>? photo;
  final double height;
  const _Photo(this.photo, {required this.height});

  @override
  Widget build(BuildContext context) {
    final url = photo?['url'] as String?;
    final fallback = Container(height: height, color: kCardNavy);
    if (url == null) return fallback;
    return Image.network(
      url,
      height: height,
      width: double.infinity,
      fit: BoxFit.cover,
      loadingBuilder: (_, child, progress) => progress == null ? child : fallback,
      errorBuilder: (_, __, ___) => fallback,
    );
  }
}

/// Fotoğrafçı ve lisans (CC lisanslarının şartı). Dokununca fotoğrafın sayfası açılır.
class _Credit extends StatelessWidget {
  final Map<String, dynamic> photo;
  const _Credit(this.photo);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => launchUrl(Uri.parse('${photo['pageUrl']}'), mode: LaunchMode.externalApplication),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
        child: Text(
          [
            if (photo['caption'] != null) '${photo['caption']}',
            '${t('Fotoğraf', 'Photo')}: ${photo['photographer']}, ${photo['license']}',
          ].join(' · '),
          style: const TextStyle(color: _soft, fontSize: 12, height: 1.4),
        ),
      ),
    );
  }
}

class DailyPlacePage extends StatefulWidget {
  final Map<String, dynamic> place;
  final bool isToday;
  const DailyPlacePage({super.key, required this.place, this.isToday = false});

  @override
  State<DailyPlacePage> createState() => _DailyPlacePageState();
}

class _DailyPlacePageState extends State<DailyPlacePage> {
  bool _faved = false;

  Map<String, dynamic> get p => widget.place;

  Future<void> _openLink(Map<String, dynamic> link) async {
    final nav = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final res = await http.get(Uri.parse('$baseUrl/api/daily-places/${link['id']}'), headers: authHeaders());
      if (res.statusCode == 200) {
        nav.push(MaterialPageRoute(
            builder: (_) => DailyPlacePage(place: jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>)));
        return;
      }
      messenger.showSnackBar(SnackBar(content: Text(t('Bu sayfa açılamadı. Biraz sonra tekrar dene.', 'This page could not be opened. Try again in a moment.'))));
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(t("Zaino'ya ulaşılamadı. Bağlantını kontrol edip tekrar dene.", 'Could not reach Zaino. Check your connection and try again.'))));
    }
  }

  Future<void> _favorite() async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final res = await http.post(
        Uri.parse('$baseUrl/api/favorites'),
        headers: authHeaders(),
        body: jsonEncode({'type': 'PLACE', 'name': p['name'], 'city': p['name'], 'country': p['country']}),
      );
      if (res.statusCode == 200 || res.statusCode == 201 || res.statusCode == 409) {
        setState(() => _faved = true);
        messenger.showSnackBar(SnackBar(content: Text(t('Favorilerine eklendi', 'Added to your favorites'))));
      } else {
        messenger.showSnackBar(SnackBar(content: Text(t('Eklenemedi. Biraz sonra tekrar dene.', 'Could not add it. Try again in a moment.'))));
      }
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(t("Zaino'ya ulaşılamadı. Bağlantını kontrol edip tekrar dene.", 'Could not reach Zaino. Check your connection and try again.'))));
    }
  }

  Widget _h(String text) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 32, 24, 12),
        child: Text(text,
            style: const TextStyle(fontFamily: kDisplayFont, color: Colors.white, fontSize: 28, fontWeight: FontWeight.w800, height: 1.15)),
      );

  Widget _body(String text) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 12),
        child: Text(text, style: const TextStyle(color: Color(0xFFE3E8F5), fontSize: 16, height: 1.55)),
      );

  @override
  Widget build(BuildContext context) {
    final h = MediaQuery.of(context).size.height;
    final photos = ((p['photos'] as List?) ?? const []).cast<Map<String, dynamic>>();
    Map<String, dynamic>? photo(int i) => i < photos.length ? photos[i] : null;
    final rawStory = p['story'];
    final s = rawStory is Map<String, dynamic> ? rawStory : const <String, dynamic>{};
    final story = ((s['story'] as List?) ?? const []).map((e) => '$e').toList();
    final timeline = ((s['timeline'] as List?) ?? const []).cast<Map<String, dynamic>>();
    final guide = ((s['guide'] as List?) ?? const []).cast<Map<String, dynamic>>();
    final links = ((p['links'] as List?) ?? const []).cast<Map<String, dynamic>>();
    final country = '${p['country'] ?? ''}';
    final soulCode = soulCountries.value[country];

    return Scaffold(
      backgroundColor: kSpaceNavy,
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          // Kapak: tam ekran fotoğraf, altı zemine karışır.
          SizedBox(
            height: h * 0.62,
            child: Stack(fit: StackFit.expand, children: [
              _Photo(photo(0), height: h * 0.62),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: [0.35, 1],
                    colors: [Color(0x00060B20), kSpaceNavy],
                  ),
                ),
              ),
              SafeArea(
                child: Align(
                  alignment: Alignment.topLeft,
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Material(
                      color: Colors.white,
                      shape: const CircleBorder(),
                      child: IconButton(
                        tooltip: t('Geri', 'Back'),
                        icon: const Icon(Icons.arrow_back_ios_new, size: 18, color: kInk),
                        onPressed: () => Navigator.maybePop(context),
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 24,
                right: 24,
                bottom: 8,
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(widget.isToday ? t('Bugün burada kaybol', 'Get lost here today') : t('Kaybolmaya devam', 'Keep getting lost'),
                      style: const TextStyle(color: kCoral, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  Text('${p['name']}',
                      style: const TextStyle(fontFamily: kDisplayFont, color: Colors.white, fontSize: 46, fontWeight: FontWeight.w800, height: 1.02, letterSpacing: -1)),
                  const SizedBox(height: 4),
                  Text(cn(country), style: const TextStyle(color: _soft)),
                ]),
              ),
            ]),
          ),
          if (photo(0) != null) _Credit(photo(0)!),
          if (p['warning'] != null)
            Container(
              margin: const EdgeInsets.fromLTRB(24, 16, 24, 0),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                border: Border.all(color: kCoral),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Icon(Icons.warning_amber_rounded, color: kCoral),
                const SizedBox(width: 10),
                Expanded(child: Text('${p['warning']}', style: const TextStyle(color: Colors.white, height: 1.4))),
              ]),
            ),
          if (s['intro'] != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
              child: Text('${s['intro']}',
                  style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800, height: 1.3)),
            ),
          if (story.isEmpty) ...[
            const SizedBox(height: 20),
            _body('${p['summary'] ?? ''}'),
          ] else ...[
            _h('${s['storyTitle'] ?? ''}'),
            for (final para in story) _body(para),
          ],
          if (photo(1) != null) ...[
            const SizedBox(height: 16),
            _Photo(photo(1), height: 320),
            _Credit(photo(1)!),
          ],
          if (timeline.isNotEmpty) ...[
            _h(t('Zaman çizgisi', 'Timeline')),
            for (final e in timeline)
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 14),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  SizedBox(
                      width: 84,
                      child: Text('${e['year']}', style: const TextStyle(color: kCoral, fontSize: 17, fontWeight: FontWeight.w800))),
                  Expanded(child: Text('${e['text']}', style: const TextStyle(color: Color(0xFFE3E8F5), fontSize: 15, height: 1.45))),
                ]),
              ),
          ],
          if (s['hidden'] != null) ...[
            _h('${s['hiddenTitle'] ?? t('Saklı bir ayrıntı', 'A hidden detail')}'),
            _body('${s['hidden']}'),
          ],
          if (photo(2) != null) ...[
            const SizedBox(height: 16),
            _Photo(photo(2), height: 300),
            _Credit(photo(2)!),
          ],
          if (s['question'] != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
              child: Text('${s['question']}',
                  style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700, height: 1.4)),
            ),
          if (guide.isNotEmpty) ...[
            _h(t('Kaybolma rehberi', 'How to get lost')),
            for (final g in guide)
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 24),
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: const BoxDecoration(border: Border(top: BorderSide(color: Color(0xFF2A3666)))),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('${g['time']}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 4),
                  Text('${g['text']}', style: const TextStyle(color: Color(0xFFE3E8F5), height: 1.45)),
                ]),
              ),
          ],
          if (s['secret'] != null) ...[
            _h(t('Küçük bir sır', 'A little secret')),
            _body('${s['secret']}'),
          ],
          if (photo(3) != null) ...[
            const SizedBox(height: 16),
            _Photo(photo(3), height: 300),
            _Credit(photo(3)!),
          ],
          if (s['films'] != null) ...[
            _h(t('Tanıdık geldi mi?', 'Look familiar?')),
            _body('${s['films']}'),
          ],
          if (links.isNotEmpty) ...[
            _h(t('Kaybolmaya devam et', 'Keep getting lost')),
            for (final l in links)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Material(
                    color: kCardNavy,
                    child: InkWell(
                      onTap: () => _openLink(l),
                      child: Stack(children: [
                        _Photo(l['photoUrl'] == null ? null : {'url': l['photoUrl']}, height: 170),
                        const Positioned.fill(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [Color(0x00060B20), Color(0xE6060B20)],
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          left: 16,
                          right: 16,
                          bottom: 12,
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text('${l['name']}, ${cn('${l['country']}')}',
                                style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800)),
                            const SizedBox(height: 2),
                            Text('${l['reason'] ?? ''}', style: const TextStyle(color: Color(0xFFE3E8F5))),
                          ]),
                        ),
                      ]),
                    ),
                  ),
                ),
              ),
          ],
          const SizedBox(height: 20),
          if (soulCode != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 10),
              child: SizedBox(
                height: 52,
                child: FilledButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => CountrySoulPage(code: soulCode, fallbackName: cn(country), fallbackNameTr: country)),
                  ),
                  child: Text(t('Bu ülkeyi keşfet', 'Explore ${cn(country)}')),
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 10),
            child: SizedBox(
              height: 52,
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: Colors.white54),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
                ),
                onPressed: _faved ? null : _favorite,
                child: Text(_faved ? t('Favorilerinde', 'In your favorites') : t('Favorilerime ekle', 'Add to favorites')),
              ),
            ),
          ),
          if (p['sourceUrl'] != null)
            Center(
              child: TextButton(
                onPressed: () => launchUrl(Uri.parse('${p['sourceUrl']}'), mode: LaunchMode.externalApplication),
                child: Text(t('Kaynak: Vikipedi', 'Source: Wikipedia'), style: const TextStyle(color: _soft)),
              ),
            ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}
