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
import '../../utils/app_logger.dart';
import '../../utils/path_level_name.dart';
import '../../utils/quiz_questions.dart';
import '../widgets/mascot_face.dart';
import '../widgets/practice_sheet.dart';
import 'play_screen.dart';

/// The levels of the Learning path, each with its number and name.
class LearningPathScreen extends StatefulWidget {
  const LearningPathScreen({super.key});

  @override
  State<LearningPathScreen> createState() => _LearningPathScreenState();
}

class _LearningPathScreenState extends State<LearningPathScreen> {
  late Future<List<PathLevel>> _levels;

  @override
  void initState() {
    super.initState();
    _levels = context.read<LearningPathService>().levels();
  }

  void _retry() => setState(() {
    _levels = context.read<LearningPathService>().levels();
  });

  static Widget _subtitle(
    AppLocalizations l10n,
    PathLevel level,
    PathProgress p,
  ) {
    final name = pathLevelName(l10n, level);
    final counts = _levelSubtitle(l10n, p);
    return Text(counts == null ? name : '$name\n$counts');
  }

  /// Quiet counts under a level's name: nothing until a song is begun, then
  /// how many are by heart and how many are being learned.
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
      body: FutureBuilder<List<PathLevel>>(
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
          final songs = levelSongs(levels);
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
                          songs,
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
                              levels[i],
                              levelProgress(
                                songs[i],
                                learning.entryFor,
                                learning.learnedSongIds,
                              ),
                            ),
                            leading:
                                levelProgress(
                                  songs[i],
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
                                  number: i + 1,
                                  level: levels[i],
                                ),
                              ),
                            ),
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

/// Where the path carries on, with one button to practise that song. A song
/// not yet on the list is first asked which verses.
class _NextStepCard extends StatefulWidget {
  const _NextStepCard({required this.levels});

  final List<PathLevel> levels;

  @override
  State<_NextStepCard> createState() => _NextStepCardState();
}

class _NextStepCardState extends State<_NextStepCard> {
  int? _loadedId;
  Song? _song;
  bool _failed = false;

  Future<void> _load(int id) async {
    _loadedId = id;
    Song? song;
    var failed = false;
    try {
      final found = await context.read<SongRepository>().getSongsByIds([id]);
      song = found.firstOrNull;
    } catch (e, st) {
      failed = true;
      AppLogger.error(
        "Loading the path's next song failed",
        error: e,
        stackTrace: st,
      );
    }
    if (!mounted || _loadedId != id) return;
    setState(() {
      _song = song;
      _failed = failed;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final learning = context.watch<LearningProvider>();
    final songs = levelSongs(widget.levels);
    final step = continueStep(
      songs,
      learning.entryFor,
      learning.learnedSongIds,
    );
    if (step == null) {
      final any = pathProgress(
        songs,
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
    final failed = _failed && _loadedId == step.songId;
    final english =
        context.watch<LyricsLanguageProvider>().lyricsLanguage ==
        LyricsLanguage.english;
    final title = song == null
        ? ''
        : english && song.hasEnglishContent
        ? (song.englishTitle ?? song.title)
        : song.title;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: CardGroup(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ListTile(
                key: const ValueKey('learn_path_next'),
                title: Text(l10n.learnPathContinue),
                subtitle: failed
                    ? Text(l10n.anErrorOccurred)
                    : song == null
                    ? null
                    : Text(
                        l10n.learnPathNextBody(
                          step.level,
                          pathLevelName(l10n, widget.levels[step.level - 1]),
                          title,
                        ),
                      ),
              ),
              // Under the text, so Tamil can wrap.
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: Wrap(
                  alignment: WrapAlignment.end,
                  spacing: 8,
                  children: [
                    if (failed)
                      TextButton.icon(
                        key: const ValueKey('learn_path_retry'),
                        onPressed: () => _load(step.songId),
                        icon: const Icon(Icons.refresh),
                        label: Text(l10n.retry),
                      ),
                    OutlinedButton(
                      key: const ValueKey('learn_path_read'),
                      onPressed: song == null
                          ? null
                          : () => openSong(context, song),
                      child: Text(l10n.learnRead),
                    ),
                    FilledButton(
                      key: const ValueKey('learn_path_practise'),
                      onPressed: song == null
                          ? null
                          : () => _learnSong(context, song),
                      child: Text(l10n.learnPractise),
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

/// A song of the path: how to practise it, or which verses to learn first.
Future<void> _learnSong(BuildContext context, Song song) async {
  if (context.read<LearningProvider>().entryFor(song.id) == null) {
    await showLearningSheet(context, song);
  } else {
    await showPracticeSheet(context, song);
  }
}

/// The songs of one level. A tap opens a song to read; its button practises
/// it, or asks which verses to learn if it is new.
class LearningLevelScreen extends StatefulWidget {
  const LearningLevelScreen({
    super.key,
    required this.number,
    required this.level,
  });

  /// Its place in the path, from 1.
  final int number;
  final PathLevel level;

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
      widget.level.songs,
    );
    final byId = {for (final s in found) s.id: s};
    return [
      for (final id in widget.level.songs)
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
      appBar: AppBar(title: Text(l10n.learnLevel(widget.number))),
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
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Text(
                        pathLevelName(l10n, widget.level),
                        key: const ValueKey('learn_level_name'),
                        style: Theme.of(context).textTheme.titleMedium,
                        textAlign: TextAlign.center,
                      ),
                    ),
                    if (levelProgress(
                      widget.level.songs,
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
                              padding: EdgeInsets.only(bottom: 8),
                              fallback: SizedBox.shrink(),
                            ),
                            Text(
                              l10n.learnLevelComplete(widget.number),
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
                              }, l10n.learnLevel(widget.number)),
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
                            trailing: _SongTrailing(
                              song: song,
                              status: songStatus(
                                learning.entryFor(song.id),
                                learned: learning.learnedSongIds.contains(
                                  song.id,
                                ),
                              ),
                            ),
                            onTap: () => openSong(context, song),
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

/// How far a level song has come, and the button that practises it (or, for a
/// song not on the list, asks which verses to learn).
class _SongTrailing extends StatelessWidget {
  const _SongTrailing({required this.song, required this.status});

  final Song song;
  final PathSongStatus status;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final added = context.watch<LearningProvider>().entryFor(song.id) != null;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (status == PathSongStatus.learning)
          Icon(Icons.check_circle_outline, semanticLabel: l10n.learnLevelAdded),
        if (status == PathSongStatus.byHeart)
          Icon(Icons.check_circle, semanticLabel: l10n.learnLevelByHeart),
        IconButton(
          key: ValueKey('learn_level_practise_${song.id}'),
          tooltip: added ? l10n.learnPractise : l10n.prayerLearn,
          icon: Icon(added ? Icons.play_circle_outline : Icons.school_outlined),
          onPressed: () => _learnSong(context, song),
        ),
      ],
    );
  }
}
