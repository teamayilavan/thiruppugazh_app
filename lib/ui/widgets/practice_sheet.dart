import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/models/song_model.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/learning_provider.dart';
import '../../providers/lyrics_language_provider.dart';
import '../../services/learning_planner.dart';
import '../../theme/app_theme.dart';
import '../screens/learning_session_screen.dart';
import 'add_to_learning_sheet.dart';

/// Opens a round of practice over the whole window, so the bottom bar cannot
/// pull the learner away.
Future<void> openPractice(NavigatorState navigator, PracticeRequest request) =>
    navigator.push(
      MaterialPageRoute<void>(
        builder: (_) => LearningSessionScreen(practice: request),
      ),
    );

/// The ways to practise a song that is on the learning list: which verses,
/// and how. Changing the verses here does not change what is being learned.
Future<void> showPracticeSheet(BuildContext context, Song song) async {
  final navigator = Navigator.of(context, rootNavigator: true);
  final request = await showModalBottomSheet<PracticeRequest>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _PracticeSheet(song: song),
  );
  if (request != null) await openPractice(navigator, request);
}

class _PracticeSheet extends StatefulWidget {
  const _PracticeSheet({required this.song});

  final Song song;

  @override
  State<_PracticeSheet> createState() => _PracticeSheetState();
}

class _PracticeSheetState extends State<_PracticeSheet> {
  int? _from;
  int? _to;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final muted = theme.extension<AppColorExtension>()!.textMuted;
    final entry = context.watch<LearningProvider>().entryFor(widget.song.id);
    if (entry == null || entry.verseCount == 0) return const SizedBox.shrink();
    final english =
        context.watch<LyricsLanguageProvider>().lyricsLanguage ==
            LyricsLanguage.english &&
        widget.song.hasEnglishContent;
    final count = entry.verseCount;
    final state = entry.state;
    final from = _from ?? state.firstVerse.clamp(0, count - 1);
    final to = _to ?? state.lastVerse.clamp(from, count - 1);
    final fresh = planPractice(
      state,
      first: from,
      last: to,
      mode: PracticeMode.newVerses,
    ).length;

    Widget way(PracticeMode mode, IconData icon, String label, [String? why]) =>
        ListTile(
          key: ValueKey('practise_${mode.name}'),
          enabled: why == null,
          textColor: why == null ? null : muted,
          iconColor: why == null ? null : muted,
          leading: Icon(icon),
          title: Text(label),
          subtitle: why == null ? null : Text(why),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => Navigator.of(context).pop(
            PracticeRequest(
              songId: widget.song.id,
              first: from,
              last: to,
              mode: mode,
            ),
          ),
        );

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(l10n.learnPractise, style: theme.textTheme.titleLarge),
                  Text(
                    english
                        ? (widget.song.englishTitle ?? widget.song.title)
                        : widget.song.title,
                    style: theme.textTheme.bodyLarge,
                  ),
                  if (count > 1) ...[
                    const SizedBox(height: 8),
                    VerseRangeRow(
                      count: count,
                      from: from,
                      to: to,
                      onChanged: (f, t) => setState(() {
                        _from = f;
                        _to = t;
                      }),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 8),
            if (fresh > 0)
              way(
                PracticeMode.newVerses,
                Icons.auto_stories_outlined,
                '${l10n.learnPractiseNewVerses} · $fresh',
              ),
            way(PracticeMode.verses, Icons.repeat, l10n.learnPractiseVerses),
            way(
              PracticeMode.wholeSong,
              Icons.record_voice_over_outlined,
              l10n.learnPractiseWhole,
              fresh > 0 ? l10n.learnPractiseWholeHint : null,
            ),
          ],
        ),
      ),
    );
  }
}

/// What a learner can do with a song already on the list, from its own page.
Future<void> showSongLearningOptions(BuildContext context, Song song) async {
  final learning = context.read<LearningProvider>();
  final entry = learning.entryFor(song.id);
  if (entry == null) return;
  final l10n = AppLocalizations.of(context)!;
  final paused = entry.learning.paused;
  final choice = await showModalBottomSheet<String>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (sheet) {
      Widget item(String value, IconData icon, String label) => ListTile(
        key: ValueKey('learn_option_$value'),
        leading: Icon(icon),
        title: Text(label),
        onTap: () => Navigator.of(sheet).pop(value),
      );
      return SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Not for a song whose text is being corrected.
              if (entry.verseCount > 0)
                item('practise', Icons.play_circle_outline, l10n.learnPractise),
              item(
                'verses',
                Icons.format_list_numbered,
                l10n.learnChangeVerses,
              ),
              paused
                  ? item('resume', Icons.play_arrow, l10n.learnResume)
                  : item('pause', Icons.pause, l10n.learnPause),
            ],
          ),
        ),
      );
    },
  );
  if (choice == null || !context.mounted) return;
  switch (choice) {
    case 'practise':
      await showPracticeSheet(context, song);
    case 'verses':
      await showLearningSheet(context, song);
    default:
      await learning.setPaused(song.id, choice == 'pause');
  }
}
