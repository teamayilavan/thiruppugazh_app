import '../providers/learning_provider.dart';

/// Where one song of the Learning path stands for this learner.
enum PathSongStatus { notBegun, learning, byHeart }

/// A song is by heart once the whole song has been held by heart (see
/// [LearningEntry.isByHeart]), even if a verse has slipped since or the song
/// was removed: [learned] is the set kept by the learning provider.
PathSongStatus songStatus(LearningEntry? entry, {bool learned = false}) {
  if (learned || (entry?.isByHeart ?? false)) return PathSongStatus.byHeart;
  return entry == null ? PathSongStatus.notBegun : PathSongStatus.learning;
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
  LearningEntry? Function(int songId) entryFor, [
  Set<int> learned = const {},
]) {
  var byHeart = 0;
  var learning = 0;
  for (final id in songIds) {
    switch (songStatus(entryFor(id), learned: learned.contains(id))) {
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

/// The next song to begin: in the level the learner is working in (the one
/// holding the song they added most recently that is not yet by heart), else
/// the first level with a song not begun. Songs already on the learning list,
/// paused ones too, are never offered. Null when every song is begun.
({int level, int songId})? nextStep(
  List<List<int>> levels,
  LearningEntry? Function(int songId) entryFor,
  Set<int> learned,
) {
  var start = 0;
  DateTime? latest;
  for (var l = 0; l < levels.length; l++) {
    for (final id in levels[l]) {
      final entry = entryFor(id);
      if (entry == null || learned.contains(id) || entry.isByHeart) continue;
      final added = entry.learning.addedAt;
      if (latest == null || added.isAfter(latest)) {
        latest = added;
        start = l;
      }
    }
  }
  for (var l = start; l < levels.length; l++) {
    for (final id in levels[l]) {
      if (entryFor(id) == null && !learned.contains(id)) {
        return (level: l + 1, songId: id);
      }
    }
  }
  // Nothing ahead: look back at what was skipped.
  for (var l = 0; l < start; l++) {
    for (final id in levels[l]) {
      if (entryFor(id) == null && !learned.contains(id)) {
        return (level: l + 1, songId: id);
      }
    }
  }
  return null;
}

/// Where the path carries on: the song added most recently that still has
/// verses to start, else the next one not begun.
({int level, int songId})? continueStep(
  List<List<int>> levels,
  LearningEntry? Function(int songId) entryFor,
  Set<int> learned,
) {
  ({int level, int songId})? current;
  DateTime? latest;
  for (var l = 0; l < levels.length; l++) {
    for (final id in levels[l]) {
      final entry = entryFor(id);
      if (entry == null || entry.learning.paused || learned.contains(id)) {
        continue;
      }
      if (entry.started >= entry.chosen) continue;
      final added = entry.learning.addedAt;
      if (latest == null || added.isAfter(latest)) {
        latest = added;
        current = (level: l + 1, songId: id);
      }
    }
  }
  return current ?? nextStep(levels, entryFor, learned);
}

/// The numbers (from 1) of the levels whose songs were not all by heart in
/// [before] and are in [after].
List<int> levelsCompletedBetween(
  List<List<int>> levels,
  Set<int> before,
  Set<int> after,
) => [
  for (var l = 0; l < levels.length; l++)
    if (levels[l].isNotEmpty &&
        levels[l].every(after.contains) &&
        !levels[l].every(before.contains))
      l + 1,
];

/// The whole path, every level together. A song in two levels counts twice
/// only if the asset lists it twice (it does not).
PathProgress pathProgress(
  List<List<int>> levels,
  LearningEntry? Function(int songId) entryFor, [
  Set<int> learned = const {},
]) => levelProgress([for (final level in levels) ...level], entryFor, learned);
