import 'dart:async';
import '../widgets/favorite_ids.dart';
import '../widgets/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/models/song_model.dart';
import '../../data/models/search_filter.dart';
import '../../data/repositories/song_repository.dart';
import '../../providers/lyrics_language_provider.dart';
import '../../l10n/app_localizations.dart';
import '../../services/recent_searches.dart';
import '../../theme/app_theme.dart';
import '../../utils/app_logger.dart';
import '../../utils/search_snippet.dart';
import '../widgets/card_group.dart';
import '../widgets/error_display_widget.dart';
import '../widgets/mascot_face.dart';
import '../widgets/song_row.dart';
import '../../../constants/app_constants.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key, this.autofocus = false});

  /// Put the cursor in the search box (and open the keyboard) at once: for
  /// openers that mean "I want to type", such as Home's search box.
  final bool autofocus;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  final ScrollController _scrollController = ScrollController();

  List<Song> _results = [];
  bool _isLoading = false;
  bool _failed = false;

  /// True once a search has answered since the box was last empty; until then
  /// "no results" would be a guess.
  bool _answered = false;
  Timer? _debounce;

  /// Goes up with every search and every clearing of the box, so an answer
  /// that comes late never replaces a newer one.
  int _run = 0;
  SearchFilter _filter = const SearchFilter();
  List<String> _recent = [];

  @override
  void initState() {
    super.initState();
    _loadRecent();
    _searchController.addListener(() {
      setState(() {});
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    _searchFocusNode.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(
      const Duration(milliseconds: AppConstants.searchDebounceMs),
      () {
        if (mounted) {
          _performSearch(query);
        }
      },
    );
  }

  Future<void> _performSearch(String query) async {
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
        _filter.copyWith(query: query.trim()),
      );
    } catch (e, st) {
      AppLogger.error('Search failed', error: e, stackTrace: st);
    }

    if (!mounted || run != _run) return;
    setState(() {
      _results = results ?? [];
      _isLoading = false;
      _failed = results == null;
      _answered = true;
    });
  }

  Future<void> _loadRecent() async {
    final recent = await RecentSearches.load();
    if (mounted) setState(() => _recent = recent);
  }

  Future<void> _rememberSearch() async {
    final recent = await RecentSearches.add(_searchController.text);
    if (mounted) setState(() => _recent = recent);
  }

  void _useRecent(String query) {
    _searchController.text = query;
    _searchController.selection = TextSelection.collapsed(offset: query.length);
    _performSearch(query);
  }

  Future<void> _clearRecent() async {
    await RecentSearches.clear();
    if (mounted) setState(() => _recent = []);
  }

  Widget _recentSearches(AppLocalizations l10n) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      children: [
        const MascotFace(Mascot.searching, height: 120),
        Row(
          children: [
            Expanded(child: SectionLabel(l10n.recentSearches)),
            TextButton(
              onPressed: _clearRecent,
              child: Text(l10n.clearRecentSearches),
            ),
          ],
        ),
        CardGroup(
          children: [
            for (final query in _recent)
              ListTile(
                leading: const Icon(Icons.history),
                title: Text(query),
                onTap: () => _useRecent(query),
              ),
          ],
        ),
      ],
    );
  }

  /// The place, plus the lyric line that matched (with the matched words in
  /// bold) when the song was found by its lyrics.
  Widget _subtitle(BuildContext context, String place, SearchSnippet? snippet) {
    final theme = Theme.of(context);
    final ext = theme.extension<AppColorExtension>()!;
    final small = theme.textTheme.bodySmall?.copyWith(color: ext.textMuted);
    if (snippet == null) return Text(place, style: small);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(place, style: small),
        const SizedBox(height: 2),
        Text.rich(
          TextSpan(
            style: theme.textTheme.bodySmall,
            children: [
              TextSpan(text: snippet.before),
              if (snippet.match.isNotEmpty)
                TextSpan(
                  text: snippet.match,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              TextSpan(text: snippet.after),
            ],
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  /// The search box, in the app bar: the same rounded field as on Home.
  Widget _searchField(AppLocalizations l10n) {
    final theme = Theme.of(context);
    final ext = theme.extension<AppColorExtension>()!;
    OutlineInputBorder border(Color color, double width) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(999),
      borderSide: BorderSide(color: color, width: width),
    );
    return TextField(
      controller: _searchController,
      focusNode: _searchFocusNode,
      onChanged: _onSearchChanged,
      autofocus: widget.autofocus,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: l10n.searchByTitleOrLyrics,
        hintStyle: TextStyle(color: ext.textMuted),
        prefixIcon: Icon(Icons.search, color: theme.colorScheme.primary),
        filled: true,
        fillColor: ext.card,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(vertical: 14),
        enabledBorder: border(ext.line!, 1.5),
        focusedBorder: border(theme.colorScheme.primary, 2),
        suffixIcon: _searchController.text.isNotEmpty
            ? IconButton(
                tooltip: l10n.clearSearch,
                icon: const Icon(Icons.close),
                onPressed: () {
                  _searchController.clear();
                  _performSearch('');
                },
              )
            : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final lyricsLang = Provider.of<LyricsLanguageProvider>(
      context,
    ).lyricsLanguage;
    return GestureDetector(
      // A tap on empty space only closes the keyboard; to a screen reader it is
      // not a control, so it must not appear as a full-screen unlabeled button.
      excludeFromSemantics: true,
      onTap: () {
        _searchFocusNode.unfocus();
      },
      child: Scaffold(
        appBar: AppBar(
          titleSpacing: 0,
          title: Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Semantics(
              label: l10n.globalSearch,
              child: _searchField(l10n),
            ),
          ),
        ),
        body: ContentWidth(
          child: Column(
            children: [
              SearchFilterOptions(
                filter: _filter,
                onFilterChanged: (newFilter) {
                  _filter = newFilter;
                  _performSearch(_searchController.text);
                },
              ),

              Expanded(
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : _failed
                    ? ErrorDisplayWidget(
                        errorMessage: l10n.searchFailed,
                        onRetry: () => _performSearch(_searchController.text),
                      )
                    : _searchController.text.trim().isEmpty &&
                          _recent.isNotEmpty
                    ? _recentSearches(l10n)
                    : !_answered && _searchController.text.trim().isNotEmpty
                    ? const SizedBox.shrink()
                    : _results.isEmpty
                    ? Center(
                        // Scrolls when the keyboard leaves too little room.
                        child: SingleChildScrollView(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              MascotFace(
                                // Searching before typing; sorry when nothing matched.
                                _searchController.text.trim().isEmpty
                                    ? Mascot.searching
                                    : Mascot.worried,
                                height: 170,
                                padding: const EdgeInsets.only(bottom: 12),
                              ),
                              Text(
                                _searchController.text.trim().isEmpty
                                    ? l10n.startTypingToSearch
                                    : l10n.noResultsFound,
                                style: Theme.of(context).textTheme.bodyLarge,
                              ),
                            ],
                          ),
                        ),
                      )
                    : Scrollbar(
                        controller: _scrollController,
                        thumbVisibility: true,
                        child: CustomScrollView(
                          controller: _scrollController,
                          slivers: [
                            SliverToBoxAdapter(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                ),
                                child: SectionLabel(
                                  l10n.searchResultCount(_results.length),
                                  padding: const EdgeInsets.fromLTRB(
                                    4,
                                    4,
                                    4,
                                    8,
                                  ),
                                ),
                              ),
                            ),
                            FavoriteIds(
                              builder: (context, favorites) => SliverCardList(
                                itemCount: _results.length,
                                itemBuilder: (context, index) {
                                  final song = _results[index];
                                  final useEnglish =
                                      lyricsLang == LyricsLanguage.english &&
                                      song.hasEnglishContent;
                                  final displayPlace = useEnglish
                                      ? (song.englishVenue ?? song.place)
                                      : song.place;
                                  return SongRow(
                                    song: song,
                                    index: index,
                                    count: _results.length,
                                    isFavorite: favorites.contains(song.id),
                                    subtitle: _subtitle(
                                      context,
                                      displayPlace,
                                      findMatchingLine(
                                        song,
                                        _searchController.text,
                                        preferEnglish:
                                            lyricsLang ==
                                            LyricsLanguage.english,
                                      ),
                                    ),
                                    onTap: () {
                                      _searchFocusNode.unfocus();
                                      _rememberSearch();
                                      openSong(context, song);
                                    },
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class SearchFilterOptions extends StatelessWidget {
  final SearchFilter filter;
  final ValueChanged<SearchFilter> onFilterChanged;

  const SearchFilterOptions({
    super.key,
    required this.filter,
    required this.onFilterChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // One row that scrolls sideways, so the results start higher up.
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Wrap(
        spacing: 8.0,
        children: [
          FilterChip(
            label: Text(l10n.searchFilterTitle),
            selected: filter.searchTitle,
            onSelected: (_) {
              onFilterChanged(
                filter.copyWith(searchTitle: !filter.searchTitle),
              );
            },
          ),
          FilterChip(
            label: Text(l10n.searchFilterLyrics),
            selected: filter.searchLyrics,
            onSelected: (_) {
              onFilterChanged(
                filter.copyWith(searchLyrics: !filter.searchLyrics),
              );
            },
          ),
          FilterChip(
            label: Text(l10n.searchFilterTemple),
            selected: filter.searchPlace,
            onSelected: (_) {
              onFilterChanged(
                filter.copyWith(searchPlace: !filter.searchPlace),
              );
            },
          ),
          FilterChip(
            label: Text(l10n.searchFilterKaumaramId),
            selected: filter.searchKaumaramId,
            onSelected: (_) {
              onFilterChanged(
                filter.copyWith(searchKaumaramId: !filter.searchKaumaramId),
              );
            },
          ),
        ],
      ),
    );
  }
}
