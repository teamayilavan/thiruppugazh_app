import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../data/models/song_model.dart';
import '../../data/models/highlight_model.dart';
import '../../data/models/note_model.dart';
import '../../data/models/link_model.dart';
import '../../data/repositories/song_repository.dart';
import '../widgets/add_to_learning_sheet.dart';
import '../widgets/practice_sheet.dart';
import '../widgets/adaptive_layout.dart';
import '../widgets/add_to_category_dialog.dart';
import '../widgets/add_link_sheet.dart';
import '../widgets/link_actions.dart';
import '../widgets/note_sheet.dart';
import '../widgets/pill_toggle.dart';
import '../widgets/song_sections.dart';
import '../widgets/song_web_links.dart';

import '../../constants/app_constants.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/app_theme.dart';
import '../../utils/app_logger.dart';
import '../../utils/highlight_lines.dart';
import '../../providers/lyrics_language_provider.dart';
import '../../providers/learning_provider.dart';
import '../../providers/lyrics_font_size_provider.dart';
import '../../providers/keep_screen_on_provider.dart';
import '../../providers/reading_state_provider.dart';
import '../../services/screen_awake_service.dart';
import '../../utils/quiz_questions.dart';
import 'chanting_screen.dart';
import 'play_screen.dart';

List<String> selectMayuragiriLyrics(Song song, bool useEnglish) {
  return useEnglish
      ? song.mayuragiriEnglishLyricsSeparatedList
      : song.mayuragiriLyricsSeparatedList;
}

/// Previous / next song for the tablet reading pane, shown in the song
/// page's own app bar. A null callback disables that button.
class ReaderNavigation {
  const ReaderNavigation({this.previous, this.next});

  final VoidCallback? previous;
  final VoidCallback? next;
}

class SongDetailScreen extends StatefulWidget {
  final Song song;

  /// Set in the tablet reading pane: the app bar then carries labelled
  /// Previous song / Next song buttons around the title.
  final ReaderNavigation? readerNavigation;

  /// Whether opening this page counts as "last read" for the Home Continue
  /// card. The reading pane passes false for the song it restores at start-up,
  /// so showing it doesn't wipe a saved chanting position.
  final bool recordOpened;

  const SongDetailScreen({
    super.key,
    required this.song,
    this.recordOpened = true,
    this.readerNavigation,
  });

  @override
  State<SongDetailScreen> createState() => _SongDetailScreenState();
}

class _SongDetailScreenState extends State<SongDetailScreen> {
  /// Width from which lyrics and meanings are shown side by side.
  static const double _twoColumnWidth = 760;

  bool _isFavorite = false;
  bool _isFavoriteLoading = false;
  List<int> _categoryIds = [];
  List<Highlight> _highlights = [];
  Note? _note;
  List<SongLink> _links = [];
  final List<VerseRange> _verseRanges = [];
  LyricsLanguage _lyricsLanguage = LyricsLanguage.tamil;

  /// The app bar shows the song title once the page title has scrolled away.
  bool _showAppBarTitle = false;

  bool get _useEnglish =>
      _lyricsLanguage == LyricsLanguage.english &&
      widget.song.hasEnglishContent;

  String get _displayTitle => _useEnglish
      ? (widget.song.englishTitle ?? widget.song.title)
      : widget.song.title;

  String get _displayPlace => _useEnglish
      ? (widget.song.englishVenue ?? widget.song.place)
      : widget.song.place;

  String get _displayTune =>
      _useEnglish ? widget.song.englishTune : widget.song.tune;

  List<String> get _displayTuneList =>
      _useEnglish ? widget.song.englishTuneList : widget.song.tuneList;

  List<String> get _displayLyricsList =>
      _useEnglish ? widget.song.englishLyricsList : widget.song.lyricsList;

  /// The line on the page that [highlight] marks.
  int _lineOf(Highlight highlight) => highlightLine(
    highlight,
    _displayLyricsList,
    _useEnglish ? widget.song.lyricsList : widget.song.englishLyricsList,
  );

  List<String> get _displayWords =>
      _useEnglish ? widget.song.englishWords : widget.song.words;

  List<String> get _displayMeanings =>
      _useEnglish ? widget.song.englishMeaningsList : widget.song.meanings;

  List<String> get _displayMayuragiriLyricsSeparated =>
      selectMayuragiriLyrics(widget.song, _useEnglish);

  @override
  void initState() {
    super.initState();
    final repo = Provider.of<SongRepository>(context, listen: false);
    _loadCategoryInfo(repo);
    // Remember this song so Home can offer "Continue".
    if (widget.recordOpened) {
      context.read<ReadingStateProvider>().recordOpened(widget.song.id);
    }
  }

  /// Whether this page is holding the screen on (the user's reading setting).
  bool _holdingScreenOn = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _lyricsLanguage = Provider.of<LyricsLanguageProvider>(
      context,
    ).lyricsLanguage;
    // Follows the setting, including a change made while the page is open.
    final keepOn = Provider.of<KeepScreenOnProvider>(context).enabled;
    if (keepOn && !_holdingScreenOn) {
      _holdingScreenOn = true;
      ScreenAwakeService.acquire();
    } else if (!keepOn && _holdingScreenOn) {
      _holdingScreenOn = false;
      ScreenAwakeService.release();
    }
  }

  @override
  void dispose() {
    if (_holdingScreenOn) {
      _holdingScreenOn = false;
      ScreenAwakeService.release();
    }
    super.dispose();
  }

  Future<void> _loadCategoryInfo(SongRepository repo) async {
    final categoryIds = await repo.getCategoryIdsForSong(widget.song.id);
    final highlights = await repo.getHighlightsForSong(widget.song.id);
    final note = await repo.getNoteForSong(widget.song.id);
    final links = await repo.getLinksForSong(widget.song.id);
    // The song we were handed may be an older copy (from a list or card
    // loaded before a favorite changed), so ask for the current state.
    bool isFavorite = widget.song.isFavorite;
    try {
      isFavorite =
          (await repo.getSongById(widget.song.id))?.isFavorite ?? isFavorite;
    } catch (e, st) {
      AppLogger.error(
        'Reading the favorite state failed',
        error: e,
        stackTrace: st,
      );
    }

    if (mounted) {
      setState(() {
        _categoryIds = categoryIds;
        _isFavorite = isFavorite;
        _highlights = highlights;
        _note = note;
        _links = links;
      });
    }
  }

  Future<void> _reloadLinks() async {
    final repo = Provider.of<SongRepository>(context, listen: false);
    final links = await repo.getLinksForSong(widget.song.id);
    if (mounted) setState(() => _links = links);
  }

  Future<void> _addLink() async {
    final added = await showAddLinkSheet(
      context,
      songId: widget.song.id,
      songLabel: '$_displayTitle · $_displayPlace',
    );
    if (added) await _reloadLinks();
  }

  Future<void> _deleteLink(SongLink link) async {
    if (link.id == null || !await confirmDeleteLink(context)) return;
    if (!mounted) return;
    await Provider.of<SongRepository>(
      context,
      listen: false,
    ).deleteLink(link.id!);
    await _reloadLinks();
  }

  Widget _buildLinksSection(AppLocalizations l10n) {
    if (_links.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.links, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          for (final link in _links)
            Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: const Icon(Icons.link),
                title: Text(
                  link.displayTitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(
                  link.url,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                onTap: () => openSavedLink(context, link.url),
                trailing: IconButton(
                  tooltip: l10n.deleteLink,
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => _deleteLink(link),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _toggleFavorite() async {
    if (_isFavoriteLoading) return;

    final repo = Provider.of<SongRepository>(context, listen: false);
    final messenger = ScaffoldMessenger.of(context);
    final wasFavorite = _isFavorite || _categoryIds.contains(1);

    setState(() {
      _isFavoriteLoading = true;
    });

    try {
      await repo.toggleFavorite(widget.song.id, !wasFavorite);

      if (!mounted) return;

      setState(() {
        _isFavorite = !wasFavorite;
        _isFavoriteLoading = false;
      });

      final l10n = AppLocalizations.of(context)!;
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            wasFavorite
                ? l10n.songRemovedFromFavorites(widget.song.title)
                : l10n.songAddedToFavorites(widget.song.title),
          ),
        ),
      );
    } catch (e, st) {
      AppLogger.error('Updating favorite failed', error: e, stackTrace: st);
      if (!mounted) return;
      setState(() {
        _isFavoriteLoading = false;
      });
      messenger.showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.errorUpdatingFavorite),
        ),
      );
    }
  }

  Future<void> _toggleHighlights(List<int> indices) async {
    final repo = Provider.of<SongRepository>(context, listen: false);

    // Check if all selected verses are already highlighted
    final allHighlighted = indices.every(
      (i) => _highlights.any((h) => _lineOf(h) == i),
    );

    if (allHighlighted) {
      // Remove highlights
      final removed = [
        for (final h in _highlights)
          if (indices.contains(_lineOf(h))) h,
      ];
      for (final h in removed) {
        await repo.removeHighlight(h.id!);
      }
      if (mounted) {
        setState(() => _highlights.removeWhere(removed.contains));
      }
    } else {
      // Add highlights
      final newHighlights = <Highlight>[];
      for (final index in indices) {
        if (!_highlights.any((h) => _lineOf(h) == index)) {
          final highlight = Highlight(
            songId: widget.song.id,
            verseIndex: index,
            textContent: _displayLyricsList[index],
            createdAt: DateTime.now(),
          );
          final id = await repo.addHighlight(highlight);
          newHighlights.add(highlight.withId(id));
        }
      }
      if (mounted) {
        setState(() {
          _highlights.addAll(newHighlights);
        });
      }
    }
  }

  List<InlineSpan> _buildLyricsTextSpans(BuildContext context) {
    _verseRanges.clear();
    final spans = <InlineSpan>[];
    int currentIndex = 0;
    final tuneLength = _displayTuneList.length;
    final lyricsFontSize = context.watch<LyricsFontSizeProvider>().fontSize;

    final highlighted = {for (final h in _highlights) _lineOf(h)};

    for (int i = 0; i < _displayLyricsList.length; i++) {
      final paragraph = _displayLyricsList[i];
      if (paragraph.trim().isEmpty) continue;

      // Determine style
      final isHighlighted = highlighted.contains(i);
      // Soft yellow in light mode, dim gold in dark mode.
      final bgColor = isHighlighted
          ? Theme.of(context).extension<AppColorExtension>()?.highlight
          : null;

      final style = Theme.of(context).textTheme.bodyLarge?.copyWith(
        fontSize: lyricsFontSize,
        height: 1.5,
        backgroundColor: bgColor,
        color: Theme.of(context).colorScheme.onSurface,
      );

      final span = TextSpan(text: paragraph, style: style);
      spans.add(span);

      final start = currentIndex;
      final end = currentIndex + paragraph.length;
      _verseRanges.add(VerseRange(start: start, end: end, index: i));
      currentIndex += paragraph.length;

      // Add separator
      if (tuneLength > 0 && (i + 1) % tuneLength == 0) {
        const sep = '\n\n';
        spans.add(const TextSpan(text: sep));
        currentIndex += sep.length;
      } else {
        const sep = '\n';
        spans.add(const TextSpan(text: sep));
        currentIndex += sep.length;
      }
    }
    return spans;
  }

  Future<void> _showNoteDialog() async {
    final content = await showNoteSheet(
      context,
      initialText: _note?.content ?? '',
      songLabel: '$_displayTitle · $_displayPlace',
    );
    if (content == null || !mounted) return;

    final repo = Provider.of<SongRepository>(context, listen: false);
    // Saving an empty note deletes it.
    if (content.isEmpty) {
      if (_note != null) await repo.deleteNote(widget.song.id);
    } else {
      await repo.saveNote(
        Note(
          songId: widget.song.id,
          content: content,
          createdAt: _note?.createdAt ?? DateTime.now(),
          updatedAt: DateTime.now(),
        ),
      );
    }
    final updatedNote = await repo.getNoteForSong(widget.song.id);
    if (mounted) setState(() => _note = updatedNote);
  }

  void _shareSongText() {
    final l10n = AppLocalizations.of(context)!;
    final textToShare =
        '''${l10n.title}:
$_displayTitle

${l10n.temple}:
$_displayPlace

${l10n.tune}:
$_displayTune

${l10n.lyrics}:
${_displayLyricsList.join('\n')}''';

    SharePlus.instance.share(
      ShareParams(title: '${l10n.lyrics}: $_displayTitle', text: textToShare),
    );
  }

  void _shareSongLink() {
    final song = widget.song;
    final l10n = AppLocalizations.of(context)!;

    // Custom scheme URI that MainWrapper detects
    // Updated to use https domain for App Links / Universal Links
    final deepLink = 'https://${AppConstants.deepLinkDomain}/song/${song.id}';
    // Fallback Play Store URL (using standard ID format, replace if actual ID differs)
    const playStoreUrl =
        'https://play.google.com/store/apps/details?id=org.ayilavan.thiruppugazh';

    final textToShare =
        '${l10n.checkOutSong(song.title)}\n\n'
        '${l10n.tapToOpenInApp}\n$deepLink\n\n'
        '${l10n.getTheAppHere}\n$playStoreUrl';

    SharePlus.instance.share(
      ShareParams(title: l10n.checkOutSong(song.title), text: textToShare),
    );
  }

  void _openChanting() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => ChantingScreen(song: widget.song),
      ),
    );
  }

  Future<void> _learnSong() async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final learning = context.read<LearningProvider>();
    await learning.ready;
    if (!mounted) return;
    if (learning.entryFor(widget.song.id) != null) {
      return showSongLearningOptions(context, widget.song);
    }
    final saved = await showLearningSheet(context, widget.song);
    if (saved && mounted) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.learnAdded)));
    }
  }

  /// A round of questions from this song.
  void _openPlay() {
    final song = widget.song;
    final random = Random();
    final questions = songRound(song, random);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PlayScreen(
          title: song.title,
          questions: questions,
          newRound: () => songRound(song, random),
        ),
      ),
    );
  }

  /// Play, for a song with enough text to ask about.
  List<Widget> _playButton(AppLocalizations l10n) => [
    if (isPlayable(widget.song))
      IconButton(
        key: const ValueKey('song_play_button'),
        icon: const Icon(Icons.extension_outlined),
        tooltip: l10n.play,
        onPressed: _openPlay,
      ),
  ];

  /// Adds this song to Learn; filled when it is already there.
  Widget _learnButton(AppLocalizations l10n) {
    final learning = context.watch<LearningProvider>();
    final added = learning.entryFor(widget.song.id) != null;
    return IconButton(
      key: const ValueKey('song_learn_button'),
      isSelected: added,
      icon: const Icon(Icons.school_outlined),
      selectedIcon: const Icon(Icons.school),
      tooltip: l10n.learnByHeart,
      onPressed: _learnSong,
    );
  }

  void _showCategorySheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => AddToCategoryDialog(
        song: widget.song,
        songLabel: '$_displayTitle · $_displayPlace',
        currentCategoryIds: _categoryIds,
        onCategoryIdsChanged: (updatedIds) {
          setState(() {
            // Favorites live in songs.is_favorite, not in song_categories,
            // so the dialog's result says nothing about it; keep the flag
            // as it was.
            _categoryIds = updatedIds;
          });
        },
      ),
    );
  }

  /// Shows the title in the app bar once the page has scrolled past it.
  bool _onScroll(ScrollUpdateNotification n) {
    if (n.depth != 0 || n.metrics.axis != Axis.vertical) return false;
    final show = n.metrics.pixels > 72;
    if (show != _showAppBarTitle) setState(() => _showAppBarTitle = show);
    return false;
  }

  PreferredSizeWidget _buildAppBar(AppLocalizations l10n) {
    final nav = widget.readerNavigation;
    if (nav != null) return _buildPaneAppBar(l10n, nav);
    return AppBar(
      title: _showAppBarTitle
          ? Text(_displayTitle, maxLines: 1, overflow: TextOverflow.ellipsis)
          : null,
      actions: [
        ..._playButton(l10n),
        _learnButton(l10n),
        IconButton(
          icon: const Icon(Icons.play_circle_outline),
          tooltip: l10n.chantingMode,
          onPressed: _openChanting,
        ),
        const SizedBox(width: 4),
      ],
    );
  }

  /// The reading pane's single bar: Previous song, the title (once scrolled),
  /// Chanting mode and Next song.
  PreferredSizeWidget _buildPaneAppBar(
    AppLocalizations l10n,
    ReaderNavigation nav,
  ) {
    return AppBar(
      automaticallyImplyLeading: false,
      titleSpacing: 4,
      title: Row(
        children: [
          TextButton.icon(
            onPressed: nav.previous,
            icon: const Icon(Icons.chevron_left),
            label: Text(l10n.previousSong),
          ),
          const SizedBox(width: 8),
          // The title joins the bar once the page's heading scrolls away,
          // as on the phone.
          Expanded(
            child: _showAppBarTitle
                ? Text(
                    _displayTitle,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  )
                : const SizedBox.shrink(),
          ),
          const SizedBox(width: 8),
        ],
      ),
      actions: [
        ..._playButton(l10n),
        _learnButton(l10n),
        IconButton(
          icon: const Icon(Icons.play_circle_outline),
          tooltip: l10n.chantingMode,
          onPressed: _openChanting,
        ),
        TextButton.icon(
          onPressed: nav.next,
          icon: const Icon(Icons.chevron_right),
          iconAlignment: IconAlignment.end,
          label: Text(l10n.nextSong),
        ),
        const SizedBox(width: 4),
      ],
    );
  }

  /// Lyrics script and text size, at the top of the page.
  Widget _buildReadingTools(AppLocalizations l10n) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 8, 0),
      child: Row(
        children: [
          PillToggle<LyricsLanguage>(
            options: [
              for (final language in LyricsLanguage.values)
                PillOption(language, language.displayName),
            ],
            selected: _lyricsLanguage,
            onChanged: (language) => context
                .read<LyricsLanguageProvider>()
                .setLyricsLanguage(language),
          ),
          const Spacer(),
          Consumer<LyricsFontSizeProvider>(
            builder: (context, fontSizeProvider, _) => Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.text_decrease),
                  tooltip: l10n.decreaseLyricsFontSize,
                  onPressed: fontSizeProvider.canDecrease
                      ? fontSizeProvider.decrease
                      : null,
                ),
                IconButton(
                  icon: const Icon(Icons.text_increase),
                  tooltip: l10n.increaseLyricsFontSize,
                  onPressed: fontSizeProvider.canIncrease
                      ? fontSizeProvider.increase
                      : null,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Favorites, Add to Categories and Song Note, in a bar that never covers
  /// the lyrics. Icon above a short label, so three fit in Tamil too.
  Widget _buildBottomBar(AppLocalizations l10n) {
    final ext = Theme.of(context).extension<AppColorExtension>()!;
    final isFavorite = _isFavorite || _categoryIds.contains(1);
    final favoriteLabel = isFavorite
        ? l10n.removeFromFavorites
        : l10n.addToFavorites;

    return Container(
      decoration: BoxDecoration(
        color: ext.card,
        border: Border(top: BorderSide(color: ext.line!)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 6, 8, 6),
          child: Row(
            children: [
              Expanded(
                child: _BarButton(
                  key: const ValueKey('song_favorite_button'),
                  icon: _isFavoriteLoading
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Icon(
                          isFavorite ? Icons.favorite : Icons.favorite_border,
                        ),
                  label: l10n.favorites,
                  selected: isFavorite,
                  semanticsLabel: favoriteLabel,
                  semanticsHint: _isFavoriteLoading
                      ? l10n.loading
                      : l10n.tapToToggleFavorite,
                  onPressed: _isFavoriteLoading ? null : _toggleFavorite,
                ),
              ),
              Expanded(
                child: _BarButton(
                  key: const ValueKey('song_category_button'),
                  icon: const Icon(Icons.playlist_add),
                  label: l10n.addToCategories,
                  semanticsLabel: l10n.addToCategories,
                  semanticsHint: l10n.tapToAddCategories,
                  onPressed: _showCategorySheet,
                ),
              ),
              Expanded(
                child: _BarButton(
                  key: const ValueKey('song_note_button'),
                  // A pencil: filled when the song has a note.
                  icon: Icon(_note != null ? Icons.edit : Icons.edit_outlined),
                  label: l10n.songNote,
                  selected: _note != null,
                  semanticsLabel: l10n.songNote,
                  onPressed: _showNoteDialog,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// One row of two equal-height action tiles. Every tile in the detail
  /// screen's button block goes through here so they line up and balance.
  Widget _actionRow(ButtonStyle style, _ActionSpec left, _ActionSpec right) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Expanded(child: _actionTile(style, left)),
          const SizedBox(width: 12),
          Expanded(child: _actionTile(style, right)),
        ],
      ),
    );
  }

  Widget _actionTile(ButtonStyle style, _ActionSpec spec) {
    return SizedBox(
      height: 84,
      child: FilledButton.tonal(
        style: style.copyWith(
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: 8, vertical: 10),
          ),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          ),
        ),
        onPressed: spec.onPressed,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(spec.icon, size: 24),
            const SizedBox(height: 6),
            Text(
              spec.label,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(height: 1.2),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final buttonStyle = FilledButton.styleFrom(
      backgroundColor: Theme.of(context).colorScheme.primaryContainer,
      foregroundColor: Theme.of(context).colorScheme.onPrimaryContainer,
    );
    final l10n = AppLocalizations.of(context)!;

    final leftSlivers = <Widget>[
      SliverToBoxAdapter(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildReadingTools(l10n),
            const SizedBox(height: 16),
            Text(
              _displayTitle,
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            if (_lyricsLanguage == LyricsLanguage.english &&
                !widget.song.hasEnglishContent)
              Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: Chip(
                  label: Text(
                    AppLocalizations.of(context)!.englishLyricsUnavailable,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  backgroundColor: Theme.of(
                    context,
                  ).colorScheme.surfaceContainerHighest,
                ),
              ),
            const SizedBox(height: 32),
            SongInfoCard(place: _displayPlace, tune: _displayTune),
            const SizedBox(height: 32),
          ],
        ),
      ),

      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.lyrics, style: Theme.of(context).textTheme.bodyLarge),
              const SizedBox(height: 8),
              const Divider(height: 16),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),

      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: SelectableText.rich(
            TextSpan(children: _buildLyricsTextSpans(context)),
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              fontSize: context.watch<LyricsFontSizeProvider>().fontSize,
              height: 1.5,
              color: Colors.black,
            ),
            contextMenuBuilder: (context, editableTextState) {
              return AdaptiveTextSelectionToolbar.buttonItems(
                anchors: editableTextState.contextMenuAnchors,
                buttonItems: [
                  ...editableTextState.contextMenuButtonItems.where(
                    (item) => item.type == ContextMenuButtonType.copy,
                  ),
                  ContextMenuButtonItem(
                    onPressed: () {
                      final selection =
                          editableTextState.textEditingValue.selection;
                      if (!selection.isValid) {
                        editableTextState.hideToolbar();
                        return;
                      }

                      // Find affected verses
                      final start = selection.start;
                      final end = selection.end;
                      final affectedIndices = <int>[];

                      for (final range in _verseRanges) {
                        // Check for intersection
                        if (range.start < end && range.end > start) {
                          affectedIndices.add(range.index);
                        }
                      }

                      editableTextState.hideToolbar();
                      if (affectedIndices.isNotEmpty) {
                        _toggleHighlights(affectedIndices);
                      }
                    },
                    label: AppLocalizations.of(context)!.highlight,
                  ),
                ],
              );
            },
          ),
        ),
      ),

      SliverToBoxAdapter(
        child: MayuragiriLyricsSection(
          lines: _displayMayuragiriLyricsSeparated,
          tuneLength: _displayTuneList.length,
        ),
      ),
    ];
    final rightSlivers = <Widget>[
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 32.0),
          child: SongMeaningsCard(
            title: l10n.meaning,
            words: _displayWords,
            meanings: _displayMeanings,
          ),
        ),
      ),

      SliverToBoxAdapter(child: _buildLinksSection(l10n)),

      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _actionTile(
                  buttonStyle,
                  _ActionSpec(
                    icon: Icons.add_link,
                    label: l10n.addLink,
                    onPressed: _addLink,
                  ),
                ),
              ),
              _actionRow(
                buttonStyle,
                _ActionSpec(
                  icon: Icons.share_outlined,
                  label: l10n.shareText,
                  onPressed: _shareSongText,
                ),
                _ActionSpec(
                  icon: Icons.install_mobile,
                  label: l10n.shareLink,
                  onPressed: _shareSongLink,
                ),
              ),
              _actionRow(
                buttonStyle,
                _ActionSpec(
                  icon: Icons.smart_display,
                  label: l10n.searchOnYouTube,
                  onPressed: () => searchOnYouTube(context, widget.song),
                ),
                _ActionSpec(
                  icon: Icons.search,
                  label: l10n.searchInGoogle,
                  onPressed: () => searchOnGoogle(context, widget.song),
                ),
              ),
              _actionRow(
                buttonStyle,
                _ActionSpec(
                  icon: Icons.language,
                  label: l10n.openKaumaramPage,
                  onPressed: () => openOnKaumaram(context, widget.song),
                ),
                _ActionSpec(
                  icon: Icons.language,
                  label: l10n.openMayuragiriPage,
                  onPressed: () => openOnMayuragiri(context, widget.song),
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    ];

    return Scaffold(
      appBar: _buildAppBar(l10n),
      body: NotificationListener<ScrollUpdateNotification>(
        onNotification: _onScroll,
        child: LayoutBuilder(
          builder: (context, constraints) {
            // With room, lyrics and meanings sit side by side and scroll
            // separately, which suits studying a verse against its meaning.
            if (Breakpoints.isLargeScreen(context) &&
                constraints.maxWidth >= _twoColumnWidth) {
              return Row(
                children: [
                  Expanded(child: CustomScrollView(slivers: leftSlivers)),
                  VerticalDivider(
                    width: 1,
                    color: Theme.of(context).colorScheme.outlineVariant,
                  ),
                  Expanded(child: CustomScrollView(slivers: rightSlivers)),
                ],
              );
            }
            // Otherwise one column; past a comfortable line length the extra
            // width becomes margin, so lyrics stay readable.
            return CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: EdgeInsets.symmetric(
                    horizontal: gutterFor(constraints.maxWidth),
                  ),
                  sliver: SliverMainAxisGroup(
                    slivers: [...leftSlivers, ...rightSlivers],
                  ),
                ),
              ],
            );
          },
        ),
      ),
      bottomNavigationBar: _buildBottomBar(l10n),
    );
  }
}

/// One button of the song page's bottom bar: an icon above a short label.
/// Selected (a favorite, a saved note) shows a soft green pill behind the
/// icon, like the selected tab in the navigation bar.
class _BarButton extends StatelessWidget {
  const _BarButton({
    super.key,
    required this.icon,
    required this.label,
    required this.semanticsLabel,
    required this.onPressed,
    this.semanticsHint,
    this.selected = false,
  });

  final Widget icon;
  final String label;
  final String semanticsLabel;
  final String? semanticsHint;
  final VoidCallback? onPressed;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ext = theme.extension<AppColorExtension>()!;
    return Semantics(
      button: true,
      toggled: selected,
      label: semanticsLabel,
      hint: semanticsHint,
      excludeSemantics: true,
      child: Tooltip(
        message: semanticsLabel,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onPressed,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    width: 56,
                    height: 30,
                    decoration: BoxDecoration(
                      color: selected ? ext.primarySoft : Colors.transparent,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    alignment: Alignment.center,
                    child: IconTheme.merge(
                      data: IconThemeData(
                        size: 24,
                        color: selected
                            ? theme.colorScheme.primary
                            : theme.colorScheme.onSurface,
                      ),
                      child: icon,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class VerseRange {
  final int start;
  final int end;
  final int index;

  VerseRange({required this.start, required this.end, required this.index});
}

class _ActionSpec {
  const _ActionSpec({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;
}
