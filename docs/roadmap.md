# Roadmap

What is planned for the app. Shipped work is in [`CHANGELOG.md`](../CHANGELOG.md); this
file is only for what is coming. New work lands on `next`, soaks, then merges to `main`.

## Next

### 1.9.0: the v2 "Calm" redesign (submitted to Play 2026-12-04, soaking on `next`)

Every screen redesigned, every feature kept; see `CHANGELOG.md` `[1.9.0+11]`. Left: once it
has soaked, merge `next` into `main` and tag `v1.9.0`. Small follow-ups (open wording points,
whether `scriptures/` stays in this repo) are listed in
[`docs/redesign-v2-calm-handoff.md`](redesign-v2-calm-handoff.md).

### Learn by heart (built on `feature/learn-and-play`, not released)

A Learn tab with verse-by-verse practice and spaced revision. Plan and owner decisions:
[`docs/learn-by-heart-plan.md`](learn-by-heart-plan.md). Where it stands, what is verified
and what is left before release: [`docs/learn-by-heart-handoff.md`](learn-by-heart-handoff.md).

After it: daily prayer, more ways to learn, a quiz, then stories (same plan, Phases 2 to 5).

### The peacock mascot (built on `feature/learn-and-play`, not released)

A quiet companion in empty states, the quiz result, Credits, Contact and Settings, with one switch
to hide him everywhere. Built 16 December 2026; see [`mascot-plan.md`](mascot-plan.md). Open: his
name, the wing-hands decision, Tamil wording review, a pass on light mode, English, a tablet and
TalkBack.

### Learning path as a self-paced programme (Stage 1 built on `feature/learn-and-play`)

Built 16 December 2026, see [`learning-path.md`](learning-path.md). Still to decide or do: the level quiz round, a finish line in the practice session, Stage 2 (longer songs, learned by halves), a Tamil wording review, a check in light mode, English and on a tablet.

### Next session: UI tweaks (the part below was written before the path was built)

More UI polish first. Then rethink the Learning path: today it is 12 fixed levels with nothing
saved. It should become a structured, self-paced programme with calm progress tracking, so a
learner feels they are moving on to the next level (no points, streaks or leaderboards). Design
brief and the Opus pass: [`learning-path.md`](learning-path.md), "Revision planned".

## Exploring

Nothing committed yet. Ideas are kept in `docs/superpowers/notes/` (local) until they are
designed and approved.

### Scripture stories in the app (planned 15 December 2026)

Planned, not built: see [`scriptures.md`](scriptures.md). The Learn tab's **Scriptures** card opens the 142 stories
by title; each story is read in the app, ends with the songs where it appears, and the song page links back to it.
The stories carry a note that they were written with the help of AI and may contain errors. Content is bundled
read-only (a separate content database, no change to the main song DB or user data). This replaces the earlier
idea of a collapsed short "Story" note and the rule to keep keyword-matched sets out until reviewed.
