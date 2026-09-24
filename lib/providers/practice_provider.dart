import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/app_constants.dart';
import '../data/database/database_helper.dart';
import '../services/daily_selection_service.dart';
import '../services/milestone_service.dart';

/// Cached practice-progress numbers for the home screen and daily card.
/// Loads once on construction and after every write; the home screen reads
/// [completedCount] / [totalDays] / [continuity] / [todayComplete] on every
/// build and must never trigger a `reading_log` scan per frame.
class PracticeProvider with ChangeNotifier {
  final DatabaseHelper _db;

  int _completedCount = 0;
  int _totalDays = 0;
  int _continuity = 0;
  bool _todayComplete = false;

  int get completedCount => _completedCount;
  int get totalDays => _totalDays;
  int get continuity => _continuity;
  bool get todayComplete => _todayComplete;

  /// Milestones newly crossed by the most recent [recordCompletion] call
  /// that haven't been shown yet, oldest-first. A screen that can show a
  /// modal (e.g. `MainWrapper`, which stays mounted for the whole app
  /// session -- see its notification-lifecycle handling for the same
  /// pattern) watches this provider, shows [pendingMilestones].first when
  /// non-empty, then calls [consumePendingMilestone] to move on to the
  /// next one. Never repopulated from historical data on startup: a
  /// milestone already in the `milestones` table (checked via
  /// `DatabaseHelper.recordMilestoneIfNew`'s return value) never lands
  /// here again, even across app restarts.
  List<MilestoneEvent> get pendingMilestones =>
      List.unmodifiable(_pendingMilestones);
  final List<MilestoneEvent> _pendingMilestones = [];

  /// Removes and returns the oldest pending milestone (or `null` if none),
  /// notifying listeners so the next one (if any) is picked up on the next
  /// rebuild. Call this only after the caller has actually shown (or
  /// otherwise permanently handled) [pendingMilestones].first -- there is
  /// no un-consume.
  MilestoneEvent? consumePendingMilestone() {
    if (_pendingMilestones.isEmpty) return null;
    final event = _pendingMilestones.removeAt(0);
    notifyListeners();
    return event;
  }

  /// Resolves once the constructor's initial [refresh] completes. Exists
  /// so callers (tests especially) can join that exact load instead of
  /// triggering a second, concurrent one -- awaiting a fresh [refresh]
  /// call right after construction doesn't cancel the constructor's own
  /// fire-and-forget one, which can then still be in flight later.
  late final Future<void> ready;

  PracticeProvider({DatabaseHelper? databaseHelper})
    : _db = databaseHelper ?? DatabaseHelper() {
    ready = refresh();
  }

  Future<void> refresh() async {
    _completedCount = await _db.getCompletedSongCount();
    _totalDays = await _db.getTotalPracticeDays();
    _continuity = await _db.getCurrentContinuity();
    _todayComplete = await _db.isDayComplete(_today());
    notifyListeners();
  }

  Future<void> recordCompletion(
    int songId,
    int dwellSeconds,
    bool completed,
  ) async {
    // Snapshot "before" state ahead of the write -- milestone detection
    // (T6/T7) needs a before/after pair, and every count must be read
    // before recordDwell changes it. Read fresh from the database, never
    // from this provider's cached fields: the cache can go stale behind
    // the DB's back (e.g. `BackupService` restoring years of history
    // mid-session), and a stale "before" would re-announce all of that
    // older progress as milestones achieved today.
    //
    // Days kept are always snapshotted, since mandalam detection runs on
    // every call (see below). The song-count and abode snapshots are
    // skipped when this call isn't a completion: an in-progress dwell
    // flush can't cross a corpus or abode milestone, and a song can only
    // be un-completed by restoring an older backup, never by this
    // provider, so there's nothing for that path to detect either way.
    final previousTotalDays = await _db.getTotalPracticeDays();
    final previousCompletedCount = completed
        ? await _db.getCompletedSongCount()
        : null;
    final previousArupadaiProgress = completed
        ? await _db.getArupadaiProgress()
        : null;

    await _db.recordDwell(songId, _today(), dwellSeconds, completed);
    await refresh();

    // Mandalam (T7) detection runs regardless of `completed`: a partial,
    // uncompleted dwell still creates/updates today's `practice_days` row
    // (see `recordDwell`'s doc comment), so the 48th distinct practice day
    // can be reached on a call that never completes a song. Gating this on
    // `completed` -- like the corpus/abode detection just below, which
    // legitimately can't cross without a completion -- would silently miss
    // that day.
    await _detectAndRecordMandalamMilestones(previousTotalDays);

    if (!completed) return;
    await _detectAndRecordMilestones(
      previousCompletedCount!,
      previousArupadaiProgress!,
    );
  }

  /// Persists every newly-crossed milestone via
  /// `DatabaseHelper.recordMilestoneIfNew` and queues it for the UI, but
  /// only for the ones that call actually inserted -- its `false` return
  /// (already recorded) covers both "genuinely already seen" and "another
  /// concurrent recordCompletion call for the same completion already
  /// claimed it", so a milestone is queued at most once no matter how many
  /// times detection itself re-derives the same crossing.
  Future<void> _detectAndRecordMilestones(
    int previousCompletedCount,
    Map<String, int> previousArupadaiProgress,
  ) async {
    final corpusEvents = detectCorpusMilestones(
      previousCompletedCount: previousCompletedCount,
      newCompletedCount: _completedCount,
    );
    final newArupadaiProgress = await _db.getArupadaiProgress();
    final abodeEvents = detectArupadaiMilestones(
      previousProgress: previousArupadaiProgress,
      newProgress: newArupadaiProgress,
    );

    final today = _today();
    var queued = false;
    for (final event in [...corpusEvents, ...abodeEvents]) {
      final isNew = await _db.recordMilestoneIfNew(event.key, today);
      if (isNew) {
        _pendingMilestones.add(event);
        queued = true;
      }
    }
    if (queued) notifyListeners();
  }

  /// Persists and queues any newly-crossed mandalam milestone (T7), the
  /// same insert-or-ignore + queue pattern as [_detectAndRecordMilestones]
  /// but kept as its own method since it's called unconditionally from
  /// [recordCompletion] -- see that call site's comment for why it must
  /// not be gated on `completed`.
  Future<void> _detectAndRecordMandalamMilestones(int previousTotalDays) async {
    final events = detectMandalamMilestones(
      previousTotalDays: previousTotalDays,
      newTotalDays: _totalDays,
    );
    if (events.isEmpty) return;

    final today = _today();
    var queued = false;
    for (final event in events) {
      final isNew = await _db.recordMilestoneIfNew(event.key, today);
      if (isNew) {
        _pendingMilestones.add(event);
        queued = true;
      }
    }
    if (queued) notifyListeners();
  }

  /// Today's hymn, pinned for the whole calendar day: picked once (lowest
  /// uncompleted song id, per [todaysHymnSongId]) and persisted, so
  /// finishing it mid-day does not advance the pick to the next song --
  /// it just shows completed until the day rolls over. Only a new local
  /// date triggers a fresh pick. Returns null when the corpus is empty.
  Future<int?> resolveTodaysHymnId() async {
    final allIds = await _db.getAllSongIds();
    if (allIds.isEmpty) return null;

    final prefs = await SharedPreferences.getInstance();
    final today = _today();
    if (prefs.getString(AppConstants.practiceTodaysHymnDatePrefsKey) == today) {
      final storedId = prefs.getInt(AppConstants.practiceTodaysHymnIdPrefsKey);
      if (storedId != null && allIds.contains(storedId)) {
        return storedId;
      }
    }

    final completedIds = await _db.getCompletedSongIds();
    final hymnId = todaysHymnSongId(
      allSongIds: allIds,
      completedSongIds: completedIds.toSet(),
      date: DateTime.now(),
    );
    await prefs.setString(AppConstants.practiceTodaysHymnDatePrefsKey, today);
    await prefs.setInt(AppConstants.practiceTodaysHymnIdPrefsKey, hymnId);
    return hymnId;
  }

  String _today() {
    final now = DateTime.now();
    final y = now.year.toString().padLeft(4, '0');
    final m = now.month.toString().padLeft(2, '0');
    final d = now.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }
}
