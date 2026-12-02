import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../widgets/adaptive_layout.dart';

/// The people behind the songs and the app, opened from the More page.
class CreditsScreen extends StatelessWidget {
  const CreditsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final textTheme = Theme.of(context).textTheme;

    final entries = <(String, String)>[
      (l10n.sriGopalaSundaram, l10n.thiruppugazhExplanatoryText),
      (l10n.thiruSendhan, l10n.kaumaramFounder),
      (l10n.kaumaramTeam, l10n.kaumaramCoFounders),
      (l10n.mayuragiriTeam, l10n.mayuragiriCredit),
      (l10n.appDevelopment, l10n.ayilavanAni),
      (l10n.contact, l10n.contactEmail),
    ];

    return Scaffold(
      appBar: AppBar(title: Text(l10n.creditsTitle)),
      body: ContentWidth(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            for (final (heading, body) in entries) ...[
              Text(
                heading,
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Text(body, style: textTheme.bodyLarge),
              const SizedBox(height: 24),
            ],
          ],
        ),
      ),
    );
  }
}
