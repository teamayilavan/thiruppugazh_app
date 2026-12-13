import 'dart:math';

import '../data/models/learning_models.dart';
import '../utils/local_date.dart';

/// How well the learner says they recalled a verse.
enum Rating { again, hard, good }

/// Days until the next review, for boxes 1 to 6.
const List<int> boxIntervalDays = [1, 3, 7, 14, 30, 60];

int intervalForBox(int box) => boxIntervalDays[box - 1];

int hardIntervalForBox(int box) => (intervalForBox(box) + 1) ~/ 2;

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
  dueOn: addDays(dateKey(now), intervalForBox(firstBox)),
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
    Rating.hard => hardIntervalForBox(box),
    Rating.again => 1,
  };
  return progress.copyWith(
    box: box,
    dueOn: addDays(dateKey(now), wait),
    lastReviewedAt: now,
    reviews: progress.reviews + 1,
    lapses: progress.lapses + (rating == Rating.again ? 1 : 0),
    verseHash: currentHash,
  );
}
