import 'dart:math';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../data/models/song_model.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/learning_provider.dart';
import '../../providers/lyrics_font_size_provider.dart';
import '../../providers/lyrics_language_provider.dart';
import '../../services/learning_path_service.dart';
import '../../services/learning_planner.dart';
import '../../services/learning_scheduler.dart';
import '../../services/path_progress.dart';
import '../../services/screen_awake_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/app_logger.dart';
import '../../utils/learning_verses.dart';
import '../../utils/local_date.dart';
import '../../utils/verse_hints.dart';
import '../widgets/adaptive_layout.dart';
import '../widgets/mascot_face.dart';
import '../widgets/pill_toggle.dart';
import '../widgets/progress_ring.dart';
import '../widgets/raised_tile.dart';
import '../widgets/song_sections.dart';
import 'learning_songs_screen.dart';

const double _sessionMaxWidth = 640;
const double _verseScale = 1.2;

/// The steps of learning a new verse.
enum _Stage { read, hints, recall }

class _Card {
  _Card(this.songId, this.verse, this.kind, {this.retry = false});

  final int songId;
  final int verse;
  final CardKind kind;

  /// A second go at a verse just rated Again: practice only, not saved.
  final bool retry;

  bool get isRecital => kind == CardKind.recite;

  String get key => isRecital ? '$songId:song' : '$songId:$verse';
}

/// Practice the learner chose: some verses of one song, and how.
class PracticeRequest {
  const PracticeRequest({
    required this.songId,
    required this.first,
    required this.last,
    required this.mode,
  });

  final int songId;
  final int first;
  final int last;
  final PracticeMode mode;
}

/// Today's review (the verses due, then any new ones), or with [practice] a
/// round the learner chose, as many times as they like.
class LearningSessionScreen extends StatefulWidget {
  const LearningSessionScreen({super.key, this.practice});

  final PracticeRequest? practice;

  /// Whether a session with cards still to answer is open.
  static bool get inProgress =>
      _LearningSessionScreenState._open.any((s) => s._hasCards);

  @override
  State<LearningSessionScreen> createState() => _LearningSessionScreenState();
}

class _LearningSessionScreenState extends State<LearningSessionScreen> {
  static final Set<_LearningSessionScreenState> _open = {};

  bool get _hasCards => !_started || _index < _cards.length;

  List<_Card> _cards = [];
  int _index = 0;
  _Stage _stage = _Stage.read;
  bool _revealed = false;
  bool _hinted = false;
  bool _newRetried = false;
  bool _saving = false;
  bool _saveFailed = false;
  bool _started = false;

  /// Verses tapped as stumbled on in the recitation being rated.
  final Set<int> _stumbled = {};

  final Set<String> _done = {};
  int _reviewed = 0;
  int _learned = 0;

  /// In practice: the verses handled in this round, and those to go over.
  final Set<int> _practised = {};
  final Set<int> _missed = {};

  /// How this round was chosen, and whether its recitation had no stumble.
  late PracticeMode _mode = widget.practice?.mode ?? PracticeMode.verses;
  bool _recitedClean = false;

  /// Songs already by heart when the session began, so the end can say which
  /// ones this session brought in.
  Set<int> _learnedAtStart = {};

  /// The Learning path, so the end can say a level was completed.
  List<PathLevel> _levels = const [];

  @override
  void initState() {
    super.initState();
    _open.add(this);
    ScreenAwakeService.acquire();
    _start();
  }

  @override
  void dispose() {
    _open.remove(this);
    ScreenAwakeService.release();
    super.dispose();
  }

  Future<void> _start() async {
    final learning = context.read<LearningProvider>();
    // Optional: without the path there is simply nothing to say about levels.
    context
        .read<LearningPathService?>()
        ?.levels()
        .then((levels) {
          if (mounted) setState(() => _levels = levels);
        })
        .catchError((Object _) {});
    await learning.ready;
    if (!mounted) return;
    _learnedAtStart = {...learning.learnedSongIds};
    setState(() {
      if (widget.practice == null) {
        _load(learning.plan(done: _done).cards);
      } else {
        _startRound(_mode);
      }
      _started = true;
    });
  }

  void _load(List<PlannedCard> cards) {
    _cards = [for (final c in cards) _Card(c.songId, c.verseIndex, c.kind)];
    _index = 0;
    _resetCard();
  }

  /// A round of practice, planned from where the learner stands now.
  void _startRound(PracticeMode mode, {Set<int>? only}) {
    final request = widget.practice!;
    final state = context
        .read<LearningProvider>()
        .entryFor(request.songId)
        ?.state;
    _mode = mode;
    _recitedClean = false;
    _load(
      state == null
          ? const []
          : planPractice(
              state,
              first: request.first,
              last: request.last,
              mode: mode,
              only: only,
            ),
    );
    _practised.clear();
    _missed.clear();
  }

  void _resetCard() {
    _stage = _Stage.read;
    _revealed = false;
    _newRetried = false;
    _saveFailed = false;
    _stumbled.clear();
    // A verse coming back after Again starts with the hint.
    _hinted = _index < _cards.length && _cards[_index].retry;
  }

  Future<void> _rate(Rating rating) async {
    if (_saving) return;
    final card = _cards[_index];
    final learning = context.read<LearningProvider>();

    // A new verse gets one more look before it is saved.
    if (card.kind == CardKind.newVerse &&
        rating == Rating.again &&
        !_newRetried) {
      setState(() {
        _newRetried = true;
        _stage = _Stage.hints;
        _revealed = false;
      });
      return;
    }

    _saving = true;
    if (_saveFailed) setState(() => _saveFailed = false);
    try {
      if (widget.practice != null) {
        await _savePractice(learning, card, rating);
      } else if (card.kind == CardKind.newVerse) {
        await learning.saveNewVerse(card.songId, card.verse);
        _learned++;
      } else if (card.isRecital) {
        await learning.saveRecitation(
          card.songId,
          rating,
          stumbled: {..._stumbled},
        );
        _reviewed++;
      } else if (!card.retry) {
        await learning.saveRating(card.songId, card.verse, rating);
        _reviewed++;
        if (rating == Rating.again) _askAgain(card);
      }
    } catch (e, st) {
      AppLogger.error('Saving practice failed', error: e, stackTrace: st);
      // Said above the buttons, so they stay free to try again.
      if (mounted) setState(() => _saveFailed = true);
      return;
    } finally {
      _saving = false;
    }
    _done.add(card.key);
    if (!mounted) return;
    setState(() {
      _index++;
      _resetCard();
    });
  }

  /// The verse comes back a few cards later.
  void _askAgain(_Card card) => _cards.insert(
    (_index + 4).clamp(0, _cards.length),
    _Card(card.songId, card.verse, CardKind.review, retry: true),
  );

  Future<void> _savePractice(
    LearningProvider learning,
    _Card card,
    Rating rating,
  ) async {
    final request = widget.practice!;
    if (card.isRecital) {
      final stumbled = {..._stumbled};
      await learning.savePracticeRecitation(
        card.songId,
        request.first,
        request.last,
        rating,
        stumbled: stumbled,
      );
      _missed.addAll(stumbled);
      _recitedClean = rating == Rating.good && stumbled.isEmpty;
      return;
    }
    if (card.kind == CardKind.newVerse) {
      await learning.savePracticeNewVerse(card.songId, card.verse);
    } else {
      await learning.savePractice(card.songId, card.verse, rating);
    }
    _practised.add(card.verse);
    // Every time, until the learner has it.
    if (rating == Rating.again) {
      _missed.add(card.verse);
      _askAgain(card);
    }
  }

  /// Whether this song is practised in English letters.
  bool _useEnglish(Song song) {
    final chosen = context.watch<LearningProvider>().practiseInEnglish;
    final following =
        context.watch<LyricsLanguageProvider>().lyricsLanguage ==
        LyricsLanguage.english;
    return (chosen ?? following) && matchingEnglishVerses(song) != null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final learning = context.watch<LearningProvider>();
    final onCard = _started && _index < _cards.length;
    final entry = onCard ? learning.entryFor(_cards[_index].songId) : null;

    return Scaffold(
      appBar: AppBar(
        leading: const CloseButton(),
        titleSpacing: 0,
        title: onCard
            ? ThickProgressBar(value: _index / _cards.length)
            : Text(
                widget.practice == null
                    ? l10n.learnByHeart
                    : l10n.learnPractise,
              ),
        actions: [
          if (onCard) ...[
            IconButton(
              tooltip: l10n.chantShowTune,
              isSelected: learning.showTune,
              icon: const Icon(Icons.music_note_outlined),
              selectedIcon: const Icon(Icons.music_note),
              onPressed: () => learning.setShowTune(!learning.showTune),
            ),
            Center(
              child: Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Text(
                  l10n.learnCardOf(_index + 1, _cards.length),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ],
      ),
      body: !_started
          ? const Center(child: CircularProgressIndicator())
          : entry == null
          ? _end(l10n, learning)
          : _cardBody(l10n, learning, entry),
    );
  }

  Widget _cardBody(
    AppLocalizations l10n,
    LearningProvider learning,
    LearningEntry entry,
  ) {
    final theme = Theme.of(context);
    final ext = theme.extension<AppColorExtension>()!;
    final card = _cards[_index];
    final song = entry.song;
    final english = _useEnglish(song);
    final verses = english
        ? matchingEnglishVerses(song)!
        : learningVerses(song);
    // The song changed under us (an import).
    if (card.verse >= verses.length) return _end(l10n, learning);
    if (card.isRecital) return _recitalBody(l10n, learning, song, english);
    final verse = verses[card.verse];
    final title = english ? (song.englishTitle ?? song.title) : song.title;
    final place = english ? (song.englishVenue ?? song.place) : song.place;
    final isNew = card.kind == CardKind.newVerse;
    final reading = isNew && _stage == _Stage.read;
    final hinting = isNew && _stage == _Stage.hints;
    final recalling = !isNew || _stage == _Stage.recall;
    final size = context.watch<LyricsFontSizeProvider>().fontSize * _verseScale;

    final muted = theme.textTheme.labelLarge?.copyWith(color: ext.textMuted);
    Widget lines(List<String> text, {double scale = 1}) =>
        _lines(text, size * scale);

    final split = reading && !english ? trustedWordSplit(song) : null;
    final tune = english && song.englishTuneList.isNotEmpty
        ? song.englishTuneList
        : song.tuneList;
    final showVerse = reading || _revealed;
    final showHint = !showVerse && (hinting || (recalling && _hinted));

    return _frame(
      l10n,
      scrollKey: ValueKey('card_${card.key}_${_stage.name}'),
      reading: reading,
      hinting: hinting,
      children: [
        Text(
          '$title · '
          '${l10n.learnVerseOf(card.verse + 1, verses.length)}',
          textAlign: TextAlign.center,
          style: theme.textTheme.titleMedium,
        ),
        if (matchingEnglishVerses(song) != null)
          _scriptToggle(l10n, learning, english),
        if (isNew) _LearnSteps(_stage),
        if (card.kind == CardKind.corrected)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(
              l10n.learnCorrected,
              textAlign: TextAlign.center,
              style: muted,
            ),
          ),
        const SizedBox(height: 16),
        if (recalling) ...[
          if (card.verse > 0) ...[
            Text(
              l10n.learnPreviousEnding,
              textAlign: TextAlign.center,
              style: muted,
            ),
            lines([verses[card.verse - 1].last], scale: 0.85),
          ] else
            lines(['$title · $place'], scale: 0.85),
          const SizedBox(height: 12),
        ],
        if (learning.showTune && tune.isNotEmpty) _tuneBox(l10n, tune),
        _instruction(
          reading
              ? l10n.learnReadAloud
              : hinting
              ? l10n.learnSayWithHints
              : card.verse > 0
              ? l10n.learnSayNext
              : l10n.learnSayFirst,
        ),
        TextPanel(
          child: showVerse
              ? _FadeIn(key: const ValueKey('learn_verse'), child: lines(verse))
              : showHint
              ? _FadeIn(
                  key: const ValueKey('learn_verse_hint'),
                  child: lines([
                    for (final line in verse) firstLettersHint(line),
                  ]),
                )
              : _CoveredLines(verse.length, size),
        ),
        if (split != null) ...[
          const SizedBox(height: 16),
          Text(l10n.learnWordsSplit, textAlign: TextAlign.center, style: muted),
          lines(split[card.verse], scale: 0.85),
        ],
        if (reading) _meaningButton(l10n, song, english),
      ],
    );
  }

  /// The card's scrolling content above its buttons.
  Widget _frame(
    AppLocalizations l10n, {
    required Key scrollKey,
    required List<Widget> children,
    bool reading = false,
    bool hinting = false,
  }) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            key: scrollKey,
            padding: const EdgeInsets.all(16),
            child: ContentWidth(
              maxWidth: _sessionMaxWidth,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: children,
              ),
            ),
          ),
        ),
        Divider(
          height: 1.5,
          thickness: 1.5,
          color: theme.extension<AppColorExtension>()!.line,
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: ContentWidth(
              maxWidth: _sessionMaxWidth,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_saveFailed)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        l10n.learnSaveFailed,
                        textAlign: TextAlign.center,
                        style: TextStyle(color: theme.colorScheme.error),
                      ),
                    ),
                  _buttons(l10n, reading: reading, hinting: hinting),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// What to do now, above the verse.
  Widget _instruction(String text) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: theme.textTheme.titleMedium?.copyWith(
          color: theme.extension<AppColorExtension>()!.textHigh,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _lines(List<String> text, double size) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final line in text)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Text(
              line,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge?.copyWith(
                fontSize: size,
                height: 1.6,
                color: theme.colorScheme.onSurface,
              ),
            ),
          ),
      ],
    );
  }

  Widget _scriptToggle(
    AppLocalizations l10n,
    LearningProvider learning,
    bool english,
  ) => Padding(
    padding: const EdgeInsets.only(top: 8),
    child: Center(
      child: Semantics(
        label: l10n.learnPractiseIn,
        child: PillToggle<bool>(
          options: [
            PillOption(false, l10n.tamil),
            PillOption(true, l10n.english),
          ],
          selected: english,
          onChanged: learning.setPractiseInEnglish,
        ),
      ),
    ),
  );

  Widget _tuneBox(AppLocalizations l10n, List<String> tune) {
    final theme = Theme.of(context);
    final ext = theme.extension<AppColorExtension>()!;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: ext.container,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.tune,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: ext.textMuted,
                ),
              ),
              for (final line in tune)
                Text(
                  line,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurface,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// The whole song from its title alone. After Show, a tap on a verse marks
  /// it as one the learner stumbled on.
  Widget _recitalBody(
    AppLocalizations l10n,
    LearningProvider learning,
    Song song,
    bool english,
  ) {
    final theme = Theme.of(context);
    final ext = theme.extension<AppColorExtension>()!;
    final verses = english
        ? matchingEnglishVerses(song)!
        : learningVerses(song);
    final title = english ? (song.englishTitle ?? song.title) : song.title;
    final place = english ? (song.englishVenue ?? song.place) : song.place;
    final tune = english && song.englishTuneList.isNotEmpty
        ? song.englishTuneList
        : song.tuneList;
    final size = context.watch<LyricsFontSizeProvider>().fontSize * _verseScale;

    // Practice may be over part of the song.
    final request = widget.practice;
    final first = request == null ? 0 : min(request.first, verses.length - 1);
    final last = request == null
        ? verses.length - 1
        : min(request.last, verses.length - 1);
    final part = first > 0 || last < verses.length - 1;

    Widget verse(int v) {
      final marked = _stumbled.contains(v);
      return Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Semantics(
          button: true,
          selected: marked,
          child: RaisedTile(
            key: ValueKey('learn_recite_verse_$v'),
            color: marked ? ext.primarySoft : ext.container,
            borderColor: marked ? theme.colorScheme.primary : null,
            edgeColor: marked ? theme.colorScheme.primary : null,
            padding: const EdgeInsets.all(8),
            onTap: () => setState(() {
              if (!_stumbled.remove(v)) _stumbled.add(v);
            }),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _lines(verses[v], size),
                if (marked)
                  Text(
                    l10n.learnStumbled,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: theme.colorScheme.onSurface,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
              ],
            ),
          ),
        ),
      );
    }

    return _frame(
      l10n,
      scrollKey: ValueKey('card_${_cards[_index].key}'),
      children: [
        Text(
          '$title · ${part ? l10n.learnChosenVerses : l10n.learnRecite}',
          textAlign: TextAlign.center,
          style: theme.textTheme.titleMedium,
        ),
        if (matchingEnglishVerses(song) != null)
          _scriptToggle(l10n, learning, english),
        const SizedBox(height: 16),
        _lines(['$title · $place'], size * 0.85),
        const SizedBox(height: 12),
        if (learning.showTune && tune.isNotEmpty) _tuneBox(l10n, tune),
        _instruction(
          _revealed ? l10n.learnReciteStumbled : l10n.learnReciteAll,
        ),
        if (_revealed)
          _FadeIn(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [for (var v = first; v <= last; v++) verse(v)],
            ),
          )
        else
          TextPanel(
            child: _hinted
                ? _FadeIn(
                    child: _lines([
                      for (var v = first; v <= last; v++)
                        firstLettersHint(verses[v].first),
                    ], size),
                  )
                : _CoveredLines(min(last - first + 1, 4), size),
          ),
      ],
    );
  }

  Widget _buttons(
    AppLocalizations l10n, {
    required bool reading,
    required bool hinting,
  }) {
    Widget button(
      String key,
      String text,
      VoidCallback? onTap, {
      bool primary = false,
    }) => RaisedAction(
      key: ValueKey(key),
      label: text,
      onTap: onTap,
      primary: primary,
      compact: true,
    );
    Widget main(String key, String text, VoidCallback onTap) =>
        button(key, text, onTap, primary: true);
    void show() => setState(() => _revealed = true);

    if (reading) {
      return RaisedActionRow(
        children: [
          main(
            'learn_next',
            l10n.learnNext,
            () => setState(() => _stage = _Stage.hints),
          ),
        ],
      );
    }
    if (hinting) {
      return RaisedActionRow(
        children: [
          if (!_revealed) button('learn_show', l10n.learnShow, show),
          main(
            'learn_next',
            l10n.learnNext,
            () => setState(() {
              _stage = _Stage.recall;
              _revealed = false;
            }),
          ),
        ],
      );
    }
    if (!_revealed) {
      return RaisedActionRow(
        children: [
          button(
            'learn_hint',
            l10n.learnHint,
            _hinted ? null : () => setState(() => _hinted = true),
          ),
          main('learn_show', l10n.learnShow, show),
        ],
      );
    }
    return RaisedActionRow(
      children: [
        button('learn_again', l10n.learnAgain, () => _rate(Rating.again)),
        button('learn_hard', l10n.learnHard, () => _rate(Rating.hard)),
        main('learn_good', l10n.learnGotIt, () => _rate(Rating.good)),
      ],
    );
  }

  Widget _meaningButton(AppLocalizations l10n, Song song, bool english) {
    final words = english ? song.englishWords : song.words;
    final meanings = english ? song.englishMeaningsList : song.meanings;
    if (words.isEmpty || words.length != meanings.length) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Center(
        child: TextButton.icon(
          icon: const Icon(Icons.menu_book_outlined),
          label: Text(l10n.learnMeaning),
          onPressed: () => showModalBottomSheet<void>(
            context: context,
            isScrollControlled: true,
            showDragHandle: true,
            builder: (context) => DraggableScrollableSheet(
              expand: false,
              initialChildSize: 0.7,
              builder: (context, controller) => SingleChildScrollView(
                controller: controller,
                padding: EdgeInsets.only(
                  bottom: MediaQuery.viewPaddingOf(context).bottom + 16,
                ),
                child: SongMeaningsCard(
                  title: l10n.learnMeaning,
                  words: words,
                  meanings: meanings,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _end(AppLocalizations l10n, LearningProvider learning) =>
      widget.practice == null
      ? _finished(l10n, learning)
      : _roundDone(l10n, learning);

  /// The end of a round of practice: no score, just what to do next.
  Widget _roundDone(AppLocalizations l10n, LearningProvider learning) {
    final request = widget.practice!;
    final entry = learning.entryFor(request.songId);
    final canRecite =
        entry != null &&
        planPractice(
          entry.state,
          first: request.first,
          last: request.last,
          mode: PracticeMode.wholeSong,
        ).isNotEmpty;
    final tomorrow = addDays(learningDay(learning.now), 1);
    var due = 0;
    for (final e in learning.entries) {
      if (e.learning.paused) continue;
      due += e.state.progress
          .where(
            (p) =>
                p.dueOn == tomorrow &&
                e.state.includes(p.verseIndex) &&
                !e.state.covers(p),
          )
          .length;
    }
    final missed = {..._missed};

    return _endPage(
      l10n,
      face: Mascot.starry,
      faceHeight: 128,
      title: l10n.learnRoundDone,
      lines: [
        if (_practised.isNotEmpty)
          Text(l10n.learnRoundSummary(_practised.length)),
        if (missed.isNotEmpty) Text(l10n.learnToGoOver(missed.length)),
        if (_recitedClean) Text(l10n.learnRecitedClean),
        if (due > 0) Text(l10n.learnDueTomorrow(due)),
      ],
      others: [
        if (missed.isNotEmpty)
          (
            'practise_missed',
            l10n.learnMissedOnes(missed.length),
            () =>
                setState(() => _startRound(PracticeMode.verses, only: missed)),
          ),
        (
          'practise_again',
          l10n.learnOnceMore,
          // New verses are no longer new: go through them all.
          () => setState(
            () => _startRound(
              _mode == PracticeMode.newVerses ? PracticeMode.verses : _mode,
            ),
          ),
        ),
        if (canRecite && _mode != PracticeMode.wholeSong)
          (
            'practise_recite',
            l10n.learnPractiseWhole,
            () => setState(() => _startRound(PracticeMode.wholeSong)),
          ),
      ],
    );
  }

  /// The end of a round or of the day's review: the peacock, what was done,
  /// then Done and what else there is to do.
  Widget _endPage(
    AppLocalizations l10n, {
    required Mascot face,
    required double faceHeight,
    required String title,
    required List<Widget> lines,
    required List<(String, String, VoidCallback)> others,
  }) {
    final theme = Theme.of(context);
    final ext = theme.extension<AppColorExtension>()!;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ContentWidth(
          maxWidth: _sessionMaxWidth,
          heightFactor: 1,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: MascotFace(
                  face,
                  height: faceHeight,
                  fallback: Icon(
                    Icons.check_circle_outline,
                    size: 56,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                title,
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: ext.textHigh,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (lines.isNotEmpty) ...[
                const SizedBox(height: 16),
                TextPanel(
                  child: DefaultTextStyle.merge(
                    textAlign: TextAlign.center,
                    style: const TextStyle(height: 1.5),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final (i, line) in lines.indexed) ...[
                          if (i > 0) const SizedBox(height: 6),
                          line,
                        ],
                      ],
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 24),
              RaisedAction(
                key: const ValueKey('learn_done'),
                label: l10n.chantDone,
                onTap: () => Navigator.of(context).pop(),
              ),
              for (final (key, label, onTap) in others)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: RaisedAction(
                    key: ValueKey(key),
                    label: label,
                    primary: false,
                    onTap: onTap,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _finished(AppLocalizations l10n, LearningProvider learning) {
    final plan = learning.plan(done: _done);
    final nextOn = plan.nextDueOn;
    final byHeart = learning.learnedSongIds.difference(_learnedAtStart).length;
    final completed = levelsCompletedBetween(
      levelSongs(_levels),
      _learnedAtStart,
      learning.learnedSongIds,
    );
    // The rarer the moment, the more he makes of it.
    final face = completed.isNotEmpty
        ? Mascot.fan
        : byHeart > 0
        ? Mascot.arogara
        : Mascot.meditating;
    return _endPage(
      l10n,
      face: face,
      faceHeight: face == Mascot.fan ? 200 : 170,
      title: l10n.learnReviewDone,
      lines: [
        Text(l10n.learnSummary(_reviewed, _learned)),
        if (byHeart > 0)
          Text(
            l10n.learnNowByHeart(byHeart),
            key: const ValueKey('learn_now_by_heart'),
          ),
        for (final level in completed) Text(l10n.learnLevelComplete(level)),
        if (nextOn != null)
          Text(
            l10n.learnNextDue(
              DateFormat.MMMd(
                Localizations.localeOf(context).languageCode,
              ).format(parseDateKey(nextOn)),
              plan.nextDueCount,
            ),
          ),
      ],
      others: [
        if (plan.cards.isNotEmpty)
          (
            'learn_more',
            l10n.learnReviseMore,
            () => setState(() => _load(plan.cards)),
          ),
        (
          'learn_practise_more',
          l10n.learnPractiseMore,
          () => Navigator.of(context).pushReplacement(
            MaterialPageRoute<void>(
              builder: (_) => const LearningSongsScreen(),
            ),
          ),
        ),
      ],
    );
  }
}

/// Read, then with hints, then from memory: where a new verse stands.
class _LearnSteps extends StatelessWidget {
  const _LearnSteps(this.stage);

  final _Stage stage;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final ext = theme.extension<AppColorExtension>()!;
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final step in _Stage.values) ...[
            if (step.index > 0) const SizedBox(width: 8),
            Expanded(
              child: Semantics(
                selected: step == stage,
                child: Column(
                  children: [
                    Container(
                      height: 6,
                      decoration: BoxDecoration(
                        color: step.index <= stage.index
                            ? theme.colorScheme.primary
                            : ext.line,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      switch (step) {
                        _Stage.read => l10n.learnRead,
                        _Stage.hints => l10n.learnStepHints,
                        _Stage.recall => l10n.learnStepRecall,
                      },
                      textAlign: TextAlign.center,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: step == stage ? ext.textHigh : ext.textMuted,
                        fontWeight: step == stage ? FontWeight.bold : null,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Bars where the words will be: said from memory, then shown.
class _CoveredLines extends StatelessWidget {
  const _CoveredLines(this.count, this.size);

  final int count;

  /// The words' text size, so little moves when they appear.
  final double size;

  @override
  Widget build(BuildContext context) {
    final ext = Theme.of(context).extension<AppColorExtension>()!;
    return Column(
      children: [
        for (var i = 0; i < count; i++)
          SizedBox(
            height: size * 1.6 + 8,
            child: FractionallySizedBox(
              widthFactor: i.isEven ? 0.8 : 0.6,
              child: Center(
                child: Container(
                  height: size * 0.6,
                  decoration: BoxDecoration(
                    color: ext.line,
                    borderRadius: BorderRadius.circular(size * 0.3),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _FadeIn extends StatelessWidget {
  const _FadeIn({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: 1),
    duration: motionOf(context, 250),
    builder: (context, value, child) => Opacity(opacity: value, child: child),
    child: child,
  );
}
