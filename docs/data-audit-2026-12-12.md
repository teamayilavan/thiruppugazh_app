# Song data audit, 2026-12-12

Scope: `assets/thiruppugazh.db` (1,340 songs, 215 temples) on `next` at `4766588`. Read-only; **nothing was changed**. Numbers below are song ids, which equal the kaumaram numbers for every song.

## How it was checked

Scripts compared the fields of each song with each other: JSON validity, characters, line and entry counts, and a consonant-skeleton comparison of lyrics, word-split lines, transliteration and meanings. `songs/*.json`, `english_data.json` and `mayuragiri_data.json` were compared with the database. Suspicious songs were read by eye; long lists were not all read.

**Not checked:** spelling against a printed or authoritative text, whether each meaning is correct, the romanisation letter by letter, or anything on a device. A wrong word that is well-formed and consistent across fields would not be found.

## A. Wrong text is shown

### A1. Tamil word-split lyrics belong to another song (7)

| Song | Shows the word-split of |
|---|---|
| 7 | 71 |
| 8 | 80 |
| 9 | 90 |
| 70 | 71 |
| 808 | 807 |
| 1046 | 1045 |
| 1048 | 1047 |

### A2. Romanised word-split lyrics are wrong (8)

7, 8, 9, 67, 808, 818, 962, 1048. Song 962 shows Tamil text in the English field. Song 1046 has the right text but is missing its first two lines.

### A3. English lyrics start with the tune pattern (23; 19 of them also show a "......... Song ........." header)

311, 340, 444, 454, 455, 475, 500, 511, 512, 551, 572, 622, 669, 807, 826, 858, 875, 960, 1018, 1148, 1150, 1153, 1305

Tune syllables inside the Tamil lyrics of 91, 481, 520, 673, 720, 803, 926, 966 and 1124 are **not** errors: they sit mid-song, match in Tamil, English and word-split, and lead into dance syllables.

### A4. Placeholder or unfinished content

- **1335 to 1340:** English word list is the single text "to come" and the English meaning is empty.
- **1305:** meanings contain `??? ..` three times, one saying "இங்கு முற்றுப் பெறவில்லை" (not finished). Already known as an odd song (14 lyric lines, 6 tune lines).

## B. Damaged text

| Problem | Songs |
|---|---|
| Line break or missing letter inside a word, lyrics | 179, 834, 985 |
| Same, meanings | 57, 556, 795, 1009, 1047, 1053, 1170 |
| Same, word list | 179, 961, 1058, 1117, 1121, 1162, 1312 |
| Same or wrongly encoded vowel signs, word-split | 813, 961, 1058, 1121, 1162 |
| Stray Latin text | 786 ("call Giri"), 1068 (".x") |
| Footnote marks `*` left in word-split | 103, 226, 559, 775, 843, 990, 1097 |

Stray carriage returns (invisible) are also present: meanings of 29 songs, words of 3.

## C. Temples and places

- `விரிஞ்சிபுரம்` (2 songs) and `விரிஞ்சிபுரம்*` (3 songs) appear as two temples.
- 29 songs have a non-breaking space in `place` (for example `ஆறு திருப்பதி`, `வைத்தீசுரன் கோயில்`). Searching with a normal space may miss them (not tried in the app).
- No English name: `திருக்கானப்பேர்`, `திருப்பூவணம்`, `விநாயகர்`.
- About 30 places have inconsistent English spellings across their songs (Kanchipuram has five).
- General songs: 1052 has English place "Madhurai"; 994 has "common - thuthippAdal".

## D. Missing content

| Missing | Songs |
|---|---|
| Meanings and word list (9) | 1328 to 1333, 1338 to 1340 |
| English lyrics and meanings (13) | 1 to 6, 67, 1328 to 1333 |
| English title and place (17) | 1 to 6, 67, 340, 444, 1327 to 1334 |
| Tamil word-split (40), English word-split (76) | includes 1 to 6 |
| Tune | 1326 (intentional), 1328 |

## E. Worth a look (may be fine)

- English lyric lines joined or repeated, which changes verse grouping: 426, 857, 1083 (joined), 59 (first two lines repeated).
- Meanings may not cover lines 13, 14, 18, 20 of song 296.
- Word-split line count differs from the lyrics in 28 songs; most are only broken differently.
- 944 and 1331 share a title and much of their text (different temples); probably two versions.
- `lyrics` (used by search, not the song page) of 1329, 1330, 1331, 1340 contains commentary prose.

## Passed

- Database integrity check; 1,340 songs, no gaps or repeated ids.
- Every list field is valid JSON; Tamil word and meaning counts pair up in every song.
- Temple song counts match.
- No HTML, mojibake or zero-width characters.
- `songs/*.json` matches the database on title, place and lyrics.
- The upgrade patches match the database, except that `english_data.json` has nothing for 340, 444, 1327, 1334.

## Fixing

- Fix the source (`songs/*.json`, `assets/mayuragiri_data.json`, `assets/english_data.json`) as well as the bundled database, or a rebuild brings the errors back.
- Installed apps keep their old database, so a fix reaches them only through a data migration like v5 (`UPDATE` only; never delete or replace a song row, or notes, highlights and links go with it).
- A3 is mechanical. A1 and A2 can be cleared mechanically, but the correct text for the A1 songs is not in `mayuragiri_data.json` under any song id, so restoring it needs an outside source. B and A4 also need checking against a reliable source.

## Proposed fix for the next release (not approved)

Status on 2026-12-12: documented only. The owner will continue in a later session; no data or code has been changed.

- **A1, A2:** clear the wrong word-split, per language, so the section is hidden. Leave 1046 (right text, two lines missing).
- **A3:** strip the tune lines from the English lyrics.
- **A4:** remove "to come" from 1335 to 1340.
- **Cleanups:** "call Giri", ".x", `*` marks, carriage returns, non-breaking spaces in `place`, merge `விரிஞ்சிபுரம்*` (songs and temple counts).
- **Files:** bundled DB, source JSON, new `assets/song_fixes_v7.json`, `migrateToV7` (DB 6 to 7, `UPDATE` of song and temple data only), tests, `CHANGELOG.md`, `docs/database.md`. User tables and backup format unchanged.
- **Verify:** upgrade from every earlier version with user data, `flutter analyze`, `flutter test`, emulator.
- **Needs a reliable source first:** B (broken words), 1305, section D (missing content), correct word-splits for the A1 and A2 songs.
