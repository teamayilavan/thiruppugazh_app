import 'dart:math';

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../data/models/song_model.dart';
import '../../data/repositories/song_repository.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/learning_provider.dart';
import '../../providers/lyrics_language_provider.dart';
import '../../providers/reading_state_provider.dart';
import '../../services/learning_path_service.dart';
import '../../services/path_progress.dart';
import '../../services/quiz_pool.dart';
import '../../theme/app_theme.dart';
import '../../utils/path_level_name.dart';
import '../../utils/quiz_questions.dart';
import '../../utils/app_logger.dart';
import '../../utils/local_date.dart';
import '../widgets/adaptive_layout.dart';
import '../widgets/card_group.dart';
import '../widgets/error_display_widget.dart';
import '../widgets/pill_toggle.dart';
import '../widgets/practice_reminder_card.dart';
import '../widgets/progress_ring.dart';
import '../widgets/raised_tile.dart';
import 'learning_path_screen.dart';
import 'learning_session_screen.dart';
import 'learning_songs_screen.dart';
import 'play_screen.dart';
import 'prayers_screen.dart';

/// The home of learning: today's practice, then cards for the songs being
/// learned, the prayers and the quick round; settings behind a small button.
class LearnScreen extends StatefulWidget {
  const LearnScreen({super.key});

  @override
  State<LearnScreen> createState() => _LearnScreenState();
}

class _LearnScreenState extends State<LearnScreen> with WidgetsBindingObserver {
  /// The path's levels, for the summary under its card. Stays null if they
  /// cannot be read; the card then has no summary.
  List<PathLevel>? _pathLevels;

  /// Fires when the next learning day begins, so a page left open moves on.
  Timer? _dayTurn;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _awaitNextDay();
    // Optional: a page without the service simply has no summary.
    context
        .read<LearningPathService?>()
        ?.levels()
        .then((levels) {
          if (mounted) setState(() => _pathLevels = levels);
        })
        .catchError((Object _) {});
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _dayTurn?.cancel();
    super.dispose();
  }

  /// A new day may have begun while the app was away.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      context.read<LearningProvider>().reload();
      // A timer does not count the time the phone slept.
      _awaitNextDay();
    }
  }

  void _awaitNextDay() {
    _dayTurn?.cancel();
    final wait = untilNextLearningDay(context.read<LearningProvider>().now);
    _dayTurn = Timer(wait + const Duration(seconds: 1), () {
      context.read<LearningProvider>().reload();
      _awaitNextDay();
    });
  }

  /// One row that opens a part of learning. With [progress] (0 to 1),
  /// a ring around its icon is filled so far.
  Widget _card({
    required String key,
    required IconData icon,
    required String title,
    String? subtitle,
    double? progress,
    required VoidCallback onTap,
  }) {
    final badge = IconBadge(icon, radius: progress == null ? 22 : 17);
    return RaisedRow(
      key: ValueKey(key),
      leading: progress == null
          ? badge
          : ProgressRing(value: progress, size: 44, stroke: 5, child: badge),
      title: title,
      subtitle: subtitle,
      onTap: onTap,
    );
  }

  /// Learning settings: how many new verses a day.
  Future<void> _openSettings() => showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (sheet) {
      final l10n = AppLocalizations.of(sheet)!;
      return SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          child: Consumer<LearningProvider>(
            builder: (context, learning, _) => Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.learnSettings,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                SwitchListTile(
                  key: const ValueKey('learn_daily_new'),
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.learnDailyNew),
                  subtitle: Text(l10n.learnDailyNewOffBody),
                  value: !learning.dailyNewOff,
                  onChanged: (on) => learning.setDailyNewOff(!on),
                ),
                if (!learning.dailyNewOff) ...[
                  SectionLabel(l10n.learnNewPerDay),
                  PillToggle<int>(
                    key: const ValueKey('learn_new_per_day'),
                    expand: true,
                    options: [
                      for (var n = 1; n <= LearningProvider.maxNewPerDay; n++)
                        PillOption(n, '$n'),
                    ],
                    selected: learning.newVersesPerDay,
                    onChanged: learning.setNewVersesPerDay,
                  ),
                ],
                const SizedBox(height: 16),
                const PracticeReminderCard(),
              ],
            ),
          ),
        ),
      );
    },
  );

  void _practise() {
    // Over the whole window, so the bottom bar cannot pull the learner away.
    Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute<void>(builder: (_) => const LearningSessionScreen()),
    );
  }

  /// Any song on the list, as often as the learner likes.
  void _practiseMore() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const LearningSongsScreen()),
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
      final english =
          context.read<LyricsLanguageProvider>().lyricsLanguage ==
          LyricsLanguage.english;
      List<Song> pool;
      try {
        pool = await quickRoundPool(
          repository: repository,
          learning: [for (final e in learning.entries) e.song],
          recentIds: recent,
          english: english,
        );
      } catch (e, st) {
        AppLogger.error('Quick round songs failed', error: e, stackTrace: st);
        pool = const [];
      }
      if (!mounted) return;
      final random = Random();
      final titles = {
        for (final s in pool) s.id: quizTitle(s, english: english),
      };
      final byId = {for (final s in pool) s.id: s};
      final questions = mixedRound(pool, random, english: english);
      final navigator = Navigator.of(context);
      await navigator.push(
        MaterialPageRoute<void>(
          builder: (_) => PlayScreen(
            title: l10n.playQuickRound,
            questions: questions,
            newRound: () => mixedRound(pool, random, english: english),
            songTitles: titles,
            onPlaySong: (id) {
              final song = byId[id];
              if (song == null) return;
              final round = songRound(song, random, english: english);
              navigator.push(
                MaterialPageRoute<void>(
                  builder: (_) => PlayScreen(
                    title: quizTitle(song, english: english),
                    questions: round,
                    newRound: () => songRound(song, random, english: english),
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
      floatingActionButton: learning.isLoaded && !learning.loadFailed
          ? FloatingActionButton.small(
              key: const ValueKey('learn_settings'),
              tooltip: l10n.learnSettings,
              onPressed: _openSettings,
              child: const Icon(Icons.tune),
            )
          : null,
      body: !learning.isLoaded
          ? const Center(child: CircularProgressIndicator())
          : learning.loadFailed
          ? ErrorDisplayWidget(
              errorMessage: l10n.learnLoadFailed,
              onRetry: learning.reload,
            )
          : SingleChildScrollView(
              // Room at the end for the settings button.
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 88),
              child: ContentWidth(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SectionLabel(l10n.practice),
                    _practiceCard(l10n, learning),
                    const SizedBox(height: 12),
                    _card(
                      key: 'learn_my_songs',
                      icon: Icons.library_music_outlined,
                      title: entries.isEmpty
                          ? l10n.learnChooseSong
                          : l10n.learnMySongs,
                      subtitle: entries.isEmpty
                          ? null
                          : l10n.learnSongsCount(entries.length),
                      onTap: entries.isEmpty
                          ? () => addLearningSong(context)
                          : () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const LearningSongsScreen(),
                              ),
                            ),
                    ),
                    const SizedBox(height: 12),
                    _card(
                      key: 'learn_all_prayers',
                      icon: Icons.self_improvement,
                      title: l10n.prayers,
                      subtitle: l10n.prayersCardBody,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const PrayersScreen(),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    _card(
                      key: 'learn_quick_round',
                      icon: Icons.extension_outlined,
                      title: l10n.playQuickRound,
                      subtitle: l10n.playQuickRoundBody,
                      onTap: () => _openQuickRound(l10n),
                    ),
                    const SizedBox(height: 12),
                    _card(
                      key: 'learn_path',
                      icon: Icons.route_outlined,
                      title: l10n.learnPath,
                      subtitle: _pathSummary(l10n, learning),
                      progress: _pathShare(learning),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const LearningPathScreen(),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  /// The part of the path by heart, once a song of it is begun.
  double? _pathShare(LearningProvider learning) {
    final levels = _pathLevels;
    if (levels == null) return null;
    final progress = pathProgress(
      levelSongs(levels),
      learning.entryFor,
      learning.learnedSongIds,
    );
    return progress.begun == 0 ? null : progress.byHeart / progress.total;
  }

  /// "5 of 110 songs by heart", once a song of the path is begun.
  String? _pathSummary(AppLocalizations l10n, LearningProvider learning) {
    final levels = _pathLevels;
    if (levels == null) return null;
    final songs = levelSongs(levels);
    final progress = pathProgress(
      songs,
      learning.entryFor,
      learning.learnedSongIds,
    );
    if (progress.begun == 0) return null;
    final summary = l10n.learnPathSummary(progress.byHeart, progress.total);
    final next = continueStep(
      songs,
      learning.entryFor,
      learning.learnedSongIds,
    );
    return next == null
        ? summary
        : '$summary\n${l10n.learnPathNextLine(next.level, pathLevelName(l10n, levels[next.level - 1]))}';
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
    final ext = theme.extension<AppColorExtension>()!;
    final heading = theme.textTheme.titleLarge?.copyWith(
      color: ext.textHigh,
      fontWeight: FontWeight.bold,
    );
    final entries = learning.entries;
    final plan = learning.plan();
    final nextOn = plan.nextDueOn;

    final List<Widget> content;
    if (entries.isEmpty) {
      content = [
        Text(l10n.learnEmpty, style: theme.textTheme.bodyLarge),
        const SizedBox(height: 16),
        RaisedAction(
          key: const ValueKey('learn_add_first'),
          label: l10n.learnAddSong,
          raised: true,
          onTap: () => addLearningSong(context),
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
          style: heading,
        ),
        Text(l10n.learnAboutMinutes(plan.estimatedMinutes)),
        if (plan.newHeldBack) Text(l10n.learnNewWaitBacklog),
        if (plan.newWaitsForHard) Text(l10n.learnNewWaitHard),
        const SizedBox(height: 16),
        RaisedAction(
          key: const ValueKey('learn_start'),
          label: l10n.learnStart,
          raised: true,
          onTap: _practise,
        ),
      ];
    } else {
      content = [
        Text(l10n.learnReviewDone, style: heading),
        if (nextOn != null) Text(_nextDue(l10n, nextOn, plan.nextDueCount)),
        if (plan.newWaitsForHard) Text(l10n.learnNewWaitHard),
        const SizedBox(height: 16),
        RaisedAction(
          key: const ValueKey('learn_practise_more'),
          label: l10n.learnPractiseMore,
          raised: true,
          primary: false,
          onTap: _practiseMore,
        ),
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
}
