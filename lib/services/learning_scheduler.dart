import 'dart:math';

import '../data/models/learning_models.dart';
import '../utils/local_date.dart';

/// How well the learner says they recalled a verse.
enum Rating { again, hard, good }

/// Days until the next review, for boxes 1 to 6.
const List<int> boxIntervalDays = [1, 3, 7, 14, 30, 60];

int intervalForBox(int box) => boxIntervalDays[box - 1];

/// A verse just learned: box 1, due tomorrow.
VerseProgress introduceVerse({
  required int songId,
  required int verseIndex,
  required String hash,
  required DateTime now,
}) => VerseProgress(
  songId: songId,
  verseIndex: verseIndex,
  verseHash: hash,
  box: firstBox,
  dueOn: addDays(learningDay(now), intervalForBox(firstBox)),
  introducedAt: now,
);

/// The verse after a review. The wait counts from today, however late the
/// review was. A slip drops two boxes rather than starting again.
VerseProgress applyRating(
  VerseProgress progress,
  Rating rating, {
  required DateTime now,
  required String currentHash,
}) {
  final box = switch (rating) {
    Rating.good => min(progress.box + 1, lastBox),
    Rating.hard => progress.box,
    Rating.again => max(progress.box - 2, firstBox),
  };
  final wait = switch (rating) {
    Rating.good => intervalForBox(box),
    // Recalled, so the wait is never shorter than the one it just lasted.
    Rating.hard => intervalForBox(box),
    Rating.again => 1,
  };
  return progress.copyWith(
    box: box,
    dueOn: addDays(learningDay(now), wait),
    lastReviewedAt: now,
    reviews: progress.reviews + 1,
    lapses: progress.lapses + (rating == Rating.again ? 1 : 0),
    verseHash: currentHash,
  );
}

/// The box a verse must reach before its song can be recited whole, and the
/// most a verse can keep after being stumbled on in a recitation.
const int reciteBox = 3;

/// The song after a recitation. Only Got it passes, and a pass is never
/// taken back.
SongRecitation applyRecitation(
  SongRecitation? current,
  Rating rating, {
  required int songId,
  required DateTime now,
}) {
  final from = current?.box ?? reciteBox;
  final box = switch (rating) {
    Rating.good => min(from + 1, lastBox),
    Rating.hard => from,
    Rating.again => max(from - 2, firstBox),
  };
  final today = learningDay(now);
  return SongRecitation(
    songId: songId,
    box: box,
    dueOn: addDays(today, rating == Rating.again ? 1 : intervalForBox(box)),
    passedOn: current?.passedOn ?? (rating == Rating.good ? today : null),
    lastReviewedAt: now,
    reviews: (current?.reviews ?? 0) + 1,
    lapses: (current?.lapses ?? 0) + (rating == Rating.again ? 1 : 0),
  );
}

/// A verse stumbled on in a recitation: practised on its own again from
/// tomorrow.
VerseProgress slipVerse(
  VerseProgress progress, {
  required DateTime now,
  required String currentHash,
}) => progress.copyWith(
  box: min(max(progress.box - 2, firstBox), reciteBox),
  dueOn: addDays(learningDay(now), 1),
  lastReviewedAt: now,
  reviews: progress.reviews + 1,
  lapses: progress.lapses + 1,
  verseHash: currentHash,
);

/// A rating given while practising freely, or null to save nothing. A verse
/// that was due ([isDue]) has its review, as in the daily session. Any other
/// verse is never pushed later: only Again changes it, by bringing it back
/// tomorrow. A verse kept up by reciting its song ([covered]) is then asked
/// on its own again.
VerseProgress? applyPractice(
  VerseProgress progress,
  Rating rating, {
  required bool isDue,
  required bool covered,
  required DateTime now,
  required String currentHash,
}) {
  if (isDue) {
    return applyRating(progress, rating, now: now, currentHash: currentHash);
  }
  if (rating != Rating.again) return null;
  final tomorrow = addDays(learningDay(now), 1);
  return progress.copyWith(
    box: covered ? min(progress.box, reciteBox) : progress.box,
    dueOn: !covered && progress.dueOn.compareTo(tomorrow) < 0
        ? progress.dueOn
        : tomorrow,
    lastReviewedAt: now,
    verseHash: currentHash,
  );
}
