# Learn by heart: handoff (updated 14 December 2026)

Start here to continue the work. Branch: `feature/learn-and-play`. Nothing is merged into
`next` or `main`, and the app version is not bumped.

**Latest session: [`session-2026-12-15.md`](session-2026-12-15.md)** (song text fixes DB v8, the
Learning path, the Scriptures plan; its "Next session" list replaces the one below).

**Session before: [`session-2026-12-14.md`](session-2026-12-14.md)** (quiz, prayer feed, Learn
layout, practice reminder, coming-soon cards; what was verified and what is left). Read the
release blocker under "Left before release" first.

**Next up (updated 15 December):** the song data fixes (DB v8) and the Learning path (12 levels)
are done; see `session-2026-12-15.md` for what comes next (wording review, Scriptures Phase 0).

Prayer lyrics stay on the Mayuragiri word split (owner, 14 December 2026); no fuller split
exists in any of the projects.

## Built

- Learn tab (second tab), practice session, add a song from the Learn tab or the song page,
  Songs I'm learning (change verses, pause, remove), new verses a day.
- Temples moved to a button on Home; Home's buttons are two rows of two.
- Database v7 (`learning_songs`, `verse_progress`), kept through recovery, in export, import
  and Auto Backup. See [`database.md`](database.md).
- Discover card, privacy policy (13 December 2026), architecture doc.
- A code review of the branch; its eight findings are fixed.

## Verified

`flutter analyze` clean and `flutter test` 510 passing. On the emulator (debug builds):

| Test | Result |
|---|---|
| Upgrade from a 1.9 build (`next`) with data | All user tables and settings identical |
| Export to a file, `pm clear`, import | Everything back, including learning progress |
| Import the same file again | No duplicates |
| Import a backup made by 1.9 | No duplicates, learning progress untouched |
| Android Auto Backup (local transport), uninstall, reinstall | All data and settings back |

Practice was checked in Tamil and English, light and dark.

## Left before release

**RELEASE BLOCKER (owner, 13 December 2026): make no signed build until both the song content
fixes (DB v8, not done) and the damaged-database recovery fix (`0ac4660`, done on this branch
only) are in.** v2 is released as a whole; the recovery fix is not ported to `next` on its own.
See the top of `CLAUDE.md`.

1. Owner's Tamil wording review: [`wording-review-learn.md`](wording-review-learn.md).
2. On the emulator: the import dialog after the last text fix; the song-page button in Tamil
   and in the tablet reading pane.
3. Change the device date: due verses appear; after 40 days the session is capped at 10.
4. TalkBack on the new screens, English and Tamil.
5. Signed release APK, built and smoke-tested (shrinking and lint run only there).
6. Watch for "isn't responding" on first launch (seen once, debug build, emulator just booted).
7. If the Play listing links to a separate copy of the privacy policy, update it too.
8. Release steps: merge into `next`, version bump, changelog heading, publish, soak, merge to
   `main`, tag.

## Watch out

- **Database version clash.** The data fix plan on `next`
  (`docs/data-audit-2026-12-12.md`) says "v7". Learning took v7, so the data fixes must be
  **v8** (`song_fixes_v8.json`, `migrateToV8`), with a v7 era added to the upgrade matrix.
- `next` has three docs commits (the data audit) that this branch does not have.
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
them. Not verified: a reminder actually firing and its tap on a device.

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
- **Card (owner, same day):** each prayer sits on a card: title centred, place and number
  under it, a short rule, the lines centred; the meaning's paragraph stays left-aligned. Dots
  close together. Review fix: only a drag that starts at an end of a long text moves the feed.
- **Verified:** `flutter analyze` clean, `flutter test` passing (587). On the emulator in Tamil
  dark: Home → feed at today's prayer, swipe up, swipe left to the meaning, list → prayer 11 in
  the feed, the new Learn order, the songs page with its two songs, the settings sheet. No errors
  in logcat; learning data on the emulator unchanged.
- **Not verified:** English light on the device, TalkBack, a real tablet.
- **Left from review (minor):** going back to a long prayer opens at its top; Retry shows no
  spinner; a fast second drag during a hand-over might skip a prayer (not seen).
- **Seen, not changed:** some stored meanings carry `**` footnote marks (e.g. song 305). The old
  prayer page showed them too; the quiz already strips them with `cleanMeaning`.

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

## Daily prayer (built and committed 13 December 2026, not pushed)

Today card on Home, prayer page, all prayers (list and feed) from the Learn tab, and Learn
these verses. No database change: the prayers are a bundled read-only asset.

- **Master data:** `scriptures/prayers/prayers_v2.json`, a copy of the file in the
  `thiruppugazh_venduthalgal` project (owner's decision). After editing the master there,
  copy it here and run `python scripts/build_prayers.py`.
- 425 prayers: 1329 and 1337 are left out. Nine use the word splits in
  `word-splits-pending-review.json`, which no expert has checked.
- Checked: `flutter analyze`, `flutter test`, the script tests, and a debug build on the
  emulator in Tamil (Home dark; prayer page light; adding to learning). Not checked: English,
  tablet and landscape on a device, TalkBack, a release build.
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

## Next feature: daily prayer (original note)

Phase 2 in [`learn-by-heart-plan.md`](learn-by-heart-plan.md). Before starting, the owner
decides which copy of the prayer data is the master (this repo's `scriptures/prayers/`, the
multimedia repo, or the venduthalgal project), and approves the Today card sketch.
