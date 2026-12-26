import 'dart:io';
import 'dart:math';

import 'package:flutter/widgets.dart' show StringCharacters;
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:thiruppugazh/data/models/song_model.dart';
import 'package:thiruppugazh/utils/learning_verses.dart';
import 'package:thiruppugazh/utils/quiz_questions.dart';

final _tamil = RegExp('[\u0B80-\u0BFF]');
final _gapMark = RegExp(r'^[.\-–—…]+$');

/// A word's Tamil letters only, so punctuation and brackets do not count.
String _tamilKey(String w) =>
    String.fromCharCodes(w.runes.where((r) => r >= 0x0B80 && r <= 0x0BFF));

/// Every text a question shows.
List<String> _texts(QuizQuestion q) => switch (q) {
  NextLineQuestion() => [q.prompt, ...q.choices],
  OrderQuestion() => q.answer,
  MissingWordQuestion() => [q.fullLine, ...q.choices],
  MeaningQuestion() => [q.phrase, ...q.choices],
};

/// Checks the question maker against every song in the bundled database.
void main() {
  setUpAll(() => sqfliteFfiInit());

  test(
    'every song with matching English makes a sound English round',
    () async {
      final db = await databaseFactoryFfi.openDatabase(
        File('assets/thiruppugazh.db').absolute.path,
        options: OpenDatabaseOptions(readOnly: true),
      );
      final rows = await db.query('songs', orderBy: 'id');
      await db.close();

      var playable = 0;
      final kinds = <Type>{};
      final problems = <String>[];
      for (final row in rows) {
        final song = Song.fromMap(row);
        if (!isPlayableInEnglish(song)) continue;
        playable++;
        final round = songRound(song, Random(1), english: true);
        if (round.length < 3) problems.add('${song.id}: ${round.length} asked');
        for (final q in round) {
          kinds.add(q.runtimeType);
          final where = '${song.id} ${q.runtimeType}';
          for (final t in _texts(q)) {
            if (_tamil.hasMatch(t) || !RegExp('[A-Za-z]').hasMatch(t)) {
              problems.add('$where: not English "$t"');
            }
          }
          final choices = switch (q) {
            NextLineQuestion() => q.choices,
            MissingWordQuestion() => q.choices,
            MeaningQuestion() => q.choices,
            OrderQuestion() => null,
          };
          if (choices != null &&
              {for (final c in choices) c.toLowerCase()}.length !=
                  quizChoiceCount) {
            problems.add('$where: choices $choices');
          }
        }
      }
      expect(problems, isEmpty, reason: problems.take(30).join('\n'));
      expect(playable, greaterThan(1300));
      expect(kinds, hasLength(4));
    },
  );

  test('every playable song makes a sound round', () async {
    final db = await databaseFactoryFfi.openDatabase(
      File('assets/thiruppugazh.db').absolute.path,
      options: OpenDatabaseOptions(readOnly: true),
    );
    final rows = await db.query('songs', orderBy: 'id');
    await db.close();

    var playable = 0;
    final perType = <Type, int>{};
    final problems = <String>[];
    for (final row in rows) {
      final song = Song.fromMap(row);
      if (!isPlayable(song)) continue;
      playable++;
      for (var seed = 1; seed <= 3; seed++) {
        final round = songRound(song, Random(seed));
        if (round.isEmpty) problems.add('${song.id}: empty round');
        for (final q in round) {
          perType[q.runtimeType] = (perType[q.runtimeType] ?? 0) + 1;
          final where = '${song.id} ${q.runtimeType}';
          final (choices, answer) = switch (q) {
            NextLineQuestion() => (q.choices, q.answer),
            MissingWordQuestion() => (q.choices, q.answer),
            MeaningQuestion() => (q.choices, q.answer),
            OrderQuestion() => (null, null),
          };
          if (choices != null) {
            if (choices.length != quizChoiceCount ||
                choices.toSet().length != quizChoiceCount) {
              problems.add('$where: choices $choices');
            }
            if (choices.where((c) => isCorrectChoice(c, answer!)).length != 1) {
              problems.add('$where: not exactly one right choice');
            }
          }
          if (q is MissingWordQuestion &&
              (q.answer.characters.length < 3 || _gapMark.hasMatch(q.answer))) {
            problems.add('$where: blanked "${q.answer}"');
          }
          if (q is MissingWordQuestion &&
              q.choices.map(_tamilKey).toSet().length != quizChoiceCount) {
            problems.add('$where: one word twice ${q.choices}');
          }
          if (q is MissingWordQuestion && trustedWordSplit(song) == null) {
            problems.add('$where: untrusted split used');
          }
          for (final t in _texts(q)) {
            if (!_tamil.hasMatch(t)) problems.add('$where: no Tamil in "$t"');
          }
        }
      }
    }
    // ignore: avoid_print
    print('playable songs: $playable, questions by type: $perType');
    expect(problems, isEmpty, reason: problems.take(30).join('\n'));
    expect(playable, greaterThan(1300));
  });
}
