import '../data/models/learning_models.dart';

/// What to do with a song's saved progress after its lyrics may have changed.
class ReconcileResult {
  const ReconcileResult(this.moves, this.corrected, this.hidden);

  /// Old verse index to new: the same text is now at another place.
  final Map<int, int> moves;

  /// The text at this index changed: keep the progress and show the verse
  /// again.
  final Set<int> corrected;

  /// No verse to show this against. Kept, never deleted.
  final Set<int> hidden;
}

/// Matches one song's [rows] with the fingerprints of its verses today. A row
/// moves only when there is exactly one place its text can be.
ReconcileResult reconcileVerses(
  List<VerseProgress> rows,
  List<String> currentHashes,
) {
  final changed = [
    for (final row in rows)
      if (row.verseIndex >= currentHashes.length ||
          currentHashes[row.verseIndex] != row.verseHash)
        row,
  ];

  bool unique(List<String> all, String hash) =>
      all.indexOf(hash) == all.lastIndexOf(hash) && all.contains(hash);
  final rowHashes = [for (final row in rows) row.verseHash];

  final moves = <int, int>{
    for (final row in changed)
      if (unique(currentHashes, row.verseHash) &&
          unique(rowHashes, row.verseHash))
        row.verseIndex: currentHashes.indexOf(row.verseHash),
  };

  // A row may not land on one that stays where it is. Cancelling a move makes
  // its row stay, so repeat until nothing changes.
  final occupied = {for (final row in rows) row.verseIndex};
  bool cancelled;
  do {
    final before = moves.length;
    moves.removeWhere(
      (_, to) => occupied.contains(to) && !moves.containsKey(to),
    );
    cancelled = moves.length != before;
  } while (cancelled);

  final corrected = <int>{};
  final hidden = <int>{};
  for (final row in changed) {
    if (moves.containsKey(row.verseIndex)) continue;
    (row.verseIndex < currentHashes.length ? corrected : hidden).add(
      row.verseIndex,
    );
  }
  return ReconcileResult(moves, corrected, hidden);
}
