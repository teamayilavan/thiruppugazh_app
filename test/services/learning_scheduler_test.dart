import 'package:flutter_test/flutter_test.dart';
import 'package:thiruppugazh/data/models/learning_models.dart';
import 'package:thiruppugazh/services/learning_scheduler.dart';

void main() {
  final now = DateTime(2027, 1, 10, 7);

  VerseProgress at(int box, {String due = '2027-01-10'}) => VerseProgress(
    songId: 1,
    verseIndex: 0,
    verseHash: 'old',
    box: box,
    dueOn: due,
    introducedAt: DateTime(2027, 1, 1),
    reviews: 2,
  );

  VerseProgress rate(VerseProgress p, Rating r, {DateTime? when}) =>
      applyRating(p, r, now: when ?? now, currentHash: 'new');

  test('a new verse starts in box 1, due tomorrow', () {
    final p = introduceVerse(songId: 1, verseIndex: 2, hash: 'h', now: now);
    expect((p.box, p.dueOn, p.reviews), (1, '2027-01-11', 0));
    expect(p.lastReviewedAt, isNull);
  });

  test('got it moves up one box and stops at six', () {
    expect(
      (rate(at(1), Rating.good).box, rate(at(1), Rating.good).dueOn),
      (2, '2027-01-13'),
    );
    expect(
      (rate(at(5), Rating.good).box, rate(at(5), Rating.good).dueOn),
      (6, '2027-03-11'),
    );
    expect(rate(at(6), Rating.good).box, 6);
  });

  test('hard keeps the box and repeats its full wait', () {
    expect(
      [for (var box = 1; box <= 6; box++) rate(at(box), Rating.hard).dueOn],
      [
        '2027-01-11',
        '2027-01-13',
        '2027-01-17',
        '2027-01-24',
        '2027-02-09',
        '2027-03-11',
      ],
    );
    expect(rate(at(3), Rating.hard).box, 3);
  });

  test('again drops two boxes, is due tomorrow and counts a lapse', () {
    expect(
      [
        for (final b in [5, 2, 1]) rate(at(b), Rating.again).box,
      ],
      [3, 1, 1],
    );
    final p = rate(at(5), Rating.again);
    expect((p.dueOn, p.lapses), ('2027-01-11', 1));
  });

  test('every rating records the review and the current text', () {
    final p = rate(at(2), Rating.good);
    expect((p.reviews, p.lastReviewedAt, p.verseHash), (3, now, 'new'));
  });

  test('the wait counts from the review day, not the old due date', () {
    final p = rate(at(1, due: '2026-11-01'), Rating.good);
    expect(p.dueOn, '2027-01-13');
  });

  test('practice after midnight still belongs to the evening before', () {
    final late = DateTime(2027, 1, 11, 0, 5);
    expect(
      introduceVerse(songId: 1, verseIndex: 0, hash: 'h', now: late).dueOn,
      '2027-01-11',
    );
    expect(rate(at(1), Rating.good, when: late).dueOn, '2027-01-13');
  });
}
