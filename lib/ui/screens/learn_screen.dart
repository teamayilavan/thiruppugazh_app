import 'dart:math';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../data/models/song_model.dart';
import '../../data/repositories/song_repository.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/learning_provider.dart';
import '../../providers/lyrics_language_provider.dart';
import '../../providers/reading_state_provider.dart';
import '../../services/quiz_pool.dart';
import '../../utils/quiz_questions.dart';
import '../../utils/app_logger.dart';
import '../../utils/local_date.dart';
import '../widgets/adaptive_layout.dart';
import '../widgets/add_to_learning_sheet.dart';
import '../widgets/card_group.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/error_display_widget.dart';
import '../widgets/pill_toggle.dart';
import 'choose_song_screen.dart';
import 'learning_session_screen.dart';
import 'play_screen.dart';
import 'prayers_screen.dart';

/// The home of learning: today's practice and the songs being learned. Later
/// features (prayers, stories, quiz) get their own cards here.
class LearnScreen extends StatefulWidget {
  const LearnScreen({super.key});

  @override
  State<LearnScreen> createState() => _LearnScreenState();
}

class _LearnScreenState extends State<LearnScreen> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// A new day may have begun while the app was away.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      context.read<LearningProvider>().reload();
    }
  }

  Future<void> _addSong() async {
    final song = await Navigator.of(
      context,
    ).push<Song>(MaterialPageRoute(builder: (_) => const ChooseSongScreen()));
    if (song != null && mounted) await showLearningSheet(context, song);
  }

  void _practise() {
    // Over the whole window, so the bottom bar cannot pull the learner away.
    Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute<void>(builder: (_) => const LearningSessionScreen()),
    );
  }

  /// A quick round is being prepared: a second tap waits for it.
  bool _openingQuickRound = false;

  /// A round mixed from the devotee's own songs (or starter songs). If the
  /// songs cannot be read, the round opens empty and says so.
  Future<void> _openQuickRound(AppLocalizations l10n) async {
    if (_openingQuickRound) return;
    _openingQuickRound = true;
    try {
      final repository = context.read<SongRepository>();
      final learning = context.read<LearningProvider>();
      final recent = context.read<ReadingStateProvider>().recentSongIds;
      List<Song> pool;
      try {
        pool = await quickRoundPool(
          repository: repository,
          learning: [for (final e in learning.entries) e.song],
          recentIds: recent,
        );
      } catch (e, st) {
        AppLogger.error('Quick round songs failed', error: e, stackTrace: st);
        pool = const [];
      }
      if (!mounted) return;
      final random = Random();
      final titles = {for (final s in pool) s.id: s.title};
      final byId = {for (final s in pool) s.id: s};
      final questions = mixedRound(pool, random);
      final navigator = Navigator.of(context);
      await navigator.push(
        MaterialPageRoute<void>(
          builder: (_) => PlayScreen(
            title: l10n.playQuickRound,
            questions: questions,
            newRound: () => mixedRound(pool, random),
            songTitles: titles,
            onPlaySong: (id) {
              final song = byId[id];
              if (song == null) return;
              final round = songRound(song, random);
              navigator.push(
                MaterialPageRoute<void>(
                  builder: (_) => PlayScreen(
                    title: song.title,
                    questions: round,
                    newRound: () => songRound(song, random),
                  ),
                ),
              );
            },
          ),
        ),
      );
    } finally {
      _openingQuickRound = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final learning = context.watch<LearningProvider>();
    final entries = learning.entries;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.learn)),
      body: !learning.isLoaded
          ? const Center(child: CircularProgressIndicator())
          : learning.loadFailed
          ? ErrorDisplayWidget(
              errorMessage: l10n.learnLoadFailed,
              onRetry: learning.reload,
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              child: ContentWidth(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SectionLabel(l10n.practice),
                    _practiceCard(l10n, learning),
                    const SizedBox(height: 12),
                    CardGroup(
                      children: [
                        ListTile(
                          key: const ValueKey('learn_quick_round'),
                          leading: const Icon(Icons.extension_outlined),
                          title: Text(l10n.playQuickRound),
                          subtitle: Text(l10n.playQuickRoundBody),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => _openQuickRound(l10n),
                        ),
                      ],
                    ),
                    SectionLabel(l10n.prayers),
                    CardGroup(
                      children: [
                        ListTile(
                          key: const ValueKey('learn_all_prayers'),
                          leading: const Icon(Icons.self_improvement),
                          title: Text(l10n.allPrayers),
                          subtitle: Text(l10n.prayersCardBody),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const PrayersScreen(),
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (entries.isNotEmpty) ...[
                      SectionLabel(l10n.learnMySongs),
                      CardGroup(
                        children: [
                          for (final entry in entries) _songRow(l10n, entry),
                          ListTile(
                            key: const ValueKey('learn_add_song'),
                            leading: const Icon(Icons.add),
                            title: Text(l10n.learnAddSong),
                            onTap: _addSong,
                          ),
                        ],
                      ),
                      SectionLabel(l10n.learnNewPerDay),
                      PillToggle<int>(
                        expand: true,
                        options: [
                          for (
                            var n = 1;
                            n <= LearningProvider.maxNewPerDay;
                            n++
                          )
                            PillOption(n, '$n'),
                        ],
                        selected: learning.newVersesPerDay,
                        onChanged: learning.setNewVersesPerDay,
                      ),
                    ],
                  ],
                ),
              ),
            ),
    );
  }

  String _nextDue(AppLocalizations l10n, String on, int count) =>
      l10n.learnNextDue(
        DateFormat.MMMd(
          Localizations.localeOf(context).languageCode,
        ).format(parseDateKey(on)),
        count,
      );

  Widget _practiceCard(AppLocalizations l10n, LearningProvider learning) {
    final theme = Theme.of(context);
    final entries = learning.entries;
    final plan = learning.plan();
    final nextOn = plan.nextDueOn;

    final List<Widget> content;
    if (entries.isEmpty) {
      content = [
        Text(l10n.learnEmpty, style: theme.textTheme.bodyLarge),
        const SizedBox(height: 12),
        FilledButton.icon(
          key: const ValueKey('learn_add_first'),
          onPressed: _addSong,
          icon: const Icon(Icons.add),
          label: Text(l10n.learnAddSong),
        ),
      ];
    } else if (entries.every((e) => e.learning.paused)) {
      content = [Text(l10n.learnAllPaused, style: theme.textTheme.bodyLarge)];
    } else if (plan.cards.isNotEmpty) {
      content = [
        Text(
          l10n.learnTodayPlan(
            plan.cards.length - plan.newOffered,
            plan.newOffered,
          ),
          style: theme.textTheme.titleMedium,
        ),
        Text(l10n.learnAboutMinutes(plan.estimatedMinutes)),
        if (plan.newHeldBack) Text(l10n.learnNewWait),
        const SizedBox(height: 12),
        FilledButton(
          key: const ValueKey('learn_start'),
          onPressed: _practise,
          child: Text(l10n.learnStart),
        ),
      ];
    } else {
      content = [
        Text(l10n.learnDoneForToday, style: theme.textTheme.titleMedium),
        if (nextOn != null) Text(_nextDue(l10n, nextOn, plan.nextDueCount)),
      ];
    }

    return CardGroup(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: content,
          ),
        ),
      ],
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
      trailing: Icon(Icons.more_vert, semanticLabel: l10n.learnOptions),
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
