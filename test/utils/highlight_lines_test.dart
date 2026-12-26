import 'package:flutter_test/flutter_test.dart';
import 'package:thiruppugazh/data/models/highlight_model.dart';
import 'package:thiruppugazh/utils/highlight_lines.dart';

void main() {
  Highlight mark(int line, String text) => Highlight(
    songId: 1,
    verseIndex: line,
    textContent: text,
    createdAt: DateTime(2027),
  );

  test('a line that moved is found by its text', () {
    expect(highlightLine(mark(4, 'b'), ['a', 'b ', 'c'], const []), 1);
  });

  test('of repeated lines, the nearest is taken', () {
    expect(highlightLine(mark(3, 'a'), ['a', 'b', 'c', 'a'], const []), 3);
    expect(highlightLine(mark(0, 'a'), ['a', 'b', 'c', 'a'], const []), 0);
  });

  test('a mark made in the other language is found there', () {
    expect(highlightLine(mark(4, 'two'), ['அ', 'ஆ'], ['one', 'two']), 1);
  });

  test('text found nowhere keeps its line number', () {
    expect(highlightLine(mark(1, 'gone'), ['a', 'b'], ['c', 'd']), 1);
  });
}
