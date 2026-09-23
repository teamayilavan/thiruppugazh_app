import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../providers/lyrics_language_provider.dart';
import '../../services/milestone_service.dart';
import '../../theme/app_theme.dart';

/// Shows the one-time acknowledgment sheet for [milestone] (T6). Callers
/// are responsible for only calling this once per milestone -- the
/// "surfaced once, ever" guarantee lives in
/// `DatabaseHelper.recordMilestoneIfNew`'s insert-or-ignore write
/// (`PracticeProvider.pendingMilestones` only ever holds a milestone that
/// call just newly inserted), not in this widget.
///
/// Mirrors `showNotificationIntroSheet`'s shape: a plain modal bottom
/// sheet, dismissed by its own button or by tapping outside -- either way
/// this is an acknowledgment, not a decision, so there's nothing to
/// return.
Future<void> showMilestoneSheet(
  BuildContext context,
  MilestoneEvent milestone,
) {
  // Resolved once, outside the builder: this mirrors
  // `ArupadaiPanelGrid`'s Tamil/romanized choice (arupadai_screen.dart) so
  // an abode milestone reads in whichever language the devotee already
  // reads lyrics in.
  final abode = milestone.abode;
  final abodeDisplayName = abode == null
      ? null
      : (Provider.of<LyricsLanguageProvider>(
                  context,
                  listen: false,
                ).lyricsLanguage ==
                LyricsLanguage.english
            ? abode.romanizedName
            : abode.tamilName);

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (context) => MilestoneSheet(
      milestone: milestone,
      abodeDisplayName: abodeDisplayName,
    ),
  );
}

/// Content of the milestone acknowledgment sheet. Copy carries the Tamil
/// cultural/numerical meaning of whichever threshold was just reached (see
/// `app_en.arb`/`app_ta.arb`'s `milestoneSongs*`/`milestoneArupadai*`
/// entries) -- never a generic "level up" or a raw count with no framing,
/// and never a manufactured currency (points/XP/score): this only ever
/// acknowledges a real number of hymns actually read.
class MilestoneSheet extends StatelessWidget {
  const MilestoneSheet({
    super.key,
    required this.milestone,
    this.abodeDisplayName,
  });

  final MilestoneEvent milestone;

  /// Resolved abode display name (Tamil or romanized, per the devotee's
  /// lyrics-language setting) -- required when [milestone] is an
  /// [MilestoneType.arupadaiAbode] event, unused otherwise.
  final String? abodeDisplayName;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = Theme.of(context).extension<AppColorExtension>()!;
    final title = _titleFor(l10n);
    final body = _bodyFor(l10n);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              milestone.type == MilestoneType.arupadaiAbode
                  ? Icons.temple_hindu_outlined
                  : Icons.auto_awesome_outlined,
              size: 32,
              color: colors.textHigh,
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: colors.textHigh,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              body,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: colors.textMuted,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 24),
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
    );
  }

  String _titleFor(AppLocalizations l10n) {
    if (milestone.type == MilestoneType.arupadaiAbode) {
      return l10n.milestoneArupadaiTitle(abodeDisplayName ?? '');
    }
    switch (milestone.count) {
      case 6:
        return l10n.milestoneSongs6Title;
      case 21:
        return l10n.milestoneSongs21Title;
      case 48:
        return l10n.milestoneSongs48Title;
      case 216:
        return l10n.milestoneSongs216Title;
      case 540:
        return l10n.milestoneSongs540Title;
      case 1008:
        return l10n.milestoneSongs1008Title;
      case 1334:
        return l10n.milestoneSongs1334Title;
      case 108:
      default:
        // `default` is unreachable in practice -- MilestoneEvent.corpusCount
        // is only ever constructed from AppConstants.milestoneCounts (see
        // detectCorpusMilestones), which is exactly the set of cases above
        // plus 108. Kept as a safe fallback rather than throwing mid-build.
        return l10n.milestoneSongs108Title;
    }
  }

  String _bodyFor(AppLocalizations l10n) {
    if (milestone.type == MilestoneType.arupadaiAbode) {
      return l10n.milestoneArupadaiBody(abodeDisplayName ?? '');
    }
    switch (milestone.count) {
      case 6:
        return l10n.milestoneSongs6Body;
      case 21:
        return l10n.milestoneSongs21Body;
      case 48:
        return l10n.milestoneSongs48Body;
      case 216:
        return l10n.milestoneSongs216Body;
      case 540:
        return l10n.milestoneSongs540Body;
      case 1008:
        return l10n.milestoneSongs1008Body;
      case 1334:
        return l10n.milestoneSongs1334Body;
      case 108:
      default:
        // See the matching comment in _titleFor -- unreachable in practice.
        return l10n.milestoneSongs108Body;
    }
  }
}
