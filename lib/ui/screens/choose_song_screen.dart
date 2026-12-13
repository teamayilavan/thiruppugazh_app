import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../constants/app_constants.dart';
import '../../data/models/search_filter.dart';
import '../../data/models/song_model.dart';
import '../../data/repositories/song_repository.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/lyrics_language_provider.dart';
import '../../providers/reading_state_provider.dart';
import '../../utils/app_logger.dart';
import '../widgets/adaptive_layout.dart';

/// Finds a song and pops with it. Before anything is typed it offers the
/// songs read lately and the favorites.
class ChooseSongScreen extends StatefulWidget {
  const ChooseSongScreen({super.key});

  @override
  State<ChooseSongScreen> createState() => _ChooseSongScreenState();
}

class _ChooseSongScreenState extends State<ChooseSongScreen> {
  Timer? _debounce;
  List<Song> _suggested = [];
  List<Song> _results = [];
  String _query = '';
  String? _searched;

  @override
  void initState() {
    super.initState();
    _loadSuggestions();
  }

  Future<void> _loadSuggestions() async {
    final reading = context.read<ReadingStateProvider>();
    final repo = context.read<SongRepository>();
    await reading.ready;
    try {
      final songs = <int, Song>{};
      for (final id in reading.recentSongIds) {
        final song = await repo.getSongById(id);
        if (song != null) songs[id] = song;
      }
      for (final song in await repo.getFavoriteSongs()) {
        songs.putIfAbsent(song.id, () => song);
      }
      if (mounted) setState(() => _suggested = songs.values.toList());
    } catch (e, st) {
      // Only a convenience; searching still works without it.
      AppLogger.error('Loading suggestions failed', error: e, stackTrace: st);
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _onChanged(String value) {
    _debounce?.cancel();
    setState(() => _query = value.trim());
    _debounce = Timer(
      const Duration(milliseconds: AppConstants.searchDebounceMs),
      _search,
    );
  }

  Future<void> _search() async {
    final query = _query;
    if (query.isEmpty || !mounted) return;
    var results = <Song>[];
    try {
      results = await context.read<SongRepository>().searchSongsWithFilter(
        SearchFilter(query: query),
      );
    } catch (e, st) {
      AppLogger.error('Searching songs failed', error: e, stackTrace: st);
    }
    if (mounted && query == _query) {
      setState(() {
        _results = results;
        _searched = query;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final english =
        context.watch<LyricsLanguageProvider>().lyricsLanguage ==
        LyricsLanguage.english;
    final songs = _query.isEmpty ? _suggested : _results;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.learnChooseSong)),
      body: ContentWidth(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: TextField(
                onChanged: _onChanged,
                maxLength: AppConstants.maxSearchQueryLength,
                decoration: InputDecoration(
                  hintText: l10n.searchByTitleOrLyrics,
                  prefixIcon: const Icon(Icons.search),
                  counterText: '',
                ),
              ),
            ),
            if (songs.isEmpty && (_query.isEmpty || _searched == _query))
              Padding(
                padding: const EdgeInsets.all(32),
                child: Text(
                  _query.isEmpty
                      ? l10n.startTypingToSearch
                      : l10n.noResultsFound,
                  textAlign: TextAlign.center,
                ),
              ),
            Expanded(
              child: ListView.builder(
                itemCount: songs.length,
                itemBuilder: (context, i) {
                  final song = songs[i];
                  final useEnglish = english && song.hasEnglishContent;
                  return ListTile(
                    title: Text(
                      useEnglish
                          ? (song.englishTitle ?? song.title)
                          : song.title,
                    ),
                    subtitle: Text(
                      useEnglish
                          ? (song.englishVenue ?? song.place)
                          : song.place,
                    ),
                    onTap: () => Navigator.of(context).pop(song),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
