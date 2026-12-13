# Learn by heart: handoff (13 December 2026)

Start here to continue the work. Branch: `feature/learn-and-play`. The commits for the daily
prayer, the recovery fix and these notes are local, **not pushed**. Nothing is merged into
`next` or `main`, and the app version is not bumped.

The next session takes up other features (owner, 13 December 2026). Read the release blocker
under "Left before release" first.

Still open from the daily prayer: on a phone, the taller Today card pushes Random song and
Recent below the first screen (offered to tighten it; not decided).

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
  expert review.
- Behaviour unchanged from 1.9: a file backup carries no settings, and importing replaces the
  notes and highlights of songs that are in the backup.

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
