# Version 2: learning, daily prayer, stories

**Superseded, 23 December 2026:** the learning features, daily prayer and quiz are built; see
[`session-2026-12-23.md`](session-2026-12-23.md). Kept as the record of the early thinking.

**Status when written:** Discussion record. Nothing is built and no design is approved yet.
**Written:** 2026-12-13, on branch `feature/learn-and-play`.
**Related:** [`learn-and-play.md`](learn-and-play.md) (practice and test options, web quiz review),
[`memorization-practice-plan.md`](memorization-practice-plan.md) (verse-by-verse spaced practice).

---

## 1. Goal

Stated by the owner on 2026-12-13:

- **Primary: help devotees learn the songs by heart.**
- **Alongside it: a daily prayer.**

Version 2 is also meant to bring in the scripture stories, the quiz, the practice and the
prayers prepared in the `thiruppugazh_venduthalgal` social media project.

Because learning comes first, stories were first proposed for a later release. **Update 15
December 2026:** the owner chose to plan them properly ([`scriptures.md`](scriptures.md)) and to
ship them in v2 after the content fixes there, without waiting for expert review; the pages carry
an AI-written note. Which release they land in is still the owner's call.

## 2. Proposed shape

The song page is the hub. All the new material is keyed by song, so it sits next to the song
it belongs to, with a few ways to browse it. It should not become three separate mini-apps.
(Proposal, not yet approved.)

```
Song page                             Browse from
  [ Chant ] [ Practice ]
  lyrics, meaning
  > Prayer in this song  (வேண்டுதல்)    Prayers: today's one, all, by theme
  > Story behind these lines            Stories: by deity, each listing its songs
```

```
Home
  Today's prayer     4 lines        [ Learn this ]
  Revise today       3 verses, about 3 min
```

- The daily prayer can build on the existing Today's Song card and daily notification.
- **Learn this** connects the two: a short prayer read today can become the next thing learned.
- Prayers and songs share the same practice screens; a prayer is just a shorter piece.

## 3. Approaches for learning

| Approach | What the devotee gets | Trade-off |
|---|---|---|
| **1. Better chanting screen** | Repeat a verse, hide lines, peek | Smallest build, but nothing brings them back to revise |
| **2. Practice on a chosen song** | Verse by verse: read, order the lines, fill the words, recite | Teaches a song once; remembering it is left to them |
| **3. Practice plus revision** | A "songs I'm learning" list; each verse comes back after a few days, then weeks | Most work: progress must be stored, backed up and upgrade-tested |

**Recommended: 3, kept lean. The owner has not chosen yet.**

- A session: show the last line of the previous verse, ask for the next verse, reveal it, and
  the learner says "got it" or "again".
- "Order the lines" and "missing word" are used only while a verse is new.
- No points, streaks or leaderboards.
- The quiz ("Play") comes later.

These map to A, B and C in `learn-and-play.md`. That note recommended B, when a fun test was
being weighed alongside practice. With learning by heart confirmed as the main goal, spaced
revision matters more than the quiz, so the recommendation is now C (approach 3 here).

Approach 3 needs a new user table (the next DB version), its migration, backup export and
import, and upgrade tests from every earlier version. See the working agreements in
`CLAUDE.md` and the design in `memorization-practice-plan.md`.

## 4. The material

Counted on 2026-12-13.

### Prayers

Source: `Social_Media/thiruppugazh_venduthalgal/data/prayers_v2.json` (outside this repo).
It is built from `scriptures/prayers/` with the owner's later trims and removals, so it, not
`prayers-ta-filtered-separated.json`, is the set to use.

| Measure | Value |
|---|---|
| Prayers | 427, from 416 songs |
| Still on the original, unsplit lyric | 11 |
| Without a meaning | 3 |
| Short (under 6 lines, with a meaning) | 176, of which 172 have word-split lyrics |

The factory's rule is to show word-split lyrics only. Whether the app follows the same rule
is open. Tamil only.

The short prayers are a natural first thing to learn, before anyone takes on a full song.

### Stories

Source: `scriptures/` (start with `scriptures/HANDOFF.md`).

| Measure | Value |
|---|---|
| Stories | 142 in English, 138 in Tamil (4 held for owner decisions) |
| Songs linked to a story, Vishnu | 228 of 272 (read song by song) |
| Songs linked to a story, Shiva | 238 of 309 (read song by song) |
| Other six sets | Songs matched by keyword only |

- No expert has reviewed the stories or the song links; the app says so (AI note).
- Superseded 15 December 2026: the keyword-matched sets are no longer kept out; the song-link
  rule is in [`scriptures.md`](scriptures.md), decision 1.
- The plan (Scriptures card, 142 stories to read, songs at the end, a link from the song page)
  is in [`scriptures.md`](scriptures.md).

### Practice and quiz

Questions are generated on the phone from each song. The web quiz's question sets are not
brought over; `learn-and-play.md` gives the reasons.

## 5. Delivery

- A script turns the source files into read-only data bundled with the app. It works offline,
  needs no database change for the content itself, and does not touch user data.
- The reels, backgrounds and voice-overs stay out of the app because of their size.
- Only learning progress is new user data (approach 3).

## 6. Order

Each step can ship on its own, so story review does not hold up the rest.

1. Daily prayer and practice with revision. (Which of the two ships first is open.)
2. Quiz.
3. Stories (planned in [`scriptures.md`](scriptures.md); no longer waits for review).

## 7. Open questions

1. Approach 1, 2 or 3?
2. Prayers without word-split lyrics: leave them out, or show the original?
3. ~~Which copy of `scriptures/` is the master?~~ Decided 15 December 2026: this repo; multimedia is a mirror. They
   differ: this one has the newer prayer files, the other has a theme study of all 1,340
   songs. The study could drive "by theme" browsing, but no scholar has checked it.
4. The source credit wording for the meanings (Kaumaram.com) is not yet confirmed.
5. The six open questions in `learn-and-play.md`, section 6, still apply except the first.

## 8. Next step

The owner picks an approach. Then a short design is written and approved, and only after that
a plan and code.
