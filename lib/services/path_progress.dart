import '../providers/learning_provider.dart';

/// Where one song of the Learning path stands for this learner.
enum PathSongStatus { notBegun, learning, byHeart }

/// A song is by heart when the whole song is on the learning list and every
/// one of its verses has survived a week (box 4 or more), the same meaning
/// as "by heart" on the learning list. A half song or a paused song with
/// verses still to learn is not.
bool isByHeart(LearningEntry entry) =>
    entry.verseCount > 0 &&
    entry.chosen == entry.verseCount &&
    entry.known == entry.verseCount;

PathSongStatus songStatus(LearningEntry? entry) {
  if (entry == null) return PathSongStatus.notBegun;
  return isByHeart(entry) ? PathSongStatus.byHeart : PathSongStatus.learning;
}

/// How many songs of a group stand where.
class PathProgress {
  const PathProgress({
    required this.total,
    required this.byHeart,
    required this.learning,
  });

  final int total;
  final int byHeart;

  /// Begun but not yet by heart.
  final int learning;

  int get begun => byHeart + learning;
  bool get complete => total > 0 && byHeart == total;
}

/// Counts the songs [songIds], looking each up with [entryFor].
PathProgress levelProgress(
  List<int> songIds,
  LearningEntry? Function(int songId) entryFor,
) {
  var byHeart = 0;
  var learning = 0;
  for (final id in songIds) {
    switch (songStatus(entryFor(id))) {
      case PathSongStatus.byHeart:
        byHeart++;
      case PathSongStatus.learning:
        learning++;
      case PathSongStatus.notBegun:
        break;
    }
  }
  return PathProgress(
    total: songIds.length,
    byHeart: byHeart,
    learning: learning,
  );
}

/// The whole path, every level together. A song in two levels counts twice
/// only if the asset lists it twice (it does not).
PathProgress pathProgress(
  List<List<int>> levels,
  LearningEntry? Function(int songId) entryFor,
) => levelProgress([for (final level in levels) ...level], entryFor);
