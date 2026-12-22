import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/models/prayer_model.dart';
import '../../data/repositories/song_repository.dart';
import '../../l10n/app_localizations.dart';
import '../../services/prayer_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/app_logger.dart';
import '../widgets/adaptive_layout.dart';
import '../widgets/error_display_widget.dart';
import '../widgets/prayer_actions.dart';
import 'prayer_list_screen.dart';

/// The prayers as a feed: one prayer fills the screen. Swipe up for the
/// next, down for the previous, left for its meaning. A new order on each
/// visit; [startAt] (a prayer's key) comes first.
class PrayersScreen extends StatefulWidget {
  const PrayersScreen({super.key, this.startAt});

  final String? startAt;

  @override
  State<PrayersScreen> createState() => _PrayersScreenState();
}

class _PrayersScreenState extends State<PrayersScreen> {
  final _pages = PageController();
  List<Prayer>? _prayers;
  List<Prayer> _order = const [];
  int _current = 0;
  bool _failed = false;
  late final SongRepository _repo;
  Set<String> _favorites = const {};

  @override
  void initState() {
    super.initState();
    _repo = context.read<SongRepository>()..addListener(_loadFavorites);
    _load();
    _loadFavorites();
  }

  @override
  void dispose() {
    _repo.removeListener(_loadFavorites);
    _pages.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final prayers = await context.read<PrayerService>().prayers();
      if (!mounted) return;
      final first = prayers.where((p) => p.key == widget.startAt).take(1);
      final rest = [
        for (final p in prayers)
          if (p.key != widget.startAt) p,
      ]..shuffle();
      setState(() {
        _prayers = prayers;
        _order = [...first, ...rest];
        _current = 0;
        _failed = false;
      });
    } catch (e, st) {
      AppLogger.error('Loading the prayers failed', error: e, stackTrace: st);
      if (mounted) setState(() => _failed = true);
    }
  }

  Future<void> _loadFavorites() async {
    try {
      final keys = await _repo.getPrayerFavoriteKeys();
      if (mounted) setState(() => _favorites = keys);
    } catch (e, st) {
      // The prayers are readable without their hearts.
      AppLogger.error(
        'Loading favorite prayers failed',
        error: e,
        stackTrace: st,
      );
    }
  }

  Future<void> _toggleFavorite(Prayer prayer) async {
    try {
      await _repo.setPrayerFavorite(
        prayer.key,
        !_favorites.contains(prayer.key),
      );
    } catch (e, st) {
      AppLogger.error(
        'Saving a favorite prayer failed',
        error: e,
        stackTrace: st,
      );
    }
  }

  /// Moves the feed one prayer on (1) or back (-1).
  void _step(int direction) {
    if (!_pages.hasClients) return;
    const duration = Duration(milliseconds: 300);
    direction > 0
        ? _pages.nextPage(duration: duration, curve: Curves.easeOut)
        : _pages.previousPage(duration: duration, curve: Curves.easeOut);
  }

  /// The prayers in song order; the one chosen comes up in the feed.
  Future<void> _openList(List<Prayer> prayers) async {
    final chosen = await Navigator.of(context).push<Prayer>(
      MaterialPageRoute(
        builder: (_) =>
            PrayerListScreen(prayers: prayers, favorites: _favorites),
      ),
    );
    if (chosen == null || !mounted || !_pages.hasClients) return;
    final index = _order.indexWhere((p) => p.key == chosen.key);
    if (index >= 0) _pages.jumpToPage(index);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final prayers = _prayers;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.prayers),
        actions: [
          if (prayers != null && prayers.isNotEmpty)
            IconButton(
              key: const ValueKey('prayers_list'),
              icon: const Icon(Icons.format_list_bulleted),
              tooltip: l10n.allPrayers,
              onPressed: () => _openList(prayers),
            ),
        ],
      ),
      body: _failed
          ? ErrorDisplayWidget(
              errorMessage: l10n.prayersLoadFailed,
              onRetry: _load,
            )
          : prayers == null
          ? const Center(child: CircularProgressIndicator())
          : _order.isEmpty
          ? const SizedBox.shrink()
          : SafeArea(
              top: false,
              child: Column(
                children: [
                  Expanded(
                    child: PageView.builder(
                      controller: _pages,
                      scrollDirection: Axis.vertical,
                      itemCount: _order.length,
                      onPageChanged: (index) =>
                          setState(() => _current = index),
                      itemBuilder: (context, index) => _PrayerPage(
                        key: ValueKey('prayer_page_${_order[index].key}'),
                        prayer: _order[index],
                        onPastEnd: _step,
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                    child: ContentWidth(
                      child: Column(
                        children: [
                          PrayerMarks(
                            prayer: _order[_current],
                            isFavorite: _favorites.contains(
                              _order[_current].key,
                            ),
                            onFavorite: () => _toggleFavorite(_order[_current]),
                          ),
                          const SizedBox(height: 4),
                          PrayerActions(prayer: _order[_current]),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

/// One prayer: its lines, and its meaning a swipe to the left.
class _PrayerPage extends StatefulWidget {
  const _PrayerPage({super.key, required this.prayer, required this.onPastEnd});

  final Prayer prayer;

  /// Called when a long text is swiped past its end: 1 down, -1 up.
  final ValueChanged<int> onPastEnd;

  @override
  State<_PrayerPage> createState() => _PrayerPageState();
}

class _PrayerPageState extends State<_PrayerPage> {
  final _sides = PageController();
  int _side = 0;

  @override
  void dispose() {
    _sides.dispose();
    super.dispose();
  }

  void _show(int side) => _sides.animateToPage(
    side,
    duration: const Duration(milliseconds: 250),
    curve: Curves.easeOut,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final hasMeaning = widget.prayer.meaning.trim().isNotEmpty;
    return Column(
      children: [
        Expanded(
          child: PageView(
            controller: _sides,
            physics: hasMeaning ? null : const NeverScrollableScrollPhysics(),
            onPageChanged: (side) => setState(() => _side = side),
            children: [
              _Side(
                prayer: widget.prayer,
                onPastEnd: widget.onPastEnd,
                child: _lines(context),
              ),
              if (hasMeaning)
                _Side(
                  prayer: widget.prayer,
                  onPastEnd: widget.onPastEnd,
                  child: _meaning(context),
                ),
            ],
          ),
        ),
        if (hasMeaning)
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _dot('lines', l10n.prayer, 0),
              _dot('meaning', l10n.meaning, 1),
            ],
          ),
      ],
    );
  }

  /// A small dot for a side; filled when shown, and a button to show it.
  Widget _dot(String name, String label, int side) {
    final scheme = Theme.of(context).colorScheme;
    final ext = Theme.of(context).extension<AppColorExtension>()!;
    final shown = _side == side;
    return Semantics(
      button: true,
      selected: shown,
      label: label,
      child: InkResponse(
        key: ValueKey('prayer_dot_$name'),
        onTap: () => _show(side),
        radius: 20,
        // Narrow boxes keep the dots close; the tap area is still 32 high.
        child: SizedBox(
          width: 16,
          height: 32,
          child: Center(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: shown ? scheme.onSurface : ext.line,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _lines(BuildContext context) {
    final theme = Theme.of(context);
    final ext = theme.extension<AppColorExtension>()!;
    final prayer = widget.prayer;
    final style = theme.textTheme.titleMedium?.copyWith(height: 1.7);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final line in prayer.lines) _line(line, style, ext.textHigh),
      ],
    );
  }

  /// A line of the prayer, with the word that asks picked out.
  Widget _line(String line, TextStyle? style, Color? wordColor) {
    final word = widget.prayer.word;
    final at = word.isEmpty ? -1 : line.indexOf(word);
    if (at < 0) return Text(line, style: style, textAlign: TextAlign.center);
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: line.substring(0, at)),
          TextSpan(
            text: word,
            style: TextStyle(color: wordColor, fontWeight: FontWeight.bold),
          ),
          TextSpan(text: line.substring(at + word.length)),
        ],
      ),
      style: style,
      textAlign: TextAlign.center,
    );
  }

  Widget _meaning(BuildContext context) {
    final theme = Theme.of(context);
    final ext = theme.extension<AppColorExtension>()!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          AppLocalizations.of(context)!.meaning,
          style: theme.textTheme.titleSmall?.copyWith(color: ext.textMuted),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          widget.prayer.meaning,
          style: theme.textTheme.bodyLarge?.copyWith(height: 1.6),
        ),
      ],
    );
  }
}

/// One side of a prayer, on a card: the song's title, its place and number,
/// then [child]. A text that does not fit scrolls; swiping on past its end
/// moves the feed.
class _Side extends StatefulWidget {
  const _Side({
    required this.prayer,
    required this.onPastEnd,
    required this.child,
  });

  final Prayer prayer;
  final ValueChanged<int> onPastEnd;
  final Widget child;

  @override
  State<_Side> createState() => _SideState();
}

class _SideState extends State<_Side> {
  /// How far past its end a drag must go to move the feed.
  static const _handOver = 48.0;

  double _past = 0;
  bool _handedOver = false;

  /// Where the drag began: only a drag that starts at an end of the text
  /// moves the feed, so a swipe that reaches the end stops there first.
  bool _startedAtTop = false;
  bool _startedAtEnd = false;

  bool _onScroll(ScrollNotification n) {
    if (n.metrics.axis != Axis.vertical) return false;
    if (n is ScrollStartNotification) {
      _past = 0;
      _handedOver = false;
      _startedAtTop = n.metrics.extentBefore == 0;
      _startedAtEnd = n.metrics.extentAfter == 0;
    } else if (n is ScrollEndNotification) {
      _past = 0;
      _handedOver = false;
    } else if (n is OverscrollNotification && n.dragDetails != null) {
      _past += n.overscroll;
      final armed = _past > 0 ? _startedAtEnd : _startedAtTop;
      if (armed && !_handedOver && _past.abs() > _handOver) {
        _handedOver = true;
        widget.onPastEnd(_past > 0 ? 1 : -1);
      }
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ext = theme.extension<AppColorExtension>()!;
    final l10n = AppLocalizations.of(context)!;
    const padding = EdgeInsets.fromLTRB(16, 16, 16, 8);
    return NotificationListener<ScrollNotification>(
      onNotification: _onScroll,
      child: LayoutBuilder(
        // A text that fits sits in the middle; a longer one scrolls.
        builder: (context, constraints) => SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          padding: padding,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: constraints.maxHeight - padding.vertical,
            ),
            child: Center(
              child: ContentWidth(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: ext.card,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: ext.line ?? Colors.transparent),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          widget.prayer.title,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          prayerPlace(l10n, widget.prayer),
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: ext.textMuted,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Center(
                          child: SizedBox(
                            width: 40,
                            height: 2,
                            child: ColoredBox(
                              color: ext.line ?? Colors.transparent,
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        widget.child,
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
