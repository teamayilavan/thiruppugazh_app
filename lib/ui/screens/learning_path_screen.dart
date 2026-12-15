import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/models/song_model.dart';
import '../../data/repositories/song_repository.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/learning_provider.dart';
import '../../providers/lyrics_language_provider.dart';
import '../../services/learning_path_service.dart';
import '../widgets/adaptive_layout.dart';
import '../widgets/add_to_learning_sheet.dart';
import '../widgets/card_group.dart';
import '../widgets/error_display_widget.dart';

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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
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
                child: CardGroup(
                  children: [
                    for (var i = 0; i < levels.length; i++)
                      ListTile(
                        key: ValueKey('learn_level_${i + 1}'),
                        title: Text(l10n.learnLevel(i + 1)),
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
              ),
            ),
          );
        },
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
                child: CardGroup(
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
                        trailing: learning.entryFor(song.id) == null
                            ? null
                            : Icon(
                                Icons.check_circle_outline,
                                semanticLabel: l10n.learnLevelAdded,
                              ),
                        onTap: () => showLearningSheet(context, song),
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
