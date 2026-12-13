import 'package:flutter/material.dart';

import '../../data/models/prayer_model.dart';
import '../../l10n/app_localizations.dart';
import '../widgets/adaptive_layout.dart';
import '../widgets/prayer_card.dart';

/// One prayer on its own page.
class PrayerScreen extends StatelessWidget {
  const PrayerScreen({super.key, required this.prayer});

  final Prayer prayer;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(AppLocalizations.of(context)!.prayer)),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          child: ContentWidth(child: PrayerCard(prayer: prayer)),
        ),
      ),
    );
  }
}
