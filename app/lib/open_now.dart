import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'l10n.dart';

/// Yerin Google Haritalar sayfası: saatleri ve bugün kapalı olup olmadığı orada yazar.
/// Bu bağlantı anahtar istemez ve ücretsizdir; aynı bilgiyi API'den çekmek ücretlidir.
Uri placeUrl(Object? name, Object? city) =>
    Uri.https('www.google.com', '/maps/search/', {'api': '1', 'query': '$name, $city'});

/// "Açık mı?" düğmesi: yeri Google Haritalar'da açar.
class OpenNowButton extends StatelessWidget {
  const OpenNowButton({super.key, required this.name, required this.city, this.style});
  final Object? name;
  final Object? city;
  final ButtonStyle? style;

  @override
  Widget build(BuildContext context) => TextButton.icon(
        style: style,
        onPressed: () => launchUrl(placeUrl(name, city), mode: LaunchMode.externalApplication),
        icon: const Icon(Icons.schedule, size: 18),
        label: Text(t('Açık mı?', 'Is it open?')),
      );
}
