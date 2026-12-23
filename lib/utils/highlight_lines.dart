import '../data/models/highlight_model.dart';

/// The line of [shown] that [highlight] marks.
///
/// Its saved text decides, because a correction to the lyrics can move the
/// line: the nearest line with that text, in the lyrics [shown] or else in the
/// song's lyrics in the [other] language. The saved line number is used only
/// when the text is in neither.
int highlightLine(
  Highlight highlight,
  List<String> shown,
  List<String> other,
) =>
    _nearest(highlight, shown) ??
    _nearest(highlight, other) ??
    highlight.verseIndex;

int? _nearest(Highlight highlight, List<String> lines) {
  final text = highlight.textContent.trim();
  int distance(int i) => (i - highlight.verseIndex).abs();
  int? best;
  for (var i = 0; i < lines.length; i++) {
    if (lines[i].trim() != text) continue;
    if (best == null || distance(i) < distance(best)) best = i;
  }
  return best;
}
