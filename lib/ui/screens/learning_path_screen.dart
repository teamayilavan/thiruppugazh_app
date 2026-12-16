import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/models/song_model.dart';
import '../../data/repositories/song_repository.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/learning_provider.dart';
import '../../providers/lyrics_language_provider.dart';
import '../../services/learning_path_service.dart';
import '../../services/path_progress.dart';
import '../widgets/adaptive_layout.dart';
import '../widgets/add_to_learning_sheet.dart';
import '../widgets/card_group.dart';
import '../widgets/error_display_widget.dart';
import '../../utils/quiz_questions.dart';
import '../widgets/mascot_face.dart';
import 'play_screen.dart';

/// The levels of the Learning path, shown as numbers only.
class LearningPathScreen extends StatefulWidget {
  const LearningPathScreen({super.key});

  @override
  State<LearningPathScreen> createState() => _LearningPathScreenState();
}

class _LearningPathScreenState extends State<LearningPathScreen> {
  late Future<List<List<int>>> _levels;

  @override
  void initState() {
    super.initState();
    _levels = context.read<LearningPathService>().levels();
  }

  void _retry() => setState(() {
    _levels = context.read<LearningPathService>().levels();
  });

  static Widget? _subtitle(AppLocalizations l10n, PathProgress p) {
    final text = _levelSubtitle(l10n, p);
    return text == null ? null : Text(text);
  }

  /// Quiet counts under a level: just its size until a song is begun, then
  /// how many are by heart and how many are being learned. A fresh path stays
  /// numbers only.
  static String? _levelSubtitle(AppLocalizations l10n, PathProgress p) {
    if (p.begun == 0) return null;
    final count = l10n.learnLevelCount(p.byHeart, p.total);
    return p.learning == 0
        ? count
        : '$count · ${l10n.learnLevelLearning(p.learning)}';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final learning = context.watch<LearningProvider>();
    return Scaffold(
      appBar: AppBar(title: Text(l10n.learnPath)),
      body: FutureBuilder<List<List<int>>>(
        future: _levels,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return ErrorDisplayWidget(
              errorMessage: l10n.learnPathLoadFailed,
              onRetry: _retry,
            );
          }
          final levels = snapshot.data;
          if (levels == null) {
            return const Center(child: CircularProgressIndicator());
          }
          return SafeArea(
            top: false,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              child: ContentWidth(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // A first visit: nothing begun or known yet.
                    if (pathProgress(
                          levels,
                          learning.entryFor,
                          learning.learnedSongIds,
                        ).begun ==
                        0) ...[
                      const MascotFace(
                        Mascot.singing,
                        height: 150,
                        fallback: SizedBox.shrink(),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: Text(
                          l10n.learnPathIntro(levels.length),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                    _NextStepCard(levels: levels),
                    CardGroup(
                      children: [
                        for (var i = 0; i < levels.length; i++)
                          ListTile(
                            key: ValueKey('learn_level_${i + 1}'),
                            title: Text(l10n.learnLevel(i + 1)),
                            subtitle: _subtitle(
                              l10n,
                              levelProgress(
                                levels[i],
                                learning.entryFor,
                                learning.learnedSongIds,
                              ),
                            ),
                            leading:
                                levelProgress(
                                  levels[i],
                                  learning.entryFor,
                                  learning.learnedSongIds,
                                ).complete
                                ? Icon(
                                    Icons.check_circle,
                                    semanticLabel: l10n.learnLevelByHeart,
                                  )
                                : null,
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => LearningLevelScreen(
                                  level: i + 1,
                                  songIds: levels[i],
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: TextButton(
                        key: const ValueKey('learn_path_follow_toggle'),
                        onPressed: () =>
                            learning.setFollowingPath(!learning.followingPath),
                        child: Text(
                          learning.followingPath
                              ? l10n.learnPathStop
                              : l10n.learnPathFollow,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// "Next in your path": the next song to begin, with one button that adds the
/// whole song (and offers Undo). Nothing is added unless it is pressed.
class _NextStepCard extends StatefulWidget {
  const _NextStepCard({required this.levels});

  final List<List<int>> levels;

  @override
  State<_NextStepCard> createState() => _NextStepCardState();
}

class _NextStepCardState extends State<_NextStepCard> {
  int? _loadedId;
  Song? _song;

  Future<void> _load(int id) async {
    _loadedId = id;
    final found = await context.read<SongRepository>().getSongsByIds([id]);
    if (!mounted || _loadedId != id) return;
    setState(() => _song = found.isEmpty ? null : found.first);
  }

  Future<void> _begin(int songId) async {
    final learning = context.read<LearningProvider>();
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final wasFollowing = learning.followingPath;
    await learning.setRange(songId, 0, null);
    await learning.setFollowingPath(true);
    messenger
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(l10n.learnPathBegun),
          // A SnackBar with an action stays until dismissed unless told not to.
          persist: false,
          duration: const Duration(seconds: 6),
          action: SnackBarAction(
            label: l10n.learnPathUndo,
            onPressed: () {
              // Never delete practice: removing a song deletes its progress.
              final entry = learning.entryFor(songId);
              if (entry == null || entry.state.progress.isNotEmpty) return;
              learning.removeSong(songId);
              learning.setFollowingPath(wasFollowing);
            },
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final learning = context.watch<LearningProvider>();
    final step = nextStep(
      widget.levels,
      learning.entryFor,
      learning.learnedSongIds,
    );
    if (step == null) {
      final any = pathProgress(
        widget.levels,
        learning.entryFor,
        learning.learnedSongIds,
      ).begun;
      return any == 0
          ? const SizedBox.shrink()
          : Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(l10n.learnPathDone),
            );
    }
    if (_loadedId != step.songId) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _load(step.songId);
      });
    }
    final song = _loadedId == step.songId ? _song : null;
    final english =
        context.watch<LyricsLanguageProvider>().lyricsLanguage ==
        LyricsLanguage.english;
    final title = song == null
        ? ''
        : english && song.hasEnglishContent
        ? (song.englishTitle ?? song.title)
        : song.title;
    final waiting = hasUnstartedVerses(learning.entries);
    final begin = FilledButton(
      key: const ValueKey('learn_path_begin'),
      onPressed: song == null ? null : () => _begin(step.songId),
      child: Text(waiting ? l10n.learnPathBeginAnyway : l10n.learnPathBegin),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: CardGroup(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ListTile(
                key: const ValueKey('learn_path_next'),
                title: Text(l10n.learnPathNext),
                subtitle: song == null
                    ? null
                    : Text(l10n.learnPathNextBody(step.level, title)),
                trailing: waiting ? null : begin,
              ),
              // The longer button goes under the text, so Tamil can wrap.
              if (waiting)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(l10n.learnPathWait),
                      const SizedBox(height: 8),
                      Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: begin,
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// The songs of one level. A tap asks which verses to learn, as anywhere
/// else a song is added to learning.
class LearningLevelScreen extends StatefulWidget {
  const LearningLevelScreen({
    super.key,
    required this.level,
    required this.songIds,
  });

  final int level;
  final List<int> songIds;

  @override
  State<LearningLevelScreen> createState() => _LearningLevelScreenState();
}

class _LearningLevelScreenState extends State<LearningLevelScreen> {
  late Future<List<Song>> _songs;

  @override
  void initState() {
    super.initState();
    _songs = _load();
  }

  /// The songs, in the level's order (the database may answer in any order).
  Future<List<Song>> _load() async {
    final found = await context.read<SongRepository>().getSongsByIds(
      widget.songIds,
    );
    final byId = {for (final s in found) s.id: s};
    return [
      for (final id in widget.songIds)
        if (byId[id] != null) byId[id]!,
    ];
  }

  void _retry() => setState(() => _songs = _load());

  /// A round of questions from the verses the learner knows in this level.
  void _quiz(List<Song> pool, Map<int, Set<int>> verses, String title) {
    final random = Random();
    final titles = {for (final s in pool) s.id: s.title};
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PlayScreen(
          title: title,
          questions: mixedRound(pool, random, verses: verses),
          newRound: () => mixedRound(pool, random, verses: verses),
          songTitles: titles,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final learning = context.watch<LearningProvider>();
    final english =
        context.watch<LyricsLanguageProvider>().lyricsLanguage ==
        LyricsLanguage.english;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.learnLevel(widget.level))),
      body: FutureBuilder<List<Song>>(
        future: _songs,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return ErrorDisplayWidget(
              errorMessage: l10n.learnPathLoadFailed,
              onRetry: _retry,
            );
          }
          final songs = snapshot.data;
          if (songs == null) {
            return const Center(child: CircularProgressIndicator());
          }
          return SafeArea(
            top: false,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              child: ContentWidth(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (levelProgress(
                      widget.songIds,
                      learning.entryFor,
                      learning.learnedSongIds,
                    ).complete)
                      Padding(
                        key: const ValueKey('learn_level_complete'),
                        padding: const EdgeInsets.only(bottom: 16),
                        child: Column(
                          children: [
                            const MascotFace(
                              Mascot.fan,
                              height: 200,
                              fadeBottom: false,
                              padding: EdgeInsets.only(bottom: 8),
                              fallback: SizedBox.shrink(),
                            ),
                            Text(
                              l10n.learnLevelComplete(widget.level),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    if ([
                          for (final s in songs)
                            if (learning.learnedSongIds.contains(s.id) ||
                                (learning
                                        .entryFor(s.id)
                                        ?.state
                                        .progress
                                        .isNotEmpty ??
                                    false))
                              s,
                        ]
                        case final begun when begun.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: CardGroup(
                          children: [
                            ListTile(
                              key: const ValueKey('learn_level_quiz'),
                              leading: const Icon(Icons.extension_outlined),
                              title: Text(l10n.learnLevelQuiz),
                              subtitle: Text(l10n.learnLevelQuizBody),
                              trailing: const Icon(Icons.chevron_right),
                              onTap: () => _quiz(begun, {
                                for (final s in begun)
                                  if (!learning.learnedSongIds.contains(s.id))
                                    s.id: {
                                      for (final p
                                          in learning
                                              .entryFor(s.id)!
                                              .state
                                              .progress)
                                        p.verseIndex,
                                    },
                              }, l10n.learnLevel(widget.level)),
                            ),
                          ],
                        ),
                      ),
                    CardGroup(
                      children: [
                        for (final song in songs)
                          ListTile(
                            key: ValueKey('learn_level_song_${song.id}'),
                            title: Text(
                              english && song.hasEnglishContent
                                  ? (song.englishTitle ?? song.title)
                                  : song.title,
                            ),
                            subtitle: Text(
                              english && song.hasEnglishContent
                                  ? (song.englishVenue ?? song.place)
                                  : song.place,
                            ),
                            trailing: switch (songStatus(
                              learning.entryFor(song.id),
                              learned: learning.learnedSongIds.contains(
                                song.id,
                              ),
                            )) {
                              PathSongStatus.notBegun => null,
                              PathSongStatus.learning => Icon(
                                Icons.check_circle_outline,
                                semanticLabel: l10n.learnLevelAdded,
                              ),
                              PathSongStatus.byHeart => Icon(
                                Icons.check_circle,
                                semanticLabel: l10n.learnLevelByHeart,
                              ),
                            },
                            onTap: () => showLearningSheet(context, song),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
