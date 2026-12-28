import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';
import 'l10n.dart';
import 'main.dart' show baseUrl, authHeaders;

/// Geziyi paylaşılabilir düz metne çevirir.
String buildTripText(Map<String, dynamic> trip) {
  final b = StringBuffer();
  final days = (trip['days'] as List?) ?? const [];
  b.writeln('✈️ ${trip['title'] ?? ''}');
  b.writeln('📍 ${trip['city'] ?? ''}, ${trip['country'] ?? ''} · '
      '${t('${days.length} gün', '${days.length} days')}');
  for (final d in days) {
    b.writeln();
    b.writeln('📅 ${t('${d['dayNumber']}. Gün', 'Day ${d['dayNumber']}')}');
    final stops = (d['stops'] as List?) ?? const [];
    if (stops.isEmpty) {
      b.writeln('  –');
    }
    for (var i = 0; i < stops.length; i++) {
      final s = stops[i];
      final note = '${s['note'] ?? ''}'.trim();
      b.writeln('  ${i + 1}. ${s['name']}${note.isEmpty ? '' : ' — $note'}');
    }
  }
  b.writeln();
  b.write(t('Zaino ile hazırlandı', 'Made with Zaino'));
  return b.toString();
}

/// Paylaşılan gezinin sayfası (docs/gezi). Kod # işaretinden sonra gelir, sayfayı sunan yere gitmez.
const String _sharePage =
    String.fromEnvironment('SHARE_URL', defaultValue: 'https://aslisara.github.io/zaino/gezi/');

String shareUrl(String code) => '$_sharePage#$code';

/// [onChanged]: link açılınca ya da kapanınca gezinin sunucudaki yeni hâliyle çağrılır.
Future<void> shareTrip(
        BuildContext context, Map<String, dynamic> trip, ValueChanged<Map<String, dynamic>> onChanged) =>
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => _ShareSheet(trip: trip, onChanged: onChanged),
    );

class _ShareSheet extends StatefulWidget {
  const _ShareSheet({required this.trip, required this.onChanged});
  final Map<String, dynamic> trip;
  final ValueChanged<Map<String, dynamic>> onChanged;

  @override
  State<_ShareSheet> createState() => _ShareSheetState();
}

class _ShareSheetState extends State<_ShareSheet> {
  late String? _code = widget.trip['shareCode'] as String?;
  bool _busy = false;
  String? _note;

  String get _url => shareUrl(_code!);
  String get _message => t('${widget.trip['title']} gezime bak: $_url', 'Have a look at my trip, ${widget.trip['title']}: $_url');

  Future<void> _setShared(bool on) async {
    setState(() {
      _busy = true;
      _note = null;
    });
    try {
      final uri = Uri.parse('$baseUrl/api/trips/${widget.trip['id']}/share');
      final res = await (on ? http.post(uri, headers: authHeaders()) : http.delete(uri, headers: authHeaders()));
      if (res.statusCode != 200) throw Exception(res.statusCode);
      final trip = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
      widget.onChanged(trip);
      if (!mounted) return;
      setState(() {
        _code = trip['shareCode'] as String?;
        if (!on) _note = t('Link kapandı, artık kimse açamaz.', 'The link is off. Nobody can open it now.');
      });
    } catch (_) {
      if (mounted) {
        setState(() => _note = t("Zaino'ya ulaşılamadı. Bağlantını kontrol edip tekrar dene.",
            'Could not reach Zaino. Check your connection and try again.'));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _copy(String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (mounted) setState(() => _note = t('Kopyalandı', 'Copied'));
  }

  void _open(String url) => launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final soft = Theme.of(context).colorScheme.onSurfaceVariant;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(t('Gezini paylaş', 'Share your trip'), style: tt.titleLarge),
                  const SizedBox(height: 6),
                  Text(
                      t('Linki açan herkes adını, gezinin tarihini, duraklarını ve notlarını görür. Üye olması gerekmez.',
                          'Anyone with the link sees your name and the dates, stops and notes of this trip. No account needed.'),
                      style: TextStyle(color: soft, height: 1.4)),
                ],
              ),
            ),
            if (_code == null)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                child: FilledButton.icon(
                  onPressed: _busy ? null : () => _setShared(true),
                  icon: const Icon(Icons.link),
                  label: Text(_busy ? t('Link hazırlanıyor...', 'Getting the link...') : t('Link oluştur', 'Create link')),
                ),
              )
            else ...[
              ListTile(
                leading: const Icon(Icons.chat),
                title: Text(t("WhatsApp'tan gönder", 'Send on WhatsApp')),
                onTap: () => _open('https://wa.me/?text=${Uri.encodeComponent(_message)}'),
              ),
              ListTile(
                leading: const Icon(Icons.link),
                title: Text(t('Linki kopyala', 'Copy link')),
                onTap: () => _copy(_url),
              ),
              ListTile(
                leading: const Icon(Icons.mail_outline),
                title: Text(t('E-postayla gönder', 'Send by email')),
                onTap: () => _open('mailto:?subject=${Uri.encodeComponent('${widget.trip['title'] ?? ''}')}'
                    '&body=${Uri.encodeComponent(_message)}'),
              ),
              ListTile(
                leading: const Icon(Icons.visibility_outlined),
                title: Text(t('Sayfaya bak', 'See the page')),
                onTap: () => _open(_url),
              ),
              ListTile(
                enabled: !_busy,
                leading: const Icon(Icons.link_off),
                title: Text(t('Linki kapat', 'Turn the link off')),
                subtitle: Text(t('Gönderdiğin link bir daha açılmaz.', 'The link you sent will stop working.')),
                onTap: () => _setShared(false),
              ),
            ],
            const Divider(),
            ListTile(
              leading: const Icon(Icons.notes),
              title: Text(t('Düz yazı olarak kopyala', 'Copy as plain text')),
              onTap: () => _copy(buildTripText(widget.trip)),
            ),
            if (_note != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
                child: Semantics(liveRegion: true, child: Text(_note!, textAlign: TextAlign.center)),
              ),
          ],
        ),
      ),
    );
  }
}
