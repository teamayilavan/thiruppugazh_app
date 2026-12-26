# Database Documentation

The application uses SQLite via the `sqflite` package. The database file `thiruppugazh.db` is pre-populated and bundled as an asset, then copied to the device on first launch.

**Current version:** 10, on `feature/learn-and-play` (version 2, not released). The store (1.9.0) has version 6. Versions 7, 9 and 10 add user-owned tables for learning and favorite prayers; 8 corrects song text. See Migration History.

---

## Schema

### `songs`

Stores the main content of all Thiruppugazh songs.

**Tamil content (v1/v2):**

| Column | Type | Notes |
|---|---|---|
| `id` | INTEGER PK | Unique identifier |
| `title` | TEXT | Tamil title |
| `lyrics` | TEXT | Full Tamil lyrics (joined string) |
| `tune` | TEXT | Tāḷa pattern (joined string) |
| `place` | TEXT | Associated temple name (Tamil) |
| `kaumaram_id` | TEXT | Reference ID on Kaumaram.com |
| `tune_list` | TEXT | JSON array of tāḷa lines |
| `lyrics_list` | TEXT | JSON array of lyric lines |
| `words` | TEXT | JSON array of word-group strings (from `word_meanings[].words`) |
| `meanings` | TEXT | JSON array of meaning strings (from `word_meanings[].meaning`) |
| `pathavurai` | TEXT | All meanings joined as a single paragraph (search use only) |
| `patham` | TEXT | Segmented word breakdown (search use only) |
| `search_content` | TEXT | Denormalized search text |
| `is_favorite` | INTEGER | 0 or 1 |

**English content (v3):**

| Column | Type | Notes |
|---|---|---|
| `english_title` | TEXT | Romanized title |
| `english_venue` | TEXT | Romanized temple name |
| `english_tune_list` | TEXT | JSON array — Tamil tune syllables transliterated |
| `english_lyrics_list` | TEXT | JSON array — romanized lyric lines (empty separators stripped) |
| `english_words` | TEXT | JSON array — `english_meanings[i].word` for each i |
| `english_meanings_list` | TEXT | JSON array — `english_meanings[i].meaning` for each i |
| `english_pathavurai` | TEXT | All English meanings joined (search use only) |

All v3 English columns are nullable. Songs without English data (17 have no `english_title`) have NULL in these columns; the app falls back to Tamil for those.

**Mayuragiri word-separated lyrics (v4):**

| Column | Type | Notes |
|---|---|---|
| `mayuragiri_lyrics_separated` | TEXT | Tamil lyrics with padham (word) separation, sourced from mayuragiri.com |
| `mayuragiri_english_lyrics_separated` | TEXT | English/romanized equivalent |

Both nullable, populated via `assets/mayuragiri_data.json` (a patch keyed by song ID, applied in the v4 migration) rather than the main `songs/*.json` rebuild — the section stays hidden for any song where scraping didn't succeed.

---

### `categories`

User-defined and system categories for organising songs.

| Column | Type | Notes |
|---|---|---|
| `id` | INTEGER PK AutoIncrement | |
| `name` | TEXT UNIQUE | `id = 1` is reserved for "Favorites" |

---

### `song_categories`

Junction table — many-to-many between songs and categories.

| Column | Type | Notes |
|---|---|---|
| `song_id` | INTEGER FK → `songs.id` | Cascade delete |
| `category_id` | INTEGER FK → `categories.id` | Cascade delete |

---

### `temples`

Distinct temple names derived from `songs.place`, with song counts.

| Column | Type | Notes |
|---|---|---|
| `id` | INTEGER PK AutoIncrement | |
| `name` | TEXT UNIQUE | Tamil temple name — used as the query key for `getSongsByTemple()` |
| `song_count` | INTEGER | Count of songs for that temple |
| `english_name` | TEXT | Romanized temple name (added in v3, nullable) |

`english_name` is populated in the v3 migration via:
```sql
UPDATE temples
SET english_name = (
  SELECT english_venue FROM songs
  WHERE songs.place = temples.name
    AND songs.english_venue IS NOT NULL
  LIMIT 1
);
```

---

### `highlights`

User-created highlights within song verses.

| Column | Type | Notes |
|---|---|---|
| `id` | INTEGER PK AutoIncrement | |
| `song_id` | INTEGER FK → `songs.id` | Cascade delete |
| `verse_index` | INTEGER | Index into `lyrics_list` |
| `text_content` | TEXT | The highlighted text |
| `created_at` | TEXT | ISO 8601 timestamp |

---

### `notes`

User notes attached to songs (one note per song).

| Column | Type | Notes |
|---|---|---|
| `id` | INTEGER PK AutoIncrement | |
| `song_id` | INTEGER FK → `songs.id` | Cascade delete |
| `content` | TEXT | Note body |
| `created_at` | TEXT | ISO 8601 timestamp |
| `updated_at` | TEXT | ISO 8601 timestamp |

---

### `links`

Web links a user attached to a song (a video, a discourse, a shared post). Many per song. Stores only the URL and an optional label — nothing is fetched, so it works fully offline; tapping a link opens it externally. Only `http`/`https` URLs are stored.

| Column | Type | Notes |
|---|---|---|
| `id` | INTEGER PK AutoIncrement | |
| `song_id` | INTEGER FK → `songs.id` | Cascade delete |
| `url` | TEXT | Absolute http(s) URL |
| `title` | TEXT | Optional user label; the UI falls back to the domain |
| `created_at` | TEXT | ISO 8601 timestamp |

---

### `learning_songs` and `verse_progress`

User data for learning by heart. `learning_songs` is the "songs I'm learning" list: `song_id` (key), `added_at`, `first_verse`, `last_verse` (0-based, inclusive; NULL = to the end), `paused`. `verse_progress` holds one row per learned verse: `song_id`, `verse_index` (key with `song_id`), `verse_hash`, `box` (1 to 6), `due_on` (`YYYY-MM-DD`, local), `introduced_at`, `last_reviewed_at`, `reviews`, `lapses`. It references `learning_songs`, so removing a song from the list removes its progress (`idx_verse_progress_due` on `due_on`).

`verse_progress.verse_index` is a **verse** index into the song's Tamil lyrics grouped by `splitIntoVerses`. (`highlights.verse_index` is in fact a line index into the lyrics shown when it was made. A lyric correction can move that line, so `highlightLine` in `lib/utils/highlight_lines.dart` finds it by `text_content` first; the row itself is never rewritten.) `verse_hash` fingerprints the verse's Tamil letters, so a later correction to the lyrics is noticed and progress is never moved onto different text silently. Never write `learning_songs` with `INSERT OR REPLACE`: it would cascade-delete the progress.

### `learned_marks`

User data for the Learning path (v9). One row when a song, or a range of its verses, first came to be **held by heart** (the whole song recited correctly, and every verse in box 4 or more): `song_id`, `first_verse`, `last_verse` (0-based, inclusive; the whole song is `0` to its last verse), `reached_on` (`YYYY-MM-DD`, local; the day the song was first recited correctly). Primary key (`song_id`, `first_verse`, `last_verse`). **No foreign key** to `learning_songs`, on purpose: removing a song from the learning list, or a verse slipping back a box, must not take the mark away, so progress on the path never goes backwards. Written by `LearningProvider` after each load; the earlier `reached_on` always wins (`saveLearnedMarkIfEarlier`). Never edited by hand and never deleted by the app. In the backup file as `learned_marks` (a list; additive, backup `version` stays 1; old backups without it import as before; bad rows and songs this install lacks are skipped). Also rescued by the damaged-database recovery.

### `song_recitations`

User data for learning by heart (v10): recitations of a whole song from memory, one row a song. `song_id` (key), `box` (1 to 6, the song's own schedule, starting from 3), `due_on` (`YYYY-MM-DD`), `passed_on` (the day it was first recited correctly, or NULL; never cleared), `last_reviewed_at`, `reviews`, `lapses`. It references `learning_songs`, so removing a song removes it (the `learned_marks` row stays). In the backup file as `song_recitations` (additive, backup `version` stays 1): on import the later practice wins and the earlier `passed_on` is kept. Also rescued by the damaged-database recovery.

Dates in the learning tables are **learning days**: practice before 3 in the morning counts towards the day before (`learningDay` in `lib/utils/local_date.dart`).

### `prayer_favorites`

User data (v10): the prayers marked as favorites. `prayer_key` (key; the bundled prayer's `key` in `assets/prayers.json`: the song number, with a suffix for a song's later prayers) and `created_at`. No foreign key. In the backup file as `prayer_favorites` (additive, backup `version` stays 1; import only adds; bad rows are skipped). Also rescued by the damaged-database recovery. If `scripts/build_prayers.py` is ever changed, existing keys must keep naming the same prayer.

## Indexes

| Index | Table | Column | Purpose |
|---|---|---|---|
| `idx_songs_is_favorite` | `songs` | `is_favorite` | Fast favorites query |
| `idx_song_categories_category_id` | `song_categories` | `category_id` | Fast category song list |
| `idx_highlights_song_id` | `highlights` | `song_id` | Fast highlight lookup per song |
| `idx_notes_song_id` | `notes` | `song_id` | Fast note lookup per song |
| `idx_links_song_id` | `links` | `song_id` | Fast link lookup per song |

---

## Migration History

| Version | Change |
|---|---|
| 1 | Initial schema |
| 2 | Added indexes (`idx_songs_is_favorite`, `idx_song_categories_category_id`, `idx_highlights_song_id`, `idx_notes_song_id`). A v1 (1.0.0) database predates `is_favorite` and the notes/highlights tables, so this step first runs the idempotent schema setup (`CREATE TABLE IF NOT EXISTS`, add `is_favorite` if missing), then the indexes. Non-fatal. |
| 3 | Added 7 English columns to `songs`; added `english_name` to `temples`; populated via `assets/english_data.json` migration asset |
| 4 | Added `mayuragiri_lyrics_separated`/`mayuragiri_english_lyrics_separated` to `songs`; populated via `assets/mayuragiri_data.json` migration asset |
| 5 | Data-only fix: `UPDATE`s songs 1328 and 1338 from `assets/song_fixes_v5.json` (`migrateToV5`). Touches only `lyrics`, `tune`, `tune_list`, `lyrics_list`, `pathavurai`, `search_content`, `mayuragiri_lyrics_separated` — never `is_favorite`, and never delete/replace (notes, highlights and category links cascade-delete with the song row). Also re-inserts songs 1–6 (`assets/song_restore_v5.json`, `INSERT OR IGNORE`, never overwriting an existing row, `is_favorite` always 0) and refreshes their temples' `song_count`. Fresh installs get the same rows from the rebuilt bundled DB. |
| 6 | Added the `links` table and `idx_links_song_id` (`migrateToV6`). Purely additive, idempotent, and non-fatal; existing data is untouched. Fresh installs create it in `onCreate`. |
| 7 | Added `learning_songs`, `verse_progress` and `idx_verse_progress_due` (`migrateToV7`). Purely additive, idempotent and non-fatal, and re-ensured on every open. Fresh installs create them in `onCreate`. |
| 8 | Data-only fix of song text (`migrateToV8`, from `assets/song_fixes_v8.json`, built by `scripts/song_data_v8.py`). `UPDATE`s only these `songs` columns: `place`, `lyrics`, `lyrics_list`, `words`, `meanings`, `pathavurai`, `patham`, `search_content`, `english_venue`, `english_lyrics_list`, `english_words`, `english_meanings_list`, `english_pathavurai`, `mayuragiri_lyrics_separated`, `mayuragiri_english_lyrics_separated`; never `is_favorite`, never delete/replace a song row. The patch holds final values (not edits), so the step is idempotent, and it is non-fatal. It then renames/merges the affected `temples` rows and re-counts their songs. What it fixes: another song's word-split is cleared (Tamil: 7, 8, 9, 70, 808, 1046, 1048; romanised: 7, 8, 9, 67, 808, 818, 962, 1048); the tune pattern and `......... Song .........` header removed from the English lyrics of 23 songs; the "to come" placeholder removed from 1335–1340; `*` footnote marks, `call Giri` (786) and `.x` (1068) removed from word-split lines; stray carriage returns removed from word lists and meanings; non-breaking spaces in `place` (29 songs, 13 temples) made normal spaces; `விரிஞ்சிபுரம்*` merged into `விரிஞ்சிபுரம்` (one temple, 5 songs, English name `virinjipuram`); letters missing from the Tamil meanings of 20 songs put back (added 2026-12-23, `LOST_LETTERS` in `scripts/song_data_v8.py`). The word-split of 33 songs that had none was added (2026-12-25, `scripts/word_splits.json`; see Known Data Issues). Fresh installs get the same text from the rebuilt bundled DB. Tests: `test/data/migration_v8_test.dart` (upgraded == fresh, idempotent, user tables unchanged) and the v7 era in `migration_matrix_test.dart`. |
| 9 | Added `learned_marks` (`migrateToV9`; `createLearnedMarksTable`, also created with the learning tables and re-ensured on every open). Purely additive, idempotent and non-fatal. Tests: `test/data/learned_marks_test.dart` (v8 to v9 keeps learning data, run twice, earlier day wins, outlives the song, backup round trip and old backups) and the matrix in `migration_matrix_test.dart`. |
| 10 | Added `prayer_favorites` while v10 was still unreleased (also created on every open, so a test install already at v10 gets it; `test/data/prayer_favorites_test.dart`). Added `song_recitations` (`migrateToV10`; `createRecitationsTable`, also created with the learning tables and re-ensured on every open). Purely additive, idempotent and non-fatal. Tests: `test/data/recitation_data_test.dart`, `recovery_learning_test.dart` and the matrix in `migration_matrix_test.dart`. |

### Recovery of an unusable database file

On open, a file that is not a valid songs database (corrupt, or no songs) is **not deleted**. It is renamed to `thiruppugazh.db.corrupt-<timestamp>`, a fresh copy of the bundled database is put in place, and the user's own tables (`categories`, `song_categories`, `notes`, `highlights`, `links`, `learning_songs`, `verse_progress`, `song_recitations`, `learned_marks`, `prayer_favorites`, and `is_favorite`) are copied back from the old file table by table (best effort, through a read-only connection of its own, never `ATTACH`: Android deletes the database of a writable connection that meets corruption). If every table copied cleanly the old file is deleted; otherwise it is kept (one at most). `DatabaseHelper.wasRecovered` is then true, which lets the Auto Backup restore run again even if its one-shot marker already exists. No schema change.

---

## Known Data Issues

- **Fixed in v5 (2026-09-30):** songs **1328** (`ஏறுமயிலேறி`) and **1338** (`சிவணிதா வியமனது`) had their lyrics stored in the `tune` column. 1338's `tune` also held the word-separated (சொற்பிரிவு) block, now recovered into `mayuragiri_lyrics_separated`. 1328's `tune`/`tune_list` held 8 lyric lines plus prose meaning; the lyrics moved to `lyrics`/`lyrics_list` and the meaning to `pathavurai`. 1328's `tune` is now empty (the true tāḷa isn't in the source data) and it still has no `words`/`meanings` or English data; four trailing lines of its prose (`6. என்னை உன்னோடு…`) belonged to a different verse and were dropped.
- **Songs 1–6 restored in v5 (2026-09-30):** `கைத்தல நிறைகனி`, `பக்கரை விசித்ரமணி`, `உம்பர் தரு`, `நினது திருவடி`, `விடமடைசு வேலை` (place `விநாயகர்`) and `முத்தைத்தரு` (`திருவருணை`) were in the 1.1.0 database but silently missing from every bundled DB since 1.2.0, because the rebuild from `songs/*.json` started at `0007.json`. Recreated from the 1.1.0 DB as `songs/0001–0006.json` (stray whitespace trimmed). They have no English data (the app falls back to Tamil) and no Mayuragiri word-separated lyrics yet. Upgraders from 1.1.0 kept their original rows; their song 1 has place `" விநாயகர்"` (leading space), so the temple list shows two `விநாயகர்` entries for them — a 1.1.0-era quirk.
- **Fixed in v8 (2026-12-15):** the errors in `docs/data-audit-2026-12-12.md` sections A1–A4 and the stray marks, carriage returns, non-breaking spaces and the split temple listed in the v8 row above. The missing letters (mostly ஸ) are missing on kaumaram.com too; they were settled from the rest of its pages and mayuragiri.com. Still wrong, awaiting a reliable source: one word in the meaning of 1009 (`(வசீகரத்) ை`), broken words (audit section B, except the stray marks), 1305, the missing content in section D, inconsistent English place spellings (section C), and the "worth a look" items (section E).
- **Word-split added (2026-12-25, part of v8):** 27 songs from mayuragiri.com, whose pages now have a split panel (`.tp-panel[data-p="p"]`): 1–9, 70, 107, 1304, 1306, 1308, 1310–1313, 1315, 1317, 1319, 1320, 1328, 1334–1337. Six (808, 1046, 1048, 1322, 1324, 1326) are the split in kaumaram.com's word meanings, arranged by hand into the sung lines, a few joined words split further: Mayuragiri shows the neighbouring song's split for the first three and unsplit text for the rest. Checked by script against our lyrics; **not yet read through by a Tamil reader**. Still none: 1305 (doubtful text; Mayuragiri changes words), 1314, 1316, 1318, 1325 (only partly split there), 1321, 1323, 1339, 1340 (only lightly split on Kaumaram), 1329–1333 (split nowhere). shaivam.org showed no Thiruppugazh text in searches and blocks automated reading. Romanised word-split was not added.
- **Lyrics of 179 (2026-12-26, part of v8):** the lost ஸ of `ஸாமீ நமோநம` is back in `lyrics`, `lyrics_list`, `words`, `patham` and `search_content`; v8 may now also update `lyrics` and `lyrics_list`.
- **Romanised word-split completed (2026-12-26, part of v8):** 1,166 songs had lost their first verse there, because `mayuragiri_scraper.py` drops the first paragraph as the tune and most English columns have none (a new scrape would lose it again). The lines are in `scripts/english_split_starts.json`: 168 songs copied from Mayuragiri's 2023 pages in the Internet Archive (the site itself now shows that verse, unsplit, in the tune's place), 998 from our own `english_words` (kaumaram.com), cut by script where the sung lines break and 12 of them arranged by hand. Checks: each finished split spells the whole song (at most 14% of letters differ, as joined words do); of 116 songs solved both ways, 110 were the same word for word, 4 differed only in where a line or dash falls, 2 in a word. 939's last line was in Tamil letters and is now in English. 444's 11th line stays unsplit, as in the Tamil. The same day 30 songs that had no romanised word-split got Mayuragiri's (`scripts/english_word_splits.json`): 1–8, 155, 205, 399, 819, 923, 943, 949, 965, 1311–1313, 1315, 1317, 1319, 1320, 1322, 1327, 1328, 1334–1337, each checked by script line for line against the Tamil. Still none: 54 songs, which the site shows unsplit, in part or with another song's text.
- **Still open:** no word-by-word meanings for 1328–1333, 1338–1340; no English data for 1–6, 67, 340, 444, 1327–1334; 1326 has no tune (intentional, not a tāḷa song); 1305 has 14 lyric lines / 6 tune lines (possibly two merged songs).

---

## `DatabaseHelper` API

**Transactions:** `runInTransaction<T>(Future<T> Function(Transaction txn) action)` runs a block atomically. The favorites/notes/highlights/categories mutation methods below all accept an optional trailing `{DatabaseExecutor? executor}` — pass the `Transaction` from `runInTransaction` to make a write participate in it instead of running against the default connection. Used by backup import (`BackupService.applyImport`, see [`automated-backup-plan.md`](automated-backup-plan.md)) so a failed or interrupted import can't leave the database half-written.

**Mutation hook:** `DatabaseHelper.onMutation` is a static `void Function()?` callback fired after every favorite/category/note/highlight write (regardless of whether it ran inside a transaction). `AutoBackupService` sets this at app startup to debounce a fresh backup snapshot write on any change.

### Songs
- `getAllSongs()` — all songs sorted by Tamil title
- `getSongById(int id)` — single song by ID
- `getRandomSong()` — one uniformly random song, chosen DB-wide (a random offset into the id-ordered table via `getSongByIndex`, not `ORDER BY RANDOM()`), not just from whatever page is loaded — backs the Home screen's random-song shuffle FAB
- `getSongByIndex(int index)` — single song by row position
- `getSongsPaginated({int page, int pageSize})` — paginated list
- `getAllSongIds({DatabaseExecutor? executor})` — every song ID as a `Set<int>`, used by backup import to skip entries referencing a song no longer in this install instead of tripping a foreign-key constraint
- `searchSongsWithFilter(SearchFilter filter)` — LIKE-based search across title, lyrics, words, place, tune, kaumaram\_id, pathavurai; handles Tamil ன/ந variation and casual "Tanglish" spelling (place/temple search only) for English/romanized fields; v3 also searches English columns in parallel

### Categories
- `getCategoriesWithSongCounts()` — categories with song counts
- `createCategory(String name)` — new category
- `updateCategory(int id, String name)` — rename
- `deleteCategory(int id)` — delete (cascades to `song_categories`)
- `addSongToCategory(int songId, int categoryId)`
- `removeSongFromCategory(int songId, int categoryId)`
- `getSongsByCategoryId(int categoryId)`
- `getCategoryIdsForSong(int songId)`

### Favorites
- `toggleFavorite(int songId, bool isFavorite)`
- `getFavoriteSongs()`
- `getFavoriteSongIds()` — just the ids, without the song text; used by backup export

### Highlights
- `addHighlight(Highlight highlight)`
- `removeHighlight(int id)`: by row id, since two highlights can share a line number after a lyric correction
- `getHighlightsForSong(int songId)`
- `getAllHighlights()`
- `getHighlightsWithSongs()` — highlights joined with song titles

### Notes
- `saveNote(Note note)` — insert or update
- `getNoteForSong(int songId)`
- `getAllNotes()`
- `getNotesWithSongs()` — notes joined with song titles
- `deleteNote(int songId)`

### Links
- `addLink(SongLink link)` — insert
- `addLinkIfAbsent(SongLink link)` — insert unless the song already has that URL; returns whether a row was added (used by backup import and the share flow)
- `deleteLink(int id)`
- `getLinksForSong(int songId)` — oldest first
- `getAllLinks()`
- `getLinksWithSongs()` — links joined with song titles

### Temples
- `getAllTemples()` — all temples sorted by Tamil name; returns `english_name` column in v3
- `getSongsByTemple(String templeName)` — songs by Tamil `place` value
