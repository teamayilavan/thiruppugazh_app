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
import '../../theme/app_theme.dart';
import '../widgets/adaptive_layout.dart';
import '../widgets/add_to_learning_sheet.dart';
import '../widgets/card_group.dart';
import '../widgets/error_display_widget.dart';
import '../../utils/app_logger.dart';
import '../../utils/path_level_name.dart';
import '../../utils/quiz_questions.dart';
import '../widgets/mascot_face.dart';
import '../widgets/practice_sheet.dart';
import '../widgets/progress_ring.dart';
import '../widgets/raised_tile.dart';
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
          final here = continueStep(
            songs,
            learning.entryFor,
            learning.learnedSongIds,
          )?.level;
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
                    const SizedBox(height: 8),
                    for (var i = 0; i < levels.length; i++)
                      _LevelStop(
                        number: i + 1,
                        level: levels[i],
                        progress: levelProgress(
                          songs[i],
                          learning.entryFor,
                          learning.learnedSongIds,
                        ),
                        here: here,
                        last: i == levels.length - 1,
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

/// One level on the trail: its ring, filled as its songs are by heart, and a
/// button that opens it. The trail is coloured as far as the learner is.
class _LevelStop extends StatelessWidget {
  const _LevelStop({
    required this.number,
    required this.level,
    required this.progress,
    required this.here,
    required this.last,
  });

  final int number;
  final PathLevel level;
  final PathProgress progress;

  /// The level the path carries on in; null once every song is begun.
  final int? here;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final ext = theme.extension<AppColorExtension>()!;
    final accent = theme.colorScheme.primary;
    final isHere = number == here;
    final reached = here == null || number <= here!;
    final counts = _levelCounts(l10n, progress);

    Widget trail({required bool shown, required bool walked}) => Expanded(
      child: Container(
        width: 6,
        color: !shown
            ? null
            : walked
            ? accent
            : ext.line,
      ),
    );

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ExcludeSemantics(
            child: Column(
              children: [
                trail(shown: number > 1, walked: reached),
                _badge(theme, ext, isHere: isHere),
                trail(shown: !last, walked: here == null || number < here!),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: MergeSemantics(
                child: Semantics(
                  button: true,
                  child: RaisedTile(
                    key: ValueKey('learn_level_$number'),
                    borderColor: isHere ? accent : null,
                    edgeColor: isHere ? accent : null,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            LearningLevelScreen(number: number, level: level),
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (isHere)
                                Text(
                                  l10n.learnPathHere,
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    color: ext.textHigh,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              Text(
                                l10n.learnLevel(number),
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(pathLevelName(l10n, level)),
                              if (counts != null)
                                Text(
                                  counts,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: ext.textMuted,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_right),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _badge(
    ThemeData theme,
    AppColorExtension ext, {
    required bool isHere,
  }) {
    const size = 48.0;
    final scheme = theme.colorScheme;
    if (progress.complete) {
      return CircleAvatar(
        radius: size / 2,
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        child: const Icon(Icons.check, size: 28),
      );
    }
    return ProgressRing(
      value: progress.byHeart / max(1, progress.total),
      size: size,
      stroke: 5,
      // A gap keeps the ring clear of the filled centre.
      child: CircleAvatar(
        radius: isHere ? 17 : 19,
        backgroundColor: isHere ? scheme.primary : ext.card,
        child: Text(
          '$number',
          style: theme.textTheme.titleMedium?.copyWith(
            color: isHere ? scheme.onPrimary : ext.textMuted,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}

/// Quiet counts of a level: nothing until a song is begun, then how many are
/// by heart and how many are being learned.
String? _levelCounts(AppLocalizations l10n, PathProgress p) {
  if (p.begun == 0) return null;
  final count = l10n.learnLevelCount(p.byHeart, p.total);
  return p.learning == 0
      ? count
      : '$count · ${l10n.learnLevelLearning(p.learning)}';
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
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (failed)
                      TextButton.icon(
                        key: const ValueKey('learn_path_retry'),
                        onPressed: () => _load(step.songId),
                        icon: const Icon(Icons.refresh),
                        label: Text(l10n.retry),
                      ),
                    RaisedActionRow(
                      children: [
                        RaisedAction(
                          key: const ValueKey('learn_path_read'),
                          label: l10n.learnRead,
                          primary: false,
                          compact: true,
                          onTap: song == null
                              ? null
                              : () => openSong(context, song),
                        ),
                        RaisedAction(
                          key: const ValueKey('learn_path_practise'),
                          label: l10n.learnPractise,
                          compact: true,
                          onTap: song == null
                              ? null
                              : () => _learnSong(context, song),
                        ),
                      ],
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
                    _LevelHeader(
                      number: widget.number,
                      level: widget.level,
                      progress: levelProgress(
                        widget.level.songs,
                        learning.entryFor,
                        learning.learnedSongIds,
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
                        padding: const EdgeInsets.only(bottom: 20),
                        child: _QuizButton(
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
                      ),
                    for (final (i, song) in songs.indexed)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _SongCard(
                          number: i + 1,
                          song: song,
                          english: english && song.hasEnglishContent,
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

/// The level's name under a large ring of its songs by heart; once all are,
/// the peacock opens his tail instead.
class _LevelHeader extends StatelessWidget {
  const _LevelHeader({
    required this.number,
    required this.level,
    required this.progress,
  });

  final int number;
  final PathLevel level;
  final PathProgress progress;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final ext = theme.extension<AppColorExtension>()!;
    final counts = _levelCounts(l10n, progress);
    final ring = ProgressRing(
      value: progress.byHeart / max(1, progress.total),
      size: 112,
      stroke: 12,
      child: progress.complete
          ? Icon(Icons.check, size: 48, color: theme.colorScheme.primary)
          : Text(
              l10n.learnCardOf(progress.byHeart, progress.total),
              style: theme.textTheme.titleLarge?.copyWith(
                color: ext.textHigh,
                fontWeight: FontWeight.bold,
              ),
            ),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        children: [
          if (progress.complete)
            MascotFace(Mascot.fan, height: 200, fallback: ring)
          else
            ring,
          const SizedBox(height: 12),
          Text(
            pathLevelName(l10n, level),
            key: const ValueKey('learn_level_name'),
            style: theme.textTheme.titleLarge?.copyWith(
              color: ext.textHigh,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          if (progress.complete)
            Padding(
              key: const ValueKey('learn_level_complete'),
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                l10n.learnLevelComplete(number),
                textAlign: TextAlign.center,
              ),
            )
          else if (counts != null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(counts, textAlign: TextAlign.center),
            ),
        ],
      ),
    );
  }
}

class _QuizButton extends StatelessWidget {
  const _QuizButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final ext = theme.extension<AppColorExtension>()!;
    final color = theme.colorScheme.onSurface;
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: RaisedTile(
          key: const ValueKey('learn_level_quiz'),
          color: ext.primarySoft,
          borderColor: theme.colorScheme.primary,
          edgeColor: theme.colorScheme.primary,
          onTap: onTap,
          child: Row(
            children: [
              Icon(Icons.extension_outlined, color: color),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.learnLevelQuiz,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: color,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      l10n.learnLevelQuizBody,
                      style: theme.textTheme.bodyMedium?.copyWith(color: color),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: color),
            ],
          ),
        ),
      ),
    );
  }
}

/// A song of the level: a tap opens it to read. It says how far the song has
/// come; its button practises it (or, for a song not on the list, asks which
/// verses to learn).
class _SongCard extends StatelessWidget {
  const _SongCard({
    required this.number,
    required this.song,
    required this.english,
  });

  /// Its place in the level, from 1.
  final int number;
  final Song song;
  final bool english;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final ext = theme.extension<AppColorExtension>()!;
    final learning = context.watch<LearningProvider>();
    final entry = learning.entryFor(song.id);
    final status = songStatus(
      entry,
      learned: learning.learnedSongIds.contains(song.id),
    );
    final said = switch (status) {
      PathSongStatus.byHeart => l10n.learnLevelByHeart,
      PathSongStatus.learning => l10n.learnProgress(
        entry!.started,
        entry.chosen,
        entry.known,
      ),
      PathSongStatus.notBegun => null,
    };
    return RaisedTile(
      key: ValueKey('learn_level_song_${song.id}'),
      padding: const EdgeInsets.fromLTRB(12, 10, 4, 10),
      onTap: () => openSong(context, song),
      child: Row(
        children: [
          SizedBox(
            width: 32,
            child: Center(
              child: switch (status) {
                PathSongStatus.byHeart => Icon(
                  Icons.check_circle,
                  color: theme.colorScheme.primary,
                ),
                PathSongStatus.learning => Icon(
                  Icons.check_circle_outline,
                  color: theme.colorScheme.primary,
                  semanticLabel: l10n.learnLevelAdded,
                ),
                PathSongStatus.notBegun => ExcludeSemantics(
                  child: Text(
                    '$number',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: ext.textMuted,
                    ),
                  ),
                ),
              },
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  english ? (song.englishTitle ?? song.title) : song.title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  english ? (song.englishVenue ?? song.place) : song.place,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: ext.textMuted,
                  ),
                ),
                if (said != null)
                  Text(
                    said,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: ext.textHigh,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
              ],
            ),
          ),
          IconButton(
            key: ValueKey('learn_level_practise_${song.id}'),
            tooltip: entry != null ? l10n.learnPractise : l10n.prayerLearn,
            iconSize: 30,
            color: theme.colorScheme.primary,
            icon: Icon(
              entry != null ? Icons.play_circle_outline : Icons.school_outlined,
            ),
            onPressed: () => _learnSong(context, song),
          ),
        ],
      ),
    );
  }
}
