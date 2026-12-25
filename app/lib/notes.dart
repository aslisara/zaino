import 'package:flutter/material.dart';
import 'l10n.dart';

/// Tam sayfa bekleme: dönen halka ve altında ne yapıldığını söyleyen kısa söz.
class WaitingNote extends StatelessWidget {
  final String text;
  const WaitingNote(this.text, {super.key});

  @override
  Widget build(BuildContext context) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text(text, style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
          ],
        ),
      );
}

/// Tam sayfa hata: ne olduğu ve yeniden deneme düğmesi.
class ErrorNote extends StatelessWidget {
  final String text;
  final VoidCallback onRetry;
  const ErrorNote(this.text, {super.key, required this.onRetry});

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(text, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              FilledButton(onPressed: onRetry, child: Text(t('Tekrar dene', 'Try again'))),
            ],
          ),
        ),
      );
}
