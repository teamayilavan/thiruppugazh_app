import 'dart:async';
import '../widgets/adaptive_layout.dart';
import '../widgets/error_display_widget.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../constants/app_constants.dart';
import '../../data/models/link_model.dart';
import '../../data/models/search_filter.dart';
import '../../data/models/song_model.dart';
import '../../data/repositories/song_repository.dart';
import '../../l10n/app_localizations.dart';
import '../../utils/app_logger.dart';
import '../../providers/lyrics_language_provider.dart';
import '../../providers/reading_state_provider.dart';

/// What the picker hands back once a link has been saved.
class PickSongResult {
  const PickSongResult({required this.song, required this.added});

  final Song song;

  /// False if the song already had this link (nothing new was saved).
  final bool added;
}

/// Lets the user choose which song a shared [url] belongs to. Saves the link
/// on selection and pops with a [PickSongResult]; pops with null if the user
/// backs out.
class PickSongScreen extends StatefulWidget {
  const PickSongScreen({super.key, required this.url, this.title});

  final String url;
  final String? title;

  @override
  State<PickSongScreen> createState() => _PickSongScreenState();
}

class _PickSongScreenState extends State<PickSongScreen> {
  final TextEditingController _controller = TextEditingController();
  Timer? _debounce;
  List<Song> _results = [];

  /// Songs read lately, offered before anything is typed: a link is usually
  /// meant for the song you have just been reading.
  List<Song> _recent = [];
  bool _isLoading = false;
  bool _failed = false;

  /// True once a search has answered since the box was last empty.
  bool _answered = false;

  /// Goes up with every search, so a late answer never replaces a newer one.
  int _run = 0;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _loadRecent();
  }

  Future<void> _loadRecent() async {
    final reading = context.read<ReadingStateProvider>();
    final repo = context.read<SongRepository>();
    await reading.ready;
    try {
      final songs = <Song>[];
      for (final id in reading.recentSongIds) {
        final song = await repo.getSongById(id);
        if (song != null) songs.add(song);
      }
      if (mounted) setState(() => _recent = songs);
    } catch (_) {
      // Only a convenience; searching still works without it.
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String query) {
    _debounce?.cancel();
    if (query.trim().isEmpty) {
      _search(query);
      return;
    }
    _debounce = Timer(
      const Duration(milliseconds: AppConstants.searchDebounceMs),
      () => _search(query),
    );
    setState(() {});
  }

  Future<void> _search(String query) async {
    _debounce?.cancel();
    final run = ++_run;
    if (query.trim().isEmpty) {
      setState(() {
        _results = [];
        _isLoading = false;
        _failed = false;
        _answered = false;
      });
      return;
    }
    setState(() {
      _isLoading = true;
      _failed = false;
    });
    final repo = Provider.of<SongRepository>(context, listen: false);
    List<Song>? results;
    try {
      results = await repo.searchSongsWithFilter(
        SearchFilter(query: query.trim()),
      );
    } catch (e, st) {
      AppLogger.error('Search for a link failed', error: e, stackTrace: st);
    }
    if (!mounted || run != _run) return;
    setState(() {
      _results = results ?? [];
      _isLoading = false;
      _failed = results == null;
      _answered = true;
    });
  }

  Future<void> _choose(Song song) async {
    if (_saving) return;
    setState(() => _saving = true);
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final repo = Provider.of<SongRepository>(context, listen: false);

    final bool added;
    try {
      added = await repo.addLinkIfAbsent(
        SongLink(
          songId: song.id,
          url: widget.url,
          title: widget.title,
          createdAt: DateTime.now(),
        ),
      );
    } catch (e, st) {
      AppLogger.error('Saving a shared link failed', error: e, stackTrace: st);
      if (!mounted) return;
      setState(() => _saving = false);
      messenger.showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.linkSaveFailed)),
      );
      return;
    }
    if (!mounted) return;
    navigator.pop(PickSongResult(song: song, added: added));
  }

  Widget _tile(
    BuildContext context,
    Song song,
    LyricsLanguage lyricsLang,
    ThemeData theme,
  ) {
    final useEnglish =
        lyricsLang == LyricsLanguage.english && song.hasEnglishContent;
    final title = useEnglish ? (song.englishTitle ?? song.title) : song.title;
    final place = useEnglish ? (song.englishVenue ?? song.place) : song.place;
    return ListTile(
      title: Text(title),
      subtitle: Text(place, style: theme.textTheme.bodySmall),
      onTap: _saving ? null : () => _choose(song),
    );
  }

  Widget _buildBody(
    BuildContext context,
    AppLocalizations l10n,
    LyricsLanguage lyricsLang,
    ThemeData theme,
  ) {
    if (_isLoading) return const Center(child: CircularProgressIndicator());

    if (_failed) {
      return ErrorDisplayWidget(
        errorMessage: l10n.searchFailed,
        onRetry: () => _search(_controller.text),
      );
    }

    final typing = _controller.text.trim().isNotEmpty;
    if (!typing && _recent.isNotEmpty) {
      return ListView(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: Text(l10n.recentlyRead, style: theme.textTheme.titleSmall),
          ),
          for (final song in _recent) _tile(context, song, lyricsLang, theme),
        ],
      );
    }
    if (_results.isEmpty) {
      if (typing && !_answered) return const SizedBox.shrink();
      return Center(
        child: Text(
          typing ? l10n.noResultsFound : l10n.startTypingToSearch,
          style: theme.textTheme.bodyLarge,
        ),
      );
    }
    return ListView.builder(
      itemCount: _results.length,
      itemBuilder: (context, index) =>
          _tile(context, _results[index], lyricsLang, theme),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final lyricsLang = Provider.of<LyricsLanguageProvider>(
      context,
    ).lyricsLanguage;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.pickSongForLink)),
      body: ContentWidth(
        child: Column(
          children: [
            Card(
              margin: const EdgeInsets.fromLTRB(12, 12, 12, 0),
              child: ListTile(
                leading: const Icon(Icons.link),
                title: Text(
                  widget.title ?? Uri.tryParse(widget.url)?.host ?? widget.url,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(
                  widget.url,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: TextField(
                controller: _controller,
                onChanged: _onChanged,
                autofocus: true,
                decoration: InputDecoration(
                  hintText: l10n.searchSongsHint,
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.0),
                  ),
                  suffixIcon: _controller.text.isNotEmpty
                      ? IconButton(
                          tooltip: l10n.clearSearch,
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _controller.clear();
                            _onChanged('');
                          },
                        )
                      : null,
                ),
              ),
            ),
            Expanded(child: _buildBody(context, l10n, lyricsLang, theme)),
          ],
        ),
      ),
    );
  }
}
