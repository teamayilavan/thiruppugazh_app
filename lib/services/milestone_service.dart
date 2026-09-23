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

  /// Stable identity, and the exact string persisted as `milestones.key`.
  final String key;
  final MilestoneType type;

  /// Set only for [MilestoneType.corpusCount] events.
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
