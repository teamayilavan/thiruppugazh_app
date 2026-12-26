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

    // The Lord and the poet, by name alone.
    final dedications = [l10n.creditMuruga, l10n.creditArunagirinathar];
    // A devotee's title, then the name.
    final devotees = <(String, String)>[
      (l10n.creditUmaMaheswariTitle, l10n.creditUmaMaheswari),
      (l10n.creditLakshmiNarasimanTitle, l10n.creditLakshmiNarasiman),
      (l10n.creditMagendranTitle, l10n.creditMagendran),
    ];
    final entries = <(String, String)>[
      (l10n.sriGopalaSundaram, l10n.thiruppugazhExplanatoryText),
      (l10n.thiruSendhan, l10n.kaumaramFounder),
      (l10n.kaumaramTeam, l10n.kaumaramCoFounders),
      (l10n.mayuragiriTeam, l10n.mayuragiriCredit),
      (l10n.appDevelopment, l10n.ayilavanAni),
      (l10n.murugaDevotees, l10n.murugaDevoteesCredit),
      // The voice in Listen; its licences ask for these.
      (l10n.creditIndicTtsTitle, l10n.creditIndicTts),
      (l10n.creditKuyilTitle, l10n.creditKuyil),
    ];

    final nameStyle = textTheme.titleMedium?.copyWith(
      fontWeight: FontWeight.bold,
    );
    final line = Divider(height: 40, thickness: 1, color: ext.line);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.creditsTitle)),
      body: ContentWidth(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            // A folded-wings greeting, before the names.
            const Center(
              child: MascotFace(
                Mascot.vanakkam,
                height: 190,
                padding: EdgeInsets.only(bottom: 24),
              ),
            ),
            for (final name in dedications) ...[
              Text(name, style: nameStyle),
              line,
            ],
            for (final (title, name) in devotees) ...[
              Text(
                title,
                style: textTheme.bodyMedium?.copyWith(color: ext.textMuted),
              ),
              const SizedBox(height: 4),
              Text(name, style: nameStyle),
              line,
            ],
            for (var i = 0; i < entries.length; i++) ...[
              // A soft line between credits.
              if (i > 0) line,
              Text(entries[i].$1, style: nameStyle),
              const SizedBox(height: 8),
              Text(entries[i].$2, style: textTheme.bodyLarge),
            ],
          ],
        ),
      ),
    );
  }
}
