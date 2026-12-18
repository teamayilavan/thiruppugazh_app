import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/models/song_model.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/learning_provider.dart';
import '../../providers/lyrics_language_provider.dart';
import '../widgets/adaptive_layout.dart';
import '../widgets/add_to_learning_sheet.dart';
import '../widgets/card_group.dart';
import '../widgets/mascot_face.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/practice_sheet.dart';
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
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ),
                ],
                CardGroup(
                  children: [
                    for (final entry in entries) _songRow(l10n, entry),
                    ListTile(
                      key: const ValueKey('learn_add_song'),
                      leading: const Icon(Icons.add),
                      title: Text(l10n.learnAddSong),
                      onTap: () => addLearningSong(context),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _songRow(AppLocalizations l10n, LearningEntry entry) {
    final english =
        context.watch<LyricsLanguageProvider>().lyricsLanguage ==
            LyricsLanguage.english &&
        entry.song.hasEnglishContent;
    final progress = l10n.learnProgress(
      entry.started,
      entry.chosen,
      entry.known,
    );
    return ListTile(
      key: ValueKey('learn_song_${entry.song.id}'),
      title: Text(
        english
            ? (entry.song.englishTitle ?? entry.song.title)
            : entry.song.title,
      ),
      subtitle: Text(
        entry.learning.paused ? '${l10n.learnPaused} · $progress' : progress,
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (entry.verseCount > 0)
            IconButton(
              key: ValueKey('learn_practise_${entry.song.id}'),
              tooltip: l10n.learnPractise,
              icon: const Icon(Icons.play_circle_outline),
              onPressed: () => showPracticeSheet(context, entry.song),
            ),
          Icon(Icons.more_vert, semanticLabel: l10n.learnOptions),
        ],
      ),
      onTap: () => _songOptions(entry),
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
