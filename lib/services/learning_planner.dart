import 'dart:math';

import '../data/models/learning_models.dart';
import '../utils/local_date.dart';
import 'learning_scheduler.dart';

/// One song on the learning list with everything needed to plan it.
class LearningSongState {
  const LearningSongState({
    required this.song,
    required this.verseHashes,
    required this.progress,
    this.corrected = const {},
    this.recitation,
  });

  final LearningSong song;

  /// One fingerprint per verse of the song today.
  final List<String> verseHashes;
  final List<VerseProgress> progress;

  /// Verses whose text changed since they were last practised.
  final Set<int> corrected;

  /// The learner's recitations of the whole song, or null before the first.
  final SongRecitation? recitation;

  /// The chosen verses are all of the song's.
  bool get isWholeSong =>
      verseHashes.isNotEmpty &&
      firstVerse == 0 &&
      lastVerse == verseHashes.length - 1;

  /// Recited correctly once: its solid verses are no longer asked one by one.
  bool get isRecited => isWholeSong && recitation?.passedOn != null;

  /// The verse is kept up by reciting the song.
  bool covers(VerseProgress row) =>
      isRecited && row.box > reciteBox && !corrected.contains(row.verseIndex);

  /// Whether the whole song can be asked for: every verse started and, until
  /// it has been passed once, solid enough.
  bool get canRecite {
    if (!isWholeSong || corrected.isNotEmpty) return false;
    final rows = [
      for (final p in progress)
        if (includes(p.verseIndex)) p,
    ];
    return rows.length == verseHashes.length &&
        (isRecited || rows.every((p) => p.box >= reciteBox));
  }

  int get firstVerse => song.firstVerse;

  /// The last verse in the chosen range, never past the end of the song.
  int get lastVerse =>
      min(song.lastVerse ?? verseHashes.length - 1, verseHashes.length - 1);

  bool includes(int verse) => verse >= firstVerse && verse <= lastVerse;
}

enum CardKind {
  review,
  corrected,
  newVerse,

  /// The whole song from memory; its card has no verse (-1).
  recite,
}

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
    required this.newWaitsForHard,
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

  /// A song with verses still to start is waiting for a hard one to settle.
  final bool newWaitsForHard;
  final int estimatedMinutes;

  /// The next day something comes due after today, and how many verses.
  final String? nextDueOn;
  final int nextDueCount;
}

const double _minutesPerReview = 0.5;
const double _minutesPerNewVerse = 2.5;
const double _minutesPerRecital = 2;

/// Sorts a whole-song card after its own song's verses.
const int _recitalVerse = 1 << 30;

/// Something due: a verse, or (with no [row]) the whole song.
typedef _Due = ({
  LearningSongState state,
  VerseProgress? row,
  String on,
  int box,
});

/// Today's session: the reviews that are due, then any new verses.
/// [doneThisSession] holds `songId:verseIndex` (and `songId:song` for a
/// recitation) keys already answered, for "revise more".
SessionPlan planSession({
  required List<LearningSongState> songs,
  required DateTime now,
  required int newPerDay,
  required int introducedToday,
  int reviewCap = 10,
  int backlogLimit = 20,
  Set<String> doneThisSession = const {},
}) {
  final today = learningDay(now);
  final active = [
    for (final s in songs)
      if (!s.song.paused) s,
  ]..sort((a, b) => a.song.addedAt.compareTo(b.song.addedAt));

  final due = <_Due>[];
  final later = <String>[];
  for (final state in active) {
    for (final row in state.progress) {
      if (!state.includes(row.verseIndex) || state.covers(row)) continue;
      final corrected = state.corrected.contains(row.verseIndex);
      if (corrected || row.dueOn.compareTo(today) <= 0) {
        if (doneThisSession.contains('${row.songId}:${row.verseIndex}')) {
          continue;
        }
        // A corrected verse is due today even if its date is later.
        final on = row.dueOn.compareTo(today) > 0 ? today : row.dueOn;
        due.add((state: state, row: row, on: on, box: row.box));
      } else {
        later.add(row.dueOn);
      }
    }
    if (!state.canRecite) continue;
    final recitation = state.recitation;
    final on = recitation?.dueOn ?? today;
    if (on.compareTo(today) > 0) {
      later.add(on);
    } else if (!doneThisSession.contains('${state.song.songId}:song')) {
      due.add((
        state: state,
        row: null,
        on: on,
        box: recitation?.box ?? reciteBox,
      ));
    }
  }

  // Oldest first, then the weakest; the chosen ones are then recited in song
  // and verse order.
  int verseOf(_Due d) => d.row?.verseIndex ?? _recitalVerse;
  due.sort((a, b) {
    var order = a.on.compareTo(b.on);
    if (order == 0) order = a.box.compareTo(b.box);
    if (order == 0) {
      order = a.state.song.addedAt.compareTo(b.state.song.addedAt);
    }
    if (order == 0) order = verseOf(a).compareTo(verseOf(b));
    return order;
  });
  final chosen = due.take(reviewCap).toList();
  final songOrder = <int>[];
  for (final d in chosen) {
    if (!songOrder.contains(d.state.song.songId)) {
      songOrder.add(d.state.song.songId);
    }
  }
  chosen.sort((a, b) {
    final order = songOrder
        .indexOf(a.state.song.songId)
        .compareTo(songOrder.indexOf(b.state.song.songId));
    return order != 0 ? order : verseOf(a).compareTo(verseOf(b));
  });

  final cards = [
    for (final d in chosen)
      d.row == null
          ? PlannedCard(d.state.song.songId, -1, CardKind.recite)
          : PlannedCard(
              d.state.song.songId,
              d.row!.verseIndex,
              d.state.corrected.contains(d.row!.verseIndex)
                  ? CardKind.corrected
                  : CardKind.review,
            ),
  ];
  final reviews = cards.length;
  final recitals = chosen.where((d) => d.row == null).length;

  final heldBack = due.length > backlogLimit;
  var room = heldBack ? 0 : max(newPerDay - introducedToday, 0);
  var waitsForHard = false;
  for (final state in active) {
    if (room == 0) break;
    // A verse that has been reviewed and is still in the first box needs to
    // settle before its song gets more.
    final shaky = state.progress.any(
      (p) => state.includes(p.verseIndex) && p.box == firstBox && p.reviews > 0,
    );
    final started = {for (final p in state.progress) p.verseIndex};
    if (shaky) {
      for (var v = state.firstVerse; v <= state.lastVerse; v++) {
        if (!started.contains(v)) waitsForHard = true;
      }
      continue;
    }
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
    newWaitsForHard: waitsForHard && newOffered == 0,
    estimatedMinutes:
        ((reviews - recitals) * _minutesPerReview +
                recitals * _minutesPerRecital +
                newOffered * _minutesPerNewVerse)
            .ceil(),
    nextDueOn: next,
    nextDueCount: later.where((d) => d == next).length,
  );
}

/// What to go over when the learner chooses to practise.
enum PracticeMode {
  /// The verses not yet started.
  newVerses,

  /// Every verse in turn, learning any not yet started.
  verses,

  /// From the title alone.
  wholeSong,
}

/// Cards for verses [first] to [last] of one song. Nothing is held back: not
/// by due dates, the daily limit, a backlog or a paused song. [only] keeps
/// just those verses, for going over the ones missed.
List<PlannedCard> planPractice(
  LearningSongState state, {
  required int first,
  required int last,
  required PracticeMode mode,
  Set<int>? only,
}) {
  final id = state.song.songId;
  final end = min(last, state.verseHashes.length - 1);
  final started = {for (final p in state.progress) p.verseIndex};
  final range = [for (var v = first; v <= end; v++) v];
  if (mode == PracticeMode.wholeSong) {
    return range.isNotEmpty && range.every(started.contains)
        ? [PlannedCard(id, -1, CardKind.recite)]
        : const [];
  }
  return [
    for (final v in range)
      if ((only == null || only.contains(v)) &&
          (mode == PracticeMode.verses || !started.contains(v)))
        PlannedCard(
          id,
          v,
          !started.contains(v)
              ? CardKind.newVerse
              : state.corrected.contains(v)
              ? CardKind.corrected
              : CardKind.review,
        ),
  ];
}
