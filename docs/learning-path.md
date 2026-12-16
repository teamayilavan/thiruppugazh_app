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

## Revision planned (16 December 2026)

The owner wants the whole idea revised: the path should be a **structured, self-paced learning
programme with progress tracking**, so learners feel the satisfaction of finishing a level and
moving to the next. Today nothing is saved and a level is only a list of songs.

Constraints that stay (`CLAUDE.md`): no points, streaks or leaderboards; opt-in and quiet; offline,
no accounts; user data is sacred (additive schema, migration, backup export and import, docs, tests
against every earlier DB version). The design pass is being done with an Opus agent; its proposal
will be added here, then reviewed with the owner before any code.
