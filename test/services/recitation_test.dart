import 'package:flutter_test/flutter_test.dart';
import 'package:thiruppugazh/data/models/learning_models.dart';
import 'package:thiruppugazh/services/learning_planner.dart';
import 'package:thiruppugazh/services/learning_scheduler.dart';

void main() {
  final now = DateTime(2027, 1, 10, 7);

  SongRecitation recitation({
    int box = 4,
    String due = '2027-01-10',
    String? passed,
  }) => SongRecitation(songId: 1, box: box, dueOn: due, passedOn: passed);

  SongRecitation recite(SongRecitation? current, Rating rating) =>
      applyRecitation(current, rating, songId: 1, now: now);

  VerseProgress row(int verse, int box, {String due = '2027-01-01'}) =>
      VerseProgress(
        songId: 1,
        verseIndex: verse,
        verseHash: 'h$verse',
        box: box,
        dueOn: due,
        introducedAt: DateTime(2027, 1, 1),
        reviews: 2,
      );

  SessionPlan plan(
    List<VerseProgress> rows, {
    SongRecitation? recitation,
    int? lastVerse,
    Set<int> corrected = const {},
    Set<String> done = const {},
  }) => planSession(
    songs: [
      LearningSongState(
        song: LearningSong(
          songId: 1,
          addedAt: DateTime(2027, 1, 1),
          lastVerse: lastVerse,
        ),
        verseHashes: const ['h0', 'h1', 'h2', 'h3'],
        progress: rows,
        corrected: corrected,
        recitation: recitation,
      ),
    ],
    now: now,
    newPerDay: 2,
    introducedToday: 0,
    doneThisSession: done,
  );

  List<(CardKind, int)> cards(SessionPlan p) => [
    for (final c in p.cards) (c.kind, c.verseIndex),
  ];

  List<VerseProgress> all(int box, {String due = '2027-02-01'}) => [
    for (var v = 0; v < 4; v++) row(v, box, due: due),
  ];

  group('rating a recitation', () {
    test('got it the first time passes and waits two weeks', () {
      final r = recite(null, Rating.good);
      expect((r.box, r.dueOn, r.passedOn), (4, '2027-01-24', '2027-01-10'));
      expect((r.reviews, r.lapses, r.lastReviewedAt), (1, 0, now));
    });

    test('hard or again does not pass', () {
      final hard = recite(null, Rating.hard);
      expect((hard.box, hard.dueOn, hard.passedOn), (3, '2027-01-17', null));
      final again = recite(null, Rating.again);
      expect((again.box, again.dueOn, again.passedOn), (1, '2027-01-11', null));
      expect(again.lapses, 1);
    });

    test('a later slip does not undo a pass', () {
      final r = recite(recitation(box: 5, passed: '2026-12-01'), Rating.again);
      expect((r.box, r.passedOn), (3, '2026-12-01'));
    });

    test('a stumbled verse drops to box 3 at most, due tomorrow', () {
      for (final (from, to) in [(6, 3), (5, 3), (4, 2), (2, 1), (1, 1)]) {
        final p = slipVerse(row(0, from), now: now, currentHash: 'new');
        expect((p.box, p.dueOn), (to, '2027-01-11'), reason: 'from $from');
        expect((p.lapses, p.verseHash), (1, 'new'));
      }
    });
  });

  group('planning a recitation', () {
    test('is offered once every verse of the song is in box 3', () {
      expect(cards(plan(all(3))), [(CardKind.recite, -1)]);
      expect(plan(all(3)).dueTotal, 1);
      expect(plan(all(3)).estimatedMinutes, 2);
    });

    test('is not offered before the whole song is ready', () {
      final shaky = [...all(3).take(3), row(3, 2, due: '2027-02-01')];
      for (final p in [
        plan(shaky),
        plan(all(3).take(3).toList()),
        plan(all(3), lastVerse: 1),
        plan(all(3), corrected: {2}),
      ]) {
        expect(cards(p).map((c) => c.$1), isNot(contains(CardKind.recite)));
      }
    });

    test('comes after the song\'s verses in a session', () {
      final rows = [row(0, 3), ...all(3).skip(1)];
      expect(cards(plan(rows)), [(CardKind.review, 0), (CardKind.recite, -1)]);
    });

    test('waits for its own due date, and is skipped once done', () {
      final later = plan(all(4), recitation: recitation(due: '2027-01-20'));
      expect(later.cards, isEmpty);
      expect(later.nextDueOn, '2027-01-20');
      expect(plan(all(3), done: {'1:song'}).cards, isEmpty);
    });

    test('a passed song is asked as one card, not verse by verse', () {
      final passed = recitation(passed: '2027-01-01');
      expect(cards(plan(all(4, due: '2027-01-01'), recitation: passed)), [
        (CardKind.recite, -1),
      ]);
    });

    test('a slipped verse of a passed song is practised on its own', () {
      final rows = [row(0, 3), ...all(4, due: '2027-01-01').skip(1)];
      final p = plan(
        rows,
        recitation: recitation(due: '2027-01-20', passed: '2027-01-01'),
      );
      expect(cards(p), [(CardKind.review, 0)]);
    });

    test('a failed first try leaves the verses as they were', () {
      final p = plan(
        all(4, due: '2027-01-01'),
        recitation: recitation(box: 1, due: '2027-01-11'),
      );
      expect(cards(p).map((c) => c.$1).toSet(), {CardKind.review});
      expect(p.cards, hasLength(4));
    });
  });
}
