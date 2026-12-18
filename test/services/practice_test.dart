import 'package:flutter_test/flutter_test.dart';
import 'package:thiruppugazh/data/models/learning_models.dart';
import 'package:thiruppugazh/services/learning_planner.dart';
import 'package:thiruppugazh/services/learning_scheduler.dart';

VerseProgress _row({int verse = 0, int box = 3, String due = '2027-01-15'}) =>
    VerseProgress(
      songId: 1,
      verseIndex: verse,
      verseHash: 'h',
      box: box,
      dueOn: due,
      introducedAt: DateTime(2027, 1, 1),
      reviews: 2,
    );

LearningSongState _state({
  int verses = 4,
  List<VerseProgress> progress = const [],
  int firstVerse = 0,
  int? lastVerse,
  bool paused = false,
}) => LearningSongState(
  song: LearningSong(
    songId: 1,
    addedAt: DateTime(2027, 1, 1),
    firstVerse: firstVerse,
    lastVerse: lastVerse,
    paused: paused,
  ),
  verseHashes: [for (var i = 0; i < verses; i++) 'h'],
  progress: progress,
);

void main() {
  final now = DateTime(2027, 1, 10, 9);

  VerseProgress? practise(
    VerseProgress row,
    Rating rating, {
    bool isDue = false,
    bool covered = false,
  }) => applyPractice(
    row,
    rating,
    isDue: isDue,
    covered: covered,
    now: now,
    currentHash: 'h',
  );

  test('Got it or Hard on a verse not due saves nothing', () {
    expect(practise(_row(), Rating.good), isNull);
    expect(practise(_row(), Rating.hard), isNull);
  });

  test('Again brings a verse back tomorrow without costing a box', () {
    final after = practise(_row(), Rating.again)!;
    expect(
      (after.dueOn, after.box, after.reviews, after.lapses),
      ('2027-01-11', 3, 2, 0),
    );
    expect(after.lastReviewedAt, now);
  });

  test('Again never moves a review later', () {
    final after = practise(_row(due: '2027-01-09'), Rating.again)!;
    expect(after.dueOn, '2027-01-09');
  });

  test('a due verse rated in practice is that day\'s review', () {
    final row = _row(due: '2027-01-10');
    final after = practise(row, Rating.good, isDue: true)!;
    final review = applyRating(row, Rating.good, now: now, currentHash: 'h');
    expect(after.toMap(), review.toMap());
  });

  test('Again on a verse kept by recitation asks for it on its own', () {
    final after = practise(_row(box: 5), Rating.again, covered: true)!;
    expect((after.box, after.dueOn), (reciteBox, '2027-01-11'));
  });

  List<(int, CardKind)> plan(
    LearningSongState state,
    PracticeMode mode, {
    int first = 0,
    int last = 3,
    Set<int>? only,
  }) => [
    for (final c in planPractice(
      state,
      first: first,
      last: last,
      mode: mode,
      only: only,
    ))
      (c.verseIndex, c.kind),
  ];

  test('practice plans any verses, due or not, paused or not', () {
    final state = _state(progress: [_row(verse: 1)], paused: true);
    expect(plan(state, PracticeMode.newVerses), [
      (0, CardKind.newVerse),
      (2, CardKind.newVerse),
      (3, CardKind.newVerse),
    ]);
    expect(plan(state, PracticeMode.verses, last: 1), [
      (0, CardKind.newVerse),
      (1, CardKind.review),
    ]);
    expect(plan(state, PracticeMode.verses, only: {1}), [(1, CardKind.review)]);
  });

  test('the whole song needs every verse in the range started', () {
    final some = _state(progress: [_row(verse: 0), _row(verse: 1)]);
    expect(plan(some, PracticeMode.wholeSong), isEmpty);
    expect(plan(some, PracticeMode.wholeSong, last: 1), [(-1, CardKind.recite)]);
  });

  test('a hard verse holding back new ones is said', () {
    final state = _state(
      progress: [_row(verse: 0, box: 1, due: '2027-01-12')],
    );
    final session = planSession(
      songs: [state],
      now: now,
      newPerDay: 2,
      introducedToday: 0,
    );
    expect((session.newOffered, session.newWaitsForHard), (0, true));
    final off = planSession(
      songs: [state],
      now: now,
      newPerDay: 0,
      introducedToday: 0,
    );
    expect(off.newWaitsForHard, isFalse);
  });
}
