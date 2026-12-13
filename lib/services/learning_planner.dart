import 'dart:math';

import '../data/models/learning_models.dart';
import '../utils/local_date.dart';

/// One song on the learning list with everything needed to plan it.
class LearningSongState {
  const LearningSongState({
    required this.song,
    required this.verseHashes,
    required this.progress,
    this.corrected = const {},
  });

  final LearningSong song;

  /// One fingerprint per verse of the song today.
  final List<String> verseHashes;
  final List<VerseProgress> progress;

  /// Verses whose text changed since they were last practised.
  final Set<int> corrected;

  int get firstVerse => song.firstVerse;

  /// The last verse in the chosen range, never past the end of the song.
  int get lastVerse =>
      min(song.lastVerse ?? verseHashes.length - 1, verseHashes.length - 1);

  bool includes(int verse) => verse >= firstVerse && verse <= lastVerse;
}

enum CardKind { review, corrected, newVerse }

class PlannedCard {
  const PlannedCard(this.songId, this.verseIndex, this.kind);

  final int songId;
  final int verseIndex;
  final CardKind kind;
}

class SessionPlan {
  const SessionPlan({
    required this.cards,
    required this.dueTotal,
    required this.newOffered,
    required this.newHeldBack,
    required this.estimatedMinutes,
    required this.nextDueOn,
    required this.nextDueCount,
  });

  final List<PlannedCard> cards;

  /// All verses due today, before the session limit.
  final int dueTotal;
  final int newOffered;

  /// Too many are due, so no new verses are offered.
  final bool newHeldBack;
  final int estimatedMinutes;

  /// The next day something comes due after today, and how many verses.
  final String? nextDueOn;
  final int nextDueCount;
}

const double _minutesPerReview = 0.5;
const double _minutesPerNewVerse = 2.5;

typedef _Due = ({LearningSongState state, VerseProgress row, String on});

/// Today's session: the reviews that are due, then any new verses.
/// [doneThisSession] holds `songId:verseIndex` keys already answered, for
/// "revise more".
SessionPlan planSession({
  required List<LearningSongState> songs,
  required DateTime now,
  required int newPerDay,
  required int introducedToday,
  int reviewCap = 10,
  int backlogLimit = 20,
  Set<String> doneThisSession = const {},
}) {
  final today = dateKey(now);
  final active = [
    for (final s in songs)
      if (!s.song.paused) s,
  ]..sort((a, b) => a.song.addedAt.compareTo(b.song.addedAt));

  final due = <_Due>[];
  final later = <String>[];
  for (final state in active) {
    for (final row in state.progress) {
      if (!state.includes(row.verseIndex)) continue;
      final corrected = state.corrected.contains(row.verseIndex);
      if (corrected || row.dueOn.compareTo(today) <= 0) {
        if (doneThisSession.contains('${row.songId}:${row.verseIndex}')) {
          continue;
        }
        // A corrected verse is due today even if its date is later.
        final on = row.dueOn.compareTo(today) > 0 ? today : row.dueOn;
        due.add((state: state, row: row, on: on));
      } else {
        later.add(row.dueOn);
      }
    }
  }

  // Oldest first, then the weakest; the chosen ones are then recited in song
  // and verse order.
  due.sort((a, b) {
    var order = a.on.compareTo(b.on);
    if (order == 0) order = a.row.box.compareTo(b.row.box);
    if (order == 0) {
      order = a.state.song.addedAt.compareTo(b.state.song.addedAt);
    }
    if (order == 0) order = a.row.verseIndex.compareTo(b.row.verseIndex);
    return order;
  });
  final chosen = due.take(reviewCap).toList();
  final songOrder = <int>[];
  for (final d in chosen) {
    if (!songOrder.contains(d.row.songId)) {
      songOrder.add(d.row.songId);
    }
  }
  chosen.sort((a, b) {
    final order = songOrder
        .indexOf(a.row.songId)
        .compareTo(songOrder.indexOf(b.row.songId));
    return order != 0 ? order : a.row.verseIndex.compareTo(b.row.verseIndex);
  });

  final cards = [
    for (final d in chosen)
      PlannedCard(
        d.row.songId,
        d.row.verseIndex,
        d.state.corrected.contains(d.row.verseIndex)
            ? CardKind.corrected
            : CardKind.review,
      ),
  ];
  final reviews = cards.length;

  final heldBack = due.length > backlogLimit;
  var room = heldBack ? 0 : max(newPerDay - introducedToday, 0);
  for (final state in active) {
    if (room == 0) break;
    // A verse that has been reviewed and is still in the first box needs to
    // settle before its song gets more.
    final shaky = state.progress.any(
      (p) => state.includes(p.verseIndex) && p.box == firstBox && p.reviews > 0,
    );
    if (shaky) continue;
    final started = {for (final p in state.progress) p.verseIndex};
    for (var v = state.firstVerse; v <= state.lastVerse && room > 0; v++) {
      if (started.contains(v)) continue;
      cards.add(PlannedCard(state.song.songId, v, CardKind.newVerse));
      room--;
    }
  }
  final newOffered = cards.length - reviews;

  later.sort();
  final next = later.isEmpty ? null : later.first;
  return SessionPlan(
    cards: cards,
    dueTotal: due.length,
    newOffered: newOffered,
    newHeldBack: heldBack,
    estimatedMinutes:
        (reviews * _minutesPerReview + newOffered * _minutesPerNewVerse).ceil(),
    nextDueOn: next,
    nextDueCount: later.where((d) => d == next).length,
  );
}
