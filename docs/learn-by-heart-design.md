# Learn by heart: design

**Status:** Built on `feature/learn-and-play` in December 2026; kept as the design record. For the
current state see [`session-2026-12-25.md`](session-2026-12-25.md).
**Written:** 2026-12-13 on `feature/learn-and-play` (3 commits behind `next`; the data audit
on `next` was read).
**Plan:** [`learn-by-heart-plan.md`](learn-by-heart-plan.md).
**Replaces as the working design:** the learning parts of
[`memorization-practice-plan.md`](memorization-practice-plan.md),
[`learn-and-play.md`](learn-and-play.md) and [`v2-content-plan.md`](v2-content-plan.md). Those
stay as the discussion record; section 14 lists where they are wrong or out of date.

Labels used below: **(owner)** decided by the owner; **(assumed)** my recommendation for an
open question, used until the owner answers; **(my call)** a minor choice I settled.

---

## Owner decisions, 2026-12-13 (these override anything below that differs)

1. **Do not wait for the data fixes.** Build the feature now; experts still have to review the
   songs and fixes. So learning takes **DB v7** and the data fixes take a later version.
   Corrected content is swapped in then: progress follows section 9.3. Songs with damaged
   text stay blocked (11.3) until corrected.
2. **Temples becomes a button on Home.** The second bottom-bar tab, freed by that, becomes the
   home of the new features: a practice card, then cards for scriptures and later ideas. This
   replaces open question 2 and the Home learning card of 7.3. The new tab and the Home
   button row need their sketches approved before they are built.
3. **Today on Home holds both** the song and the prayer.
4. **Practice in English letters is offered as an option.**
5. **No prayer is left out for lack of a word split.** The 11 get splits, in
   `scriptures/prayers/word-splits-pending-review.json` (proposals, not yet checked by an
   expert). This replaces the "left out" rule in section 8. To review: 1313 (low
   confidence), 1329 (a fragment with no meaning), 1330 (no meaning), 1335 (the stored
   meaning belongs to another verse), 1337 (courtesan theme).

## Open questions for the owner

Ordered by how much they change what gets built. The design below uses the recommendation.

1. **Release order.** The data fixes on `next` (proposed DB v7) must reach devices before
   anyone memorises from the data (section 11).
   - a. Data fixes (DB v7) → Learn by heart (DB v8) → Daily prayer → Quiz → Stories.
   - b. Data fixes together with the Daily prayer (no schema change for either) → Learn by
     heart (DB v8) → Quiz → Stories.
   - c. Learn by heart first, data fixes after (learning would take DB v7).
   - **Recommendation: a.** The data must be right before people memorise it; learning is
     the primary goal and the only release that adds user data, so it should soak alone; the
     prayer's "Learn these verses" button then works on the day the prayer ships. Option b
     is also sound if you want something out sooner. Option c teaches known-wrong text.
2. **Where learning starts on the song page.**
   - a. A fourth button in the bottom bar, **Learn by heart** (மனப்பாடம்), next to Favorites,
     Add to Categories and Song Note, with the same soft-green pill when the song is being
     learned.
   - b. An icon in the app bar beside Chanting mode.
   - c. A full-width button under the title.
   - **Recommendation: a.** It is a "my relationship with this song" action like the other
     three, and it shows its state. Risk: four labels in Tamil at 360 dp; the bar labels are
     one line (`maxLines: 1`), so "வகைகளில் சேர்" may need a shorter word. Checked on the
     emulator before the screen is approved.
3. **Today's prayer on Home** (Daily prayer phase; does not block Learn by heart).
   - a. Its own card under Today's song.
   - b. One **Today** card with two rows: today's prayer (first two lines) and today's song.
   - c. The prayer replaces Today's song.
   - **Recommendation: b.** Home already has the hero, Discover card, search, Today's song,
     three buttons and the list; one card keeps it calm.
4. **Practice in English letters.** The app has a Tamil / English lyrics switch.
   - a. Practice is always in Tamil script.
   - b. Practice follows the lyrics switch, for songs whose English verses match the Tamil
     verse for verse (after the data fixes, all but a handful); other songs show Tamil.
   - **Recommendation: b.** It is cheap (the identity of a verse stays Tamil, section 9.2) and
     serves devotees who cannot read Tamil script.

Everything else is settled below and marked.

---

## 1. Intent

Help a devotee learn Thiruppugazh songs by heart and keep them: a short daily session that
brings back each verse just before it would be forgotten. A daily prayer sits alongside as
the gentle daily reading and a natural first thing to learn. **(owner)**

## 2. Goals

- A devotee can pick a song (or part of one), learn it a verse at a time, and still recite
  it months later.
- A daily session of a few minutes, opened by the devotee, never forced.
- Progress is user data: kept through updates, in backups, never silently lost or shifted.
- Works offline, in Tamil and English UI, on phones and tablets, light and dark.

## 3. Non-goals

- Teaching the melody or checking pronunciation (no audio, no speech recognition).
- Judging recitation. The learner rates themselves.
- Replacing a guru or class. This is a practice companion.

## 4. Anti-goals (must never happen)

- Points, streaks, badges, levels, leaderboards, "you missed a day", red overdue counts,
  sharing scores. **(CLAUDE.md)**
- Notifications that nag. The existing opt-in daily reminder stays the only one.
- Pulling the devotee out of what they are doing: no pop-ups asking them to practise.
- Teaching wrong text, or quietly attaching progress to a verse whose text changed.

## 5. The material, measured (bundled DB, 2026-12-13)

| Measure | Value |
|---|---|
| Songs | 1,340 |
| Verses (`splitIntoVerses` on Tamil `lyrics_list` and `tune_list` length) | 10,498 |
| Songs with exactly 8 verses | 1,280 |
| Songs with 4 verses | 55 (2, 3, 15, 16 verses: one or two songs each) |
| Lines per verse | 2 lines: 5,799 verses; 3 lines: 4,000; 1 line: 529; 4 to 12 lines: 170 |
| Characters per verse | median 78, 90th percentile 109, max 415 |
| Songs with no tune (verses fall back to line pairs) | 1326 (15 verses), 1328 (4) |
| Songs whose lines are not a whole number of tune lengths | 1305 only (14 lines, tune of 6) |
| Songs whose English verse count differs from Tamil | 28 (the 23 A3 songs, plus 59, 426, 857, 1083, 1323) |

So the unit is regular: a typical song is 8 verses of 2 or 3 short lines; the tune pattern
(`tune_list`) is one verse long and is the same for every verse of the song. In print a
Thiruppugazh song is 8 அடிகள் with the tune repeating; these verses are those அடிகள்,
and the first four and last four form the two halves.

## 6. The learning method

### 6.1 Unit

One **verse**, exactly as `splitIntoVerses(song.lyricsList, song.tuneList.length)` gives it
(CLAUDE.md "Verses"). Always computed from the **Tamil** fields, whatever the lyrics switch
shows, because English verse counts differ in 28 songs (section 9.2). **(my call)**

Long verses (4 to 12 lines, 18 songs) stay one unit; the hint step gives them more help.
Splitting them would break the "same verses as the song page" rule. **(my call)**

### 6.2 What the learner chooses

A song goes on **Songs I'm learning** with a range of verses:

- Whole song (default), first half (verses 1 to 4), second half (5 to 8), or "from verse a
  to b". Halves are offered when the verse count is even and at least 4. **(my call)**
- A prayer adds its song with the prayer's verse range (section 8).
- One contiguous range per song. Adding a second part widens the range. **(my call)**

### 6.3 Stages of a new verse (one sitting, about 2 to 3 minutes)

1. **Read and understand.** The verse large; the tune pattern (சந்தம்) above it; the
   word-split form (பதம் பிரித்தது) of the same verse below it when trustworthy (section
   11.2); a **Meaning** button opening the song's word meanings in a sheet. Prompt: "Read it
   aloud three times." Button: **Next**.
2. **With hints.** Each word of the verse shows only its first letter (grapheme), e.g.
   `கை… நி… ய… ட…`, with `......` kept. The learner recites aloud, then taps **Show** to check.
   Button: **Next**.
3. **From the cue.** Only the cue (section 6.4) and the tune show. The learner recites,
   taps **Show**, and rates: **Again / Hard / Got it**.
   - Again: back to stage 2 once, then stage 3 again. Whatever the second rating, the verse
     is saved (it is new; tomorrow will tell). **(my call)**
   - Hard or Got it: saved.

A saved new verse starts in **box 1, due tomorrow**. Leaving the sitting before stage 3
saves nothing for that verse; it is offered again next time.

"Order the lines" and "missing word" are **not** in this phase (section 13).

### 6.4 Recall cues

- Verse 2 onward: **the last line of the previous verse.** Devotees rarely lose the middle
  of a verse; they lose how the next one starts. Cueing from the previous verse trains that
  bridge on every review.
- Verse 1: the song title (in this tradition the title is the opening words) and the place.
- Always available: the tune pattern (toggle, remembered), and **Hint** (stage 2 view of
  this verse, once).

### 6.5 Self-rating

Three buttons after **Show**, labels to be settled in the wording review:

| Rating | Meaning shown to the learner |
|---|---|
| Again | I could not recall it, or got it wrong |
| Hard | I got there with stumbles or with the hint |
| Got it | I recited it smoothly |

Three, not four: "Easy" adds a decision without changing much for verses this short. Two
(got it / again) loses the useful middle. **(my call)**

### 6.6 Revision schedule (Leitner boxes, exact)

**Changed 16 December 2026** (`learning-review-2026-12-16.md`): Hard now repeats the box's full
wait (the "Hard" column below is historical), the day turns at 3 in the morning, and a whole-song
recitation decides "by heart".

| Box | Interval after landing here | Hard: next review in |
|---|---|---|
| 1 | 1 day | 1 day |
| 2 | 3 days | 2 days |
| 3 | 7 days | 4 days |
| 4 | 14 days | 7 days |
| 5 | 30 days | 15 days |
| 6 | 60 days | 30 days |

Rules, applied when a **due** verse is rated (`today` is the device's local date):

- **Got it:** box + 1 (max 6); due = today + interval of the new box.
- **Hard:** box unchanged; due = today + ceil(interval / 2), at least 1 day.
- **Again:** box − 2 (min 1); due = tomorrow; `lapses` + 1. The verse comes back once more
  in this session after up to three other verses (or at the end), starting with the hint
  view. That second attempt is practice only; it does not change the schedule. Not a reset
  to box 1: a verse known for months and slipped once is not new. **(my call, from the
  November plan)**
- `reviews` + 1 and `last_reviewed_at` = now on every saved rating.
- The interval counts from the day of the review, not from the old due date.

"Learning" = box 1 to 3; "known" = box 4 to 6 (survived a 7-day gap). Display only.

Workload check: a devotee who knows 50 songs (400 verses) all in box 6 has about 7 reviews
a day. A new song of 8 verses, rated Got it every time, is fully introduced in about 4 days
and reaches "known" in about 3 weeks.

### 6.7 Missed days

Nothing happens. Due verses wait; no counter, no colour change, no message about absence.
When the learner returns, the oldest due verses come first, capped per session (6.8). New
verses wait while there is a backlog (6.9).

### 6.8 Daily session size

- **Reviews:** up to 10 per session, chosen by oldest due date, then lowest box; shown
  grouped by song and in verse order within a song, so a song is revised as it is recited.
  After the session, if more are due: **Revise 10 more** (optional). **(my call)**
- **New verses:** up to N a day, N = 2 by default, choice of 1 to 4. **(my call)**
- **Estimate** shown before starting: 0.5 min per review, 2.5 min per new verse, rounded
  up. To be tuned after use.

Honest sizing: a revision-only day is about 3 to 5 minutes; a day with two new verses about
8 to 10. The earlier "about 3 minutes" target only holds for revision days.

### 6.9 Where new verses come from

- From songs in the order they were added; the first active song with unstarted verses in
  its range supplies them, in verse order. Pausing a song lets the next one go first.
- **Gate per song:** no new verses from a song while one of its verses that has been
  reviewed at least once is still in box 1 (rated Hard at its first review, or slipped back).
  Verses introduced and not yet reviewed do not block, so two a day is possible.
- **Backlog hold:** no new verses while more than 20 verses are due. The Home card says
  so quietly ("Revise first; new verses wait").
- Counted per local day: verses whose `introduced_at` falls on today.

### 6.10 Long songs and parts of songs

A range keeps long songs manageable (1326 has 15 verses, 1289 has 16). Range changes never
delete progress: narrowing a range hides the verses outside it (they keep their rows and
come back if the range widens). **(my call)**

### 6.11 Pause and remove

- **Pause:** nothing from the song is due or offered; progress kept. Resume continues;
  overdue verses simply come due.
- **Remove:** deletes the song's learning row and its verse progress, after a destructive
  confirmation that says so (`showConfirmDialog`, `destructive: true`). Same as deleting a
  note: the user's explicit choice.

---

## 7. Screens and flows

Sketches are at a 360 dp wide phone, Tamil UI (the longer case), text scale 0.9. Wording is
draft for the owner's wording review.

### 7.1 Song page (open question 2, option a)

```
┌────────────────────────────────────────┐
│ ←                                  ▷   │
│ கைத்தல நிறைகனி  …                       │
│                                        │
├────────────────────────────────────────┤
│   ♡          ≡+         ✎        ◎     │
│ பிடித்தவை  வகைகளில்…  குறிப்பு  மனப்பாடம் │
└────────────────────────────────────────┘
```

- Not learning: tap opens the **Learn by heart** sheet (7.2).
- Learning: the icon has the soft-green pill; tap opens the song's learning sheet (7.5).
- Not learnable (section 11.3): the button stays, tap explains why in a snackbar. **(my call)**

### 7.2 Learn by heart sheet

```
┌────────────────────────────────────────┐
│              ───                       │
│ மனப்பாடம்                               │
│ கைத்தல நிறைகனி · விநாயகர்                 │
│                                        │
│ ┌────────────────────────────────────┐ │
│ │ ● முழுப் பாடல் (8 அடிகள்)            │ │
│ │ ○ முதல் பாதி (அடி 1–4)               │ │
│ │ ○ இரண்டாம் பாதி (அடி 5–8)            │ │
│ │ ○ அடி [1 ▾] முதல் [8 ▾] வரை           │ │
│ └────────────────────────────────────┘ │
│ நாளுக்கு 2 புதிய அடிகள். ஒவ்வொன்றும்      │
│ 1, 3, 7… நாட்களில் மீண்டும் வரும்.        │
│                                        │
│ [          கற்கத் தொடங்கு           ]  │
└────────────────────────────────────────┘
```

After Start: snackbar "Added to Songs I'm learning" with **Start now** (opens a session
with this song's first new verses). The sheet never starts a session on its own.

### 7.3 Home card (only when the learning list is not empty)

Placed under the search field, above Today's song. **(my call)**

```
┌────────────────────────────────────────┐
│ ◎ மனப்பாடம்                             │
│ இன்று: 5 அடிகள் மீள்பார்வை, 2 புதியவை     │
│ சுமார் 8 நிமிடம்                          │
│ [  தொடங்கு  ]        [ என் பாடல்கள் ]   │
└────────────────────────────────────────┘
```

States: something to do (above); done for today ("Done for today. Next: tomorrow, 4
verses."); backlog hold ("Revise first; new verses wait."); all paused ("All your songs are
paused."). The two buttons wrap to two rows if Tamil needs it.

### 7.4 Session screen

Review card before and after **Show**:

```
┌────────────────────────────────────────┐
│ ✕  மனப்பாடம்                  ♪   3/7   │
│ ▓▓▓▓▓▓▓▓░░░░░░░░░░░░                    │
│ கைத்தல நிறைகனி · அடி 3 / 8               │
│                                        │
│ முந்தைய அடியின் முடிவு                    │
│   கற்பக மெனவினை ...... கடிதேகும்          │
│                                        │
│ ┌ சந்தம் ────────────────────────────┐  │
│ │ தத்தன தனதன தத்தன தனதன            │  │
│ │ தத்தன தனதன ...... தனதான          │  │
│ └───────────────────────────────────┘  │
│ அடுத்த அடியைச் சொல்லிப் பாருங்கள்.        │
│                                        │
│ [  குறிப்பு  ]      [     காட்டு     ]   │
└────────────────────────────────────────┘

        after Show: the verse appears large
│   மத்தமு மதியமும் வைத்திடு மரன்மகன்       │
│   மற்பொரு திரள்புய ...... மதயானை          │
│                                        │
│ [மீண்டும்] [தடுமாற்றம்] [சரியாக]           │
```

- Verse text uses the lyric text size (A− / A+ setting) × 1.2, like chanting's larger text.
- Rating buttons: equal width in one row; if a Tamil label would need more than two lines
  they stack in a column. Tested at 320 dp.
- ✕ asks nothing: every rating is saved the moment it is given, so leaving loses nothing.
- The screen keeps itself awake, like chanting (`ScreenAwakeService`).
- New verses use the same frame with the three stages of 6.3; the progress line counts
  cards, not points.

End of session:

```
│                 ✓                       │
│        இன்றைய பயிற்சி நிறைவு               │
│   7 அடிகள் மீள்பார்வை · 2 புதிய அடிகள்       │
│   அடுத்தது: நாளை, 4 அடிகள்                │
│ [ இன்னும் 10 ]               [ முடிந்தது ]  │
```

No score, no "x of y correct". "Revise 10 more" shows only when more are due.

### 7.5 Songs I'm learning

```
┌────────────────────────────────────────┐
│ ←  நான் கற்கும் பாடல்கள்             ⚙   │
│ ┌────────────────────────────────────┐ │
│ │ கைத்தல நிறைகனி                      │ │
│ │ விநாயகர் · 8 அடிகளில் 5 · 2 நினைவில்   │ │
│ │ ■■□□□                ▷  ⋮           │ │
│ ├────────────────────────────────────┤ │
│ │ முத்தைத்தரு                         │ │
│ │ திருவருணை · அடி 1–4 · நிறுத்தம்        │ │
│ └────────────────────────────────────┘ │
└────────────────────────────────────────┘
```

- Per song: verses started and verses known, as words; a small bar of verse marks (not
  started / learning / known) with the counts also in text, so colour is never the only
  signal.
- ▷ opens Chanting mode for the song. ⋮ (or tap) opens the song's sheet: Open song, Change
  verses, Pause / Resume, Remove.
- ⚙: new verses a day (1 to 4), as a `PillToggle`.
- Corrected verses (9.3) show "1 verse corrected in an update" under the song.

### 7.6 Tablet and landscape

- Session and sheets: one centred column, max width 640 dp, on every size. In landscape
  phones the content scrolls and the buttons stay at the bottom.
- Songs I'm learning lives in the Home tab's navigator, so the rail and reading pane stay;
  opening a song uses `openSong` (pane-aware).
- Tested at the harness sizes: 400×800, 800×400, 800×1280, 1280×800.

### 7.7 Entry points

| Where | What |
|---|---|
| Song page bottom bar | Learn by heart sheet / the song's learning sheet |
| Home | Learning card (only when learning something) |
| Discover | A "Learn songs by heart" card; Try it opens Songs I'm learning |
| Today's prayer page | "Learn these verses" (Daily prayer phase) |
| Daily reminder | Unchanged in this phase: same text, still opens Today's song. **(my call)** Its text is fixed when scheduled (`ReminderNotificationService`), so it cannot say how many verses are due without a different scheduling design. |

---

## 8. Daily prayer and how it connects

Phase after Learn by heart (open question 1). No schema change and no user data.

- **Source:** `Social_Media/thiruppugazh_venduthalgal/data/prayers_v2.json` (427 prayers from
  416 songs, the owner's trims and removals). A script turns it into a bundled read-only
  asset (about 0.8 MB of JSON).
- **Kept:** prayers with word-split lyrics (`lyric_source` `mayuragiri`, `words`, `split`):
  416 today. The 11 on the original unsplit lyric are left out, matching the owner's hard rule
  for the posts. **(my call, flagged for the owner)** 1329 and 1337 are marked "not to be used"
  in the factory; both are unsplit, so already out.
- **Today's prayer:** one per local date, deterministic like Today's song, using a separate
  seed so it is not tied to the song pick. **(my call)** Not tied to the Instagram schedule,
  which can skip or reorder.
- **Prayer page:** the word-split lines with the asking word emphasised (theme colour), the
  meaning, "title · place · song N", buttons **Open song** and **Learn these verses**.
- **The link to learning:** every prayer is a stretch of its song's lyrics. Measured by
  matching Tamil letters line by line: 426 of 427 prayers map onto the song's lines (1304,
  built from the `words` source, needs a looser match); of those, 422 end exactly at a verse
  end, 366 start at a verse start and 60 start mid-verse after trims. So **a prayer is a verse range of its song**, computed at
  build time and stored in the asset. "Learn these verses" adds the song with that range (or
  widens an existing range). Progress lives on the song's verses, so learning a prayer and
  later the whole song share it; nothing is learned twice.
- A prayer that starts mid-verse is learned from the start of that verse (the recited unit is
  the verse).
- The prayer text (word-split, trimmed) is for reading and understanding; practice uses the
  verse in its sung (lyric) form, the form that is recited.

---

## 9. Data model

### 9.1 Tables (DB v8, assuming the data fixes take v7)

```sql
CREATE TABLE IF NOT EXISTS learning_songs(
  song_id     INTEGER PRIMARY KEY,
  added_at    TEXT    NOT NULL,            -- ISO 8601 local time
  first_verse INTEGER NOT NULL DEFAULT 0,  -- 0-based, inclusive
  last_verse  INTEGER,                     -- 0-based, inclusive; NULL = to the end
  paused      INTEGER NOT NULL DEFAULT 0,  -- 0 or 1
  FOREIGN KEY(song_id) REFERENCES songs(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS verse_progress(
  song_id          INTEGER NOT NULL,
  verse_index      INTEGER NOT NULL,  -- 0-based index into splitIntoVerses(Tamil)
  verse_hash       TEXT    NOT NULL,  -- fingerprint of the verse text last practised (9.2)
  box              INTEGER NOT NULL,  -- 1..6
  due_on           TEXT    NOT NULL,  -- YYYY-MM-DD, local date
  introduced_at    TEXT    NOT NULL,  -- ISO 8601 local time
  last_reviewed_at TEXT,              -- ISO 8601 local time
  reviews          INTEGER NOT NULL DEFAULT 0,
  lapses           INTEGER NOT NULL DEFAULT 0,
  PRIMARY KEY(song_id, verse_index),
  FOREIGN KEY(song_id) REFERENCES learning_songs(song_id) ON DELETE CASCADE
);

CREATE INDEX IF NOT EXISTS idx_verse_progress_due ON verse_progress(due_on);
```

- `verse_progress` hangs off `learning_songs`: Remove deletes one row and the cascade does the
  rest; a verse row can never exist without its song's learning row.
- Songs are never deleted (migrations only `UPDATE` or `INSERT OR IGNORE`), so the cascade
  from `songs` is consistency only, as for notes, highlights and links.
- No `CHECK` constraints: values are validated in Dart, so a constraint failure can never
  abort an import transaction. **(my call)**
- No review log table. Nothing in this design reads one; add it when something needs it.
- `due_on` is a date, not a time: a verse due "tomorrow" is due all of tomorrow, whatever the
  hour or time zone.
- Naming note: `highlights.verse_index` is in fact a **line** index into whichever lyric list
  is displayed. `verse_progress.verse_index` is a verse index into the Tamil verses. The
  database doc must say so plainly.

### 9.2 Identity of a verse

A verse is `(song_id, verse_index)` over the **Tamil** verses, plus a **fingerprint** of its
text:

- `verseFingerprint(lines)`: join the verse's lines, keep only Tamil-block letters
  (U+0B80 to U+0BFF), FNV-1a 32-bit over the UTF-8 bytes, stored as `f1:` + 8 hex digits.
  Spaces, `......`, punctuation and line-break placement inside the verse do not change it; any
  letter change does. The `f1:` prefix leaves room to change the method later.
- Not `String.hashCode` (not stable across Dart versions).
- Why Tamil: English verse counts differ from Tamil in 28 songs, and the English data is the
  part most likely to be corrected (A3 in the audit). A correction to English never touches
  learning progress.

### 9.3 When a later release corrects a song's lyrics

On loading a learning song, the app recomputes its Tamil verses and **reconciles** each
progress row:

1. Same index, same fingerprint: nothing to do.
2. Fingerprint not at its index but found at exactly one other index that has no row: the row
   **moves** there (a verse was inserted or removed above it). Done in one transaction.
3. Otherwise the verse is **corrected**: the row keeps its box and history, comes due today,
   and its card says "This verse was corrected in an app update. Check it against the text
   below." Rating it stores the new fingerprint. Nothing is reset silently, nothing is
   attached to different text silently.
4. A row whose index is past the end and matches nothing is kept (it stays in the database and
   in backups) but not shown. The song row shows nothing about it. **(my call: rare; never
   deleted automatically)**

A range end past the new verse count is clamped when used, not rewritten.

### 9.4 Migration

- `AppConstants.dbVersion` 7 → 8; `DatabaseSchema.createLearningTables(DatabaseExecutor)`;
  `migrateToV8` calls it inside try/catch (non-fatal, idempotent: `IF NOT EXISTS`).
- `initializeSchema` (fresh installs, `onCreate`) also calls it.
- `onOpen` safety net, as for `links`: ensure the learning tables on every open, so a failed
  one-time migration cannot leave backups failing.
- `_rescueUserData` (corrupt-file recovery) copies `learning_songs` then `verse_progress`,
  only for songs present, and skips a table the old file does not have.
- If the order changes (open question 1, option c), learning takes v7 and the data fixes v8.
  Whichever merges into `next` second renumbers.

### 9.5 Backup export and import

Export (`buildBackupJson`), two new top-level keys; backup `version` stays 1:

```json
"learning_songs": [
  {"song_id": 1, "added_at": "2027-01-04T07:12:00.000", "first_verse": 0,
   "last_verse": null, "paused": 0}
],
"verse_progress": [
  {"song_id": 1, "verse_index": 0, "verse_hash": "f1:9c2e41a7", "box": 3,
   "due_on": "2027-01-15", "introduced_at": "2027-01-04T07:15:00.000",
   "last_reviewed_at": "2027-01-08T06:58:00.000", "reviews": 3, "lapses": 0}
]
```

Validation (`validateBackupMap`): each key optional; when present it must be a list of at most
20,000 entries (all songs' verses are 10,498; the general 10,000 cap would be too small for a
devotee learning everything). Rows are parsed one at a time; a malformed row is skipped and
counted, as for notes and links. Row checks: ints, `box` 1 to 6, `verse_index` ≥ 0,
`first_verse` ≥ 0, `last_verse` null or ≥ `first_verse`, `due_on` a valid `YYYY-MM-DD`.

Import (`applyImport`, inside the existing transaction, after links):

- `learning_songs`: skip songs not in this install; insert when absent; **keep the local row
  when present** (a restored backup must not undo a range or pause chosen since). **(my call)**
- `verse_progress`: skip rows whose song is not in this install or has no `learning_songs` row
  after the step above; insert when absent; when present, **the row with the later
  `last_reviewed_at` wins** (null counts as oldest; a tie keeps the local row).
- So re-importing the same backup changes nothing and duplicates nothing; importing an older
  backup never rolls progress back; a newer one brings it forward.
- `ImportResult` gains `learningSongsImported/Skipped` and `versesImported/Skipped` (default
  0); `totalSkipped` includes them. `BackupPreview` gains `learningSongs`.
- The confirmation dialog keeps its approved text and adds one line only when the backup has
  learning data: "It also has N songs you are learning. For each verse, the most recent
  practice is kept." (new key `importConfirmationLearning`, both languages).
- **Auto Backup:** covered with no extra work: `AutoBackupService` writes `buildBackupJson`
  after every `DatabaseHelper.onMutation`, and its silent restore uses `applyImport`. Every
  learning write must fire `onMutation` (a review session gives one debounced write, 5 s after
  the last rating).
- An old app (1.9) importing a new backup ignores the unknown keys; nothing breaks.

### 9.6 Settings keys (new keys only)

| Key | Type | Default | Where set |
|---|---|---|---|
| `learn_new_verses_per_day` | int (1 to 4) | 2 | Songs I'm learning, ⚙ |
| `learn_show_tune` | bool | true | Session screen ♪ toggle |

Not `chant_show_tune`: chanting and practice are separate choices. Both keys ride along in
Android Auto Backup with the other preferences (`sharedpref` domain); they are not in the JSON
backup, like every other setting.

---

## 10. Architecture

| Piece | File | Kind |
|---|---|---|
| Tamil verses and learnability | `lib/utils/learning_verses.dart` | pure |
| Fingerprint | `lib/utils/verse_fingerprint.dart` | pure |
| Hint masking | `lib/utils/verse_hints.dart` | pure |
| Dates (`YYYY-MM-DD`) | `lib/utils/local_date.dart` | pure |
| Models | `lib/data/models/learning_models.dart` | data |
| Scheduler (ratings, intervals) | `lib/services/learning_scheduler.dart` | pure |
| Session planner | `lib/services/learning_planner.dart` | pure |
| Reconciler | `lib/services/verse_reconciler.dart` | pure |
| Schema and DAO | `database_schema.dart`, `database_helper.dart` | sqflite |
| Store interface | `lib/data/repositories/learning_store.dart` | for fakes in tests |
| State | `lib/providers/learning_provider.dart` | `ChangeNotifier` |
| UI | `learning_session_screen.dart`, `learning_list_screen.dart`, `add_to_learning_sheet.dart`, `learning_card.dart` | widgets |

- Every rule that decides what the learner sees is a pure function with the clock passed in,
  so it is tested without a database or a real date.
- `LearningProvider` listens to `SongRepository`; an import already calls
  `repository.refresh()`, so learning screens reload after an import with no new wiring.
- Notifications are deferred to the end of the frame (`ReadingStateProvider._notify` pattern).
- No new dependency. Grapheme handling uses `characters`, which Flutter already ships.

---

## 11. Data quality prerequisites

In a reading app a wrong word is a flaw; in memorisation it is learned and repeated for years.

### 11.1 Before release

- **The data-fix release first** (`docs/data-audit-2026-12-12.md` on `next`, proposed DB v7).
  For learning the parts that matter are: A1 and A2 (word-split of the wrong song: 7, 8, 9,
  70, 808, 1046, 1048), A3 (English, if practice follows the lyrics switch), and B for the
  Tamil lyrics themselves: **179, 834, 985** have a line break or missing letter inside a
  word. These three need the correct text from a reliable source; until then they are blocked
  from learning (11.3).
- **1305** (14 lines against a 6-line tune, "not finished" in its meanings): blocked.

### 11.2 Word-split shown in practice

The word-split lines follow word boundaries; the lyric lines follow the metre and cut words
(`ரத்தி ருகமலக` against `இரு கமல கரத்து`). So the word-split of verse *i* is only roughly
verse *i*: at the edges a word may sit in the neighbouring verse. Measured per verse with a
letter-pair (Dice) similarity of the Tamil letters: of the 1,281 songs whose word-split gives
the same number of verses as the lyrics, 1,181 have every verse at 0.7 or above, but only 629
at 0.8 or above. Rules **(my call)**:

- Show a verse's word-split only when the song's word-split gives the same number of verses,
  with the same line count in each, and every verse pair scores at least 0.5. This rejects all
  seven A1 songs (six score 0.06 to 0.21; song 7's verse count differs) and about five more
  (1083, 1050, 110, 1247, 231). Otherwise show no word-split for that song.
- It is a reading aid in stage 1 only, never the thing checked.

### 11.3 Learnability

`isLearnable(song)`: at least one Tamil verse, and not in a small, documented
`learningBlocklist` (1305, 179, 834, 985 until fixed). Not learnable songs keep the song page
button, which explains that this song's text is being checked.

### 11.4 Meanings

Word meanings are not aligned to verses in the database. Stage 1 opens the whole song's
meanings (the existing `SongMeaningsCard`). The prayers pipeline already aligns the stored
word meanings to lyric text (`scriptures/prayers/scripts/sentences.py`), so per-verse meanings
are feasible later, after their own check.

---

## 12. Accessibility

- Every tap target at least 48 dp; the existing accessibility tests extend to the new screens.
- TalkBack: the hidden verse is not in the semantics tree until **Show**; masked hints are
  read as "Hint: first letters of each word" rather than as fragments; the card position
  ("Verse 3 of 8, card 3 of 7") is announced; rating buttons have full labels.
- Colour is never the only signal (verse marks have counts in words; selected states have
  icons).
- Contrast from `app_theme.dart` only, light and dark (the theme tests check 4.5:1); no
  Material default colours.
- Text: the app's fixed 0.9 scale stays **(owner)**; learners who need larger text use the
  A− / A+ lyric size, which practice follows. This is a real gap for low-vision users that
  this design does not change.
- Motion: no animation beyond the existing page transitions and progress bar.

---

## 13. Approaches considered

| Approach | Why not chosen |
|---|---|
| A. Better chanting screen only (repeat, hide, peek) | Nothing brings verses back to revise; good later as an aid |
| B. Practice on a chosen song, no saved progress | Teaches once; remembering is left to chance |
| **C. Practice plus spaced revision, lean** | **Chosen (owner)** |
| Full SRS algorithm (SM-2, FSRS) | Ease factors and stability are opaque to the learner and need more state and tuning; for 2-line verses fixed boxes are predictable and explainable |
| Whole song as the unit | One weak verse would drag the whole song; long songs would be unmanageable |
| Recognition exercises (order the lines, missing word) as the core | They build familiarity, not recall; "missing word" needs real-word blanks, but lyric lines cut words at metre breaks and the word-split does not align line for line (11.2). They fit the quiz better |
| Prayers as separate learning units | A prayer is a verse range of its song; separate units would learn the same text twice and split progress |
| Typing or speech recognition to check answers | Typing Tamil on a phone is hard; no reliable offline Tamil speech recognition |

---

## 14. Where the earlier documents are wrong or out of date

1. **DB version.** `memorization-practice-plan.md` and the November plan put learning at DB v7.
   The data fix plan on `next` also proposes `migrateToV7`. One of them must move (9.4).
2. **No mechanism for corrected lyrics.** Both plans say progress must be "reset or remapped
   on purpose" but give no way to detect a change. The fingerprint and reconcile (9.2, 9.3)
   are that mechanism.
3. **Verse identity across scripts.** No document notes that chanting splits English lyrics by
   the English tune length, so verse *i* in English is not verse *i* in Tamil for 28 songs.
   Identity must be Tamil.
4. **Word-split alignment.** `learn-and-play.md` counts 1,272 songs whose word-split line
   count matches. Matching counts do not mean matching verses: words straddle verse edges
   (11.2), so "fill the missing word" and a per-verse word-split toggle are harder than those
   documents assume.
5. **Session length.** "About 3 minutes" holds for revision days only (6.8).
6. **Reminder.** The v2 sketch shows "Revise today: 3 verses". The reminder's text is fixed at
   scheduling time and repeats daily; it cannot carry a count. Counts live on the Home card.
7. **Prayers.** "Prayers and songs share the same practice screens; a prayer is just a shorter
   piece" (`v2-content-plan.md`): better, a prayer *is* a verse range of its song (section 8).
8. **"Again" rules.** `memorization-practice-plan.md` resets to box 1; `learn-and-play.md` notes
   the kinder step-down. This design takes the step-down.
9. **Starter songs** in `D:\thiruppugazh_learning_and_memorization_plan.md` suggest
   ஏறுமயிலேறி (1328), which has no tune and no meanings, and 1 and 6, which have no
   word-split. Starter lists need the data checks first; none is in this phase.
10. **Missing file.** `memorization-practice-plan.md` points to `docs/gamification-ideas.md`; it
    is not on this branch (it lives on the parked `v2-features`, which is not to be used).
11. **Song count of the material.** The plans speak of "1,340 songs of varying length"; in fact
    1,280 have exactly 8 verses (section 5), which makes halves and session estimates simple.
12. **Existing bug found on the way (not in scope):** highlights store a line index into
    whichever script is displayed; for the 28 songs whose English lines differ, a highlight
    made in one script marks a different line in the other.

---

## 15. Deliberately left out

- Points, streaks, badges, history graphs, heatmaps, review log (anti-goals or speculative).
- Recognition exercises (order the lines, missing word): the Quiz phase.
- "I already know this song" fast start, "Practise now" outside the schedule, whole-song
  recitation check, per-verse meanings, chanting-screen hide/peek and verse repeat: the depth
  phase, after this one has been used.
- Audio of any kind, recording, speech recognition (new permission, rights, size).
- Curated starter paths (need owner curation and data checks).
- Practice reminders with counts, any new notification.
- Sync or accounts. Backup covers moving devices.
- Stories (need expert review first).
