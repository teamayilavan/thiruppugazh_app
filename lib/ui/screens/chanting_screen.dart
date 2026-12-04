import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../constants/app_constants.dart';
import '../../data/models/song_model.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/lyrics_font_size_provider.dart';
import '../../providers/lyrics_language_provider.dart';
import '../../providers/reading_state_provider.dart';
import '../../services/screen_awake_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/verses.dart';
import '../widgets/pill_toggle.dart';

/// A distraction-free view for chanting: one verse at a time in large text,
/// the screen kept awake, moved through by hand (swipe or buttons) or
/// advanced automatically at a pace the user sets.
class ChantingScreen extends StatefulWidget {
  const ChantingScreen({super.key, required this.song, this.initialIndex = 0});

  final Song song;

  /// Which verse to start on (used by "Continue").
  final int initialIndex;

  /// Seconds per verse the user can choose from in auto mode.
  static const List<int> paceOptions = [5, 10, 15, 20, 25, 30, 60];
  static const int defaultPaceSeconds = 20;

  @override
  State<ChantingScreen> createState() => _ChantingScreenState();
}

class _ChantingScreenState extends State<ChantingScreen>
    with WidgetsBindingObserver, SingleTickerProviderStateMixin {
  late final PageController _pageController;

  /// Fills the ring around Pause over the current verse's time in auto mode.
  late final AnimationController _ring;
  late int _index;
  Timer? _timer;

  bool _auto = false;
  bool _playing = false;
  bool _finished = false;
  bool _showTune = true;
  int _paceSeconds = ChantingScreen.defaultPaceSeconds;

  /// Verse count for the language currently shown; refreshed every build so
  /// timers and buttons never use a stale length.
  int _verseCount = 0;

  /// Lyric lines are drawn this much larger than in the normal reader.
  static const double _chantScale = 1.3;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _ring = AnimationController(vsync: this);
    _index = widget.initialIndex < 0 ? 0 : widget.initialIndex;
    _pageController = PageController(initialPage: _index);
    ScreenAwakeService.acquire();
    _loadPrefs();
    WidgetsBinding.instance.addPostFrameCallback((_) => _recordPosition());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    _ring.dispose();
    _pageController.dispose();
    ScreenAwakeService.release();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Don't advance verses while the app is out of sight.
    if (state == AppLifecycleState.paused && _playing) _setPlaying(false);
  }

  Future<void> _loadPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (!mounted) return;
      final pace = prefs.getInt(AppConstants.chantPaceSecondsPrefsKey);
      setState(() {
        _auto = prefs.getBool(AppConstants.chantAutoPrefsKey) ?? false;
        _showTune = prefs.getBool(AppConstants.chantShowTunePrefsKey) ?? true;
        if (pace != null && ChantingScreen.paceOptions.contains(pace)) {
          _paceSeconds = pace;
        }
      });
    } catch (_) {
      // Preferences are a convenience; defaults are fine.
    }
  }

  Future<void> _savePref(String key, Object value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (value is bool) {
        await prefs.setBool(key, value);
      } else if (value is int) {
        await prefs.setInt(key, value);
      }
    } catch (_) {}
  }

  void _recordPosition() {
    if (!mounted) return;
    final state = context.read<ReadingStateProvider>();
    final songId = widget.song.id;
    if (_verseCount > 0 && _index >= _verseCount - 1) {
      // Reached the last verse: the song is done, so don't offer to resume
      // mid-song next time.
      state.recordOpened(songId);
      state.clearChantPosition(songId);
    } else {
      state.recordChantPosition(songId, _index);
    }
  }

  void _scheduleAdvance() {
    _timer?.cancel();
    if (!_auto || !_playing) {
      _ring
        ..stop()
        ..value = 0;
      return;
    }
    final pace = Duration(seconds: _paceSeconds);
    _timer = Timer(pace, _advance);
    _ring
      ..duration = pace
      ..forward(from: 0);
  }

  void _advance() {
    if (!mounted) return;
    if (_index >= _verseCount - 1) {
      setState(() {
        _playing = false;
        _finished = true;
      });
      return;
    }
    _goTo(_index + 1);
  }

  void _goTo(int index) {
    if (index < 0 || index >= _verseCount) return;
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeInOut,
    );
  }

  void _onPageChanged(int index) {
    setState(() {
      _index = index;
      _finished = false;
    });
    _recordPosition();
    // Any move, by hand or by timer, restarts the countdown.
    _scheduleAdvance();
  }

  void _next() {
    if (_index >= _verseCount - 1) {
      _timer?.cancel();
      _ring.stop();
      setState(() {
        _playing = false;
        _finished = true;
      });
      _recordPosition();
      return;
    }
    _goTo(_index + 1);
  }

  void _setPlaying(bool playing) {
    setState(() {
      _playing = playing;
      if (playing) _finished = false;
    });
    _scheduleAdvance();
  }

  void _setAuto(bool auto) {
    setState(() => _auto = auto);
    _savePref(AppConstants.chantAutoPrefsKey, auto);
    // Choosing Auto means "go": start counting straight away.
    _setPlaying(auto);
  }

  void _setPace(int seconds) {
    setState(() => _paceSeconds = seconds);
    _savePref(AppConstants.chantPaceSecondsPrefsKey, seconds);
    _scheduleAdvance();
  }

  void _toggleTune() {
    setState(() => _showTune = !_showTune);
    _savePref(AppConstants.chantShowTunePrefsKey, _showTune);
  }

  void _startAgain() {
    // The verse pages are off screen while "complete" shows; bring them back
    // on the first verse, then line the page view up once it is built.
    setState(() {
      _finished = false;
      _index = 0;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _pageController.hasClients) _pageController.jumpToPage(0);
    });
    _recordPosition();
    if (_auto) _setPlaying(true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final fontProvider = context.watch<LyricsFontSizeProvider>();
    final useEnglish =
        context.watch<LyricsLanguageProvider>().lyricsLanguage ==
            LyricsLanguage.english &&
        widget.song.hasEnglishContent;

    final song = widget.song;
    final title = useEnglish ? (song.englishTitle ?? song.title) : song.title;
    final lines = useEnglish ? song.englishLyricsList : song.lyricsList;
    final tuneLines = useEnglish ? song.englishTuneList : song.tuneList;
    final verses = splitIntoVerses(lines, tuneLines.length);
    _verseCount = verses.length;
    if (verses.isNotEmpty && _index >= verses.length) {
      // A saved position past the end (the song data changed, or the other
      // language has fewer verses): land on the last verse instead.
      _index = verses.length - 1;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _pageController.hasClients) {
          _pageController.jumpToPage(_index);
        }
      });
    }

    final fontSize = fontProvider.fontSize * _chantScale;

    return Scaffold(
      appBar: AppBar(
        title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          if (tuneLines.isNotEmpty)
            IconButton(
              tooltip: l10n.chantShowTune,
              isSelected: _showTune,
              icon: const Icon(Icons.music_note_outlined),
              selectedIcon: const Icon(Icons.music_note),
              onPressed: _toggleTune,
            ),
          IconButton(
            tooltip: l10n.decreaseLyricsFontSize,
            icon: const Icon(Icons.text_decrease),
            onPressed: fontProvider.canDecrease ? fontProvider.decrease : null,
          ),
          IconButton(
            tooltip: l10n.increaseLyricsFontSize,
            icon: const Icon(Icons.text_increase),
            onPressed: fontProvider.canIncrease ? fontProvider.increase : null,
          ),
        ],
      ),
      body: verses.isEmpty
          ? Center(child: Text(l10n.noResultsFound))
          : _finished
          ? _buildFinished(l10n, theme, title)
          : Column(
              children: [
                _buildProgress(l10n, theme),
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: verses.length,
                    onPageChanged: _onPageChanged,
                    itemBuilder: (context, i) => _VersePage(
                      lines: verses[i],
                      tuneLines: _showTune ? tuneLines : const [],
                      tuneLabel: l10n.tune,
                      fontSize: fontSize,
                    ),
                  ),
                ),
                _buildControls(l10n, theme),
              ],
            ),
    );
  }

  /// A thin bar with "3 of 8" beside it, under the app bar.
  Widget _buildProgress(AppLocalizations l10n, ThemeData theme) {
    final ext = theme.extension<AppColorExtension>()!;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
      child: Row(
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(3),
              child: LinearProgressIndicator(
                value: _verseCount == 0 ? 0 : (_index + 1) / _verseCount,
                minHeight: 6,
                backgroundColor: ext.primarySoft,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            l10n.chantProgress(_index + 1, _verseCount),
            style: theme.textTheme.titleSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  String _paceLabel(AppLocalizations l10n, int seconds) =>
      seconds == 60 ? l10n.chantOneMinute : l10n.chantSeconds(seconds);

  Widget _buildControls(AppLocalizations l10n, ThemeData theme) {
    final atFirst = _index <= 0;
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                PillToggle<bool>(
                  options: [
                    PillOption(false, l10n.chantManual),
                    PillOption(true, l10n.chantAuto),
                  ],
                  selected: _auto,
                  onChanged: _setAuto,
                ),
                if (_auto) ...[
                  const SizedBox(width: 12),
                  _buildPaceButton(l10n),
                ],
              ],
            ),
            const SizedBox(height: 16),
            if (_auto)
              _buildAutoNav(l10n, theme, atFirst)
            else
              Row(
                children: [
                  Expanded(
                    child: Tooltip(
                      message: l10n.chantPrevious,
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(52),
                        ),
                        onPressed: atFirst ? null : () => _goTo(_index - 1),
                        icon: const Icon(Icons.chevron_left),
                        label: Text(
                          l10n.chantPrevious,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Tooltip(
                      message: l10n.chantNext,
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(52),
                        ),
                        onPressed: _next,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Flexible(
                              child: Text(
                                l10n.chantNext,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 4),
                            const Icon(Icons.chevron_right),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  /// One button showing the current pace; tap it to choose another.
  Widget _buildPaceButton(AppLocalizations l10n) {
    return PopupMenuButton<int>(
      tooltip: l10n.chantPace,
      initialValue: _paceSeconds,
      onSelected: _setPace,
      itemBuilder: (context) => [
        for (final seconds in ChantingScreen.paceOptions)
          CheckedPopupMenuItem(
            value: seconds,
            checked: seconds == _paceSeconds,
            child: Text(_paceLabel(l10n, seconds)),
          ),
      ],
      // A screen reader says what the button is for, then the pace:
      // "Time per verse, 20s".
      child: Semantics(
        label: l10n.chantPace,
        value: _paceLabel(l10n, _paceSeconds),
        excludeSemantics: true,
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            border: Border.all(
              color: Theme.of(context).extension<AppColorExtension>()!.line!,
              width: 1.5,
            ),
            borderRadius: BorderRadius.circular(999),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.timer_outlined, size: 20),
              const SizedBox(width: 6),
              Text(_paceLabel(l10n, _paceSeconds)),
              const Icon(Icons.arrow_drop_down),
            ],
          ),
        ),
      ),
    );
  }

  /// Auto mode: small previous and next, and a big Pause/Play whose ring
  /// fills over the current verse's time.
  Widget _buildAutoNav(AppLocalizations l10n, ThemeData theme, bool atFirst) {
    final scheme = theme.colorScheme;
    final ext = theme.extension<AppColorExtension>()!;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        IconButton.filledTonal(
          tooltip: l10n.chantPrevious,
          iconSize: 32,
          icon: const Icon(Icons.chevron_left),
          onPressed: atFirst ? null : () => _goTo(_index - 1),
        ),
        Tooltip(
          message: _playing ? l10n.chantPause : l10n.chantPlay,
          child: Semantics(
            button: true,
            label: _playing ? l10n.chantPause : l10n.chantPlay,
            excludeSemantics: true,
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () => _setPlaying(!_playing),
              child: SizedBox(
                width: 80,
                height: 80,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 68,
                      height: 68,
                      decoration: BoxDecoration(
                        color: scheme.primary,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        _playing ? Icons.pause : Icons.play_arrow,
                        size: 36,
                        color: scheme.onPrimary,
                      ),
                    ),
                    if (_playing)
                      SizedBox(
                        width: 80,
                        height: 80,
                        child: AnimatedBuilder(
                          animation: _ring,
                          builder: (context, _) => CircularProgressIndicator(
                            value: _ring.value,
                            strokeWidth: 4,
                            color: scheme.primary,
                            backgroundColor: ext.primarySoft,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
        IconButton.filledTonal(
          tooltip: l10n.chantNext,
          iconSize: 32,
          icon: const Icon(Icons.chevron_right),
          onPressed: _next,
        ),
      ],
    );
  }

  /// Shown after the last verse: a quiet "complete", Start again and Done.
  Widget _buildFinished(AppLocalizations l10n, ThemeData theme, String title) {
    final scheme = theme.colorScheme;
    final ext = theme.extension<AppColorExtension>()!;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: ext.primarySoft,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.check, size: 36, color: scheme.primary),
            ),
            const SizedBox(height: 18),
            Text(
              l10n.chantFinished,
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 26),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 12,
              runSpacing: 12,
              children: [
                FilledButton.tonalIcon(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 48),
                    backgroundColor: ext.primarySoft,
                    foregroundColor: scheme.onSurface,
                  ),
                  onPressed: _startAgain,
                  icon: const Icon(Icons.replay),
                  label: Text(l10n.chantStartAgain),
                ),
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 48),
                  ),
                  onPressed: () => Navigator.of(context).maybePop(),
                  child: Text(l10n.chantDone),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _VersePage extends StatelessWidget {
  const _VersePage({
    required this.lines,
    required this.tuneLines,
    required this.tuneLabel,
    required this.fontSize,
  });

  final List<String> lines;
  final List<String> tuneLines;
  final String tuneLabel;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ext = theme.extension<AppColorExtension>()!;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (tuneLines.isNotEmpty)
              Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 24),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: ext.container,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tuneLabel,
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 4),
                    for (final tune in tuneLines)
                      Text(
                        tune,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          fontSize: fontSize * 0.55,
                          height: 1.5,
                        ),
                      ),
                  ],
                ),
              ),
            for (final line in lines)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Text(
                  line,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontSize: fontSize,
                    height: 1.6,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
