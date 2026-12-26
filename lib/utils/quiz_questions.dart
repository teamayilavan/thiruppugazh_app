import 'dart:math';

import 'package:flutter/widgets.dart' show StringCharacters;

import '../data/models/song_model.dart';
import 'learning_verses.dart';

/// Choices offered for a tap-to-answer question.
const int quizChoiceCount = 3;

/// Longer meanings are left out of questions: three of them would not fit a
/// phone screen. (About nine in ten meanings are shorter.)
const int quizMaxMeaningLength = 160;

/// One quiz question, made from one place in one song.
sealed class QuizQuestion {
  const QuizQuestion({required this.songId, required this.verseIndex});

  final int songId;

  /// The verse the question comes from, for ordering and the end summary.
  final int verseIndex;
}

/// "Which line comes next?"
final class NextLineQuestion extends QuizQuestion {
  const NextLineQuestion({
    required super.songId,
    required super.verseIndex,
    required this.prompt,
    required this.choices,
    required this.answer,
  });

  final String prompt;
  final List<String> choices;
  final String answer;
}

/// "Put these lines in order."
final class OrderQuestion extends QuizQuestion {
  const OrderQuestion({
    required super.songId,
    required super.verseIndex,
    required this.shuffled,
    required this.answer,
  });

  final List<String> shuffled;
  final List<String> answer;
}

/// "Which word is missing?", from the word-split form of a line.
final class MissingWordQuestion extends QuizQuestion {
  const MissingWordQuestion({
    required super.songId,
    required super.verseIndex,
    required this.before,
    required this.after,
    required this.choices,
    required this.answer,
    required this.fullLine,
  });

  /// The line's text before and after the blank, spacing kept.
  final String before;
  final String after;
  final List<String> choices;
  final String answer;
  final String fullLine;
}

/// "What does this phrase mean?"
final class MeaningQuestion extends QuizQuestion {
  const MeaningQuestion({
    required super.songId,
    required super.verseIndex,
    required this.phrase,
    required this.choices,
    required this.answer,
  });

  final String phrase;
  final List<String> choices;
  final String answer;
}

/// Answers are judged by text, so a repeated line is never marked wrong.
bool isCorrectChoice(String choice, String answer) =>
    choice.trim() == answer.trim();

/// Whether a song can be played: not damaged, and long enough to ask about.
bool isPlayable(Song song) =>
    !learningBlocklist.contains(song.id) && _lines(song).length >= 4;

/// Whether [song]'s questions can be asked in English letters, with English
/// meanings: its English lyrics match the Tamil ones, as practice needs too.
bool isPlayableInEnglish(Song song) =>
    isPlayable(song) && matchingEnglishVerses(song) != null;

/// [song]'s title in the language its questions are asked in.
String quizTitle(Song song, {required bool english}) =>
    english && isPlayableInEnglish(song)
    ? song.englishTitle ?? song.title
    : song.title;

/// About [count] questions from [song], in song order, types taking turns.
/// Fewer when the song is short or a type cannot be made; never a broken one.
/// With [verses], only those verses are asked about. With [english], they are
/// in English if [isPlayableInEnglish], else in Tamil.
List<QuizQuestion> songRound(
  Song song,
  Random random, {
  int count = 10,
  Set<int>? verses,
  bool english = false,
}) {
  if (!isPlayable(song) || count <= 0) return const [];
  final maker = _SongQuestions(
    song,
    random,
    verses,
    english: english && isPlayableInEnglish(song),
  );
  final asked = [
    for (var i = 0; i < maker.lines.length; i++)
      if (maker.asks(i)) i,
  ];
  if (asked.isEmpty) return const [];
  final positions = <int>{
    for (var i = 0; i < count; i++) asked[(i * asked.length / count).floor()],
  }.toList();
  final maxPerType = (count * 0.4).ceil();
  final perType = <_Kind, int>{};
  final start = random.nextInt(_Kind.values.length);
  final round = <QuizQuestion>[];
  for (var i = 0; i < positions.length; i++) {
    for (var k = 0; k < _Kind.values.length; k++) {
      final kind = _Kind.values[(start + i + k) % _Kind.values.length];
      if ((perType[kind] ?? 0) >= maxPerType) continue;
      final question = maker.make(kind, positions[i]);
      if (question != null) {
        round.add(question);
        perType[kind] = (perType[kind] ?? 0) + 1;
        break;
      }
    }
  }
  return round;
}

/// Songs widely sung and taught first, for a quick round before the devotee
/// has songs of their own (owner-approved, 2026-12-14).
const List<int> quizStarterSongIds = [
  1, 2, 3, 6, 8, 9, 13, 101, 107, 114, 170, 192, 213, 228, 243, 269, 359, //
  525, 567, 1307, 1328,
];

/// A quick round makes questions from at most this many songs, chosen at
/// random, so a long favorites list does not slow it down.
const int quickRoundMaxSongs = 15;

/// Questions a quick round takes from any one song.
const int _perSongInMix = 3;

/// About [count] questions mixed from [songs]: at most 3 from a song, never
/// two in a row from the same song, and the question types taking turns.
/// [verses] is for a level quiz: it limits a song, by id, to the verses it
/// names, and lets a round of a single song be a full round of it.
List<QuizQuestion> mixedRound(
  List<Song> songs,
  Random random, {
  int count = 10,
  Map<int, Set<int>>? verses,
  bool english = false,
}) {
  final alone = verses != null && songs.length == 1;
  final queues = <List<QuizQuestion>>[
    for (final song in ([...songs]..shuffle(random)).take(quickRoundMaxSongs))
      if (songRound(
            song,
            random,
            count: alone ? count : _perSongInMix,
            verses: verses?[song.id],
            english: english,
          )
          case final qs when qs.isNotEmpty)
        [...qs],
  ];
  // Each turn takes the question whose type has been asked least so far,
  // then from the song asked least, never the song just asked.
  final round = <QuizQuestion>[];
  final perType = <Type, int>{};
  final perSong = <int, int>{};
  int? last;
  while (round.length < count) {
    List<QuizQuestion>? bestQueue;
    QuizQuestion? best;
    (int, int)? bestScore;
    for (final queue in queues) {
      for (final q in queue) {
        if (!alone && q.songId == last) continue;
        final score = (perType[q.runtimeType] ?? 0, perSong[q.songId] ?? 0);
        if (bestScore == null ||
            score.$1 < bestScore.$1 ||
            (score.$1 == bestScore.$1 && score.$2 < bestScore.$2)) {
          bestScore = score;
          best = q;
          bestQueue = queue;
        }
      }
    }
    if (best == null) break;
    bestQueue!.remove(best);
    round.add(best);
    perType[best.runtimeType] = (perType[best.runtimeType] ?? 0) + 1;
    perSong[best.songId] = (perSong[best.songId] ?? 0) + 1;
    last = best.songId;
  }
  return round;
}

enum _Kind { nextLine, missingWord, order, meaning }

class _Line {
  const _Line(this.text, this.verse);
  final String text;
  final int verse;
}

List<_Line> _lines(Song song, {bool english = false}) {
  final verses = english ? matchingEnglishVerses(song)! : learningVerses(song);
  return [
    for (var v = 0; v < verses.length; v++)
      for (final line in verses[v]) _Line(line.trim(), v),
  ];
}

/// Makes questions for one song, never the same one twice.
class _SongQuestions {
  _SongQuestions(this.song, this.random, this.verses, {required this.english})
    : lines = _lines(song, english: english);

  final bool english;

  /// The verses to ask about, or null for all of them.
  final Set<int>? verses;

  bool asks(int line) => verses?.contains(lines[line].verse) ?? true;

  final Song song;
  final Random random;
  final List<_Line> lines;
  final Set<String> _used = {};

  /// The word-split lines, one for one with [lines], or null when the split
  /// cannot be trusted (another song's text, or lines that do not match).
  late final List<String>? _split = () {
    final verses = trustedWordSplit(song, english: english);
    if (verses == null) return null;
    final flat = [for (final v in verses) ...v.map((l) => l.trim())];
    return flat.length == lines.length ? flat : null;
  }();

  late final List<(String, String)>? _pairs = () {
    final words = english ? song.englishWords : song.words;
    final meanings = english ? song.englishMeaningsList : song.meanings;
    if (words.length != meanings.length) return null;
    final pairs = [
      for (var i = 0; i < words.length; i++)
        (
          // The English phrases end in a colon.
          words[i].trim().replaceFirst(RegExp(r'\s*:$'), ''),
          cleanMeaning(meanings[i]),
        ),
    ];
    if (pairs.length < 4 || pairs.any((p) => p.$1.isEmpty || p.$2.isEmpty)) {
      return null;
    }
    return pairs;
  }();

  QuizQuestion? make(_Kind kind, int position) => switch (kind) {
    _Kind.nextLine => _nextLine(position),
    _Kind.order => _order(position),
    _Kind.missingWord => _missingWord(position),
    _Kind.meaning => _meaning(position),
  };

  /// Picks [n] distinct texts from [pool], leaving out [exclude]. English
  /// texts that differ only in capitals (`maNi`, `mani`) count as one.
  List<String>? _pick(Iterable<String> pool, int n, Set<String> exclude) {
    final seen = {for (final t in exclude) t.toLowerCase()};
    final options = [
      for (final t in pool)
        if (seen.add(t.trim().toLowerCase())) t.trim(),
    ]..shuffle(random);
    return options.length < n ? null : options.sublist(0, n);
  }

  List<String> _withAnswer(List<String> decoys, String answer) =>
      [...decoys, answer]..shuffle(random);

  QuizQuestion? _nextLine(int position) {
    if (position >= lines.length - 1 || !asks(position + 1)) return null;
    final prompt = lines[position].text;
    final answer = lines[position + 1].text;
    if (!_used.add('next:$prompt')) return null;
    // A prompt that is followed by different lines in different places (or
    // ends the song somewhere) has no single right answer.
    for (var i = 0; i < lines.length; i++) {
      if (lines[i].text != prompt) continue;
      if (i == lines.length - 1 || lines[i + 1].text != answer) return null;
    }
    final decoys = _pick(lines.map((l) => l.text), quizChoiceCount - 1, {
      answer,
      prompt,
    });
    if (decoys == null) return null;
    return NextLineQuestion(
      songId: song.id,
      verseIndex: lines[position].verse,
      prompt: prompt,
      choices: _withAnswer(decoys, answer),
      answer: answer,
    );
  }

  QuizQuestion? _order(int position) {
    const size = 4;
    if (lines.length < size) return null;
    final from = min(position, lines.length - size);
    if (!_used.add('order:$from')) return null;
    for (var i = from; i < from + size; i++) {
      if (!asks(i)) return null;
    }
    final answer = [for (var i = from; i < from + size; i++) lines[i].text];
    if (answer.toSet().length != size) return null;
    var shuffled = [...answer];
    while (_sameOrder(shuffled, answer)) {
      shuffled.shuffle(random);
    }
    return OrderQuestion(
      songId: song.id,
      verseIndex: lines[position].verse,
      shuffled: shuffled,
      answer: answer,
    );
  }

  static bool _sameOrder(List<String> a, List<String> b) {
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  QuizQuestion? _missingWord(int position) {
    final split = _split;
    if (split == null) return null;
    final line = split[position];
    final candidates = _words(line).toList();
    if (candidates.isEmpty) return null;
    final (start, answer) = candidates[random.nextInt(candidates.length)];
    if (!_used.add('word:$position')) return null;
    final before = line.substring(0, start);
    final after = line.substring(start + answer.length);
    final otherLines = {
      for (var i = 0; i < split.length; i++)
        if (i != position) _lettersOf(split[i]),
    };
    final length = answer.characters.length;
    final decoys = _pick(
      [
        for (final l in split)
          for (final (_, word) in _words(l))
            if ((word.characters.length - length).abs() <= 2 &&
                // A word that turns this line into another line of the
                // song would be a second right answer.
                !otherLines.contains(_lettersOf('$before$word$after')))
              word,
      ],
      quizChoiceCount - 1,
      {answer},
    );
    if (decoys == null) return null;
    return MissingWordQuestion(
      songId: song.id,
      verseIndex: lines[position].verse,
      before: before,
      after: after,
      choices: _withAnswer(decoys, answer),
      answer: answer,
      fullLine: line,
    );
  }

  QuizQuestion? _meaning(int position) {
    final pairs = _pairs;
    if (pairs == null) return null;
    final index = (position * pairs.length / lines.length).floor();
    if (!_used.add('meaning:$index')) return null;
    final (phrase, answer) = pairs[index];
    if (answer.length > quizMaxMeaningLength) return null;
    final decoys = _pick(
      [
        for (final p in pairs)
          // A phrase can appear twice with two meanings; neither is a
          // wrong answer for it.
          if (p.$1 != phrase && p.$2.length <= quizMaxMeaningLength) p.$2,
      ],
      quizChoiceCount - 1,
      {answer},
    );
    if (decoys == null) return null;
    return MeaningQuestion(
      songId: song.id,
      verseIndex: lines[position].verse,
      phrase: phrase,
      choices: _withAnswer(decoys, answer),
      answer: answer,
    );
  }
}

final _word = RegExp(r'\S+');

/// Tamil, or the Latin letters (some with marks) of the English lyrics.
bool _isLetter(int rune) =>
    (rune >= 0x0B80 && rune <= 0x0BFF) ||
    (rune >= 0x41 && rune <= 0x5A) ||
    (rune >= 0x61 && rune <= 0x7A) ||
    (rune >= 0xC0 && rune <= 0x24F) ||
    (rune >= 0x1E00 && rune <= 0x1EFF);

/// [text]'s letters only: punctuation, brackets and spaces dropped.
String _lettersOf(String text) =>
    String.fromCharCodes(text.runes.where(_isLetter));

/// The words of [line] worth blanking, with where each starts: the letters
/// of a token only (a comma or full stop stays in the line), 3 or more
/// letters, and no bracket or mark inside it.
Iterable<(int, String)> _words(String line) sync* {
  for (final m in _word.allMatches(line)) {
    final token = m.group(0)!;
    final units = token.codeUnits;
    final first = units.indexWhere(_isLetter);
    final last = units.lastIndexWhere(_isLetter);
    if (first < 0) continue;
    final core = token.substring(first, last + 1);
    if (core != _lettersOf(core) || core.characters.length < 3) continue;
    yield (m.start + first, core);
  }
}

/// A stored meaning made fit to show: no leading dots, footnote stars or
/// extra spaces.
String cleanMeaning(String raw) => raw
    .replaceAll('*', '')
    .replaceFirst(RegExp(r'^[\s.…]+'), '')
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim();
