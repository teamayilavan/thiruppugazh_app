# Learn by heart: implementation plan

**Status:** Built on `feature/learn-and-play` in December 2026; kept as the design record. For the
current state see [`session-2026-12-25.md`](session-2026-12-25.md).
The design is [`learn-by-heart-design.md`](learn-by-heart-design.md).
**Written:** 2026-12-13.

This plan follows the design's recommendations for its open questions (release order a,
bottom-bar button, one "Today" card, practice follows the lyrics switch). If the owner
answers differently, the affected tasks are marked **[Q1]** to **[Q4]**.

**Status:** Phase 1 is built; see [`learn-by-heart-handoff.md`](learn-by-heart-handoff.md)
for what is verified and what is left.

## Owner decisions, 2026-12-13 (these override the text below)

- The data fixes are not a prerequisite. **Phase 1 is DB v7**: read every "v8" below as v7 and
  drop the v7 era from the upgrade matrix (v6 stays). The data fixes take a later version.
- The second tab (today Temples) becomes the new features' home; Temples moves to a Home
  button. Tasks 1.14 and 1.15 are redesigned around it, with sketches approved first. The
  learning card lives on that tab, not on Home.
- Practice in English letters is an option the devotee chooses.

## Working rules for every phase

- Each phase ships on its own through `next`: build, publish, soak, merge `next` into `main`,
  tag. Version bump only when preparing the release.
- Before each screen: describe it (sketch, strings, data impact) and wait for the owner's yes,
  as in the redesign. A yes covers that screen only.
- Every task is test-first: write the failing test, make it pass, `dart format` the changed
  files, `flutter analyze` clean, `flutter test` all green, then one commit (only when the
  owner says commit). Commit message lines are suggestions.
- Every user-visible string in `app_en.arb` and `app_ta.arb`, then `flutter gen-l10n`; new
  strings listed in `docs/wording-review.*` for the owner's wording pass.
- Colours only from `app_theme.dart`. Widget tests pump with `theme: lightTheme` (and a dark
  run where colour matters).
- UI tasks end with an emulator check (AVD `Medium_Phone_API_36`, Tamil and English, light and
  dark) using UI Automator labels (`design/comparison/tools/ui.sh`); screenshots only when the
  owner asks.

## Phases

| Phase | Ships as | Schema | User data | Detail here |
|---|---|---|---|---|
| 0. Song data fixes | 1.10.0 | DB v7, data only | untouched | Plan exists on `next` (`docs/data-audit-2026-12-12.md`); prerequisites listed below |
| 1. Learn by heart | 1.11.0 | DB v8, two new tables | new: learning progress | Full task list |
| 2. Daily prayer | 1.12.0 | none | none | Task list, less detail |
| 3. Learning depth | later | none expected | same tables | Outline |
| 4. Quiz | with v2 | none | none (results not saved) | Built 2026-12-14; see below |
| 5. Stories | after expert review | none | none | Outline |

**[Q1]** Option b moves Phase 2 into Phase 0's release; option c swaps the DB numbers of
Phases 0 and 1 (the task list says where).

---

## Phase 0: song data fixes (prerequisite)

Already proposed on `next` (not yet approved). For learning, make sure it covers:

- A1, A2: clear the wrong word-splits (7, 8, 9, 70, 808, 1046, 1048; romanised list).
- A3: strip the tune lines from English lyrics (23 songs), so English verses match Tamil.
- Record which songs still have damaged Tamil lyrics (179, 834, 985) and 1305: Phase 1 blocks
  them until a reliable source fixes them.
- Add a v6 era to `test/data/migration_matrix_test.dart` (commit `0c75b2a`, the 1.9 bundled
  DB). The matrix stops at v5 today.

Phase 1 must not start its migration task before Phase 0's DB number is fixed on `next`.

---

## Phase 1: Learn by heart (DB v8)

Design sections are cited as (D6.6) and so on.

### Task 1.1: Tamil verses and learnability

- **Files:** `lib/utils/learning_verses.dart`; test `test/utils/learning_verses_test.dart`.
- **Interface:**
  ```dart
  /// The verses a song is learned in: always the Tamil lyrics, grouped by
  /// splitIntoVerses, whatever the lyrics-language setting shows.
  List<List<String>> learningVerses(Song song);

  /// Songs whose Tamil text is known to be damaged or incomplete (D11.3).
  const Set<int> learningBlocklist = {179, 834, 985, 1305};

  bool isLearnable(Song song);

  /// The English verses to display for practice, or null when they do not
  /// match the Tamil verses line for line (D6.1, [Q4]).
  List<List<String>>? matchingEnglishVerses(Song song);
  ```
- **Tests:** an 8-verse song with a 2-line tune gives 8 verses of 2 lines; a song with no tune
  pairs its lines; blocklisted id is not learnable; empty lyrics not learnable; result does not
  change with `LyricsLanguageProvider`; English verses returned when shapes match and null when
  English has an extra verse (the A3 shape) or a different line count.
- **Verify:** analyze, test.
- **Commit:** `feat(learn): Tamil verses and learnability for learning`

### Task 1.2: Verse fingerprint

- **Files:** `lib/utils/verse_fingerprint.dart`; test `test/utils/verse_fingerprint_test.dart`.
- **Interface:** `String verseFingerprint(List<String> lines);` returns `f1:` + 8 lowercase hex
  digits; FNV-1a 32-bit over UTF-8 of the Tamil-block letters (U+0B80 to U+0BFF) of the joined
  lines (D9.2).
- **Tests:** pinned vectors for three real verses (compute the expected values once with a
  short Python reference in the scratchpad and write them into the test); spaces, `......`,
  punctuation and moving a line break inside the verse do not change the value; changing one
  letter or swapping two lines does; empty input has a fixed value; result never depends on
  `String.hashCode`.
- **Commit:** `feat(learn): stable fingerprint of a verse's Tamil text`

### Task 1.3: Local dates and models

- **Files:** `lib/utils/local_date.dart`, `lib/data/models/learning_models.dart`; tests
  `test/utils/local_date_test.dart`, `test/models/learning_models_test.dart`.
- **Interface:**
  ```dart
  String dateKey(DateTime local);            // 'YYYY-MM-DD'
  DateTime parseDateKey(String key);         // throws FormatException
  String addDays(String key, int days);      // calendar days, DST-safe
  bool isValidDateKey(Object? value);

  class LearningSong {
    final int songId; final DateTime addedAt;
    final int firstVerse; final int? lastVerse; final bool paused;
    Map<String, Object?> toMap(); factory LearningSong.fromMap(Map m); // throws on bad rows
    LearningSong copyWith({int? firstVerse, int? lastVerse, bool clearLastVerse, bool? paused});
  }

  class VerseProgress {
    final int songId; final int verseIndex; final String verseHash;
    final int box; final String dueOn; final DateTime introducedAt;
    final DateTime? lastReviewedAt; final int reviews; final int lapses;
    Map<String, Object?> toMap(); factory VerseProgress.fromMap(Map m); // throws on bad rows
    VerseProgress copyWith({int? verseIndex, String? verseHash, int? box, String? dueOn,
        DateTime? lastReviewedAt, int? reviews, int? lapses});
  }
  ```
- **Tests:** round trip `toMap`/`fromMap`; `fromMap` rejects box 0 and 7, negative indexes,
  `last_verse < first_verse`, a bad `due_on`, wrong types, a missing hash; `addDays` across
  month and year ends and across a DST change (use a zone with DST in a `DateTime` built from
  fields); `dateKey` uses local fields, not UTC.
- **Commit:** `feat(learn): learning models and local-date helpers`

### Task 1.4: Scheduler

- **Files:** `lib/services/learning_scheduler.dart`; test
  `test/services/learning_scheduler_test.dart`.
- **Interface:**
  ```dart
  enum Rating { again, hard, good }
  const List<int> boxIntervalDays = [1, 3, 7, 14, 30, 60]; // boxes 1..6
  int intervalForBox(int box);
  int hardIntervalForBox(int box);                          // ceil(interval/2), min 1

  VerseProgress introduceVerse({required int songId, required int verseIndex,
      required String hash, required DateTime now});        // box 1, due tomorrow

  VerseProgress applyRating(VerseProgress p, Rating r,
      {required DateTime now, required String currentHash});
  ```
- **Tests (one per rule in D6.6):** Got it moves 1→2 due +3, 5→6 due +60, 6 stays 6 due +60;
  Hard keeps box, due +1/+2/+4/+7/+15/+30 by box; Again from 5 → 3 and from 2 → 1 and from
  1 → 1, due tomorrow, lapses + 1; reviews + 1 and `lastReviewedAt = now` every time; hash
  replaced by `currentHash`; due counted from today even when the verse was 40 days overdue;
  rating at 23:59 and 00:01 gives dates one day apart; 31 December to 1 January.
- **Commit:** `feat(learn): Leitner scheduler with the agreed intervals`

### Task 1.5: Reconciler

- **Files:** `lib/services/verse_reconciler.dart`; test
  `test/services/verse_reconciler_test.dart`.
- **Interface:**
  ```dart
  class ReconcileResult {
    final Map<int, int> moves;   // old verse index -> new index
    final Set<int> corrected;    // keep row, due today, show the note
    final Set<int> hidden;       // past the end, no match: keep, do not show
  }
  ReconcileResult reconcileVerses(List<VerseProgress> rows, List<String> currentHashes);
  ```
- **Tests:** nothing changed → empty result; one verse's text fixed → `corrected`; a verse
  inserted at the top → every row moves down one; two identical verses (same hash twice) →
  ambiguous, `corrected`, never moved; target index already has a row → `corrected`; song now
  shorter and the row matches nothing → `hidden`; result is deterministic for the same input.
- **Commit:** `feat(learn): reconcile progress when a song's lyrics are corrected`

### Task 1.6: Session planner

- **Files:** `lib/services/learning_planner.dart`; test
  `test/services/learning_planner_test.dart`.
- **Interface:**
  ```dart
  class LearningSongState {
    final LearningSong song; final List<String> verseHashes;
    final List<VerseProgress> progress; final Set<int> corrected;
  }
  enum CardKind { review, corrected, newVerse }
  class PlannedCard { final int songId; final int verseIndex; final CardKind kind; }
  class SessionPlan {
    final List<PlannedCard> cards;
    final int dueTotal;          // all due today, before the cap
    final int newOffered;
    final bool newHeldBack;      // backlog over the limit
    final int estimatedMinutes;  // 0.5 per review, 2.5 per new, rounded up
    final String? nextDueOn;     // for "Next: tomorrow, 4 verses"
    final int nextDueCount;
  }
  SessionPlan planSession({
    required List<LearningSongState> songs, required DateTime now,
    required int newPerDay, required int introducedToday,
    int reviewCap = 10, int backlogLimit = 20, Set<String> doneThisSession = const {},
  });
  ```
- **Tests:** only due rows (`dueOn <= today`) are reviews; corrected rows are due; the cap
  takes the oldest due first, then the lowest box; the chosen cards come grouped by song in
  verse order; paused songs give nothing; the range limits both reviews and new verses; a range
  past the end is clamped; new verses come from the earliest added song with unstarted verses;
  the song gate blocks on a verse with `reviews > 0` in box 1; unreviewed box 1 verses do not
  block (8 verses, 2 a day, all rated Got it, are all introduced on the 4th day);
  `newPerDay` minus `introducedToday`
  limits; more than 20 due sets `newHeldBack` and offers no new; estimate for 5 reviews and 2
  new is 8; nothing due gives `nextDueOn` and its count; "Revise 10 more" works by passing
  `doneThisSession`.
- **Commit:** `feat(learn): plan a day's session`

### Task 1.7: Schema and migration to v8

- **Files:** `lib/data/database/database_schema.dart`, `lib/data/database/database_helper.dart`,
  `lib/constants/app_constants.dart`; tests `test/data/migration_v8_test.dart`,
  `test/data/migration_matrix_test.dart`.
- **Changes:** `static Future<void> createLearningTables(DatabaseExecutor db)` with the SQL in
  D9.1; `initializeSchema` calls it; `migrateToV8` wraps it in try/catch and logs; `dbVersion =
  8`; `onUpgrade` adds `if (oldVersion < 8)`; `onOpen` ensures the learning tables next to the
  links safety net; `@visibleForTesting migrateToV8` on the helper like v5 and v6.
  **[Q1 option c]:** the same as v7, and Phase 0 becomes v8.
- **Tests:** a fresh database has both tables and the index; a v7 database opened by the app
  gains them and keeps its user rows; running `migrateToV8` twice changes nothing; if a view
  named `learning_songs` already exists the migration fails, the app still opens, and songs
  still load; deleting a `learning_songs` row deletes its `verse_progress` rows (foreign keys
  on); a `verse_progress` insert without a learning row fails.
- **Matrix:** add eras v6 (`0c75b2a`) and v7 (the Phase 0 commit); add `learning_songs` and
  `verse_progress` to `_userTables`; assert both tables exist after every upgrade; a new case
  seeds learning rows into a v8 database, closes, reopens, and compares every user table.
- **Docs in the same commit:** `docs/database.md` (version, tables, the two `verse_index`
  meanings, migration row, recovery list).
- **Commit:** `feat(db): v8 adds learning tables (additive, idempotent, non-fatal)`

### Task 1.8: Database methods

- **Files:** `lib/data/database/database_helper.dart`; test `test/data/learning_dao_test.dart`.
- **Interface** (each write takes `{DatabaseExecutor? executor}` and fires `onMutation`):
  ```dart
  Future<List<LearningSong>> getLearningSongs({DatabaseExecutor? executor});
  Future<bool> insertLearningSongIfAbsent(LearningSong s, {DatabaseExecutor? executor});
  Future<void> updateLearningSong(LearningSong s);
  Future<void> deleteLearningSong(int songId);
  Future<List<VerseProgress>> getVerseProgress({int? songId});
  Future<void> saveVerseProgress(VerseProgress p, {DatabaseExecutor? executor});
  Future<bool> importVerseProgressIfNewer(VerseProgress p, {required DatabaseExecutor executor});
  Future<void> applyVerseMoves(int songId, Map<int, int> moves);  // one transaction
  Future<int> countVersesIntroducedOn(String dateKey);
  ```
- **Tests (sqflite ffi on a seeded DB):** insert, read, update; insert-if-absent keeps the local
  row; delete cascades; `saveVerseProgress` upserts; `importVerseProgressIfNewer` inserts when
  absent, replaces when the incoming `last_reviewed_at` is later, keeps local when older, equal
  or null; moves rewrite indexes without collisions (moving 0→1 and 1→2 together);
  `onMutation` called once per write; counting by date uses `introduced_at`'s local date.
- **Commit:** `feat(db): learning queries and writes`

### Task 1.9: Recovery of a corrupt database keeps learning data

- **Files:** `lib/data/database/database_helper.dart` (`_rescueUserData`); test
  `test/data/recovery_learning_test.dart` (pattern: `recovery_then_restore_test.dart`).
- **Change:** add `learning_songs` then `verse_progress` to the rescue statements, both
  filtered to `songs` present, `verse_progress` also to `learning_songs` present; a table
  missing from the old file is skipped, not a failure.
- **Tests:** a corrupt file with learning rows is set aside and every learning row is in the
  new database; an old file without the tables still counts as fully rescued.
- **Commit:** `fix(db): rescue learning progress when recovering a damaged database`

### Task 1.10: Backup export, validation and import

- **Files:** `lib/services/backup_service.dart`, `lib/l10n/app_en.arb`, `lib/l10n/app_ta.arb`;
  tests `test/services/backup_learning_test.dart`, `test/services/backup_service_test.dart`.
- **Changes (D9.5):** `buildBackupJson` adds `learning_songs` and `verse_progress`;
  `validateBackupMap` checks both are lists of at most `maxBackupLearningRows = 20000`;
  `BackupPreview.learningSongs`; `ImportResult` gains four fields with default 0 and includes
  them in the totals; `applyImport` imports learning songs then verses inside the existing
  transaction, skipping and counting bad rows; the confirmation dialog adds
  `importConfirmationLearning(count)` only when count > 0.
- **Tests:**
  - Round trip: seed songs, learning rows and progress; export; wipe user tables; import;
    every learning row equal.
  - An old backup (no learning keys, as written by 1.9) imports exactly as before and leaves
    local learning untouched.
  - Importing the same backup twice: no duplicates, nothing changed the second time.
  - Older backup over newer local progress: local kept. Newer backup: progress brought forward.
  - Local learning song with a different range: local range kept.
  - Rows for a song not in this install, rows with box 9, a bad date or wrong types: skipped
    and counted; the rest imported.
  - A verse row whose song has no learning row (in the backup or locally): skipped.
  - 20,001 rows: `FormatException`.
  - Auto restore: `AutoBackupService.maybeRestore` with the real `applyImport` on a fresh
    database restores learning rows (pattern: `auto_backup_service_test.dart`).
  - `arb_parity_test` passes with the new key.
- **Docs:** `docs/automated-backup-plan.md` lists the new keys.
- **Commit:** `feat(backup): learning progress in export, import and auto backup`

### Task 1.11: Store and provider

- **Files:** `lib/data/repositories/learning_store.dart` (abstract `LearningStore` and
  `SqliteLearningStore` over `DatabaseHelper`), `lib/providers/learning_provider.dart`,
  `lib/main.dart` (register), `test/support/shell_harness.dart` (register with a fake),
  `test/support/fake_learning_store.dart`; test `test/providers/learning_provider_test.dart`.
- **Interface:**
  ```dart
  class LearningProvider with ChangeNotifier {
    LearningProvider({required LearningStore store, required SongRepository songs,
        DateTime Function()? clock});
    late final Future<void> ready;
    bool isLearning(int songId);
    List<LearningSongSummary> get songs;   // title, place, range, started, known, corrected
    SessionPlan get today;
    int get newVersesPerDay;               // pref learn_new_verses_per_day, 1..4, default 2
    Future<void> setNewVersesPerDay(int n);
    bool get showTune;                     // pref learn_show_tune, default true
    Future<void> setShowTune(bool v);
    Future<void> addSong(int songId, {int firstVerse = 0, int? lastVerse});
    Future<void> addOrWidenRange(int songId, int firstVerse, int lastVerse); // used by prayers
    Future<void> setRange(int songId, int firstVerse, int? lastVerse);
    Future<void> setPaused(int songId, bool paused);
    Future<void> removeSong(int songId);
    Future<void> saveNewVerse(int songId, int verseIndex);
    Future<void> saveRating(int songId, int verseIndex, Rating rating);
    Future<void> reload();
  }
  ```
  Loads songs with `SongRepository.getSongsByIds` (add a pass-through), computes Tamil hashes,
  runs the reconciler, applies moves through the store, keeps `corrected` in memory, and
  reloads when `SongRepository` notifies (imports call `refresh()`). Notifications deferred
  past the build phase (`ReadingStateProvider._notify` pattern). Preferences: new keys in
  `AppConstants` (`learnNewVersesPerDayPrefsKey`, `learnShowTunePrefsKey`).
- **Tests (fake store, fixed clock):** add then plan offers the first two verses; saving a new
  verse and a rating writes through the store; moving the clock a day makes them due; a
  repository notification reloads; a corrected verse appears as `CardKind.corrected`; remove
  deletes; pause hides; a bad stored pref value falls back to 2; no notification during a
  build (pump a widget that reads the provider while it loads).
- **Commit:** `feat(learn): learning provider`

### Task 1.12: Hint masking

- **Files:** `lib/utils/verse_hints.dart`; test `test/utils/verse_hints_test.dart`.
- **Interface:** `String firstLettersHint(String line);` keeps the first grapheme cluster
  (`characters`) of each space-separated word plus `…`, keeps `......` markers as they are.
- **Tests:** `கைத்தல நிறைகனி` → `கை… நி…`; a word starting with a consonant and virama keeps
  the cluster (`க்…` is never split); a `......` marker is kept; English line; extra spaces;
  empty line.
- **Commit:** `feat(learn): first-letter hints for a verse`

### Task 1.13: Session screen

Hard stop: show the owner the session sketches (D7.4) and the strings first.

- **Files:** `lib/ui/screens/learning_session_screen.dart`,
  `lib/ui/widgets/learning_verse_view.dart` (cue, tune box, verse, masked verse), ARB files;
  tests `test/ui/screens/learning_session_screen_test.dart`, `test/ui/accessibility_test.dart`.
- **Behaviour:** takes a `SessionPlan`; review cards (cue, Hint, Show, three ratings); new
  verses in three stages (D6.3) with word-split only when Task 1.1's guard and the similarity
  rule (D11.2) allow (put that check in `learning_verses.dart`, test it there); corrected
  cards with the note; Again re-queues after up to three cards; screen kept awake; ✕ leaves
  with everything already saved; end screen with "Revise 10 more" only when more are due.
  Practice text follows the lyrics switch when `matchingEnglishVerses` allows [Q4].
- **Tests:** a full review flow saves the right ratings in order; Again brings the verse back
  once, its second rating is not saved; leaving after two ratings keeps those two; a new verse
  goes read → hints → cue and is saved only at the end; the verse is absent from the
  semantics tree before Show; every button ≥ 48 dp; no overflow in Tamil at 320×640,
  400×800, 800×400 and 1280×800 (content max width 640); dark theme renders with theme
  colours; English shown for a matching song and Tamil for a mismatched one.
- **Verify:** emulator, Tamil and English, light and dark, phone and tablet AVD sizes; TalkBack
  reads the cue, not the hidden verse.
- **Commit:** `feat(learn): practice session screen`

### Task 1.14: Start learning from the song page

Hard stop: the bottom-bar change and the sheet [Q2].

- **Files:** `lib/ui/widgets/add_to_learning_sheet.dart`, `lib/ui/screens/song_detail_screen.dart`
  (fourth `_BarButton`), ARB files; tests `test/ui/widgets/add_to_learning_sheet_test.dart`,
  `test/ui/screens/song_detail_screen_test.dart`.
- **Behaviour:** D7.1 and D7.2. Halves only for an even verse count of 4 or more; custom range
  with two dropdowns, end ≥ start; Start learning adds and shows the snackbar with Start now;
  when learning, the button is selected and opens the song's sheet; blocklisted songs explain.
- **Tests:** 8-verse song offers four choices; 15-verse song offers whole and custom only; the
  chosen range is what the provider receives; the button is selected after adding; the four
  labels fit at 360 dp in Tamil (no ellipsis on Learn by heart; if another label ellipsises,
  report to the owner rather than shorten it unasked); tablet reading pane shows the same bar.
- **Commit:** `feat(learn): learn a song or part of it from the song page`

### Task 1.15: Songs I'm learning and the Home card

Hard stop: both screens.

- **Files:** `lib/ui/screens/learning_list_screen.dart`, `lib/ui/widgets/learning_card.dart`,
  `lib/ui/screens/home_screen.dart`, ARB files; tests
  `test/ui/screens/learning_list_screen_test.dart`, `test/ui/widgets/learning_card_test.dart`,
  `test/ui/screens/home_screen_test.dart`.
- **Behaviour:** D7.3 and D7.5. Card hidden with nothing learned; the four card states; Start
  opens the session; list rows with counts in words and verse marks; ▷ opens chanting; the
  song sheet: Open song (`openSong`, pane-aware), Change verses, Pause/Resume, Remove
  (`showConfirmDialog`, destructive); ⚙ new verses a day.
- **Tests:** each card state from a fake provider; Home finders scoped to the card (lesson from
  the Today's song test); remove asks and then deletes; pause changes the row text; on a tablet
  the list stays in the Home tab and a song opens in the pane.
- **Commit:** `feat(learn): songs I'm learning and the Home card`

### Task 1.16: Discover, docs, changelog

- **Files:** `lib/ui/screens/discover_screen.dart` (feature `learn`, Try it opens Songs I'm
  learning), ARB files, `docs/architecture.md`, `docs/roadmap.md`, `CHANGELOG.md`
  (`[Unreleased]`), `docs/wording-review.*`; test `test/ui/screens/discover_screen_test.dart`.
- **Commit:** `docs: learn by heart in architecture, roadmap and changelog`

### Task 1.17: Release checks (no code)

1. `flutter analyze` clean; `flutter test` all green, including the upgrade matrix from v1 to v8
   with user data (needs full git history).
2. Upgrade on the emulator with real data: install the 1.10 debug build from its tag, add
   favorites, categories, notes, highlights, links, a chant position; install the new debug
   build over it; check all of it is there; learn two verses; restart; check they are there.
3. Backup round trip on the device: Save to a file, clear app data, import, compare the
   Songs I'm learning screen and due counts; import the same file again, nothing duplicated.
4. Auto backup: rate a verse, wait 10 s, read `files/auto_backup/thiruppugazh_auto_backup.json`
   with `adb shell run-as` (`MSYS_NO_PATHCONV=1`) and find the two keys.
5. An old backup from 1.9 imports.
6. Day change: set the emulator date forward one day; due verses appear; set forward 40 days;
   the session is capped at 10 and new verses wait.
7. TalkBack pass on the new screens, English and Tamil.
8. Signed release APK built and smoke-tested (shrinking and lint run only there). Ask first:
   installing it on the emulator wipes the debug build's data.
9. State plainly in the handoff what was and was not checked.

---

## Phase 2: Daily prayer (no schema change)

Hard stop per screen. No user data, no backup change.

1. **Build script.** `scripts/build_prayers.py` with `scripts/test_build_prayers.py`
   (pattern: `build_db.py`). Input: the path to `prayers_v2.json` and the bundled DB. Output:
   `assets/prayers.json`, a list of `{key, song, title, place, lines, word, meaning,
   first_verse, last_verse}`. Keeps `lyric_source` in `mayuragiri`, `words`, `split`; maps
   each prayer to verses by aligning Tamil letters with the song's word-split, then lyrics
   (1304 needs the looser match); **fails** if any kept prayer does not map. Tests: a trimmed
   prayer starting mid-verse; one ending at verse 4; 1304; an unsplit prayer left out.
   Commit: `feat(prayers): build the bundled prayer data`.
   Before writing it, settle with the owner which copy is the master for the prayer data
   (`scriptures/prayers/` here, the multimedia repo, or the factory's `data/`).
2. **Model and pick.** `lib/data/models/prayer_model.dart`, `lib/services/prayer_service.dart`:
   `Future<List<Prayer>> loadPrayers(AssetBundle)`, `Prayer prayerForDate(DateTime, List<Prayer>)`
   using `daily_song_service.dart`'s mixing with its own seed. Pinned vectors for a few dates.
   Add `assets/prayers.json` to `pubspec.yaml`.
3. **Today card [Q3].** Replace `TodaysSongCard` on Home with a Today card holding the prayer
   row and the song row; widget tests in Tamil and English; the home-screen widget
   (`todays_song_widget`) is unchanged.
4. **Prayer page.** `lib/ui/screens/prayer_screen.dart`: lines with the asking word in the
   theme accent, the meaning, "title · place · song N", Open song, Learn these verses
   (`LearningProvider.addOrWidenRange`; hidden if Phase 1 has not shipped). Tests: widening a
   range; a prayer without meaning.
5. **All prayers.** A list in song order, reached from the prayer page and a Discover card.
6. **Credits.** The meanings' source line, once the Kaumaram.com wording is confirmed (open
   item in the roadmap).
7. Release checks as in Task 1.17 points 1, 7, 8 (no data changes, so no upgrade data checks
   beyond the matrix).

---

## Phase 3: learning depth (outline)

Each item its own small release or task group, after Phase 1 has been used for a while:

- "I already know this song": add all verses at box 3, first reviews spread over a week.
- Practise a song now, outside the schedule (Again and Hard count; Got it changes nothing).
- Whole-song check for songs whose verses are all known: recite through, flag only stumbles.
- Per-verse meanings, reusing the alignment in `scriptures/prayers/scripts/sentences.py`,
  checked song by song before use.
- Chanting screen aids: repeat a verse, hide and peek.
- Tuning: session cap, time estimates, intervals, from the owner's and devotees' experience.

## Phase 4: Quiz (outline)

**Built 2026-12-14** on `feature/learn-and-play`, to ship with v2. Design:
`docs/superpowers/specs/2026-12-14-quiz-design.md` (local, git-ignored); what was verified is in
[`learn-by-heart-handoff.md`](learn-by-heart-handoff.md).

Questions generated on the phone from one song (later, from the songs being learned): order
the lines, which verse comes next, missing word (blanks real words from the word-split only),
what does this word mean. Judged by text, not position. Result shown once, never saved; no
points. No schema or backup change. Design and owner approval first.

## Phase 5: Stories (outline)

After expert review of the briefs (Vishnu and Shiva sets first). A collapsed story note on the
song page from a bundled read-only JSON asset; a browse section later. See `docs/roadmap.md`.

---

## Risks and how each is reduced

| Risk | Reduced by |
|---|---|
| Devotees memorise wrong text | Phase 0 first; blocklist for 179, 834, 985, 1305; word-split shown only when it matches (D11.2); a correction is shown, not hidden (D9.3) |
| A lyric correction shifts or loses progress | Tamil-only identity, fingerprint, reconcile with moves only when unambiguous; reconciler tests; nothing deleted automatically |
| An update loses user data | Additive tables; idempotent, non-fatal migration; onOpen safety net; rescue path; upgrade matrix v1 to v8 with user data; emulator upgrade with real data |
| Backup breaks or duplicates | Optional keys, version 1 unchanged; newest-wins merge; tests for old backups, re-import, older over newer, bad rows; device round trip |
| Two migrations claim the same DB number | Phase 0 fixes its number on `next` before Task 1.7; renumber rule in D9.4 |
| The learner is overwhelmed and gives up | Cap of 10 reviews, 2 new a day, backlog hold, no penalties, honest time estimate |
| Self-rating is inflated | Plain guidance on each button; nothing rewards high ratings |
| Tamil layout breaks (four bar buttons, rating labels) | Tests at 320 and 360 dp in Tamil; stacking rule; emulator check; owner sees each screen first |
| Date bugs (midnight, DST, travel) | Dates stored as local `YYYY-MM-DD`; clock injected; tests at day, month and year edges |
| Scope grows | Phase 1 list fixed in this plan; everything else in Phases 3 to 5 |
| A release-only failure (shrinking, lint) | Signed release APK smoke test before publishing |
| Prayer data drifts from the factory's copy | One master copy chosen before Phase 2; build script fails on any unmapped prayer |
