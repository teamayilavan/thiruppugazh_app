/// Pure, dependency-free milestone-detection logic (T6). No DB access, no
/// widget/localization dependency -- given a before/after snapshot of the
/// devotee's progress, this decides which (if any) milestones were just
/// crossed. Mirrors the `daily_selection_service.dart` pattern: fully
/// unit-testable, deterministic, no I/O.
///
/// ## Milestone key format
///
/// Every milestone is identified by a stable, predictable string key,
/// persisted as the primary key of the `milestones` table
/// (`DatabaseHelper.recordMilestoneIfNew` / `hasMilestone`). Two shapes
/// exist today; **Task 7's day-48 mandalam ceremony must follow the same
/// scheme** for its own key so the whole `milestones` table stays
/// consistent:
///
///   - Corpus-wide completion count: `'songs_<count>'`, e.g. `'songs_108'`,
///     one per threshold in [AppConstants.milestoneCounts].
///   - Arupadai Veedu abode completion: `'arupadai_<romanizedName>'`, e.g.
///     `'arupadai_pazhani'` -- built from [ArupadaiAbode.romanizedName]
///     verbatim (see [milestoneKeyForAbode]) so there is no separate
///     slugification step to keep in sync with `arupadai.dart`.
///   - Mandalam (T7): `'mandalam_<n>'`, 1-based, e.g. `'mandalam_1'` for the
///     first 48 distinct practice days ever, `'mandalam_2'` for 96, and so
///     on -- see [detectMandalamMilestones]. This is a *day* count
///     (`DatabaseHelper.getTotalPracticeDays()`), not the corpus-wide
///     `'songs_48'` completion count above -- both legitimately use
///     மண்டலம் framing, but they are independent thresholds over
///     independent numbers, and their copy must read distinctly (see
///     `mandalamCompleteTitle`/`Body` vs `milestoneSongs48Title`/`Body` in
///     the ARB files).
library;

import '../constants/app_constants.dart';
import '../constants/arupadai.dart';

/// What kind of milestone [MilestoneEvent] describes.
enum MilestoneType {
  /// Crossed one of [AppConstants.milestoneCounts] corpus-wide completed
  /// songs.
  corpusCount,

  /// Completed every song in one of the six [Arupadai.abodes].
  arupadaiAbode,

  /// Reached a multiple of [AppConstants.mandalamDays] distinct practice
  /// days ever (T7) -- a day count, not a completed-song count.
  mandalam,
}

/// One newly-crossed milestone: what to persist (`key`) and enough
/// context to render its acknowledgment sheet without re-deriving
/// anything.
class MilestoneEvent {
  MilestoneEvent.corpusCount(this.count)
    : type = MilestoneType.corpusCount,
      abode = null,
      key = 'songs_$count';

  MilestoneEvent.arupadaiAbode(ArupadaiAbode abode)
    : type = MilestoneType.arupadaiAbode,
      count = null,
      abode = abode,
      key = 'arupadai_${abode.romanizedName}';

  /// [number] is the 1-based mandalam number (1 for the first 48 practice
  /// days, 2 for 96, ...) -- reuses [count] rather than adding a dedicated
  /// field, since it plays the same "which threshold" role
  /// [MilestoneType.corpusCount] events use it for.
  MilestoneEvent.mandalam(int number)
    : type = MilestoneType.mandalam,
      count = number,
      abode = null,
      key = 'mandalam_$number';

  /// Stable identity, and the exact string persisted as `milestones.key`.
  final String key;
  final MilestoneType type;

  /// The corpus-count threshold for [MilestoneType.corpusCount] events, or
  /// the 1-based mandalam number for [MilestoneType.mandalam] events. Set
  /// only for those two types; `null` for [MilestoneType.arupadaiAbode].
  final int? count;

  /// Set only for [MilestoneType.arupadaiAbode] events.
  final ArupadaiAbode? abode;

  @override
  String toString() => 'MilestoneEvent($key)';

  @override
  bool operator ==(Object other) => other is MilestoneEvent && other.key == key;

  @override
  int get hashCode => key.hashCode;
}

/// The `milestones.key` for a corpus-wide count threshold. Kept as a
/// standalone function (rather than only via [MilestoneEvent.corpusCount])
/// so callers checking `DatabaseHelper.hasMilestone` don't need to build a
/// throwaway event just to get the key string.
String milestoneKeyForCount(int count) => 'songs_$count';

/// The `milestones.key` for an abode-completion milestone.
String milestoneKeyForAbode(ArupadaiAbode abode) =>
    'arupadai_${abode.romanizedName}';

/// The `milestones.key` for a mandalam milestone ([number] is 1-based).
String milestoneKeyForMandalam(int number) => 'mandalam_$number';

/// Corpus-wide count milestones newly crossed going from
/// [previousCompletedCount] to [newCompletedCount]. Naturally idempotent:
/// calling this again with the same (now-current) count as both arguments
/// crosses nothing, since every threshold check is a strict "was below,
/// now at or above" comparison -- a milestone already reflected in
/// [previousCompletedCount] never re-fires.
///
/// A single completion can only ever move the corpus count up by one, so
/// in practice this returns at most one event -- but it's written to
/// handle a larger jump (e.g. a restored backup) crossing several
/// thresholds at once, returned in ascending order.
List<MilestoneEvent> detectCorpusMilestones({
  required int previousCompletedCount,
  required int newCompletedCount,
}) {
  final events = <MilestoneEvent>[];
  for (final threshold in AppConstants.milestoneCounts) {
    if (previousCompletedCount < threshold && newCompletedCount >= threshold) {
      events.add(MilestoneEvent.corpusCount(threshold));
    }
  }
  return events;
}

/// Arupadai Veedu abode-completion milestones newly crossed, comparing
/// per-abode completed-song counts before/after (each map keyed by
/// [ArupadaiAbode.tamilName], the same shape `DatabaseHelper
/// .getArupadaiProgress()` returns). Idempotent for the same reason as
/// [detectCorpusMilestones]: only a before-below/after-at-or-above
/// transition fires.
List<MilestoneEvent> detectArupadaiMilestones({
  required Map<String, int> previousProgress,
  required Map<String, int> newProgress,
}) {
  final events = <MilestoneEvent>[];
  for (final abode in Arupadai.abodes) {
    if (abode.songCount <= 0) continue;
    final before = previousProgress[abode.tamilName] ?? 0;
    final after = newProgress[abode.tamilName] ?? 0;
    if (before < abode.songCount && after >= abode.songCount) {
      events.add(MilestoneEvent.arupadaiAbode(abode));
    }
  }
  return events;
}

/// Mandalam milestones newly crossed going from [previousTotalDays] to
/// [newTotalDays] -- the permanent, never-reset count of distinct calendar
/// days that have ever had at least one recorded dwell
/// (`DatabaseHelper.getTotalPracticeDays()`), *not* a completed-song count
/// and *not* a consecutive streak. Same before-below/after-at-or-above
/// crossing shape as [detectCorpusMilestones], generalized to every
/// multiple of [AppConstants.mandalamDays] (48, 96, 144, ...) so a second
/// mandalam is detected the same way without new code, and a large jump
/// (e.g. a restored backup) can cross several at once, returned in
/// ascending order -- in ordinary single-day-at-a-time use this returns at
/// most one event, exactly like [detectCorpusMilestones].
List<MilestoneEvent> detectMandalamMilestones({
  required int previousTotalDays,
  required int newTotalDays,
}) {
  final events = <MilestoneEvent>[];
  final highestPossible = newTotalDays ~/ AppConstants.mandalamDays;
  for (var number = 1; number <= highestPossible; number++) {
    final threshold = number * AppConstants.mandalamDays;
    if (previousTotalDays < threshold && newTotalDays >= threshold) {
      events.add(MilestoneEvent.mandalam(number));
    }
  }
  return events;
}
