import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../theme/app_theme.dart';
import '../../utils/quiz_questions.dart';
import '../widgets/adaptive_layout.dart';
import '../widgets/card_group.dart';
import '../widgets/mascot_face.dart';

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

  /// The pick for a multiple-choice question, once answered.
  String? _picked;

  /// Order question: the lines' positions in the order tapped.
  final List<int> _tapped = [];
  bool _checked = false;

  final List<QuizQuestion> _missed = [];
  int _right = 0;

  QuizQuestion get _question => _questions[_index];
  bool get _finished => _index >= _questions.length;
  bool get _answered => _picked != null || _checked;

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
    if (_answered) return;
    setState(() {
      _picked = choice;
      _score();
    });
  }

  void _tapLine(int i) {
    if (_answered) return;
    setState(() {
      final at = _tapped.indexOf(i);
      if (at >= 0) {
        _tapped.removeRange(at, _tapped.length);
      } else {
        _tapped.add(i);
      }
    });
  }

  void _check() => setState(() {
    _checked = true;
    _score();
  });

  void _score() {
    if (_answeredRight) {
      _right++;
    } else {
      _missed.add(_question);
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final total = _questions.length;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title, maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          if (!_finished && total > 0)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Center(child: Text(l10n.learnCardOf(_index + 1, total))),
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
    final prompt = switch (q) {
      NextLineQuestion(:final prompt) => prompt,
      MissingWordQuestion(:final before, :final after) =>
        '$before ____ $after'.replaceAll(RegExp(r'\s+'), ' ').trim(),
      MeaningQuestion(:final phrase) => phrase,
      OrderQuestion() => null,
    };

    return Column(
      children: [
        LinearProgressIndicator(value: _index / _questions.length),
        Expanded(
          child: SingleChildScrollView(
            key: ValueKey('play_$_index'),
            padding: const EdgeInsets.all(16),
            child: ContentWidth(
              maxWidth: _playMaxWidth,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    heading,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleMedium,
                  ),
                  if (widget.songTitles[q.songId] case final title?)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        title,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: ext.textMuted,
                        ),
                      ),
                    ),
                  if (prompt != null) ...[
                    const SizedBox(height: 12),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: ext.container,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(
                          prompt,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.titleMedium,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  if (q is OrderQuestion)
                    ..._orderCards(q)
                  else
                    for (final choice in _choices(q)) _choiceCard(choice),
                  if (_answered) ..._afterAnswer(l10n, q),
                ],
              ),
            ),
          ),
        ),
        _bottomButton(l10n),
      ],
    );
  }

  List<String> _choices(QuizQuestion q) => switch (q) {
    NextLineQuestion(:final choices) ||
    MissingWordQuestion(:final choices) ||
    MeaningQuestion(:final choices) => choices,
    OrderQuestion() => const [],
  };

  String _answerOf(QuizQuestion q) => switch (q) {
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

  Widget _choiceCard(String choice) {
    final q = _question;
    final isAnswer = _answered && isCorrectChoice(choice, _answerOf(q));
    final isWrongPick = _answered && choice == _picked && !isAnswer;
    return _card(
      key: ValueKey('play_choice_$choice'),
      text: choice,
      mark: isAnswer
          ? _Mark.right
          : isWrongPick
          ? _Mark.wrong
          : null,
      onTap: () => _pick(choice),
    );
  }

  List<Widget> _orderCards(OrderQuestion q) => [
    for (var i = 0; i < q.shuffled.length; i++)
      _card(
        key: ValueKey('play_line_$i'),
        text: q.shuffled[i],
        number: _tapped.contains(i) ? _tapped.indexOf(i) + 1 : null,
        onTap: () => _tapLine(i),
      ),
  ];

  Widget _card({
    required Key key,
    required String text,
    required VoidCallback onTap,
    _Mark? mark,
    int? number,
  }) {
    final theme = Theme.of(context);
    final ext = theme.extension<AppColorExtension>()!;
    final l10n = AppLocalizations.of(context)!;
    final markColor = switch (mark) {
      _Mark.right => ext.correct,
      _Mark.wrong => ext.wrong,
      null => null,
    };
    final state = switch (mark) {
      _Mark.right => l10n.playCorrect,
      _Mark.wrong => l10n.playWrong,
      null => null,
    };
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Semantics(
        button: true,
        label: state == null ? null : '$state. ',
        child: Material(
          key: key,
          color: ext.card,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(
              color: markColor ?? ext.line!,
              width: markColor == null ? 1 : 2,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    if (number != null) ...[
                      CircleAvatar(
                        radius: 14,
                        backgroundColor: theme.colorScheme.primary,
                        foregroundColor: theme.colorScheme.onPrimary,
                        child: Text('$number'),
                      ),
                      const SizedBox(width: 12),
                    ],
                    Expanded(
                      child: Text(text, style: theme.textTheme.bodyLarge),
                    ),
                    if (mark != null) ...[
                      const SizedBox(width: 8),
                      Icon(
                        mark == _Mark.right ? Icons.check_circle : Icons.cancel,
                        color: markColor,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _afterAnswer(AppLocalizations l10n, QuizQuestion q) {
    final theme = Theme.of(context);
    final ext = theme.extension<AppColorExtension>()!;
    final right = _answeredRight;
    return [
      const SizedBox(height: 8),
      Semantics(
        liveRegion: true,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              right ? Icons.check_circle : Icons.cancel,
              color: right ? ext.correct : ext.wrong,
            ),
            const SizedBox(width: 8),
            Text(
              right ? l10n.playCorrect : l10n.playWrong,
              style: theme.textTheme.titleMedium,
            ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      _fullTextBox(fullText(q)),
    ];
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

  Widget _bottomButton(AppLocalizations l10n) {
    final q = _question;
    final canCheck =
        q is OrderQuestion && !_checked && _tapped.length == q.shuffled.length;
    if (!_answered && !canCheck) return const SizedBox.shrink();
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: ContentWidth(
          maxWidth: _playMaxWidth,
          child: FilledButton(
            key: const ValueKey('play_next'),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
            ),
            onPressed: _answered ? _next : _check,
            child: Text(_answered ? l10n.playNext : l10n.playCheck),
          ),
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
            // A friendly face for any score; the gentlest one when most were missed.
            Center(
              child: MascotFace(
                _missed.isEmpty
                    ? Mascot.winning
                    : _right * 2 >= _questions.length
                    ? Mascot.wellDone
                    : Mascot.dontWorry,
                height: 190,
              ),
            ),
            const SizedBox(height: 8),
            Semantics(
              liveRegion: true,
              child: Text(
                l10n.playResult(_right, _questions.length),
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineSmall,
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
            FilledButton(
              key: const ValueKey('play_again'),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
              ),
              onPressed: _again,
              child: Text(l10n.playAgain),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
              ),
              onPressed: () => Navigator.of(context).maybePop(),
              child: Text(l10n.playDone),
            ),
          ],
        ),
      ),
    );
  }
}

enum _Mark { right, wrong }
