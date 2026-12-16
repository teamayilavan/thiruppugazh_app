# Learning path

Decided by the owner on 15 December 2026. A card on the Learn tab opens **12 levels**, shown as
numbers only (no description of the rule). Nothing is saved and there are no points: a level is
a list of songs, and tapping one asks which verses to learn, like everywhere else.

## The rule

All **110 songs of 8 lines or fewer** (8 of 4 lines, 102 of 8 lines), shortest first. The path
stops there; longer songs (16 and 24 lines are most of the book) are not in it.

| Levels | Songs |
|---|---|
| 1 | The 4-line songs (8) |
| 2 to 6 | 8 lines, 2 to 3 words per line on average (52 songs) |
| 7 to 9 | 8 lines, 4 words per line (25) |
| 10 to 12 | 8 lines, 5 or more words per line (25) |

Inside a group the songs are ordered Arupadai Veedu (the six abodes) first, then other temples,
then common songs (`பொதுப்பாடல்கள்`), then by words per line and song number, and cut into levels
of 8 to 11. Words per line is the average over the printed lyric lines, not counting the `......`
marker. The four songs the app does not let anyone learn (`learningBlocklist`: 179, 834, 985, 1305)
are left out; none is short.

## Where it lives

- `assets/learning_path.json`: the song ids of each level. Built from the bundled database by
  `scripts/build_learning_path.py` (tests: `scripts/test_build_learning_path.py`). Rebuild it
  after any change to the song lyrics that changes a song's line count.
- `lib/services/learning_path_service.dart`: reads the asset.
- `lib/ui/screens/learning_path_screen.dart`: the levels list and one level's songs.
- Tests: `test/services/learning_path_service_test.dart` (the asset against the database),
  `test/ui/screens/learning_path_test.dart`.

No database, backup or preference change.

## Known weak songs (to fix later)

Included on purpose, as the owner asked. They work for learning; the quiz has fewer kinds of
question for them. Remove a song from this list when its text is fixed.

| Song | Level | Weak spot |
|---|---|---|
| 3 | 3 | no word-split |
| 107 | 2 | no word-split |
| 1247 | 12 | no clean word-split |
| 1304 | 12 | no word-split |
| 1328, 1330, 1332 | 9 | no word list or meanings, no English |
| 1329 | 5 | no word list or meanings, no English |
| 1333 | 3 | no word list or meanings, no English |
| 1337 | 6 | no word-split |

## Revision built (16 December 2026)

Design: [`learning-path-programme-proposal.md`](learning-path-programme-proposal.md). The owner
approved Stage 1 only (the 110 songs of 8 lines or fewer); Stage 2 and longer songs are not built.

| Phase | Built |
|---|---|
| 1 Progress, derived | `lib/services/path_progress.dart`; level rows read "3 of 11 by heart · 2 learning" once a song is begun (a fresh path stays numbers only); a tick on a finished level and song; the Learn card reads "5 of 110 songs by heart" |
| 2 Lasting marks | DB v9 `learned_marks` (`docs/database.md`); `LearningProvider.learnedSongIds`; in backup, recovery |
| 3 Following | "Next in your path" card with **Begin** (adds the whole song, Undo); `nextStep` picks the next song in the level you are working in, never a song already on your list; "Follow / Stop following" and the Learn-tab "Next: Level n" line (`learn_path_following`) |
| 4 Moments | a quiet note with the peacock on a finished level's page; "Quiz this level" on a level page once a verse in it is learned (`mixedRound` over the learned verses; results never count); the end of a practice session says "N songs are now by heart" when a song became by heart in it |

**By heart, since 16 December 2026** (`learning-review-2026-12-16.md`): the whole song recited
correctly and every verse in box 4 or more.

**Added the same day, from the proposal (4.2, 4.4, 4.5):** while an active song has verses not yet
begun (`hasUnstartedVerses`) the next-step card says current songs come first and offers **Begin
anyway**, and the Learn tab leaves out "Next: Level n"; the end of a session says which level was
completed in it (`levelsCompletedBetween`).

Not built: a note in the
remove confirmation that a path song keeps its mark, Stage 2.
