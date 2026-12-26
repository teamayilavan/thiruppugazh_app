import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/models/song_model.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/lyrics_font_size_provider.dart';
import '../../providers/lyrics_language_provider.dart';
import '../../services/screen_awake_service.dart';
import '../../speech/listen_controller.dart';
import '../../speech/listen_lines.dart';
import '../../speech/speech_engine.dart';
import '../../speech/spoken_line.dart';
import '../../theme/app_theme.dart';
import '../widgets/adaptive_layout.dart';
import '../widgets/pill_toggle.dart';
import '../widgets/raised_tile.dart';

/// Reads the word-separated lyrics aloud, slowly, marking the line and word
/// being read so the devotee can follow. Tap a line to hear it.
class ListenScreen extends StatefulWidget {
  const ListenScreen({super.key, required this.song, this.engine});

  final Song song;

  /// Replaced in tests.
  final SpeechEngine? engine;

  @override
  State<ListenScreen> createState() => _ListenScreenState();
}

class _ListenScreenState extends State<ListenScreen>
    with WidgetsBindingObserver {
  late final ListenController _controller;

  /// English letters were chosen on the song page, and this song has them.
  late final bool _english;

  /// They were chosen, but this song has none that match the Tamil.
  late final bool _noEnglish;
  late final List<GlobalKey> _lineKeys;
  int _shownIndex = 0;
  bool _keepingAwake = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final wanted =
        context.read<LyricsLanguageProvider>().lyricsLanguage ==
        LyricsLanguage.english;
    final english = wanted ? englishListenLines(widget.song) : null;
    _english = english != null;
    _noEnglish = wanted && !_english;
    _controller =
        ListenController(
            lines: widget.song.mayuragiriLyricsSeparatedList,
            english: english,
            tuneLength: widget.song.tuneList.length,
            engine: widget.engine ?? KuyilEngine(),
          )
          ..addListener(_followLine)
          ..addListener(_keepAwakeWhileReading);
    _controller.loadPrefs();
    _lineKeys = [for (final _ in _controller.lines) GlobalKey()];
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller.dispose();
    if (_keepingAwake) ScreenAwakeService.release();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused && _controller.playing) {
      _controller.pause();
    }
  }

  /// The screen stays on only while a line is being read; a page left open
  /// must let the phone sleep.
  void _keepAwakeWhileReading() {
    if (_controller.playing == _keepingAwake) return;
    _keepingAwake = _controller.playing;
    _keepingAwake ? ScreenAwakeService.acquire() : ScreenAwakeService.release();
  }

  /// Keeps the line being read in view.
  void _followLine() {
    if (_controller.index == _shownIndex) return;
    _shownIndex = _controller.index;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final line = _lineKeys[_shownIndex].currentContext;
      if (line == null) return;
      Scrollable.ensureVisible(
        line,
        alignment: 0.35,
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _english
              ? widget.song.englishTitle ?? widget.song.title
              : widget.song.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: ListenableBuilder(
        listenable: _controller,
        builder: (context, _) => Column(
          children: [
            Expanded(child: ContentWidth(child: _buildLyrics(l10n))),
            _buildControls(l10n),
          ],
        ),
      ),
    );
  }

  Widget _buildLyrics(AppLocalizations l10n) {
    final theme = Theme.of(context);
    final ext = theme.extension<AppColorExtension>()!;
    final size = widget.song.tuneList.isEmpty ? 2 : widget.song.tuneList.length;
    // Every line is built, not only those in view, so any can be scrolled to.
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
            child: Text(
              _noEnglish
                  ? '${l10n.listenNote}\n${l10n.englishLyricsUnavailable}'
                  : l10n.listenNote,
              style: theme.textTheme.bodyMedium?.copyWith(color: ext.textMuted),
            ),
          ),
          for (var i = 0; i < _controller.lines.length; i++) ...[
            if (_controller.lines[i].isSpoken) _buildLine(i),
            if ((i + 1) % size == 0) const SizedBox(height: 20),
          ],
        ],
      ),
    );
  }

  Widget _buildLine(int i) {
    final scheme = Theme.of(context).colorScheme;
    final ext = Theme.of(context).extension<AppColorExtension>()!;
    final line = _controller.lines[i];
    final current = i == _controller.index;
    final style = Theme.of(context).textTheme.bodyLarge?.copyWith(
      fontSize: context.watch<LyricsFontSizeProvider>().fontSize,
      height: 1.6,
      color: scheme.onSurface,
    );
    return Semantics(
      key: _lineKeys[i],
      button: true,
      selected: current,
      child: Material(
        color: current ? ext.primarySoft : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => _controller.playFrom(i),
          child: Container(
            constraints: const BoxConstraints(minHeight: 48),
            alignment: AlignmentDirectional.centerStart,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: Text.rich(
              TextSpan(
                style: style,
                children: [
                  for (var w = 0; w < line.words.length; w++) ...[
                    if (w > 0) const TextSpan(text: ' '),
                    TextSpan(
                      text: line.words[w],
                      // Colour only: a bolder word would move the others.
                      style: current && w == _controller.word
                          ? TextStyle(
                              color: scheme.onPrimary,
                              backgroundColor: scheme.primary,
                            )
                          : null,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildControls(AppLocalizations l10n) {
    final theme = Theme.of(context);
    final ext = theme.extension<AppColorExtension>()!;
    final playing = _controller.playing;
    final playLabel = playing ? l10n.chantPause : l10n.chantPlay;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: ext.line!)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_controller.failed)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(
                    l10n.listenFailed,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.error,
                    ),
                  ),
                ),
              Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 12,
                runSpacing: 8,
                children: [
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 320),
                    child: PillToggle<SpeechVoice>(
                      expand: true,
                      options: [
                        PillOption(SpeechVoice.female, l10n.listenVoiceFemale),
                        PillOption(SpeechVoice.male, l10n.listenVoiceMale),
                      ],
                      selected: _controller.voice,
                      onChanged: _controller.setVoice,
                    ),
                  ),
                  _buildPaceButton(l10n),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  RaisedIconAction(
                    tooltip: l10n.listenPreviousLine,
                    icon: Icons.chevron_left,
                    onTap: () => _controller.step(-1),
                  ),
                  RaisedIconAction(
                    tooltip: playLabel,
                    icon: playing ? Icons.pause : Icons.play_arrow,
                    primary: true,
                    onTap: _controller.toggle,
                  ),
                  RaisedIconAction(
                    tooltip: l10n.listenNextLine,
                    icon: Icons.chevron_right,
                    onTap: () => _controller.step(1),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _paceLabel(AppLocalizations l10n, SpeechPace pace) => switch (pace) {
    SpeechPace.fast => l10n.listenPaceFast,
    SpeechPace.steady => l10n.listenPaceSteady,
    SpeechPace.slow => l10n.listenPaceSlow,
  };

  Widget _buildPaceButton(AppLocalizations l10n) {
    final ext = Theme.of(context).extension<AppColorExtension>()!;
    return PopupMenuButton<SpeechPace>(
      tooltip: l10n.listenPace,
      initialValue: _controller.pace,
      onSelected: _controller.setPace,
      itemBuilder: (context) => [
        for (final pace in SpeechPace.values)
          CheckedPopupMenuItem(
            value: pace,
            checked: pace == _controller.pace,
            child: Text(_paceLabel(l10n, pace)),
          ),
      ],
      child: Semantics(
        label: l10n.listenPace,
        value: _paceLabel(l10n, _controller.pace),
        excludeSemantics: true,
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            border: Border.all(color: ext.line!, width: 1.5),
            borderRadius: BorderRadius.circular(999),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.speed, size: 20),
              const SizedBox(width: 6),
              Text(_paceLabel(l10n, _controller.pace)),
              const Icon(Icons.arrow_drop_down),
            ],
          ),
        ),
      ),
    );
  }
}
