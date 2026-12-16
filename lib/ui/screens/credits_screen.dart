import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../theme/app_theme.dart';
import '../widgets/adaptive_layout.dart';
import '../widgets/mascot_face.dart';

/// The people behind the songs and the app, opened from the More page.
class CreditsScreen extends StatelessWidget {
  const CreditsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final textTheme = Theme.of(context).textTheme;
    final ext = Theme.of(context).extension<AppColorExtension>()!;

    final entries = <(String, String)>[
      (l10n.sriGopalaSundaram, l10n.thiruppugazhExplanatoryText),
      (l10n.thiruSendhan, l10n.kaumaramFounder),
      (l10n.kaumaramTeam, l10n.kaumaramCoFounders),
      (l10n.mayuragiriTeam, l10n.mayuragiriCredit),
      (l10n.appDevelopment, l10n.ayilavanAni),
      (l10n.murugaDevotees, l10n.murugaDevoteesCredit),
    ];

    return Scaffold(
      appBar: AppBar(title: Text(l10n.creditsTitle)),
      body: ContentWidth(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            // A folded-wings thank-you, before the names.
            const Center(
              child: MascotFace(
                Mascot.namaskaram,
                height: 190,
                padding: EdgeInsets.only(bottom: 24),
              ),
            ),
            for (var i = 0; i < entries.length; i++) ...[
              // A soft line between credits.
              if (i > 0) Divider(height: 40, thickness: 1, color: ext.line),
              Text(
                entries[i].$1,
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(entries[i].$2, style: textTheme.bodyLarge),
            ],

          ],
        ),
      ),
    );
  }
}
