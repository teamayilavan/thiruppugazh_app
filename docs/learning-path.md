# Learning path

Levels and their order decided by the owner on 18 December 2026 (first built 15 December as 12
numbered levels). A card on the Learn tab opens **14 named levels**. There are no points: a level is
a list of songs, and tapping one asks which verses to learn, like everywhere else.

## The rule

All **110 songs of 8 lines or fewer** (8 of 4 lines, 102 of 8 lines). Longer songs are not in it.
The groups come in this order; a group of more than 10 songs is split into parts of nearly equal size.

| Levels | Group | Songs |
|---|---|---|
| 1 | Vinayagar Thuthi (song 3) | 1 |
| 2 | 4 Lines Thiruppugazh | 8 |
| 3 to 4 | Arupadai Thiruppugazh | 18 (9, 9) |
| 5 to 6 | Pancha Bootha Sthalam | 12 (6, 6) |
| 7 to 10 | Thiruppugazh Sthalams (other temples) | 37 (10, 9, 9, 9) |
| 11 to 14 | Pothu Paadalgal | 34 (9, 9, 8, 8) |

- Arupadai Veedu songs run in the order of the abodes (Thirupparankundram, Tiruchendur, Pazhani,
  Swamimalai, Thiruthani, Pazhamudhircholai).
- Pancha Bootha songs run earth, water, fire, air, ether: Kanchipuram, Thiruvanaikaval,
  Tiruvannamalai (`திருவருணை`), Kalahasti, Chidambaram.
- Inside one temple, and in the other groups, fewest words per line come first, then song number.
- `குன்றுதோறாடல்` is counted with the other temples, not as an Arupadai abode.
- The 4-line songs stay together in level 2 whatever their temple.
- The four songs in `learningBlocklist` (179, 834, 985, 1305) are left out; none is short.

## Where it lives

- `assets/learning_path.json`: each level's group, part and song ids. Built from the bundled database by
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
| 3 | 1 | no word-split |
| 107 | 3 | no word-split |
| 1247 | 14 | no clean word-split |
| 1304 | 14 | no word-split |
| 1328, 1330, 1332 | 6, 10, 10 | no word list or meanings, no English |
| 1329 | 8 | no word list or meanings, no English |
| 1333 | 7 | no word list or meanings, no English |
| 1337 | 13 | no word-split |

## Revision built (16 December 2026)

Design: [`learning-path-programme-proposal.md`](learning-path-programme-proposal.md). The owner
approved Stage 1 only (the 110 songs of 8 lines or fewer); Stage 2 and longer songs are not built.

| Phase | Built |
|---|---|
| 1 Progress, derived | `lib/services/path_progress.dart`; level rows read "3 of 11 by heart · 2 learning" once a song is begun (a fresh path shows no counts); a tick on a finished level and song; the Learn card reads "5 of 110 songs by heart" |
| 2 Lasting marks | DB v9 `learned_marks` (`docs/database.md`); `LearningProvider.learnedSongIds`; in backup, recovery |
| 3 Following | "Continue your path" card with **Practise** (`continueStep`): the song being learned with verses to start, else the next not begun. It replaced Begin, Follow / Stop following and the "current songs come first" message on 18 December 2026 (`practice-plan.md`) |
| 4 Moments | a quiet note with the peacock on a finished level's page; "Quiz this level" on a level page once a verse in it is learned (`mixedRound` over the learned verses; results never count); the end of a practice session says "N songs are now by heart" when a song became by heart in it |

**By heart, since 16 December 2026** (`learning-review-2026-12-16.md`): the whole song recited
correctly and every verse in box 4 or more.

**Added the same day:** the end of a session says which level was completed in it
(`levelsCompletedBetween`). Since 18 December the path no longer waits for songs being learned.

Not built: a note in the
remove confirmation that a path song keeps its mark, Stage 2.
