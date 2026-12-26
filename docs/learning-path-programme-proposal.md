# Learning path as a self-paced programme: proposal

**Owner's decisions (16 December 2026):** Stage 1 only, the songs of 8 lines or fewer; **Stage 2
and the longer songs are out of scope for now** (question 5 is dropped). The recommendations for
questions 1 to 4 and 6 are accepted: marks are kept (`learned_marks`, DB v9), levels stay numbers,
Begin adds the whole song with Undo, the "Next in your path" line is on, and there is no reset.
Phase 5 (Stage 2 content) is not built. Work starts at Phase 1.

**Status:** design proposal, now approved for Stage 1. Nothing was built when this was written. Written 16 December
2026 on `feature/learn-and-play` (after `990faec`). Brief: `docs/learning-path.md`, "Revision
planned".

## 0. In one paragraph

Keep the 12 numbered levels and the 110 short songs, and make the path something the learner can
**follow**: one tap begins the next song, the path screen shows calm "x of y" counts per level, and
a level is complete when every song in it has been held **by heart** (the app's existing meaning:
every verse in box 4 or higher, `LearningEntry.known` in `lib/providers/learning_provider.dart`).
Almost everything is **derived** from the existing `learning_songs` and `verse_progress` tables. The
only new storage is one small additive table, `learned_marks`, which records the day a song (or half
a song) first came to be held by heart, so that progress never goes backwards when a verse slips or
a song is removed. A second stage of 12 levels later extends the path into the 12- and 16-line
songs, learned **half a song at a time**.

---

## 1. What exists today (from the code)

| Fact | Where |
|---|---|
| Path = 12 lists of song ids, nothing saved | `assets/learning_path.json`, `lib/services/learning_path_service.dart` |
| Level list shows "Level n", level page lists songs; a song row shows only a check if it is on the learning list; tap opens the verse sheet | `lib/ui/screens/learning_path_screen.dart` (lines 61 to 73, 154 to 174) |
| Per-verse progress: box 1 to 6, `due_on`, `reviews`, `lapses`, `last_reviewed_at` | `lib/data/models/learning_models.dart`, `database_schema.dart` `createLearningTables` |
| "By heart" = box >= 4 (survived a 7-day gap); shown as "{started} of {total} verses started · {known} by heart" | `learning_provider.dart` `LearningEntry.known`; `app_en.arb` `learnProgress` |
| Rating Again drops **two boxes** (box 4 becomes 2) | `lib/services/learning_scheduler.dart` `applyRating` |
| Removing a song deletes its verse progress (FK `ON DELETE CASCADE`) | `database_schema.dart` lines 202 to 230; `database_helper.dart` `deleteLearningSong` |
| New verses come from songs in the order added; a song with a reviewed verse still in box 1 waits; no new verses while more than 20 are due | `lib/services/learning_planner.dart` `planSession` |
| Halves are already offered in the verse sheet (count >= 4 and even) | `lib/ui/widgets/add_to_learning_sheet.dart` |
| DB is v8; settings are not in the backup file but `sharedpref` is in Auto Backup; the backup file is the Auto Backup snapshot too | `app_constants.dart`; `android/.../xml/backup_rules.xml`; `backup_service.dart` `buildBackupJson` |

Measured on the bundled DB (this session): the 12 levels hold **680 verses** (level 1: 28; levels
4 to 6: 76 to 80 each). Of the 102 eight-line songs, 41 split into 4 verses and 61 into 8 (one line
each), because a verse is `tune_list.length` lines (`lib/utils/verses.dart`). Almost every longer
song also splits into **8 verses** (702 of 703 sixteen-line songs, all 496 twenty-four-line songs),
so a long song is not more verses, it is longer verses.

**Pace, honestly:** at the default 2 new verses a day, level 1 is introduced in about 2 weeks and
held by heart about 3 weeks later; the whole path takes about a year (half that at 4 a day). So
progress must be visible **inside** a level, not only at its end. Docs and code agree on all of the
above; where docs were silent I trusted the code.

## 2. The programme structure

### 2.1 Stages, levels, units

| Term | Recommendation |
|---|---|
| **Stage** | Stage 1 = today's 12 levels (110 songs, unchanged). Stage 2 (later, section 5) = 12 more levels of 12- and 16-line songs. Shown as a small section label, not a separate screen. |
| **Level** | Unchanged: 8 to 11 songs, numbered. |
| **Unit** | Stage 1: **a whole song** (2 to 8 verses). Stage 2: **half a song** (8 printed lines of a 16-line song, 6 of a 12-line song), first half then second half. |

### 2.2 When a unit, a song and a level are done

| Thing | Rule | Stored? |
|---|---|---|
| Unit **begun** | the song is on the learning list and at least one verse of the unit has a `verse_progress` row | derived |
| Unit **held by heart** (live) | every verse index of the unit has a row with `box >= 4` | derived |
| Unit **learned** (lasting) | it has been held by heart at least once: a row in `learned_marks` | stored (2.3) |
| Song learned | all its units learned | derived |
| Level **complete** | every song in the level learned; date = latest `reached_on` of its marks | derived |

Unit ranges come from `learningVerses(song).length` at run time; a half is `0..n~/2-1` and
`n~/2..n-1`, the same split the verse sheet uses.

### 2.3 Why one small table, not pure derivation

Pure derivation from boxes would make progress go **backwards**: one "Again" on a known verse
drops it from box 4 to 2, and "Remove" deletes the song's progress by cascade. A learner who saw
"Level 1 complete" and later sees "7 of 8" would feel punished, which is the opposite of the brief.
So the first time a unit is held by heart, the app writes a mark; the mark stays. The live state
still drives revision as today (the slipped verse simply comes due), and "My songs" still shows the
live "by heart" count. **Recommend:** marks are kept.

### 2.4 Open, not locked

All levels stay open (self-paced). The path suggests a **next step** but never blocks: any song in
any level can be begun from its level page, exactly as now. No "locked" icons.

### 2.5 Next step and "where you left off" (derived)

`nextStep` = the first unit, in path order, that is not learned and not on the learning list,
**starting in the current level**. Current level = the level of the most recently added path song
that is not yet learned (from `learning_songs.added_at`); if none, the first incomplete level. So a
learner who skipped ahead to level 5 continues in level 5, and earlier gaps are shown but not pushed.

### 2.6 Revision of earlier levels

Nothing new: learned songs stay on the learning list and keep coming back through the existing
boxes (60-day interval at the top). The path only asks the learner **not to remove** learned songs:
the remove confirmation for a path song adds one sentence ("Its place in the path stays marked;
revision of it stops."). No separate "level revision" mode in this proposal.

### 2.7 Songs already being learned, or paused

Progress is derived from the learning list however the song was added, so songs a learner already
has count at once; nothing is duplicated. A paused song shows "Paused" on its row, counts as begun,
and is never offered as the next step (resuming stays in "My songs" or the row's tap).

### 2.8 Names

**Keep numbers** ("Level 3" / "நிலை 3"), as the owner decided. They are calm and translate
cleanly; devotional names per level would need 24 approved names and add little.

## 3. Progress tracking: data model

### 3.1 Derived, no storage

| Value | From |
|---|---|
| unit begun / held by heart now | `LearningProvider.entries` (`learning_songs` + `verse_progress`) |
| level counts, current level, next step | path asset + entries + marks |
| completion dates | `learned_marks.reached_on` |
| "following the path" | preference key (3.3) |

Pure functions, new file `lib/services/path_progress.dart` (no Flutter imports):

```dart
class PathUnit { int stage, level, songId, firstVerse; int? lastVerse; }   // lastVerse null = to end
enum UnitState { notBegun, learning, paused, learned }

List<PathUnit> unitsOf(PathDefinition path, Map<int, int> verseCounts);
bool heldByHeartNow(PathUnit u, LearningSongState? s);                // every verse in range box >= 4
List<LearnedMark> marksToAdd(List<PathUnit> units,
    Map<int, LearningSongState> states, Set<String> markKeys);       // reached_on = latest
                                                                     // last_reviewed_at in the unit
UnitState stateOf(PathUnit u, LearningEntry? e, Set<String> markKeys);
LevelProgress levelProgress(int level, List<PathUnit> units, ...);   // learned, learning, total,
                                                                     // completedOn
PathUnit? nextStep(List<PathUnit> units, Map<int, LearningEntry> entries, Set<String> markKeys);
```

### 3.2 New table (DB v9)

```sql
CREATE TABLE IF NOT EXISTS learned_marks(
  song_id     INTEGER NOT NULL,
  first_verse INTEGER NOT NULL,
  last_verse  INTEGER NOT NULL,      -- resolved, inclusive; never null
  reached_on  TEXT    NOT NULL,      -- YYYY-MM-DD, local
  PRIMARY KEY(song_id, first_verse, last_verse),
  FOREIGN KEY(song_id) REFERENCES songs(id) ON DELETE CASCADE
)
```

- **No** foreign key to `learning_songs`, on purpose: removing a song must not remove its mark.
- Written only with `INSERT OR IGNORE`. Never updated except by import (keeps the earlier date).
- Marks are general (song + verse range), not tied to a level number, so rebuilding the asset
  never invalidates them.
- **Migration:** `AppConstants.dbVersion` 8 to 9; `DatabaseSchema.createPathTables(db)`, called
  from `initializeSchema` (fresh installs), from `migrateToV9` (try/catch, logged, non-fatal) and
  from the `onOpen` safety net beside `createLearningTables` (`database_helper.dart` line 186).
  `CREATE TABLE IF NOT EXISTS` makes it idempotent. No existing table is touched.
- **Recovery:** the damaged-database rescue in `database_helper.dart` (lines 366 to 391) copies
  `learned_marks` too (`keep: knownSong`, `ConflictAlgorithm.ignore`). Easy to forget; it is in
  the test list.
- **Backfill:** none needed. The first load after upgrade writes marks for units already held by
  heart, dated by their latest `last_reviewed_at`.

### 3.3 New preference key

`learn_path_following` (bool, default false), `AppConstants.learnPathFollowingPrefsKey`. New key
only. Like other settings it is not in the backup file and is covered by Auto Backup (`sharedpref`
include). After a manual restore on a new phone it is false; the path still shows all progress and
one tap on Continue sets it again.

### 3.4 Backup

- Export: new top-level key `learned_marks`: list of `{song_id, first_verse, last_verse, reached_on}`
  in `buildBackupJson`. Backup `version` stays 1. Auto Backup gets it for free, since the snapshot
  is the same JSON.
- Import: parse each row strictly (`LearnedMark.fromMap` throws on bad ints or a bad date key),
  skip unknown songs, then `INSERT ... ON CONFLICT DO UPDATE SET reached_on = MIN(reached_on,
  excluded.reached_on)`. Re-importing never duplicates (primary key) and keeps the earliest date.
- `validateBackupMap`: add `learned_marks` to the list-and-size check with `maxBackupLearningRows`.
- Old backups (no key) import as before; an older app ignores the unknown key.
- Import preview: no new count (marks are a by-product of verses; one fewer line in Tamil).

## 4. How progress is shown

### 4.1 Learn tab card (`learn_screen.dart`, `learn_path`)

```
[route]  Learning path                                   >
         Level 3 · 4 of 11 songs by heart                    (following, mid-level)
```
Not following: no subtitle (as now). All 12 complete: "All 12 levels complete".

### 4.2 Path screen

First open (not following):
```
           (peacock, singing, 150 px; hidden if switched off)
  110 short songs in 12 levels, shortest first.
  Go at your own pace. Any song can be begun at any time.
  [ Begin with level 1 ]
  ------------------------------------------------------------
  Level 1    8 songs                                         >
  Level 2    11 songs                                        >
  ...
```
Following:
```
  CONTINUE
  +----------------------------------------------------------+
  | Level 3                                                  |
  | Next: <song title>                                       |
  | <place>                                                  |
  | [ Begin this song ]                                      |
  +----------------------------------------------------------+
  LEVELS
  Level 1   Complete · 4 Mar                          ✓      >
  Level 2   Complete · 2 Apr                          ✓      >
  Level 3   4 of 11 by heart · 3 learning                    >
            [████████░░░░░░░░░░░░]                          (bar: learned solid, learning light)
  Level 4   11 songs                                         >
  ...
  ⋮ menu:  Stop following the path
```
- Counts are always in words; the thin bar is decoration (`excludeFromSemantics`), so colour is
  never the only carrier. Counts in the subtitle, never in `trailing`, so Tamil can wrap.
- When the next step is blocked by the planner (Continue would only add work that waits), the card
  says so in one line: "Your current songs come first" and the button reads "Begin anyway".
  Shown when any active song still has verses not yet begun (derived from `entries`).

### 4.3 Level screen

```
  Level 3                                     4 of 11 by heart
  <title>          By heart                                ✓
  <title>          Learning · 5 of 8 verses begun · 2 by heart
  <title>          Paused · 3 of 8 verses begun
  <title>          Not begun                     [ Begin ]   (only on the next-step row)
  <title>          Not begun
  ...
  [ Play a round with this level ]        (quiz over the level's songs; result not saved)
```
Tap on any row keeps today's behaviour (verse sheet). "Begin" adds the whole song (Stage 2: the
first half) directly via `LearningProvider.addVerses`, with a SnackBar "Added to your songs. It
begins in today's practice." and Undo (Undo calls `removeSong`, safe because no verse has been
practised yet).

### 4.4 Learn tab practice card ("continue where you left off")

When following, and every active song's chosen verses have all been begun, one quiet line is added
under the existing content (also under "Done for today"):
```
  Next in your path: <title>   [ Begin ]
```
Never a dialog, never a notification.

### 4.5 Completing a song or a level

On the session's finish view (`learning_session_screen.dart` `_finished`, line 505), compare
learned units before and after the session (a snapshot taken when the session opens; no storage):
```
  (peacock, namaskaram)
  <song title> is now by heart.
  Level 3 is complete. Level 4 is there when you are ready.
```
Shown once, because the comparison only spans that session. No confetti, no sound, no counts of
days. Mascot only here and on the first-open intro, never on rows; text always carries the meaning.

### 4.6 Tamil drafts (to be reviewed)

| Key (proposed) | English | Tamil draft |
|---|---|---|
| `pathLevelCount` | {learned} of {total} songs by heart | {total} பாடல்களில் {learned} மனப்பாடம் |
| `pathLearningCount` | {n} learning | {n} கற்றலில் |
| `pathLevelComplete` | Complete · {date} | {date} அன்று நிறைவு |
| `pathContinue` | Continue | தொடர்க |
| `pathNext` | Next: {title} | அடுத்து: {title} |
| `pathBegin` | Begin with level 1 | நிலை 1 இலிருந்து தொடங்குக |
| `pathBeginSong` | Begin this song | இந்தப் பாடலைத் தொடங்குக |
| `pathNotBegun` | Not begun | தொடங்கவில்லை |
| `pathSongLearned` | {title} is now by heart. | {title} இப்போது மனப்பாடம். |
| `pathLevelDone` | Level {n} is complete. | நிலை {n} நிறைவடைந்தது. |
| `pathStop` | Stop following the path | பாதையைப் பின்பற்றுவதை நிறுத்து |
| `pathFirstHalf` | First half by heart | முதல் பாதி மனப்பாடம் |

Check at 300 dp in Tamil: the Continue card title and the level subtitles wrap to two lines.

## 5. Self-paced and opt-in

| Action | Behaviour | Data |
|---|---|---|
| Start | "Begin with level 1" (or "Begin" on any song): sets `learn_path_following`, adds the song | pref + existing `learning_songs` |
| Pause the path | "Stop following": hides Continue and the Learn-tab line; songs keep being practised | pref = false |
| Pause a song | unchanged ("My songs") | existing `paused` |
| Skip | begin any song in any level; Continue moves to that level (2.5) | none |
| Reset | **not built.** Marks are a record, not a setting; relearning a song uses the existing Remove (destructive confirm; its mark stays) | none |

Interactions:
- **New verses a day, backlog hold, per-song gate:** unchanged. The path never adds verses itself;
  it only adds songs when asked, and the planner feeds them in at the chosen pace.
- **Practice reminder:** unchanged; no path-specific notification ever.
- **Quiz:** a level round uses `mixedRound` over the level's songs. Quiz results never count
  towards progress; only self-rated recitation does.
- **Mascot switch:** respected everywhere through `MascotFace`.

## 6. Content

- **Keep the 12 levels as they are.** Their order (shortest first, Arupadai Veedu first, then by
  words per line) is sound, and learners may already be using them.
- **Weak songs** (`docs/learning-path.md`): keep them in place. They work for learning; only the
  quiz is thinner. Fixing their text later changes nothing in the path (same ids). The level round
  already drops question types with missing data.
- **Stage 2 (recommended next content):** 12 more levels, about 96 songs, learned by halves:

| Source | Songs available | Proposed in Stage 2 |
|---|---|---|
| 12-line songs (4 verses of 3 lines) | 8 | all 8, first |
| 16-line songs, Arupadai Veedu | 157 | about 60, fewest words per line first |
| 16-line songs, other temples and common | 546 | about 28, fewest words per line |

  Built by extending `scripts/build_learning_path.py` (same ordering rule, `MAX_LINES` 16, unit
  "half"). Asset becomes `{"version": 2, "stages": [{"unit": "song", "levels": [...]},
  {"unit": "half", "levels": [...]}]}`; the service still reads the old `{"levels": ...}` shape as
  Stage 1. The 24-line songs (496) and the 14 long ones stay outside the path (learnable any time
  from the song page); a Stage 3 can be decided after Stage 2 has been used.

## 7. Implementation plan

Each phase is one or two commits, with `flutter analyze` clean, `flutter test` passing, and a debug
APK checked on `Medium_Phone_API_36` in Tamil and English, light and dark.

| Phase | What | Files | Effort |
|---|---|---|---|
| 1. Derived progress, read-only | `path_progress.dart` pure functions (live "by heart" only); counts on level list and level rows; Learn card subtitle | new `lib/services/path_progress.dart`; `learning_path_screen.dart`; `learn_screen.dart`; arb x2 | 1 day |
| 2. Lasting marks (DB v9) | table, migration, store methods, provider writes marks after load, recovery copy, backup export/import, `docs/database.md` | `database_schema.dart`, `database_helper.dart`, `app_constants.dart`, `learning_store.dart`, new `learned_mark.dart` model, new `LearningPathProvider` (listens to `LearningProvider`), `backup_service.dart` | 1.5 days |
| 3. Following and Continue | pref key, first-open intro, Continue card, Begin + Undo, Learn-tab line, Stop following, remove-confirm sentence | `learning_path_screen.dart`, `learn_screen.dart`, `learning_songs_screen.dart`, `main.dart`, arb x2 | 1 day |
| 4. Moments and level round | finish-view lines, mascot placement, level quiz button | `learning_session_screen.dart`, `learning_path_screen.dart` | 0.5 day |
| 5. Stage 2 content | script, asset v2, service parsing both shapes, half units, owner review of the song list | `scripts/build_learning_path.py` (+ its test), `assets/learning_path.json`, `learning_path_service.dart` | 1 day + review |

Phase 1 alone already answers "no feeling of progress" with no schema risk, and can ship if Phase 2
is delayed. `CHANGELOG.md` `[Unreleased]` and `docs/learning-path.md` updated in each phase.

### Tests (the important cases)

- **Pure functions:** unit held by heart only when every verse in range is box >= 4; a verse
  without a row blocks it; range outside the song is clamped; halves for 4 and 8 verses; a slipped
  verse keeps the unit learned when a mark exists; `marksToAdd` dates by latest review; next step
  starts in the level of the latest added unlearned song; paused never offered; all-complete
  returns null.
- **Migration:** upgrade from **every** earlier version v1 to v8 to v9 with user data present
  (extend `test/data/migration_matrix_test.dart`), comparing all user tables before and after;
  `migrateToV9` run twice is a no-op; a failing `migrateToV9` does not stop the open and the
  `onOpen` net creates the table; fresh install has the table.
- **Removal:** removing a learning song deletes its `verse_progress` but **not** its mark.
- **Recovery:** extend `test/data/recovery_learning_test.dart`: marks survive the damaged-DB rescue.
- **Backup:** export contains `learned_marks`; import into an empty DB restores them; import twice
  makes no duplicate; an earlier date in the backup wins; bad rows and unknown songs are skipped and
  counted; a backup without the key imports exactly as before; `validateBackupMap` rejects an
  oversized or non-list `learned_marks` (extend `test/services/backup_learning_test.dart`).
- **Provider:** marks written once per unit across reloads; no `notifyListeners` during build.
- **Widgets:** level counts in Tamil and English; Continue card; Begin adds the whole song and Undo
  removes it; Stop following hides the Learn-tab line; mascot off shows no image.
- **Asset (Phase 5):** both asset shapes parse; every Stage 2 song exists, is learnable and splits
  into an even number of verses.

### Risks

| Risk | Mitigation |
|---|---|
| A lyric correction changes a song's verse count, so a half's range moves | marks hold resolved ranges; a mark whose range no longer matches a unit is ignored for the path (kept in the table), and the unit is re-earned from live boxes |
| Rebuilding the asset moves songs between levels | marks are per song, so only level grouping changes; note it in `docs/learning-path.md` |
| Recovery or backup forgets the new table | explicit tests above |
| The path feels like pressure | no locks, no dates except completion, no notifications, Stop following |

### Deliberately not built

Locked levels; percentages or big numbers; certificates, badges, trophies; streaks or "days in a
row"; daily path goals; path notifications; auto-adding songs; a pass/fail test to finish a level;
sharing progress; a reset that deletes verse progress; Stage 3.

## 8. Open questions for the owner

1. **Should "learned" last once reached** (the `learned_marks` table, DB v9), or follow the live
   boxes only (no schema change, but progress can go backwards)? *Recommend: last.*
2. **Level names:** keep numbers only? *Recommend: yes.*
3. **Begin from the path adds the whole song directly** (with Undo), skipping the verse sheet?
   *Recommend: yes; a tap on the song row still opens the sheet for a custom range.*
4. **"Next in your path" line on the Learn tab** practice card when the current songs are all
   begun? *Recommend: yes, only while following.*
5. **Stage 2 song list:** mechanical (shortest 16-line, Arupadai Veedu first), or with up to about
   10 well-known songs swapped in by you? *Recommend: mechanical, with your swaps before the asset
   is built.*
6. **Reset:** none beyond Stop following? *Recommend: none; relearning uses the existing Remove.*
