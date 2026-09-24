import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../../l10n/app_localizations.dart';
import '../../services/milestone_service.dart';
import '../../theme/app_theme.dart';

/// Full-screen ceremony (T7) for a mandalam: [AppConstants.mandalamDays]
/// (48) distinct practice days ever, the traditional length of a vow of
/// devotion. Pushed by `MainWrapper._maybeShowPendingMilestone` in place of
/// the usual `showMilestoneSheet` modal whenever the pending event is
/// [MilestoneType.mandalam] -- described by the plan as "the key retention
/// checkpoint", so it earns a genuine full-screen moment rather than
/// another sheet.
///
/// Deliberately restrained: no confetti, no animation, no manufactured
/// currency -- colors come only from [AppColorExtension]/[ColorScheme]
/// (standing rule 9), same as [MilestoneSheet]. The optional share is
/// text-only, mirroring `song_detail_screen.dart`'s existing
/// `_shareSongText` use of `share_plus`'s `SharePlus.instance.share` --
/// no new dependency, no rendered image. Its copy names a completed
/// *practice*, never a raw count that invites comparison (standing rule
/// 3): no "day 48 of 1334", just "a mandalam of practice".
class MandalamCompleteScreen extends StatelessWidget {
  const MandalamCompleteScreen({super.key, required this.milestone});

  /// Must be a [MilestoneType.mandalam] event.
  final MilestoneEvent milestone;

  void _share(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    SharePlus.instance.share(
      ShareParams(
        title: l10n.mandalamCompleteTitle(milestone.count ?? 1),
        text: l10n.mandalamCompleteShareText,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = Theme.of(context).extension<AppColorExtension>()!;
    final mandalamNumber = milestone.count ?? 1;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Icon(Icons.spa_outlined, size: 56, color: colors.textHigh),
              const SizedBox(height: 24),
              Text(
                l10n.mandalamCompleteTitle(mandalamNumber),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: colors.textHigh,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                l10n.mandalamCompleteBody,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: colors.textMuted,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => _share(context),
                  icon: const Icon(Icons.ios_share_outlined),
                  label: Text(l10n.share),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(l10n.milestoneContinueLabel),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
