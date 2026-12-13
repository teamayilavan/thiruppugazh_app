import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/models/category_model.dart';
import '../../data/models/song_model.dart';
import '../../data/repositories/song_repository.dart';
import '../../providers/song_list_provider.dart';
import '../../providers/lyrics_language_provider.dart';
import '../../providers/reading_state_provider.dart';
import '../widgets/discover_card.dart';
import '../widgets/todays_song_card.dart';
import '../widgets/adaptive_layout.dart';
import '../../utils/verses.dart';
import 'chanting_screen.dart';
import 'search_screen.dart';
import 'temples_screen.dart';
import 'song_list_screen.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/app_theme.dart';
import '../../utils/app_logger.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ScrollController _scrollController = ScrollController();
  bool _isRandomLoading = false;

  /// Songs marked favorite, for the small heart in the list. Reloaded
  /// whenever the repository reports a change (a heart tapped on a song
  /// page, an import).
  Set<int> _favoriteIds = {};
  SongRepository? _repo;

  /// True once the hero image has scrolled away; the top bar then shows the
  /// title and a search button.
  bool _collapsed = false;

  @override
  void initState() {
    super.initState();
    // Trigger initial load if not already loaded or if empty
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final provider = Provider.of<SongListProvider>(context, listen: false);
      if (!provider.isInitialized) {
        provider.loadInitialSongs();
      }
      _repo = Provider.of<SongRepository>(context, listen: false)
        ..addListener(_loadFavorites);
      _loadFavorites();
    });
  }

  @override
  void dispose() {
    _repo?.removeListener(_loadFavorites);
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadFavorites() async {
    final repo = _repo;
    if (repo == null) return;
    try {
      final songs = await repo.getFavoriteSongs();
      if (!mounted) return;
      final ids = {for (final s in songs) s.id};
      if (ids.length != _favoriteIds.length || !ids.containsAll(_favoriteIds)) {
        setState(() => _favoriteIds = ids);
      }
    } catch (e, st) {
      // The heart is a convenience; the list works without it.
      AppLogger.error(
        'Loading favorites for Home failed',
        error: e,
        stackTrace: st,
      );
    }
  }

  void _openSearch() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const SearchScreen(autofocus: true),
      ),
    );
  }

  void _openTemples() {
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const TemplesScreen()));
  }

  void _openFavorites() {
    final l10n = AppLocalizations.of(context)!;
    // Favorites is the built-in category with id 1.
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) =>
            SongListScreen(category: Category(id: 1, name: l10n.favorites)),
      ),
    );
  }

  /// The last songs opened, newest first, in a sheet; tap one to open it.
  Future<void> _openRecent() async {
    final repo = Provider.of<SongRepository>(context, listen: false);
    final ids = context.read<ReadingStateProvider>().recentSongIds;
    final songs = <Song>[];
    for (final id in ids) {
      try {
        final song = await repo.getSongById(id);
        if (song != null) songs.add(song);
      } catch (e, st) {
        AppLogger.error(
          'Loading a recent song failed',
          error: e,
          stackTrace: st,
        );
      }
    }
    if (!mounted) return;
    final l10n = AppLocalizations.of(context)!;
    final lyricsLang = context.read<LyricsLanguageProvider>().lyricsLanguage;
    final reading = context.read<ReadingStateProvider>();
    final pageContext = context;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) {
        final theme = Theme.of(sheetContext);
        final ext = theme.extension<AppColorExtension>()!;
        return SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.7,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
                  child: Text(
                    l10n.recentlyRead,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                if (songs.isEmpty)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
                    child: Text(
                      l10n.recentEmpty,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  )
                else
                  Flexible(
                    // The rows sit in a card-green panel on the sheet, as in
                    // the other sheets, so the list reads apart from it.
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                      child: Material(
                        color: ext.card,
                        clipBehavior: Clip.antiAlias,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: BorderSide(color: ext.line!),
                        ),
                        child: ListView.separated(
                          shrinkWrap: true,
                          itemCount: songs.length,
                          separatorBuilder: (_, _) =>
                              Divider(height: 1, thickness: 1, color: ext.line),
                          itemBuilder: (_, i) {
                            final song = songs[i];
                            return _recentTile(
                              l10n: l10n,
                              song: song,
                              lyricsLang: lyricsLang,
                              savedIndex: reading.chantIndexFor(song.id),
                              onOpen: () {
                                Navigator.of(sheetContext).pop();
                                openSong(pageContext, song);
                              },
                              onResume: (index) {
                                Navigator.of(sheetContext).pop();
                                Navigator.of(pageContext).push(
                                  MaterialPageRoute(
                                    builder: (_) => ChantingScreen(
                                      song: song,
                                      initialIndex: index,
                                    ),
                                  ),
                                );
                              },
                            );
                          },
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// One song in the Recent sheet. A song you stopped chanting part way
  /// shows "Chanting: 3 of 8" and a play button that resumes at that verse.
  Widget _recentTile({
    required AppLocalizations l10n,
    required Song song,
    required LyricsLanguage lyricsLang,
    required int? savedIndex,
    required VoidCallback onOpen,
    required ValueChanged<int> onResume,
  }) {
    final useEnglish =
        lyricsLang == LyricsLanguage.english && song.hasEnglishContent;
    final lines = useEnglish ? song.englishLyricsList : song.lyricsList;
    final tuneLines = useEnglish ? song.englishTuneList : song.tuneList;
    final verseCount = splitIntoVerses(lines, tuneLines.length).length;
    final resumeAt = savedIndex != null && verseCount > 0
        ? savedIndex.clamp(0, verseCount - 1)
        : null;
    final place = _placeOf(song, lyricsLang);
    return ListTile(
      leading: const Icon(Icons.history),
      title: Text(_titleOf(song, lyricsLang)),
      subtitle: Text(
        resumeAt == null
            ? place
            : '$place · ${l10n.continueChantingAt(resumeAt + 1, verseCount)}',
      ),
      trailing: resumeAt == null
          ? null
          : IconButton(
              key: ValueKey('recent_resume_${song.id}'),
              tooltip: l10n.continueWhereLeftOff,
              icon: const Icon(Icons.play_circle_outline),
              onPressed: () => onResume(resumeAt),
            ),
      onTap: onOpen,
    );
  }

  static String _titleOf(Song song, LyricsLanguage lang) =>
      lang == LyricsLanguage.english && song.hasEnglishContent
      ? (song.englishTitle ?? song.title)
      : song.title;

  static String _placeOf(Song song, LyricsLanguage lang) =>
      lang == LyricsLanguage.english && song.hasEnglishContent
      ? (song.englishVenue ?? song.place)
      : song.place;

  /// A pill that looks like a search field and opens Search.
  Widget _buildSearchField(AppLocalizations l10n) {
    final theme = Theme.of(context);
    final ext = theme.extension<AppColorExtension>()!;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Semantics(
        button: true,
        label: l10n.globalSearch,
        excludeSemantics: true,
        child: Material(
          key: const ValueKey('home_search_field'),
          color: ext.card,
          shape: StadiumBorder(side: BorderSide(color: ext.line!, width: 1.5)),
          child: InkWell(
            customBorder: const StadiumBorder(),
            onTap: _openSearch,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 52),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Row(
                  children: [
                    Icon(Icons.search, color: theme.colorScheme.primary),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        l10n.searchByTitleOrLyrics,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: ext.textMuted,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Favorites, Temples, Random song and Recent: two rows of two, so Tamil
  /// labels have room.
  Widget _buildActions(AppLocalizations l10n) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Builder(
        builder: (context) {
          const gap = 10.0;
          // Icon beside the label, so two rows cost little more than one.
          const height = 56.0;
          Widget row(Widget first, Widget second) => Row(
            children: [
              Expanded(child: first),
              const SizedBox(width: gap),
              Expanded(child: second),
            ],
          );
          return Column(
            children: [
              row(
                _HomeAction(
                  key: const ValueKey('home_favorites'),
                  height: height,
                  icon: const Icon(Icons.favorite_border),
                  label: l10n.favorites,
                  onTap: _openFavorites,
                ),
                _HomeAction(
                  key: const ValueKey('home_temples'),
                  height: height,
                  icon: const Icon(Icons.temple_hindu_outlined),
                  label: l10n.temples,
                  onTap: _openTemples,
                ),
              ),
              const SizedBox(height: gap),
              row(
                _HomeAction(
                  key: const ValueKey('home_random'),
                  height: height,
                  icon: _isRandomLoading
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.shuffle),
                  label: l10n.randomSong,
                  hint: _isRandomLoading
                      ? l10n.loading
                      : l10n.tapToViewRandomSong,
                  onTap: _isRandomLoading ? null : _openRandomSong,
                ),
                _HomeAction(
                  key: const ValueKey('home_recent'),
                  height: height,
                  icon: const Icon(Icons.history),
                  label: l10n.homeRecent,
                  onTap: _openRecent,
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _openRandomSong() async {
    if (_isRandomLoading) return;

    final repo = Provider.of<SongRepository>(context, listen: false);
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context)!;

    setState(() {
      _isRandomLoading = true;
    });

    try {
      final randomSong = await repo.getRandomSong();

      if (!mounted) return;
      setState(() {
        _isRandomLoading = false;
      });

      if (randomSong == null) {
        messenger.showSnackBar(SnackBar(content: Text(l10n.noSongsFound)));
        return;
      }

      openSong(context, randomSong);
    } catch (e, st) {
      AppLogger.error('Opening a random song failed', error: e, stackTrace: st);
      if (!mounted) return;
      setState(() {
        _isRandomLoading = false;
      });
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.errorLoadingRandomSong)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final ext = theme.extension<AppColorExtension>()!;
    final size = MediaQuery.sizeOf(context);
    final heroHeight = size.height < Breakpoints.shortHeight
        ? size.height * 0.4
        : 350.0;

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      body: Consumer<SongListProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading && provider.songs.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!provider.isLoading && provider.songs.isEmpty) {
            return RefreshIndicator(
              onRefresh: provider.refreshSongs,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: SizedBox(
                  height: MediaQuery.of(context).size.height,
                  child: Center(child: Text(l10n.noSongsFound)),
                ),
              ),
            );
          }

          final lyricsLang = Provider.of<LyricsLanguageProvider>(
            context,
          ).lyricsLanguage;
          final selectedSongId = SongPaneScope.maybeOf(context)?.selectedSongId;
          final topInset = MediaQuery.paddingOf(context).top;

          return NotificationListener<ScrollNotification>(
            onNotification: (ScrollNotification scrollInfo) {
              if (scrollInfo.depth == 0) {
                final collapsed =
                    scrollInfo.metrics.pixels >
                    heroHeight - kToolbarHeight - topInset;
                if (collapsed != _collapsed) {
                  setState(() => _collapsed = collapsed);
                }
              }
              // Fetch more songs well before the end of the list.
              if (scrollInfo.metrics.pixels >=
                  scrollInfo.metrics.maxScrollExtent - 2500) {
                if (!provider.isLoading && provider.hasMore) {
                  provider.loadMoreSongs();
                }
              }
              return false;
            },
            child: RefreshIndicator(
              onRefresh: provider.refreshSongs,
              child: Scrollbar(
                controller: _scrollController,
                interactive: true,
                thickness: 10.0,
                radius: const Radius.circular(10.0),
                child: CustomScrollView(
                  controller: _scrollController,
                  slivers: [
                    // The hero image; once it scrolls away, a slim bar with
                    // the title and a search button stays at the top.
                    SliverAppBar(
                      pinned: true,
                      automaticallyImplyLeading: false,
                      expandedHeight: heroHeight,
                      backgroundColor: theme.colorScheme.surface,
                      surfaceTintColor: Colors.transparent,
                      shape: _collapsed
                          ? Border(bottom: BorderSide(color: ext.line!))
                          : null,
                      title: _collapsed ? Text(l10n.thiruppugazhTitle) : null,
                      actions: [
                        if (_collapsed)
                          IconButton(
                            tooltip: l10n.globalSearch,
                            icon: const Icon(Icons.search),
                            onPressed: _openSearch,
                          ),
                      ],
                      flexibleSpace: FlexibleSpaceBar(
                        background: Semantics(
                          image: true,
                          label: l10n.thiruppugazhHeroImage,
                          child: Image.asset(
                            'assets/images/hero.webp',
                            width: double.infinity,
                            height: heroHeight,
                            fit: BoxFit.cover,
                            // The source is 2048x2048; decode only what the
                            // screen can show instead of ~16 MB of bitmap.
                            cacheWidth:
                                (size.width *
                                        MediaQuery.devicePixelRatioOf(context))
                                    .round(),
                          ),
                        ),
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16.0),
                        child: Semantics(
                          header: true,
                          child: Text(
                            l10n.thiruppugazhTitle,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                    // Discover sits just under the title, and only until
                    // it is closed or used.
                    const SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.only(bottom: 16),
                        child: DiscoverCard(),
                      ),
                    ),
                    SliverToBoxAdapter(child: _buildSearchField(l10n)),
                    const SliverToBoxAdapter(child: TodaysSongCard()),
                    SliverToBoxAdapter(child: _buildActions(l10n)),
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
                        child: Semantics(
                          header: true,
                          child: Text(
                            l10n.allSongsCount(
                              provider.totalCount > 0
                                  ? provider.totalCount
                                  : provider.songs.length,
                            ),
                            style: theme.textTheme.titleSmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                      sliver: DecoratedSliver(
                        decoration: BoxDecoration(
                          color: ext.card,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: ext.line!),
                        ),
                        sliver: SliverList.separated(
                          itemCount:
                              provider.songs.length +
                              (provider.hasMore ? 1 : 0),
                          itemBuilder: (context, index) {
                            if (index == provider.songs.length) {
                              return const Padding(
                                padding: EdgeInsets.all(16.0),
                                child: Center(
                                  child: CircularProgressIndicator(),
                                ),
                              );
                            }

                            final song = provider.songs[index];
                            final displayTitle = _titleOf(song, lyricsLang);
                            final displayPlace = _placeOf(song, lyricsLang);
                            final isFavorite =
                                song.isFavorite ||
                                _favoriteIds.contains(song.id);

                            return Semantics(
                              button: true,
                              label:
                                  '${index + 1}. $displayTitle. $displayPlace'
                                  '${isFavorite ? '. ${l10n.favorites}' : ''}',
                              hint: l10n.tapToViewSongDetails,
                              excludeSemantics: true,
                              child: ListTile(
                                shape: index == 0
                                    ? const RoundedRectangleBorder(
                                        borderRadius: BorderRadius.vertical(
                                          top: Radius.circular(16),
                                        ),
                                      )
                                    : null,
                                leading: SizedBox(
                                  width: 36,
                                  child: Text(
                                    '${index + 1}',
                                    textAlign: TextAlign.center,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: ext.textMuted,
                                    ),
                                  ),
                                ),
                                title: Text(displayTitle),
                                subtitle: Text(
                                  displayPlace.isNotEmpty
                                      ? displayPlace
                                      : l10n.tuneNotAvailable,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: ext.textMuted,
                                  ),
                                ),
                                trailing: isFavorite
                                    ? Icon(
                                        Icons.favorite,
                                        size: 18,
                                        color: theme.colorScheme.primary,
                                      )
                                    : null,
                                tileColor: song.id == selectedSongId
                                    ? ext.primarySoft
                                    : null,
                                onTap: () => openSong(context, song),
                              ),
                            );
                          },
                          separatorBuilder: (context, index) => Divider(
                            height: 1,
                            thickness: 1,
                            indent: 16,
                            endIndent: 16,
                            color: ext.line,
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

/// One of the three Home buttons: an icon above a short label, on a white
/// card with a soft border.
class _HomeAction extends StatelessWidget {
  const _HomeAction({
    super.key,
    required this.height,
    required this.icon,
    required this.label,
    required this.onTap,
    this.hint,
  });

  final double height;
  final Widget icon;
  final String label;
  final String? hint;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ext = theme.extension<AppColorExtension>()!;
    return Semantics(
      button: true,
      label: label,
      hint: hint,
      excludeSemantics: true,
      child: Tooltip(
        message: label,
        child: Material(
          color: ext.card,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: ext.line!),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: onTap,
            child: SizedBox(
              height: height,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconTheme.merge(
                      data: IconThemeData(
                        size: 24,
                        color: theme.colorScheme.primary,
                      ),
                      child: icon,
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        label,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelLarge?.copyWith(
                          height: 1.2,
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
