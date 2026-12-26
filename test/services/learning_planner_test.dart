import 'package:flutter_test/flutter_test.dart';
import 'package:thiruppugazh/data/models/learning_models.dart';
import 'package:thiruppugazh/services/learning_planner.dart';
import 'package:thiruppugazh/services/learning_scheduler.dart';
import 'package:thiruppugazh/utils/local_date.dart';

void main() {
  final now = DateTime(2027, 1, 10, 7);

  VerseProgress row(
    int verse, {
    int song = 1,
    int box = 2,
    String due = '2027-01-10',
    int reviews = 1,
  }) => VerseProgress(
    songId: song,
    verseIndex: verse,
    verseHash: 'h$verse',
    box: box,
    dueOn: due,
    introducedAt: DateTime(2027, 1, 1),
    reviews: reviews,
  );

  LearningSongState state(
    List<VerseProgress> progress, {
    int id = 1,
    int verses = 8,
    int first = 0,
    int? last,
    bool paused = false,
    Set<int> corrected = const {},
  }) => LearningSongState(
    song: LearningSong(
      songId: id,
      addedAt: DateTime(2027, 1, id),
      firstVerse: first,
      lastVerse: last,
      paused: paused,
    ),
    verseHashes: [for (var i = 0; i < verses; i++) 'h$i'],
    progress: progress,
    corrected: corrected,
  );

  SessionPlan plan(
    List<LearningSongState> songs, {
    int newPerDay = 2,
    int introducedToday = 0,
    Set<String> done = const {},
  }) => planSession(
    songs: songs,
    now: now,
    newPerDay: newPerDay,
    introducedToday: introducedToday,
    doneThisSession: done,
  );

  List<(int, int, CardKind)> cards(SessionPlan p) => [
    for (final c in p.cards) (c.songId, c.verseIndex, c.kind),
  ];

  test('a new song offers its first verses', () {
    expect(cards(plan([state([])])), [
      (1, 0, CardKind.newVerse),
      (1, 1, CardKind.newVerse),
    ]);
  });

  test('only due rows are reviewed, and corrected rows count as due', () {
    final p = plan([
      state(
        [row(0), row(1, due: '2027-01-11'), row(2, due: '2027-02-01')],
        corrected: {2},
      ),
    ], newPerDay: 0);
    expect(cards(p), [(1, 0, CardKind.review), (1, 2, CardKind.corrected)]);
    expect((p.dueTotal, p.nextDueOn, p.nextDueCount), (2, '2027-01-11', 1));
  });

  test('the cap takes the oldest first and groups by song in verse order', () {
    final p = plan([
      state([for (var i = 0; i < 8; i++) row(i, due: '2027-01-0${9 - i}')]),
      state([
        for (var i = 0; i < 8; i++) row(i, song: 2, due: '2027-01-10'),
      ], id: 2),
    ], newPerDay: 0);
    expect(p.dueTotal, 16);
    expect(
      [for (final c in p.cards) (c.songId, c.verseIndex)],
      [for (var i = 0; i < 8; i++) (1, i), (2, 0), (2, 1)],
    );
  });

  test('paused songs give nothing and the range limits everything', () {
    expect(
      plan([
        state([row(0)], paused: true),
      ]).cards,
      isEmpty,
    );
    final p = plan([
      state([row(0), row(4)], first: 4, last: 99),
    ]);
    expect(cards(p), [
      (1, 4, CardKind.review),
      (1, 5, CardKind.newVerse),
      (1, 6, CardKind.newVerse),
    ]);
  });

  test('a shaky reviewed verse holds back that song only', () {
    final p = plan([
      state([row(0, box: 1, due: '2027-01-11')]),
      state([], id: 2),
    ]);
    expect([for (final c in p.cards) c.songId], [2, 2]);
  });

  test('eight verses at two a day are all started on the fourth day', () {
    final progress = <int, VerseProgress>{};
    var day = now;
    final startedPerDay = <int>[];
    for (var d = 0; d < 4; d++) {
      final p = planSession(
        songs: [state(progress.values.toList())],
        now: day,
        newPerDay: 2,
        introducedToday: 0,
      );
      for (final c in p.cards) {
        progress[c.verseIndex] = c.kind == CardKind.newVerse
            ? introduceVerse(
                songId: 1,
                verseIndex: c.verseIndex,
                hash: 'h${c.verseIndex}',
                now: day,
              )
            : applyRating(
                progress[c.verseIndex]!,
                Rating.good,
                now: day,
                currentHash: 'h${c.verseIndex}',
              );
      }
      startedPerDay.add(progress.length);
      day = parseDateKey(addDays(dateKey(day), 1));
    }
    expect(startedPerDay, [2, 4, 6, 8]);
  });

  test('new verses respect the daily limit and a backlog', () {
    expect(plan([state([])], introducedToday: 1).newOffered, 1);
    expect(plan([state([])], introducedToday: 3).newOffered, 0);
    final p = plan([
      state([for (var i = 0; i < 21; i++) row(i)], verses: 30),
    ]);
    expect((p.newHeldBack, p.newOffered, p.cards.length), (true, 0, 10));
  });

  test('the estimate is half a minute a review and 2.5 a new verse', () {
    final p = plan([
      state([for (var i = 0; i < 5; i++) row(i)]),
    ]);
    expect(p.estimatedMinutes, 8);
  });

  test('revise ten more skips what this session already did', () {
    final p = plan(
      [
        state([row(0), row(1)]),
      ],
      newPerDay: 0,
      done: {'1:0'},
    );
    expect(cards(p), [(1, 1, CardKind.review)]);
  });
}
