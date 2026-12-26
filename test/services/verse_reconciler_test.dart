import 'package:flutter_test/flutter_test.dart';
import 'package:thiruppugazh/data/models/learning_models.dart';
import 'package:thiruppugazh/services/verse_reconciler.dart';

void main() {
  VerseProgress row(int index, String hash) => VerseProgress(
    songId: 1,
    verseIndex: index,
    verseHash: hash,
    box: 2,
    dueOn: '2027-01-10',
    introducedAt: DateTime(2027, 1, 1),
  );

  final rows = [row(0, 'a'), row(1, 'b'), row(2, 'c')];

  test('unchanged text changes nothing', () {
    final r = reconcileVerses(rows, ['a', 'b', 'c']);
    expect(r.moves, isEmpty);
    expect(r.corrected, isEmpty);
    expect(r.hidden, isEmpty);
  });

  test('a fixed verse is marked corrected', () {
    expect(reconcileVerses(rows, ['a', 'B', 'c']).corrected, {1});
  });

  test('a verse inserted at the top moves every row down', () {
    final r = reconcileVerses(rows, ['new', 'a', 'b', 'c']);
    expect(r.moves, {0: 1, 1: 2, 2: 3});
    expect(r.corrected, isEmpty);
  });

  test('a repeated verse is never moved', () {
    final r = reconcileVerses([row(0, 'a')], ['x', 'a', 'a']);
    expect(r.moves, isEmpty);
    expect(r.corrected, {0});
  });

  test('two rows with the same text are never moved', () {
    final r = reconcileVerses([row(0, 'a'), row(1, 'a')], ['x', 'y', 'a']);
    expect(r.moves, isEmpty);
    expect(r.corrected, {0, 1});
  });

  test('never moves onto a row that stays', () {
    final r = reconcileVerses([row(0, 'b'), row(1, 'b2')], ['x', 'b']);
    expect(r.moves, isEmpty);
    expect(r.corrected, {0, 1});
  });

  test('a row past the end with no match is hidden, not lost', () {
    final r = reconcileVerses(rows, ['a', 'b']);
    expect(r.hidden, {2});
    expect(r.corrected, isEmpty);
  });
}
