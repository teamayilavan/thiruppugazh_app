# Learn and Play: options and research

**Superseded, 23 December 2026:** the learning features, daily prayer and quiz are built; see
[`session-2026-12-23.md`](session-2026-12-23.md). Kept as the record of the early thinking.

**Status when written:** Discussion only. Nothing is built. The owner is thinking it over and will come back with a direction.
**Written:** 2026-12-12, on branch `feature/learn-and-play` (from `next` at `4766588`).
**Update 2026-12-13:** learning by heart is confirmed as the main goal, with a daily prayer
alongside. The recommendation is now C, not B; still undecided. See
[`v2-content-plan.md`](v2-content-plan.md).

---

## 1. What the owner wants

Agreed so far:

- The main purpose is to **help devotees learn songs by heart**.
- **Having fun** while doing it is a bonus.
- Do **both**: practice on a chosen song, and some kind of fun test.
- Questions can be **generated on the phone, on the fly**.
- The patterns of the existing web quiz **do not have to be copied**.

Not decided: which of the three approaches in section 3, and the questions in section 6.

## 2. Related documents

| Document | What it covers |
|---|---|
| `docs/memorization-practice-plan.md` (2026-10-24) | Verse-by-verse spaced practice: exercise ladder, 5-box schedule, DB v7 sketch, data prerequisites |
| `D:\thiruppugazh_learning_and_memorization_plan.md` (2026-11-19, **outside the repo**) | Expands the above; suggests upgrading the chanting screen first |
| `docs/audit-2026-11-19-triage.md`, section 4 | What was checked in the November plan, and what was not |

Points from the November plan worth keeping if the file is lost:

- **Chanting Studio (no DB change):** repeat a verse 3x, 5x or in a loop; word-split toggle; hide lines and peek; per-verse meaning sheet; transliteration under the Tamil.
- **Verse bridge:** people forget how the next verse *starts*. Cue recall with the closing line of the previous verse.
- **Rhythm:** a visual beat guide parsed from `tune_list`, optional quiet click or haptic.
- **Kinder scheduling:** "Again" steps down two boxes instead of resetting to box 1.
- **Where to start:** a few curated starter songs, a short-songs filter, an Arupadai Veedu set.
- **Later, optional:** record yourself and listen back (needs `RECORD_AUDIO`, owner decision).

## 3. Approaches

### A. Chanting screen first

Add verse repeat, a word-split toggle, hide-and-peek and verse meanings to the existing chanting screen.

- Good: smallest build, closest to real recitation, no new screens to learn.
- Bad: no fun test, so it covers only half of what the owner wants.

### B. Practice and Play on a chosen song (recommended)

```
Song page
  [ Chant ]   [ Practice ]   [ Play ]

Practice: one verse at a time
  read with words split -> tap lines into order
  -> fill missing words -> recite, then reveal

Play: about 2 minutes, mixed questions from this song
  which line comes next? / missing word / order the verse / what does this word mean?
  ends with "7 of 9. These 2 verses need another look"  [ Practice them ]
```

- Good: gives both learning and fun; the two share one question maker; no database or backup change.
- Bad: nothing reminds the learner which verses to revise on which day.

### C. Full daily revision from the start

B, plus saved progress per verse, a box scheduler and a "due today" list.

- Good: strongest for long-term memory.
- Bad: much more work (DB v7, migration, backup export and import, upgrade tests) before knowing whether people use practice at all.

### Recommendation

Build **B**, then add verse repeat and hide-and-peek to the chanting screen, then **C** once people have used it for a while.

### Ruled out for bringing the web quiz over

| Option | Why not |
|---|---|
| Link to the website | Needs internet, and its content problems come along |
| Bundle the question sets (JSON) | 73 MB beside a 37 MB database, errors included |
| Convert the sets to SQLite (the quiz repo's `docs/flutter-migration-plan.md`) | Meant for a standalone app; this app already has the songs |

## 4. Proposed shape of B

These are proposals to react to, not decisions.

**Shared question maker.** A plain Dart file under `lib/utils/`, no UI, with the random source passed in so tests are repeatable. Input: one song. Output: a list of questions. Verses come from `splitIntoVerses` (`lib/utils/verses.dart`).

| Question | Built from | Kind |
|---|---|---|
| Order the lines | one verse | recognition |
| Which line comes next? | line pairs, including across verses (the verse bridge) | recognition / partial recall |
| Missing word | word-separated lyrics; choices from this and other songs | recognition |
| What does this word mean? | `words` and `meanings` | understanding |
| Recite, then reveal | one verse, cued by the previous verse's last line | recall (self-rated) |

**Rules**

- Judge answers by text, not position, so repeated lines do not count as wrong.
- Blank real words, never metre fragments.
- Missing data hides that question type; it never shows a blank card.
- The result is shown once and not saved. No points, streaks or leaderboards.
- No database, backup, permission or dependency change. Any toggle is a new preference key.
- Every string goes in both `app_en.arb` and `app_ta.arb`; layouts are tested in Tamil.

## 5. Data check of this app (2026-12-12, `assets/thiruppugazh.db`)

| Measure | Value |
|---|---|
| Songs | 1,340 |
| With word-separated lyrics (`mayuragiri_lyrics_separated`) | 1,300 |
| Word-separated line count matches the main lyrics | 1,272 |
| Songs needing a fallback (no word-split, or lines do not match) | 68 |
| Without English lyrics | 13 |
| General songs (`place` starts with பொது) | 315 |

The line-count match does not prove the two agree word for word.

### Bug found: tune syllables inside English lyrics

For these songs (kaumaram number) the English lyrics have more lines than the Tamil, and tune syllables such as `thanathana` appear among them:

311, 340, 444, 454, 455, 475, 500, 511, 512, 551, 572, 622, 669, 807, 826, 858, 875, 960, 1018, 1148, 1150, 1153, 1305

- Found by a script; **not checked on a device**, and not every song was read by eye.
- `song_fixes_v5.json` and `song_restore_v5.json` do not correct them.
- Worth fixing whatever happens with this feature. Fixing it in existing installs needs a data migration, so plan it separately.
- Song 1305 is already a known odd case (`docs/database.md`).

## 6. Open questions

1. **A, B or C?**
2. Does Play use only the chosen song, or also a mixed round across favorites? (Proposal: chosen song first.)
3. Is the result shown once and forgotten? (Proposal: yes.)
4. Keep a "which place?" question at all? About a quarter of songs are general songs with no place.
5. Where do Practice and Play sit on the song page, next to Chant?
6. Tamil only at first, or English transliteration too? (The English fields need the bug above fixed.)
7. Should the tune (`tune_list`) be shown while practising?

## 7. Review of the existing web quiz

Project: `D:\Dev\Projects\Project_Arunagirichelvar\thirupugal-quiz`, commit `f40ec83` (SvelteKit, hosted on Cloudflare Pages at quiz.arunagirichelvar.com). Nothing in that project was changed.

**Verdict:** works as software; the content is not ready.

**Checked**

- Live site and `data/manifest.json` answer (500 sets, Tamil and English).
- On a throwaway clone: build succeeds and all 49 tests pass.
- Not done: playing through the quiz in a browser.

**Content problems** (counted by script over all 1,000 set files; each set has 4 fill-in, 3 place and 3 ordering questions)

| Problem | Tamil | English |
|---|---|---|
| Place question whose correct answer is "பொதுப்பாடல்கள்" / "common" (of 1,500) | 368 | 379 |
| Place answer's first word visible in the lines shown | 151 | 130 |
| Questions showing tune syllables as lyrics | 16 | 48 |
| Ordering questions with duplicate lines | 2 | 25 |

- **Fill in the blanks:** all 2,000 per language have a word bank of exactly the answers, with no decoys. Nearly all blank one word in each of 8 lines, often a metre fragment such as "ளைத்திடு".
- **Generator and data disagree:** `scripts/generate-questions.mjs` now makes one line with 4 to 6 blanks and 2 decoys. The committed sets are older, so `bun run generate` would change the quiz.

**Smaller problems**

- Analytics appears blocked on the live site: its Content-Security-Policy (`static/_headers`) does not allow the PostHog script. Seen in headers and page source, not in a browser. `vercel.json` has the wider policy, but the site is on Cloudflare.
- The README says nothing is sent to a server, which the analytics code contradicts.
- `npm run check` reports 3 errors, all in `storage.test.ts`, and 14 warnings.
- `npm install` refuses Node 25 (the project asks for 22; `.nvmrc` says 24).

**Data difference:** 1,334 quiz songs matched this app's database; lyrics differ in 8 (179, 1328 to 1333, 1340).

## 8. Next step

The owner picks a direction. Then a short design is written and approved, and only after that a plan and code.
