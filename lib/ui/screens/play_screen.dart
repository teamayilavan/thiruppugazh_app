import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../l10n/app_localizations.dart';
import '../../theme/app_theme.dart';
import '../../utils/quiz_questions.dart';
import '../widgets/adaptive_layout.dart';
import '../widgets/card_group.dart';
import '../widgets/mascot_face.dart';
import '../widgets/raised_tile.dart';

const double _playMaxWidth = 640;

/// Asks a round of quiz questions, one at a time, then shows how it went.
///
/// Nothing is saved: leaving half way, or at the end, changes no data.
class PlayScreen extends StatefulWidget {
  const PlayScreen({
    super.key,
    required this.title,
    required this.questions,
    required this.newRound,
    this.songTitles = const {},
    this.onPlaySong,
  });

  final String title;
  final List<QuizQuestion> questions;

  /// Makes a fresh round for Play again.
  final List<QuizQuestion> Function() newRound;

  /// Song titles by id, shown beside missed lines in a mixed round.
  final Map<int, String> songTitles;

  /// Opens a missed song's own round (quick round only).
  final void Function(int songId)? onPlaySong;

  @override
  State<PlayScreen> createState() => _PlayScreenState();
}

class _PlayScreenState extends State<PlayScreen> {
  late List<QuizQuestion> _questions = widget.questions;
  int _index = 0;

  /// The choice picked, for a question with choices.
  String? _picked;

  /// Order question: the lines' positions in the order tapped.
  final List<int> _tapped = [];

  /// Once checked, the answer cannot be changed.
  bool _checked = false;

  final List<QuizQuestion> _missed = [];
  int _right = 0;

  QuizQuestion get _question => _questions[_index];
  bool get _finished => _index >= _questions.length;

  bool get _canCheck => switch (_question) {
    OrderQuestion(:final shuffled) => _tapped.length == shuffled.length,
    _ => _picked != null,
  };

  bool get _answeredRight => switch (_question) {
    NextLineQuestion(:final answer) ||
    MissingWordQuestion(:final answer) ||
    MeaningQuestion(:final answer) => isCorrectChoice(_picked!, answer),
    OrderQuestion(:final shuffled, :final answer) => _isInOrder([
      for (final i in _tapped) shuffled[i],
    ], answer),
  };

  static bool _isInOrder(List<String> lines, List<String> answer) {
    if (lines.length != answer.length) return false;
    for (var i = 0; i < lines.length; i++) {
      if (!isCorrectChoice(lines[i], answer[i])) return false;
    }
    return true;
  }

  void _pick(String choice) {
    if (!_checked) setState(() => _picked = choice);
  }

  /// Puts a line in the next free place, or takes it back out.
  void _tapLine(int i) {
    if (_checked) return;
    setState(() {
      if (!_tapped.remove(i)) _tapped.add(i);
    });
  }

  void _check() {
    setState(() {
      _checked = true;
      if (_answeredRight) {
        _right++;
      } else {
        _missed.add(_question);
      }
    });
    if (_answeredRight) {
      HapticFeedback.lightImpact();
    } else {
      HapticFeedback.mediumImpact();
    }
  }

  void _next() => setState(() {
    _index++;
    _picked = null;
    _tapped.clear();
    _checked = false;
  });

  void _again() => setState(() {
    _questions = widget.newRound();
    _index = 0;
    _picked = null;
    _tapped.clear();
    _checked = false;
    _missed.clear();
    _right = 0;
  });

  /// No movement when the phone asks for reduced motion.
  Duration _motion(int ms) => MediaQuery.disableAnimationsOf(context)
      ? Duration.zero
      : Duration(milliseconds: ms);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final total = _questions.length;
    final asking = !_finished && total > 0;
    return Scaffold(
      appBar: AppBar(
        leading: const CloseButton(),
        titleSpacing: 0,
        title: asking
            ? _progress(total)
            : Text(widget.title, maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          if (asking)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Center(
                child: Text(
                  l10n.learnCardOf(_index + 1, total),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
        ],
      ),
      body: total == 0
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(l10n.playNoQuestions, textAlign: TextAlign.center),
              ),
            )
          : _finished
          ? _summary(l10n)
          : _questionView(l10n),
    );
  }

  /// The count beside it says the same in words, so screen readers skip it.
  Widget _progress(int total) => ExcludeSemantics(
    child: TweenAnimationBuilder<double>(
      tween: Tween(end: (_index + (_checked ? 1 : 0)) / total),
      duration: _motion(350),
      curve: Curves.easeOut,
      builder: (context, value, _) => LinearProgressIndicator(
        value: value,
        minHeight: 14,
        borderRadius: BorderRadius.circular(7),
      ),
    ),
  );

  Widget _questionView(AppLocalizations l10n) {
    final theme = Theme.of(context);
    final ext = theme.extension<AppColorExtension>()!;
    final q = _question;
    final heading = switch (q) {
      NextLineQuestion() => l10n.playNextLine,
      OrderQuestion() => l10n.playOrderLines,
      MissingWordQuestion() => l10n.playMissingWord,
      MeaningQuestion() => l10n.playMeaning,
    };

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            key: ValueKey('play_$_index'),
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            child: ContentWidth(
              maxWidth: _playMaxWidth,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    [widget.title, ?widget.songTitles[q.songId]].join(' · '),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: ext.textMuted,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Semantics(
                    header: true,
                    child: Text(
                      heading,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: ext.textHigh,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  ...switch (q) {
                    NextLineQuestion(:final prompt) => [
                      _promptBox(Text(prompt, style: _promptStyle)),
                      ..._choiceTiles(q),
                    ],
                    MeaningQuestion(:final phrase) => [
                      _promptBox(Text(phrase, style: _promptStyle)),
                      ..._choiceTiles(q),
                    ],
                    MissingWordQuestion() => [
                      _promptBox(_lineWithGap(l10n, q)),
                      Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 12,
                        runSpacing: 12,
                        children: [
                          for (final choice in q.choices)
                            IntrinsicWidth(child: _choiceTile(q, choice)),
                        ],
                      ),
                    ],
                    OrderQuestion() => _orderLines(q),
                  },
                ],
              ),
            ),
          ),
        ),
        _bottom(l10n, q),
      ],
    );
  }

  TextStyle? get _promptStyle => Theme.of(
    context,
  ).textTheme.titleLarge?.copyWith(height: 1.5, fontWeight: FontWeight.w600);

  Widget _promptBox(Widget child) {
    final ext = Theme.of(context).extension<AppColorExtension>()!;
    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: ext.container,
        border: Border.all(color: ext.line!, width: 1.5),
        borderRadius: BorderRadius.circular(16),
      ),
      child: child,
    );
  }

  /// The line with its gap; the picked word stands in it.
  Widget _lineWithGap(AppLocalizations l10n, MissingWordQuestion q) {
    final scheme = Theme.of(context).colorScheme;
    final ext = Theme.of(context).extension<AppColorExtension>()!;
    final picked = _picked;
    final color = !_checked
        ? scheme.primary
        : _answeredRight
        ? ext.correct!
        : ext.wrong!;
    return Semantics(
      label: '${q.before} ${picked ?? l10n.playBlank} ${q.after}',
      excludeSemantics: true,
      child: Text.rich(
        TextSpan(
          style: _promptStyle,
          children: [
            TextSpan(text: q.before),
            WidgetSpan(
              alignment: PlaceholderAlignment.middle,
              child: AnimatedContainer(
                key: const ValueKey('play_gap'),
                duration: _motion(150),
                constraints: const BoxConstraints(minWidth: 72),
                margin: const EdgeInsets.symmetric(horizontal: 6),
                padding: const EdgeInsets.symmetric(horizontal: 8),
                decoration: BoxDecoration(
                  color: picked == null ? null : ext.card,
                  border: Border(bottom: BorderSide(color: color, width: 3)),
                ),
                child: Text(
                  picked ?? ' ',
                  textAlign: TextAlign.center,
                  style: _promptStyle,
                ),
              ),
            ),
            TextSpan(text: q.after),
          ],
        ),
      ),
    );
  }

  static List<String> _choices(QuizQuestion q) => switch (q) {
    NextLineQuestion(:final choices) ||
    MissingWordQuestion(:final choices) ||
    MeaningQuestion(:final choices) => choices,
    OrderQuestion() => const [],
  };

  static String _answerOf(QuizQuestion q) => switch (q) {
    NextLineQuestion(:final answer) ||
    MissingWordQuestion(:final answer) ||
    MeaningQuestion(:final answer) => answer,
    OrderQuestion() => '',
  };

  /// The text to remember, shown once a question is answered.
  static String fullText(QuizQuestion q) => switch (q) {
    NextLineQuestion(:final prompt, :final answer) => '$prompt\n$answer',
    OrderQuestion(:final answer) => answer.join('\n'),
    MissingWordQuestion(:final fullLine) => fullLine,
    MeaningQuestion(:final phrase, :final answer) => '$phrase\n$answer',
  };

  List<Widget> _choiceTiles(QuizQuestion q) => [
    for (final choice in _choices(q))
      Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: _choiceTile(q, choice),
      ),
  ];

  Widget _choiceTile(QuizQuestion q, String choice) {
    final isAnswer = _checked && isCorrectChoice(choice, _answerOf(q));
    final isPicked = choice == _picked;
    return _tile(
      key: ValueKey('play_choice_$choice'),
      text: choice,
      selected: isPicked,
      mark: isAnswer
          ? _Mark.right
          : _checked && isPicked
          ? _Mark.wrong
          : null,
      onTap: () => _pick(choice),
    );
  }

  /// Numbered places at the top, then the lines still to be placed. An empty
  /// place is slim, so all the lines fit on a phone without scrolling.
  List<Widget> _orderLines(OrderQuestion q) {
    final scheme = Theme.of(context).colorScheme;
    final ext = Theme.of(context).extension<AppColorExtension>()!;
    return [
      for (var place = 0; place < q.shuffled.length; place++)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            children: [
              CircleAvatar(
                radius: 14,
                backgroundColor: place < _tapped.length
                    ? scheme.primary
                    : ext.container,
                foregroundColor: place < _tapped.length
                    ? scheme.onPrimary
                    : ext.textMuted,
                child: Text('${place + 1}'),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: place < _tapped.length
                    ? _tile(
                        key: ValueKey('play_line_${_tapped[place]}'),
                        text: q.shuffled[_tapped[place]],
                        selected: true,
                        mark: !_checked
                            ? null
                            : isCorrectChoice(
                                q.shuffled[_tapped[place]],
                                q.answer[place],
                              )
                            ? _Mark.right
                            : _Mark.wrong,
                        onTap: () => _tapLine(_tapped[place]),
                      )
                    : Container(
                        height: 28,
                        decoration: BoxDecoration(
                          color: ext.container,
                          border: Border.all(color: ext.line!, width: 1.5),
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
              ),
            ],
          ),
        ),
      if (_tapped.length < q.shuffled.length) const SizedBox(height: 14),
      for (var i = 0; i < q.shuffled.length; i++)
        if (!_tapped.contains(i))
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _tile(
              key: ValueKey('play_line_$i'),
              text: q.shuffled[i],
              onTap: () => _tapLine(i),
            ),
          ),
    ];
  }

  Widget _tile({
    required Key key,
    required String text,
    required VoidCallback onTap,
    bool selected = false,
    _Mark? mark,
  }) {
    final theme = Theme.of(context);
    final ext = theme.extension<AppColorExtension>()!;
    final l10n = AppLocalizations.of(context)!;
    final (fill, line, state) = switch (mark) {
      _Mark.right => (ext.correctSoft, ext.correct, l10n.playCorrect),
      _Mark.wrong => (ext.wrongSoft, ext.wrong, l10n.playWrong),
      null when selected => (ext.primarySoft, theme.colorScheme.primary, null),
      null => (null, null, null),
    };
    return Semantics(
      button: true,
      selected: selected,
      label: state == null ? null : '$state. ',
      child: RaisedTile(
        key: key,
        onTap: _checked ? null : onTap,
        color: fill,
        borderColor: line,
        edgeColor: line,
        child: Row(
          children: [
            Expanded(
              child: Text(
                text,
                textAlign: _question is MissingWordQuestion
                    ? TextAlign.center
                    : null,
                style: theme.textTheme.bodyLarge?.copyWith(
                  height: 1.4,
                  color: theme.colorScheme.onSurface,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (mark != null) ...[
              const SizedBox(width: 8),
              Icon(
                mark == _Mark.right ? Icons.check_circle : Icons.cancel,
                color: line,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _fullTextBox(String text) {
    final theme = Theme.of(context);
    final ext = theme.extension<AppColorExtension>()!;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: ext.container,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Text(text, style: theme.textTheme.bodyLarge),
      ),
    );
  }

  /// Check, always in the same place; then the result in a panel that rises
  /// over it.
  Widget _bottom(AppLocalizations l10n, QuizQuestion q) {
    if (_checked) return _resultPanel(l10n, q);
    final ext = Theme.of(context).extension<AppColorExtension>()!;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: ext.line!, width: 1.5)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: ContentWidth(
            maxWidth: _playMaxWidth,
            child: RaisedAction(
              key: const ValueKey('play_check'),
              label: l10n.playCheck,
              onTap: _canCheck ? _check : null,
            ),
          ),
        ),
      ),
    );
  }

  Widget _resultPanel(AppLocalizations l10n, QuizQuestion q) {
    final theme = Theme.of(context);
    final ext = theme.extension<AppColorExtension>()!;
    final right = _answeredRight;
    final color = right ? ext.correct! : ext.wrong!;
    final panel = Container(
      width: double.infinity,
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.5,
      ),
      decoration: BoxDecoration(
        color: right ? ext.correctSoft : ext.wrongSoft,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: ContentWidth(
            maxWidth: _playMaxWidth,
            heightFactor: 1,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Semantics(
                  liveRegion: true,
                  child: Row(
                    children: [
                      Icon(
                        right ? Icons.check_circle : Icons.cancel,
                        color: color,
                        size: 30,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          right ? l10n.playCorrect : l10n.playWrong,
                          style: theme.textTheme.titleLarge?.copyWith(
                            color: color,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Flexible(
                  child: SingleChildScrollView(
                    child: Text(
                      fullText(q),
                      style: theme.textTheme.bodyLarge?.copyWith(height: 1.5),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                RaisedAction(
                  key: const ValueKey('play_next'),
                  label: l10n.playNext,
                  onTap: _next,
                  color: right ? null : color,
                  onColor: right ? null : ext.wrongSoft,
                ),
              ],
            ),
          ),
        ),
      ),
    );
    return TweenAnimationBuilder<double>(
      key: ValueKey('play_result_$_index'),
      tween: Tween(begin: 1, end: 0),
      duration: _motion(220),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) => ClipRect(
        child: FractionalTranslation(
          translation: Offset(0, value),
          child: child,
        ),
      ),
      child: panel,
    );
  }

  /// Fills to the score, around a friendly face for any score: the gentlest
  /// one when most were missed. The words below say the score.
  Widget _scoreRing(AppLocalizations l10n) {
    final total = _questions.length;
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: 208,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned.fill(
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: _right / total),
                duration: _motion(800),
                curve: Curves.easeOutCubic,
                builder: (context, value, _) => CircularProgressIndicator(
                  value: value,
                  strokeWidth: 14,
                  strokeAlign: BorderSide.strokeAlignInside,
                  strokeCap: StrokeCap.round,
                ),
              ),
            ),
            MascotFace(
              _missed.isEmpty
                  ? Mascot.winning
                  : _right * 2 >= total
                  ? Mascot.wellDone
                  : Mascot.dontWorry,
              height: 136,
              fallback: Text(
                l10n.learnCardOf(_right, total),
                style: Theme.of(context).textTheme.displaySmall,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _summary(AppLocalizations l10n) {
    final theme = Theme.of(context);
    final ext = theme.extension<AppColorExtension>()!;
    final missedSongs = <int>{for (final q in _missed) q.songId};
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: ContentWidth(
        maxWidth: _playMaxWidth,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 16),
            Center(child: _scoreRing(l10n)),
            const SizedBox(height: 16),
            Semantics(
              liveRegion: true,
              child: Text(
                l10n.playResult(_right, _questions.length),
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineMedium?.copyWith(
                  color: ext.textHigh,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            if (_missed.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  l10n.playAllRight,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyLarge,
                ),
              )
            else ...[
              SectionLabel(l10n.playMissed),
              for (final q in _missed) ...[
                if (widget.songTitles[q.songId] case final title?)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(
                      title,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: ext.textMuted,
                      ),
                    ),
                  ),
                _fullTextBox(fullText(q)),
                const SizedBox(height: 12),
              ],
              if (widget.onPlaySong != null)
                for (final id in missedSongs)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: OutlinedButton(
                      key: ValueKey('play_song_$id'),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                      ),
                      onPressed: () => widget.onPlaySong!(id),
                      child: Text(
                        missedSongs.length > 1 && widget.songTitles[id] != null
                            ? '${l10n.playThisSong}: ${widget.songTitles[id]}'
                            : l10n.playThisSong,
                      ),
                    ),
                  ),
            ],
            const SizedBox(height: 16),
            RaisedAction(
              key: const ValueKey('play_again'),
              label: l10n.playAgain,
              onTap: _again,
            ),
            const SizedBox(height: 12),
            RaisedAction(
              label: l10n.playDone,
              primary: false,
              onTap: () => Navigator.of(context).maybePop(),
            ),
          ],
        ),
      ),
    );
  }
}

enum _Mark { right, wrong }
