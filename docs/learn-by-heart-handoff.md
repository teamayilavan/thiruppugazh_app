# Learn by heart: handoff (updated 23 December 2026)

How the learning features, the prayers and the quiz were built and checked. Branch:
`feature/learn-and-play`; merged into `next` as 2.0.0+12 on 26 December 2026; `main` is still 1.9.0.

**To continue the work, start with [`session-2026-12-25.md`](session-2026-12-25.md):** it holds the
current state, what is left before release and the order. Earlier sessions:
[23](session-2026-12-23.md), [22](session-2026-12-22.md), [16](session-2026-12-16.md), [15](session-2026-12-15.md) and
[14](session-2026-12-14.md) December.

Later parts have their own documents: [`learning-path.md`](learning-path.md),
[`practice-plan.md`](practice-plan.md) (practise any song, any time),
[`learning-review-2026-12-16.md`](learning-review-2026-12-16.md) (the revision rules) and
[`mascot-plan.md`](mascot-plan.md).

Prayer lyrics stay on the Mayuragiri word split (owner, 14 December 2026); no fuller split
exists in any of the projects.

## Built

- Learn tab (second tab), practice session, add a song from the Learn tab or the song page,
  Songs I'm learning (change verses, pause, remove), new verses a day.
- Temples moved to a button on Home; Home's buttons are two rows of two.
- Database v7 (`learning_songs`, `verse_progress`), v9 (`learned_marks`) and v10
  (`song_recitations`, `prayer_favorites`), kept through recovery, in export, import
  and Auto Backup. See [`database.md`](database.md).
- Discover card, privacy policy (13 December 2026), architecture doc.
- A code review of the branch; its eight findings are fixed.

## Verified

On 13 December 2026, on the emulator (debug builds):

| Test | Result |
|---|---|
| Upgrade from a 1.9 build (`next`) with data | All user tables and settings identical |
| Export to a file, `pm clear`, import | Everything back, including learning progress |
| Import the same file again | No duplicates |
| Import a backup made by 1.9 | No duplicates, learning progress untouched |
| Android Auto Backup (local transport), uninstall, reinstall | All data and settings back |

Practice was checked in Tamil and English, light and dark.

## Left before release

See [`session-2026-12-25.md`](session-2026-12-25.md). Both release-blocker fixes are in this branch.
Two small checks from the first build are still open: the import dialog after its last text fix, and
the song page's Learn button in Tamil and in the tablet reading pane. "Isn't responding" was seen
once on a first launch (debug build, emulator just booted), so watch for it.

## Watch out

- Songs 179, 834, 985 and 1305 cannot be added to Learn until their text is fixed
  (`learningBlocklist` in `lib/utils/learning_verses.dart`); remove them there once fixed.
- The word splits for 11 prayers (`scriptures/prayers/word-splits-pending-review.json`) await
  expert review. The other prayers use the Mayuragiri split as it is (owner, 14 December 2026);
  about 144 are only partly separated there (song 505, for example).
- Behaviour unchanged from 1.9: a file backup carries no settings, and importing replaces the
  notes and highlights of songs that are in the backup.

## Practice reminder (built 14 December 2026)

`PracticeReminderProvider` follows `LearningProvider` (a proxy provider in `main.dart`) and plans
a week of one-off notifications (ids 8100-8106, channel `practice_reminder`) through
`ReminderNotificationService.schedulePractice`. Today is skipped when today's plan has no cards;
nothing is scheduled when no song is active. It re-plans only when the outcome changes. Tapping
opens `LearningSessionScreen`. Verified: unit and widget tests; on the emulator the switch asked
for permission and seven 7 pm alarms appeared in `dumpsys alarm`, then switching off removed
them. Since 23 December the plan is made each time the app opens (`practiceReminderProvider`, not
lazy); before that it stopped after a week unless Settings was opened. Not verified: a reminder actually firing and its tap on a device.

## Prayer feed and Learn layout (built 14 December 2026)

Owner's request: prayers as a full-screen feed, and the Learn tab as cards.

- **Feed** (`prayers_screen.dart`): a vertical `PageView` of prayers in a new shuffle, each page a
  two-page horizontal `PageView` (lines, meaning) with a Prayer / Meaning switch. A prayer
  that fits sits in the middle; a long one scrolls, and a swipe past its end moves the feed.
  **Open song**, **Favorites** and **Share** (`PrayerActionBar`, on the song page's `BottomActionBar`)
  act on the prayer on screen. "Learn these verses" was removed on 23 December 2026.
  Home's prayer opens the feed at today's prayer (`startAt`). A list icon opens
  `prayer_list_screen.dart` (song order); the prayer tapped comes up in the feed. The old
  single-prayer page and `PrayerCard` are gone.
- **Learn** (`learn_screen.dart`): Practice, Songs I'm learning (opens
  `learning_songs_screen.dart`; with no songs it reads "Choose a song" and opens the chooser),
  Prayers, Quick round. "New verses a day" is in a sheet behind a small settings button.
- **Layout (redesigned 23 December):** the lines come first, large and centred, straight on the
  page; below a short rule, the song's title, place and number. No card, no dots. Review fix: only a drag that starts at an end of a long text moves the feed.
- **Verified:** `flutter analyze` clean, `flutter test` passing (587). On the emulator in Tamil
  dark: Home → feed at today's prayer, swipe up, swipe left to the meaning, list → prayer 11 in
  the feed, the new Learn order, the songs page with its two songs, the settings sheet. No errors
  in logcat; learning data on the emulator unchanged.
- **Not verified:** English light on the device, TalkBack, a real tablet.
- **Left from review (minor):** going back to a long prayer opens at its top; Retry shows no
  spinner; a fast second drag during a hand-over might skip a prayer (not seen).
- Footnote marks in the meanings are removed by `build_prayers.py`, which also puts back the
  letters missing at the source (23 December).

## Quiz (built 14 December 2026)

Phase 4. **Play** on the song page (a one-song round) and **Quick round** on the Learn tab
(mixed from favorites, learning and recent songs, topped up from a starter list of 21 songs:
1, 2, 3, 6, 8, 9, 13, 101, 107, 114, 170, 192, 213, 228, 243, 269, 359, 525, 567, 1307, 1328,
owner-approved). Four question types: next line, order the lines, missing word, meaning.
Nothing is saved; no database, backup or preference change.

- **Code:** `lib/utils/quiz_questions.dart` (question maker), `lib/services/quiz_pool.dart`,
  `lib/ui/screens/play_screen.dart`; colors `correct` and `wrong` in `app_theme.dart`.
- **Rules worth knowing:** answers judged by text; missing word only from a trusted word-split
  (`trustedWordSplit`), words of 3 or more letters; meanings over 160 characters are left out
  (`quizMaxMeaningLength`); songs in `learningBlocklist` are never played; songs 8 and 9 get
  missing-word questions only once the v8 fixes clear their wrong split.
- **Verified:** `flutter analyze` clean, `flutter test` 573 passing, including a test that
  builds rounds for all 1,336 playable songs in the bundled database. Debug build on the
  emulator: a quick round in Tamil (dark) and English (light), a one-song round from the song
  page in Tamil, every question type, right and wrong answers, the summary, and Play this song.
  A device check found a quick round giving four meaning questions in a row; fixed (types now
  take turns) and checked again.
- **Code review** (fresh reviewer, whole branch): fixed a missing word offered with its
  punctuated twin, a wrong word that made another line of the song, a phrase with two meanings,
  the quick round doing nothing on a database error or opening twice, and a slow tap with very
  many favorites (now at most 15 songs a round). Left: TalkBack labels on the choice cards.
- **Not verified:** TalkBack, the tablet reading pane on a device (widget test only), a release
  build.
- **Left:** owner's Tamil wording review (new rows at the end of
  [`wording-review-learn.md`](wording-review-learn.md)).

## Daily prayer (built 13 December 2026)

Today card on Home, and the prayers from the Learn tab; the feed above replaced the first prayer
page. No database change at first (favorites came with v10): the prayers are a bundled read-only asset.

- **Master data:** `scriptures/prayers/prayers_v2.json`, a copy of the file in the
  `thiruppugazh_venduthalgal` project (owner's decision). After editing the master there,
  copy it here and run `python scripts/build_prayers.py`.
- 425 prayers: 1329 and 1337 are left out. Nine use the word splits in
  `word-splits-pending-review.json`, which no expert has checked.
- Not checked: English, tablet and landscape on a device, TalkBack.
- Left: owner's Tamil wording review of the new strings; the meanings' source credit.

### Fixed while testing: recovery from a corrupt database

`_rescueUserData` attached the set-aside file to the new database's connection. On Android,
corruption met there deletes that connection's database, the new one. Reproduced on the
emulator by cutting the database to 8 MiB (`run-as ... truncate -s 8388608`): no songs, the
auto-restore failed and was marked as attempted, and the learning list was gone after a
restart. It now reads the old file through sqflite's read-only connection, which ignores
corruption. After the fix the same cut restores from the snapshot, and a readable old file is
rescued in full. Desktop tests cannot show the deletion; repeat the emulator check if the
recovery code changes.

The same code is in `main` and `next`. The owner decided not to port it: it ships with v2.
