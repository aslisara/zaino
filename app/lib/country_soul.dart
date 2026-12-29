import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import 'country_tone.dart';
import 'l10n.dart';
import 'notes.dart';
import 'retry.dart';
import 'smart_bag.dart';
import 'main.dart' show baseUrl, authHeaders, kBrandFont, kDisplayFont, kCardNavy, kCoral, kDeepCoral, kIce, kInk, kNavy, kSpaceNavy;

// ---------------- Ülkenin Ruhu ----------------
// İçerik veritabanından okunur (AI kullanılmaz). Ülke ISO koduyla tanınır,
// uygulamadaki listeyle Türkçe ad (nameTr) üzerinden eşleşir.

/// İçeriği hazır ülkeler: Türkçe ad -> ISO kodu. Keşfet'teki düğme buna göre görünür.
final ValueNotifier<Map<String, String>> soulCountries = ValueNotifier(const {});
const _soulKey = 'soul_countries';
bool _soulLoaded = false;
Future<void>? _soulLoading;

/// Önce telefondaki son listeyi gösterir, sonra sunucudan yeniler. Sunucu uyuyorsa uyanana kadar
/// dener; ülke kartı açılınca da çağrılır. Alınmışsa ya da deneme sürüyorsa yenisini başlatmaz.
Future<void> loadSoulCountries() {
  if (_soulLoaded) return Future.value();
  return _soulLoading ??= () async {
    try {
      await _showSavedSoul();
      await retryUntilLoaded(_fetchSoul);
    } finally {
      _soulLoading = null;
    }
  }();
}

Map<String, String> _soulMap(String body) => {
      for (final c in jsonDecode(body) as List<dynamic>) '${c['nameTr']}': '${c['code']}',
    };

Future<void> _showSavedSoul() async {
  try {
    final raw = (await SharedPreferences.getInstance()).getString(_soulKey);
    if (raw != null && soulCountries.value.isEmpty) soulCountries.value = _soulMap(raw);
  } catch (_) {
    // Kayıtlı kopya yalnız kolaylık; okunamazsa sunucudan gelen beklenir.
  }
}

Future<bool> _fetchSoul() async {
  try {
    final res = await http.get(Uri.parse('$baseUrl/api/countries'), headers: authHeaders()).timeout(const Duration(seconds: 70));
    if (res.statusCode != 200) return false;
    final body = utf8.decode(res.bodyBytes);
    soulCountries.value = _soulMap(body);
    _soulLoaded = true;
    await (await SharedPreferences.getInstance()).setString(_soulKey, body);
  } catch (_) {
    // Sunucu uyuyor olabilir; yeniden denenir.
  }
  return _soulLoaded;
}

final Map<String, Future<String?>> _taglines = {};

/// Ülkeyi anlatan tek cümle, uygulama dilinde. Alınamazsa null; bir sonraki açılışta yeniden istenir.
Future<String?> countryTagline(String code) {
  final key = '$code-${appLang.value}';
  return _taglines[key] ??= () async {
    try {
      final res = await http.get(Uri.parse('$baseUrl/api/countries/$code?lang=${appLang.value}'), headers: authHeaders());
      if (res.statusCode == 200) {
        return (jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>)['tagline'] as String?;
      }
    } catch (_) {
      // Sunucu uyuyor olabilir; kart cümlesiz görünür.
    }
    _taglines.remove(key);
    return null;
  }();
}

FlutterTts? _tts;

/// Kelimeyi telefonun kendi seslendirmesiyle, ülkenin dilinde okur.
Future<void> speakWord(BuildContext context, String text, String lang) async {
  final messenger = ScaffoldMessenger.of(context);
  try {
    final tts = _tts ??= FlutterTts();
    await tts.stop();
    await tts.setLanguage(lang);
    await tts.setSpeechRate(0.4);
    await tts.speak(text);
  } catch (_) {
    messenger.showSnackBar(SnackBar(
        content: Text(t('Bu cihazda sesli okuma kullanılamıyor', 'Text-to-speech is not available on this device'))));
  }
}

class _Palette {
  final bool dark;
  _Palette(BuildContext context) : dark = Theme.of(context).brightness == Brightness.dark;

  Color get ink => dark ? Colors.white : kInk;
  Color get soft => dark ? const Color(0xFFB4BDD3) : const Color(0xFF4A5578);
  Color get infoCard => dark ? kCardNavy : kIce;
  Color get plainCard => dark ? kCardNavy : Colors.white;
  Color get accentText => dark ? kCoral : kDeepCoral; // açık zeminde #FF8066 okunmaz
  Color get divider => dark ? const Color(0xFF2A3666) : const Color(0xFFDDE1EC);
}

TextStyle _display(double size, Color color) =>
    TextStyle(fontFamily: kDisplayFont, fontSize: size, fontWeight: FontWeight.w800, height: 1.1, color: color, letterSpacing: -0.5);

Widget _backButton(BuildContext context) => Padding(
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
    );

class _SpeakButton extends StatelessWidget {
  final String text;
  final String lang;
  const _SpeakButton(this.text, this.lang);

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Material(
      color: dark ? kNavy : kInk,
      shape: const CircleBorder(),
      child: IconButton(
        tooltip: t('Sesli oku: $text', 'Say it: $text'),
        icon: const Icon(Icons.volume_up, color: Colors.white, size: 20),
        onPressed: () => speakWord(context, text, lang),
      ),
    );
  }
}

/// 05 · Ülkenin ruhu: ülkenin ana sayfası.
class CountrySoulPage extends StatefulWidget {
  final String code;
  final String fallbackName;

  /// Uygulamadaki Türkçe ülke adı (gezi ve çanta eşleşmesi için).
  final String fallbackNameTr;
  const CountrySoulPage({super.key, required this.code, required this.fallbackName, required this.fallbackNameTr});

  @override
  State<CountrySoulPage> createState() => _CountrySoulPageState();
}

class _CountrySoulPageState extends State<CountrySoulPage> {
  Map<String, dynamic>? _c;
  String? _error;
  late String _lang;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    _lang = appLang.value;
    setState(() => _error = null);
    try {
      final res = await http.get(
        Uri.parse('$baseUrl/api/countries/${widget.code}?lang=$_lang'),
        headers: authHeaders(),
      );
      if (!mounted) return;
      if (res.statusCode == 200) {
        setState(() => _c = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>);
      } else {
        setState(() => _error = t('Bu sayfa açılamadı. Biraz sonra tekrar dene.', 'This page could not be opened. Try again in a moment.'));
      }
    } catch (_) {
      if (mounted) setState(() => _error = t("Zaino'ya ulaşılamadı. Bağlantını kontrol edip tekrar dene.", 'Could not reach Zaino. Check your connection and try again.'));
    }
  }

  @override
  Widget build(BuildContext context) {
    // Dil değiştiyse içeriği o dilde yeniden iste.
    if (_c != null && appLang.value != _lang) WidgetsBinding.instance.addPostFrameCallback((_) => _load());
    final c = _c;
    if (c == null) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.fallbackName)),
        body: _error == null
            ? WaitingNote(t('Hikâyesini getiriyorum...', 'Bringing you its story...'))
            : ErrorNote(_error!, onRetry: _load),
      );
    }
    final p = _Palette(context);
    final tone = toneForCode(widget.code);
    final name = '${c['name']}';
    final speech = '${c['speechLang'] ?? 'it-IT'}';
    final concept = c['concept'] as Map<String, dynamic>?;
    final history = c['history'] as Map<String, dynamic>?;
    final moments = (history?['moments'] as List?) ?? const [];
    final rules = (c['rules']?['items'] as List?) ?? const [];
    final rhythm = (c['rhythm'] as List?) ?? const [];
    final words = (c['words'] as List?) ?? const [];
    final turkey = c['turkey'] as Map<String, dynamic>?;
    final food = c['food'] as Map<String, dynamic>?;
    final book = c['book'] as Map<String, dynamic>?;
    final song = c['song'] as Map<String, dynamic>?;

    return Scaffold(
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          // Kapak: ülkenin rengi ve deseni; rengi seçilmemiş ülkede tepeler ve güneş.
          SizedBox(
            height: 300,
            child: Stack(children: [
              Positioned.fill(child: CustomPaint(painter: tone == null ? const _HillsPainter() : TonePainter(tone, textBelow: true))),
              Positioned(left: 24, right: 24, bottom: 22, child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name,
                      style: tone == null
                          ? _display(52, Colors.white)
                          : const TextStyle(
                              fontFamily: kBrandFont, fontWeight: FontWeight.w500, fontSize: 52, height: 1.1, color: Colors.white)),
                  const SizedBox(height: 6),
                  Text('${c['tagline'] ?? ''}', style: TextStyle(color: tone == null ? const Color(0xFFD9E4FF) : Colors.white, fontSize: 16)),
                ],
              )),
              SafeArea(child: _backButton(context)),
            ]),
          ),
          if (concept != null)
            Container(
              color: p.infoCard,
              padding: const EdgeInsets.fromLTRB(24, 22, 24, 24),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(t('Ülkeyi açan kelime', 'The word that unlocks it'), style: TextStyle(color: p.ink, fontSize: 14)),
                const SizedBox(height: 8),
                Row(children: [
                  Expanded(child: Text('${concept['word']}', style: _display(32, p.ink))),
                  _SpeakButton('${concept['word']}', speech),
                ]),
                const SizedBox(height: 10),
                Text('${concept['text']}', style: TextStyle(color: p.ink, fontSize: 16, height: 1.45)),
              ]),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 28, 24, 0),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              if (moments.isNotEmpty) ...[
                Text(t('${moments.length} anda $name', '${moments.length} moments that made $name'),
                    style: _display(26, p.ink)),
                const SizedBox(height: 14),
                for (final m in moments)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      SizedBox(width: 80, child: Text('${m['year']}', style: _display(22, p.accentText))),
                      Expanded(child: Text('${m['title']}', style: TextStyle(color: p.ink, fontSize: 16, height: 1.4))),
                    ]),
                  ),
                InkWell(
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => HistoryPage(content: c))),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(t('5 dakikada hikâyesini oku', 'Read its story in 5 minutes'),
                        style: TextStyle(color: p.ink, fontWeight: FontWeight.w700, decoration: TextDecoration.underline)),
                  ),
                ),
                const SizedBox(height: 18),
              ],
              Divider(color: p.ink, thickness: 1.5, height: 1.5),
              if (rules.isNotEmpty || rhythm.isNotEmpty)
                _row(context, p, Icons.coffee_outlined, t('Yazılı olmayan kurallar', 'Unwritten rules'),
                    rules.isNotEmpty
                        ? (rhythm.isNotEmpty
                            ? t('${rules.first['title']} ve günün ritmi', '${rules.first['title']} and the rhythm of the day')
                            : '${rules.first['title']}')
                        : t('Bir günün ritmi', 'The rhythm of a day'),
                    () => Navigator.push(context, MaterialPageRoute(builder: (_) => RulesPage(content: c)))),
              if (turkey != null &&
                  (((turkey['words'] as List?) ?? const []).isNotEmpty || ((turkey['stories'] as List?) ?? const []).isNotEmpty))
                _row(context, p, Icons.account_balance_outlined, t('Türkiye ile bağı', 'Its link to Türkiye'),
                    _turkeySubtitle(turkey),
                    () => Navigator.push(context, MaterialPageRoute(builder: (_) => TurkeyPage(content: c)))),
              const SizedBox(height: 24),
              if (food != null)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(color: p.plainCard, borderRadius: BorderRadius.circular(6)),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('${food['title']}', style: _display(24, p.ink)),
                    const SizedBox(height: 10),
                    Text('${food['text']}', style: TextStyle(color: p.ink, fontSize: 15, height: 1.45)),
                  ]),
                ),
              if (words.isNotEmpty) ...[
                const SizedBox(height: 28),
                Text(t('Çevrilemeyen ${words.length} kelime', '${words.length} untranslatable words'), style: _display(26, p.ink)),
                const SizedBox(height: 8),
                for (final w in words) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Row(children: [
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text.rich(TextSpan(children: [
                            TextSpan(text: '${w['word']} ', style: TextStyle(color: p.ink, fontSize: 17, fontWeight: FontWeight.w800)),
                            if (w['pronunciation'] != null)
                              TextSpan(text: '${w['pronunciation']}', style: TextStyle(color: p.soft, fontSize: 14)),
                          ])),
                          const SizedBox(height: 2),
                          Text('${w['meaning']}', style: TextStyle(color: p.ink, fontSize: 15)),
                        ]),
                      ),
                      _SpeakButton('${w['word']}', speech),
                    ]),
                  ),
                  Divider(color: p.divider, height: 1),
                ],
              ],
              if (book != null || song != null) ...[
                const SizedBox(height: 28),
                Text(t('Yola çıkmadan', 'Before you go'), style: _display(26, p.ink)),
                const SizedBox(height: 14),
                IntrinsicHeight(
                  child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    if (book != null)
                      Expanded(child: _recCard(t('Oku', 'Read'), book, p.infoCard, p.ink, kInk,
                          Uri.parse('https://www.google.com/search?q=${Uri.encodeQueryComponent('${book['title']} ${book['by']}')}'))),
                    if (book != null && song != null) const SizedBox(width: 12),
                    if (song != null)
                      Expanded(child: _recCard(t('Dinle', 'Listen'), song, p.dark ? kNavy : kSpaceNavy, Colors.white, kCoral,
                          Uri.parse('https://www.youtube.com/results?search_query=${Uri.encodeQueryComponent('${song['title']} ${song['by']}')}'))),
                  ]),
                ),
              ],
              const SizedBox(height: 28),
              Center(
                child: TextButton(
                  onPressed: () => SmartBagPage.openForCountry(context, widget.fallbackNameTr),
                  child: Text(t('$name çantamı hazırla', 'Pack my bag for $name'),
                      style: TextStyle(color: p.ink, fontWeight: FontWeight.w700, decoration: TextDecoration.underline)),
                ),
              ),
              const SizedBox(height: 40),
            ]),
          ),
        ],
      ),
    );
  }

  String _turkeySubtitle(Map<String, dynamic> turkey) {
    final pairs = (turkey['words'] as List?) ?? const [];
    final stories = (turkey['stories'] as List?) ?? const [];
    if (pairs.isNotEmpty) {
      final p = pairs.first;
      return '${p['foreign']} → ${p['turkish']}${stories.isNotEmpty ? ' · ${stories.first['title']}' : ''}';
    }
    return '${stories.first['title']}';
  }

  Widget _row(BuildContext context, _Palette p, IconData icon, String title, String subtitle, VoidCallback onTap) {
    return Column(children: [
      ListTile(
        contentPadding: const EdgeInsets.symmetric(vertical: 6),
        leading: Icon(icon, color: p.ink, size: 28),
        title: Text(title, style: TextStyle(color: p.ink, fontWeight: FontWeight.w800, fontSize: 16)),
        subtitle: Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: p.soft)),
        trailing: Icon(Icons.chevron_right, color: p.ink),
        onTap: onTap,
      ),
      Divider(color: p.divider, height: 1),
    ]);
  }

  Widget _recCard(String kind, Map<String, dynamic> r, Color bg, Color fg, Color kindColor, Uri link) {
    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(6),
      child: InkWell(
        borderRadius: BorderRadius.circular(6),
        onTap: () => launchUrl(link, mode: LaunchMode.externalApplication),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(kind, style: TextStyle(color: kindColor == kInk ? fg : kindColor, fontSize: 13)),
            const SizedBox(height: 8),
            Text('${r['title']}', style: TextStyle(color: fg, fontSize: 16, fontWeight: FontWeight.w800, height: 1.25)),
            const SizedBox(height: 8),
            Text('${r['by'] ?? ''}', style: TextStyle(color: fg.withValues(alpha: 0.85))),
          ]),
        ),
      ),
    );
  }
}

/// 06 · 5 dakikada hikâyesi.
class HistoryPage extends StatelessWidget {
  final Map<String, dynamic> content;
  const HistoryPage({super.key, required this.content});

  @override
  Widget build(BuildContext context) {
    final p = _Palette(context);
    final h = content['history'] as Map<String, dynamic>;
    final moments = (h['moments'] as List?) ?? const [];
    return Scaffold(
      body: ListView(padding: EdgeInsets.zero, children: [
        Container(
          color: toneForCode(content['code'])?.color ?? kNavy,
          padding: const EdgeInsets.fromLTRB(16, 0, 24, 28),
          child: SafeArea(
            bottom: false,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _backButton(context),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.only(left: 8),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('${h['title'] ?? content['name']}', style: _display(40, Colors.white)),
                  if (h['intro'] != null) ...[
                    const SizedBox(height: 14),
                    Text('${h['intro']}', style: const TextStyle(color: Colors.white, fontSize: 16)),
                  ],
                ]),
              ),
            ]),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 40),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            for (final m in moments) ...[
              Text('${m['year']}', style: _display(48, p.accentText)),
              const SizedBox(height: 6),
              Text('${m['title']}', style: _display(22, p.ink)),
              const SizedBox(height: 10),
              Text('${m['text']}', style: TextStyle(color: p.ink, fontSize: 16, height: 1.55)),
              const SizedBox(height: 32),
            ],
          ]),
        ),
      ]),
    );
  }
}

/// 07 · Yazılı olmayan kurallar ve bir günün ritmi.
class RulesPage extends StatelessWidget {
  final Map<String, dynamic> content;
  const RulesPage({super.key, required this.content});

  @override
  Widget build(BuildContext context) {
    final p = _Palette(context);
    final rules = (content['rules']?['items'] as List?) ?? const [];
    final rhythm = (content['rhythm'] as List?) ?? const [];
    return Scaffold(
      body: ListView(padding: EdgeInsets.zero, children: [
        Container(
          color: p.infoCard,
          padding: const EdgeInsets.fromLTRB(16, 0, 24, 28),
          child: SafeArea(
            bottom: false,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _backButton(context),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.only(left: 8),
                child: Text('${content['rules']?['title'] ?? t('Yazılı olmayan kurallar', 'Unwritten rules')}',
                    style: _display(40, p.ink)),
              ),
            ]),
          ),
        ),
        if (rules.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              for (var i = 0; i < rules.length; i++) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('${rules[i]['title']}', style: TextStyle(color: p.ink, fontSize: 17, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 6),
                    Text('${rules[i]['text']}', style: TextStyle(color: p.ink, fontSize: 15, height: 1.5)),
                  ]),
                ),
                if (i < rules.length - 1) Divider(color: p.divider, height: 1),
              ],
            ]),
          ),
        if (rhythm.isNotEmpty)
          Container(
            color: kInk,
            padding: const EdgeInsets.fromLTRB(24, 28, 24, 40),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(t('Bir günün ritmi', 'The rhythm of a day'), style: _display(28, Colors.white)),
              const SizedBox(height: 18),
              SizedBox(height: 90, child: CustomPaint(size: Size.infinite, painter: _RhythmPainter(rhythm.length))),
              const SizedBox(height: 18),
              for (final r in rhythm)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 7),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    SizedBox(width: 76, child: Text('${r['time']}', style: const TextStyle(color: kCoral, fontSize: 16, fontWeight: FontWeight.w800))),
                    Expanded(child: Text('${r['text']}', style: const TextStyle(color: Colors.white, fontSize: 16, height: 1.35))),
                  ]),
                ),
            ]),
          ),
      ]),
    );
  }
}

/// 08 · Türkiye ile bağı.
class TurkeyPage extends StatelessWidget {
  final Map<String, dynamic> content;
  const TurkeyPage({super.key, required this.content});

  @override
  Widget build(BuildContext context) {
    final p = _Palette(context);
    final turkey = content['turkey'] as Map<String, dynamic>;
    final pairs = (turkey['words'] as List?) ?? const [];
    final stories = (turkey['stories'] as List?) ?? const [];
    return Scaffold(
      body: ListView(padding: EdgeInsets.zero, children: [
        Container(
          color: toneForCode(content['code'])?.color ?? kNavy,
          padding: const EdgeInsets.fromLTRB(16, 0, 24, 28),
          child: SafeArea(
            bottom: false,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _backButton(context),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.only(left: 8),
                child: Text('${turkey['title'] ?? t('Türkiye ile bağı', 'Its link to Türkiye')}', style: _display(40, Colors.white)),
              ),
            ]),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 40),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            if (pairs.isNotEmpty) ...[
              if (turkey['wordsTitle'] != null) Text('${turkey['wordsTitle']}', style: _display(24, p.ink)),
              const SizedBox(height: 12),
              Divider(color: p.ink, thickness: 1.5, height: 1.5),
              for (final w in pairs) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: Row(children: [
                    Expanded(child: Text('${w['foreign']}', style: TextStyle(color: p.ink, fontSize: 16))),
                    Text('${w['turkish']}', style: TextStyle(color: p.ink, fontSize: 16, fontWeight: FontWeight.w800)),
                  ]),
                ),
                Divider(color: p.divider, height: 1),
              ],
              const SizedBox(height: 28),
            ],
            for (var i = 0; i < stories.length; i++)
              Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 24),
                padding: i == 0 ? const EdgeInsets.all(22) : EdgeInsets.zero,
                decoration: i == 0 ? BoxDecoration(color: p.infoCard, borderRadius: BorderRadius.circular(6)) : null,
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('${stories[i]['title']}', style: _display(22, p.ink)),
                  const SizedBox(height: 8),
                  Text('${stories[i]['text']}', style: TextStyle(color: p.ink, fontSize: 15, height: 1.5)),
                ]),
              ),
          ]),
        ),
      ]),
    );
  }
}

/// Kapak çizimi: açık mavi gök, mercan güneş, katmanlı lacivert tepeler.
class _HillsPainter extends CustomPainter {
  const _HillsPainter();

  @override
  void paint(Canvas canvas, Size s) {
    canvas.drawRect(Offset.zero & s, Paint()..color = kIce);
    canvas.drawCircle(Offset(s.width * 0.78, s.height * 0.2), s.width * 0.09, Paint()..color = kCoral);
    Path hill(double y, double a) => Path()
      ..moveTo(0, s.height * y)
      ..cubicTo(s.width * 0.3, s.height * (y - a), s.width * 0.6, s.height * (y + a), s.width, s.height * (y - a * 0.5))
      ..lineTo(s.width, s.height)
      ..lineTo(0, s.height)
      ..close();
    canvas.drawPath(hill(0.34, 0.08), Paint()..color = const Color(0xFFAFC0EE));
    canvas.drawPath(hill(0.44, 0.06), Paint()..color = const Color(0xFF6F86C9));
    canvas.drawPath(hill(0.55, 0.05), Paint()..color = const Color(0xFF3A57A8));
    canvas.drawRect(Rect.fromLTWH(0, s.height * 0.58, s.width, s.height * 0.42), Paint()..color = kNavy);
    canvas.drawPath(hill(0.6, 0.04), Paint()..color = kNavy);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Günün ritmi için iki tepeli dalga ve her saat için bir nokta.
class _RhythmPainter extends CustomPainter {
  final int points;
  _RhythmPainter(this.points);

  double _y(double x) {
    // Sabah ve akşam yükselen, öğleden sonra dinlenmeye inen bir gün.
    const peaks = [(0.25, 0.55), (0.72, 0.75)];
    var v = 0.0;
    for (final (c, h) in peaks) {
      final d = (x - c) / 0.17;
      v += h * (1 / (1 + d * d * d * d));
    }
    return v.clamp(0.0, 1.0);
  }

  @override
  void paint(Canvas canvas, Size s) {
    final path = Path()..moveTo(0, s.height);
    for (var i = 0; i <= 60; i++) {
      final x = i / 60;
      path.lineTo(x * s.width, s.height - _y(x) * s.height * 0.95);
    }
    path
      ..lineTo(s.width, s.height)
      ..close();
    canvas.drawPath(path, Paint()..color = const Color(0xFF3A57A8));
    if (points == 0) return;
    final dot = Paint()..color = kCoral;
    for (var i = 0; i < points; i++) {
      final x = 0.15 + 0.7 * (points == 1 ? 0.5 : i / (points - 1));
      canvas.drawCircle(Offset(x * s.width, s.height - _y(x) * s.height * 0.95), 6, dot);
    }
  }

  @override
  bool shouldRepaint(covariant _RhythmPainter old) => old.points != points;
}
