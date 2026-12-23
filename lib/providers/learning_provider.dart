import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/app_constants.dart';
import '../data/models/learning_models.dart';
import '../data/models/song_model.dart';
import '../data/repositories/learning_store.dart';
import '../data/repositories/song_repository.dart';
import '../services/learning_planner.dart';
import '../services/learning_scheduler.dart';
import '../services/verse_reconciler.dart';
import '../utils/app_logger.dart';
import '../utils/learning_verses.dart';
import '../utils/local_date.dart';
import '../utils/verse_fingerprint.dart';

/// One song on the learning list, ready to show.
class LearningEntry {
  const LearningEntry({required this.song, required this.state});

  final Song song;
  final LearningSongState state;

  LearningSong get learning => state.song;
  int get verseCount => state.verseHashes.length;

  /// Verses in the chosen range.
  int get chosen => state.lastVerse < state.firstVerse
      ? 0
      : state.lastVerse - state.firstVerse + 1;

  int get started =>
      state.progress.where((p) => state.includes(p.verseIndex)).length;

  /// The whole song has been recited from memory and every verse of it has
  /// survived a week. Half a song, or a verse not yet started, is not the
  /// song.
  bool get isByHeart => state.isRecited && known == verseCount;

  /// Verses that have survived a week or more.
  int get known => state.progress
      .where((p) => state.includes(p.verseIndex) && p.box >= 4)
      .length;
}

/// The learning list and today's work.
class LearningProvider with ChangeNotifier {
  LearningProvider({
    required LearningStore store,
    required SongRepository songs,
    DateTime Function()? clock,
  }) : _store = store,
       _songs = songs,
       _clock = clock ?? DateTime.now {
    _songs.addListener(reload);
    ready = reload();
  }

  static const int defaultNewPerDay = 2;
  static const int maxNewPerDay = 4;

  final LearningStore _store;
  final SongRepository _songs;
  final DateTime Function() _clock;

  late final Future<void> ready;

  List<LearningEntry> _entries = [];
  Set<int> _learnedSongIds = {};
  int _introducedToday = 0;
  String? _introducedOn;
  bool _failed = false;
  int _newPerDay = defaultNewPerDay;
  bool _showTune = true;
  bool _dailyNewOff = false;
  bool? _inEnglish;
  bool _loaded = false;
  bool _disposed = false;
  Future<void>? _loading;
  bool _again = false;

  bool get isLoaded => _loaded;

  /// The list could not be read and there is nothing to show from before.
  bool get loadFailed => _failed && _entries.isEmpty;
  List<LearningEntry> get entries => List.unmodifiable(_entries);

  /// Songs that have ever been held by heart as a whole. Unlike
  /// [LearningEntry.known] this never goes back: a slipped verse or a removed
  /// song keeps its place on the Learning path.
  Set<int> get learnedSongIds => _learnedSongIds;
  int get newVersesPerDay => _newPerDay;
  bool get showTune => _showTune;

  /// The daily review holds no new verses: they are started only in practice.
  bool get dailyNewOff => _dailyNewOff;

  /// The script chosen for practice, or null to follow the lyrics setting.
  bool? get practiseInEnglish => _inEnglish;
  DateTime get now => _clock();

  LearningEntry? entryFor(int songId) {
    for (final e in _entries) {
      if (e.song.id == songId) return e;
    }
    return null;
  }

  /// Today's session, leaving out what [done] (`songId:verse`) has covered.
  /// [at] asks what a later time would bring, for the reminder.
  SessionPlan plan({Set<String> done = const {}, DateTime? at}) {
    final now = at ?? _clock();
    return planSession(
      songs: [for (final e in _entries) e.state],
      now: now,
      newPerDay: _dailyNewOff ? 0 : _newPerDay,
      // Yesterday's count does not hold back a new day.
      introducedToday: learningDay(now) == _introducedOn ? _introducedToday : 0,
      doneThisSession: done,
    );
  }

  /// Writes a mark for each song newly held by heart as a whole, dated by
  /// the day it was first recited, and reads back every mark. A failure here must not
  /// hide the learning list, so it is only logged.
  Future<void> _recordLearned() async {
    try {
      final marks = await _store.marks();
      final have = {
        for (final m in marks)
          if (m.firstVerse == 0) m.songId,
      };
      for (final e in _entries) {
        if (have.contains(e.song.id) || !e.isByHeart) continue;
        final mark = LearnedMark(
          songId: e.song.id,
          firstVerse: 0,
          lastVerse: e.verseCount - 1,
          reachedOn: e.state.recitation!.passedOn!,
        );
        await _store.saveMark(mark);
        have.add(e.song.id);
      }
      _learnedSongIds = have;
    } catch (e, st) {
      AppLogger.error(
        'Recording learned songs failed',
        error: e,
        stackTrace: st,
      );
    }
  }

  /// Reloads from storage. Calls made while loading are folded into one more
  /// pass, so an older read can never finish after a newer one.
  Future<void> reload() {
    if (_loading != null) {
      _again = true;
      return _loading!;
    }
    return _loading = _load().whenComplete(() {
      _loading = null;
      if (_again) {
        _again = false;
        return reload();
      }
    });
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final perDay = prefs.get(AppConstants.learnNewVersesPerDayPrefsKey);
      _newPerDay = perDay is int && perDay >= 1 && perDay <= maxNewPerDay
          ? perDay
          : defaultNewPerDay;
      final tune = prefs.get(AppConstants.learnShowTunePrefsKey);
      _showTune = tune is bool ? tune : true;
      final newOff = prefs.get(AppConstants.learnDailyNewOffPrefsKey);
      _dailyNewOff = newOff is bool && newOff;
      final script = prefs.get(AppConstants.learnScriptPrefsKey);
      _inEnglish = script == 'en'
          ? true
          : script == 'ta'
          ? false
          : null;

      final learning = await _store.songs();
      final songs = {
        for (final s in await _songs.getSongsByIds([
          for (final l in learning) l.songId,
        ]))
          s.id: s,
      };
      var progress = await _store.progress();
      final recitations = {
        for (final r in await _store.recitations()) r.songId: r,
      };
      final results = <int, ReconcileResult>{};
      var moved = false;
      for (final l in learning) {
        final song = songs[l.songId];
        if (song == null || !isLearnable(song)) continue;
        // One song's trouble must not hide the others.
        try {
          final result = reconcileVerses([
            for (final p in progress)
              if (p.songId == l.songId) p,
          ], _hashes(song));
          results[l.songId] = result;
          if (result.moves.isNotEmpty) {
            await _store.moveVerses(l.songId, result.moves);
            moved = true;
          }
        } catch (e, st) {
          AppLogger.error(
            'Matching verses failed for song ${l.songId}',
            error: e,
            stackTrace: st,
          );
        }
      }
      if (moved) progress = await _store.progress();

      _entries = [
        for (final l in learning)
          if (songs[l.songId] case final song?)
            LearningEntry(
              song: song,
              state: LearningSongState(
                song: l,
                // A song whose text is being corrected offers nothing, and
                // its progress is left as it is.
                verseHashes: isLearnable(song) ? _hashes(song) : const [],
                progress: [
                  for (final p in progress)
                    if (p.songId == l.songId) p,
                ],
                corrected: results[l.songId]?.corrected ?? const {},
                recitation: recitations[l.songId],
              ),
            ),
      ];
      await _recordLearned();
      final today = learningDay(_clock());
      _introducedToday = await _store.countIntroducedOn(today);
      _introducedOn = today;
      _failed = false;
    } catch (e, st) {
      _failed = true;
      AppLogger.error('Loading learning data failed', error: e, stackTrace: st);
    }
    _loaded = true;
    _notify();
  }

  static List<String> _hashes(Song song) => [
    for (final verse in learningVerses(song)) verseFingerprint(verse),
  ];

  /// Adds the song with the chosen verses, or changes them if it is already
  /// on the list. Progress is never removed by changing the range.
  Future<void> setRange(int songId, int firstVerse, int? lastVerse) async {
    final current = entryFor(songId)?.learning;
    if (current == null) {
      await _store.addSong(
        LearningSong(
          songId: songId,
          addedAt: _clock(),
          firstVerse: firstVerse,
          lastVerse: lastVerse,
        ),
      );
    } else {
      await _store.updateSong(
        current.copyWith(
          firstVerse: firstVerse,
          lastVerse: lastVerse,
          clearLastVerse: lastVerse == null,
        ),
      );
    }
    await reload();
  }

  /// True if the verses from [first] to [last] are all being learned now.
  bool covers(int songId, int first, int last) {
    final current = entryFor(songId)?.learning;
    if (current == null || current.paused) return false;
    final end = current.lastVerse;
    return current.firstVerse <= first && (end == null || end >= last);
  }

  /// Starts learning these verses (a null [last] is the song's end). A song
  /// already on the list is widened to include them and resumed; its range is
  /// never narrowed.
  Future<void> addVerses(int songId, int first, int? last) async {
    await ready;
    final current = entryFor(songId)?.learning;
    if (current == null) return setRange(songId, first, last);
    final end = current.lastVerse;
    final from = first < current.firstVerse ? first : current.firstVerse;
    final to = end == null || last == null ? null : (last > end ? last : end);
    await _store.updateSong(
      current.copyWith(
        firstVerse: from,
        lastVerse: to,
        clearLastVerse: to == null,
        paused: false,
      ),
    );
    await reload();
  }

  Future<void> setPaused(int songId, bool paused) async {
    final current = entryFor(songId)?.learning;
    if (current == null) return;
    await _store.updateSong(current.copyWith(paused: paused));
    await reload();
  }

  Future<void> removeSong(int songId) async {
    await _store.removeSong(songId);
    await reload();
  }

  /// Does nothing if the verse is already started, so it never starts over.
  Future<void> saveNewVerse(int songId, int verseIndex) async {
    final hash = _hashAt(songId, verseIndex);
    if (hash == null || _rowAt(songId, verseIndex) != null) return;
    await _store.saveVerse(
      introduceVerse(
        songId: songId,
        verseIndex: verseIndex,
        hash: hash,
        now: _clock(),
      ),
    );
    await reload();
  }

  /// A rating in the daily review. A verse no longer due has had its review
  /// already, so it is not scored again.
  Future<void> saveRating(int songId, int verseIndex, Rating rating) async {
    final hash = _hashAt(songId, verseIndex);
    final entry = entryFor(songId);
    final row = _rowAt(songId, verseIndex);
    if (hash == null || entry == null || row == null) return;
    final now = _clock();
    if (!_isDue(entry, row, now)) return;
    await _store.saveVerse(
      applyRating(row, rating, now: now, currentHash: hash),
    );
    await reload();
  }

  static bool _isDue(LearningEntry entry, VerseProgress row, DateTime now) =>
      entry.state.corrected.contains(row.verseIndex) ||
      row.dueOn.compareTo(learningDay(now)) <= 0;

  /// Records a recitation of the whole song. The verses in [stumbled] go back
  /// to being practised on their own. One no longer due is not counted again.
  Future<void> saveRecitation(
    int songId,
    Rating rating, {
    Set<int> stumbled = const {},
  }) async {
    final entry = entryFor(songId);
    if (entry == null) return;
    final now = _clock();
    final due = entry.state.recitation?.dueOn;
    if (due != null && due.compareTo(learningDay(now)) > 0) return;
    await _store.saveRecitation(
      applyRecitation(entry.state.recitation, rating, songId: songId, now: now),
      verses: [
        for (final row in entry.state.progress)
          if (stumbled.contains(row.verseIndex))
            if (_hashAt(songId, row.verseIndex) case final hash?)
              slipVerse(row, now: now, currentHash: hash),
      ],
    );
    await reload();
  }

  VerseProgress? _rowAt(int songId, int verseIndex) {
    for (final row in entryFor(songId)?.state.progress ?? const []) {
      if (row.verseIndex == verseIndex) return row;
    }
    return null;
  }

  /// A rating given in practice (see [applyPractice]).
  Future<void> savePractice(int songId, int verseIndex, Rating rating) async {
    final hash = _hashAt(songId, verseIndex);
    final entry = entryFor(songId);
    final row = _rowAt(songId, verseIndex);
    if (hash == null || entry == null || row == null) return;
    final now = _clock();
    final covered = entry.state.covers(row);
    final after = applyPractice(
      row,
      rating,
      isDue: !covered && _isDue(entry, row, now),
      covered: covered,
      now: now,
      currentHash: hash,
    );
    if (after == null) return;
    await _store.saveVerse(after);
    await reload();
  }

  /// A verse learned in practice. It joins the learning range, so the daily
  /// review asks for it later; a paused song stays paused.
  Future<void> savePracticeNewVerse(int songId, int verseIndex) async {
    final current = entryFor(songId)?.learning;
    if (current == null || _rowAt(songId, verseIndex) != null) return;
    final end = current.lastVerse;
    if (verseIndex < current.firstVerse || (end != null && verseIndex > end)) {
      final first = min(current.firstVerse, verseIndex);
      final last = end == null ? null : max(end, verseIndex);
      await _store.updateSong(
        current.copyWith(
          firstVerse: first,
          lastVerse: last,
          clearLastVerse: last == null,
        ),
      );
    }
    await saveNewVerse(songId, verseIndex);
  }

  /// Verses [first] to [last] recited in practice. It counts as the song's
  /// recitation only when the daily review would ask for it now; otherwise
  /// only the verses stumbled on come back tomorrow.
  Future<void> savePracticeRecitation(
    int songId,
    int first,
    int last,
    Rating rating, {
    Set<int> stumbled = const {},
  }) async {
    final entry = entryFor(songId);
    if (entry == null) return;
    final due = entry.state.recitation?.dueOn;
    if (first == 0 &&
        last >= entry.verseCount - 1 &&
        entry.state.canRecite &&
        (due == null || due.compareTo(learningDay(_clock())) <= 0)) {
      return saveRecitation(songId, rating, stumbled: stumbled);
    }
    for (final verse in stumbled) {
      await savePractice(songId, verse, Rating.again);
    }
  }

  String? _hashAt(int songId, int verseIndex) {
    final hashes = entryFor(songId)?.state.verseHashes;
    return hashes != null && verseIndex < hashes.length
        ? hashes[verseIndex]
        : null;
  }

  Future<void> setNewVersesPerDay(int count) async {
    _newPerDay = count.clamp(1, maxNewPerDay);
    _notify();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(AppConstants.learnNewVersesPerDayPrefsKey, _newPerDay);
  }

  Future<void> setDailyNewOff(bool value) async {
    _dailyNewOff = value;
    _notify();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.learnDailyNewOffPrefsKey, value);
  }

  Future<void> setShowTune(bool value) async {
    _showTune = value;
    _notify();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.learnShowTunePrefsKey, value);
  }

  Future<void> setPractiseInEnglish(bool value) async {
    _inEnglish = value;
    _notify();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      AppConstants.learnScriptPrefsKey,
      value ? 'en' : 'ta',
    );
  }

  /// Never notify in the middle of a frame.
  void _notify() {
    if (_disposed) return;
    final binding = SchedulerBinding.instance;
    if (binding.schedulerPhase == SchedulerPhase.persistentCallbacks) {
      binding.addPostFrameCallback((_) {
        if (!_disposed) notifyListeners();
      });
    } else {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _songs.removeListener(reload);
    super.dispose();
  }
}
