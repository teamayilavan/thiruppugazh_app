import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/models/song_model.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/learning_provider.dart';
import '../../providers/lyrics_language_provider.dart';
import '../../theme/app_theme.dart';
import '../widgets/adaptive_layout.dart';
import '../widgets/add_to_learning_sheet.dart';
import '../widgets/mascot_face.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/practice_sheet.dart';
import '../widgets/progress_ring.dart';
import '../widgets/raised_tile.dart';
import 'choose_song_screen.dart';

/// Chooses a song and asks which verses to learn.
Future<void> addLearningSong(BuildContext context) async {
  final song = await Navigator.of(
    context,
  ).push<Song>(MaterialPageRoute(builder: (_) => const ChooseSongScreen()));
  if (song != null && context.mounted) await showLearningSheet(context, song);
}

/// The songs being learned, each with its options, and a way to add one.
class LearningSongsScreen extends StatefulWidget {
  const LearningSongsScreen({super.key});

  @override
  State<LearningSongsScreen> createState() => _LearningSongsScreenState();
}

class _LearningSongsScreenState extends State<LearningSongsScreen> {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final entries = context.watch<LearningProvider>().entries;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.learnMySongs)),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          child: ContentWidth(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (entries.isEmpty) ...[
                  const Center(
                    child: MascotFace(
                      Mascot.starry,
                      height: 170,
                      padding: EdgeInsets.only(top: 8),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(4, 8, 4, 16),
                    child: Text(
                      l10n.learnEmpty,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ),
                ],
                for (final entry in entries)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _songCard(l10n, entry),
                  ),
                const SizedBox(height: 4),
                RaisedAction(
                  key: const ValueKey('learn_add_song'),
                  label: l10n.learnAddSong,
                  primary: entries.isEmpty,
                  onTap: () => addLearningSong(context),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// A song: a ring filled as its chosen verses are by heart (the words say
  /// the same), a button to practise it; a tap shows its options.
  Widget _songCard(AppLocalizations l10n, LearningEntry entry) {
    final theme = Theme.of(context);
    final ext = theme.extension<AppColorExtension>()!;
    final accent = theme.colorScheme.primary;
    final english =
        context.watch<LyricsLanguageProvider>().lyricsLanguage ==
            LyricsLanguage.english &&
        entry.song.hasEnglishContent;
    final paused = entry.learning.paused;
    final progress = l10n.learnProgress(
      entry.started,
      entry.chosen,
      entry.known,
    );
    return RaisedTile(
      key: ValueKey('learn_song_${entry.song.id}'),
      padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
      color: paused ? ext.container : null,
      onTap: () => _songOptions(entry),
      child: Row(
        children: [
          ProgressRing(
            value: entry.chosen == 0 ? 0 : entry.known / entry.chosen,
            size: 44,
            stroke: 5,
            child: Icon(
              paused
                  ? Icons.pause
                  : entry.isByHeart
                  ? Icons.check
                  : Icons.music_note,
              size: 20,
              color: accent,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  english
                      ? (entry.song.englishTitle ?? entry.song.title)
                      : entry.song.title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  paused ? '${l10n.learnPaused} · $progress' : progress,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: ext.textMuted,
                  ),
                ),
              ],
            ),
          ),
          if (entry.verseCount > 0)
            IconButton(
              key: ValueKey('learn_practise_${entry.song.id}'),
              tooltip: l10n.learnPractise,
              iconSize: 30,
              color: accent,
              icon: const Icon(Icons.play_circle_outline),
              onPressed: () => showPracticeSheet(context, entry.song),
            ),
          Icon(Icons.more_vert, semanticLabel: l10n.learnOptions),
        ],
      ),
    );
  }

  Future<void> _songOptions(LearningEntry entry) async {
    final l10n = AppLocalizations.of(context)!;
    final learning = context.read<LearningProvider>();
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
                if (entry.verseCount > 0)
                  item(
                    'practise',
                    Icons.play_circle_outline,
                    l10n.learnPractise,
                  ),
                item('open', Icons.music_note_outlined, l10n.learnOpenSong),
                item(
                  'verses',
                  Icons.format_list_numbered,
                  l10n.learnChangeVerses,
                ),
                paused
                    ? item('resume', Icons.play_arrow, l10n.learnResume)
                    : item('pause', Icons.pause, l10n.learnPause),
                item('remove', Icons.delete_outline, l10n.learnRemove),
              ],
            ),
          ),
        );
      },
    );
    if (!mounted || choice == null) return;
    switch (choice) {
      case 'practise':
        await showPracticeSheet(context, entry.song);
      case 'open':
        openSong(context, entry.song);
      case 'verses':
        await showLearningSheet(context, entry.song);
      case 'pause':
      case 'resume':
        await learning.setPaused(entry.song.id, choice == 'pause');
      case 'remove':
        final confirmed = await showConfirmDialog(
          context,
          title: l10n.learnRemoveTitle,
          message: l10n.learnRemoveMessage,
          confirmLabel: l10n.learnRemove,
          destructive: true,
        );
        if (confirmed) await learning.removeSong(entry.song.id);
    }
  }
}
