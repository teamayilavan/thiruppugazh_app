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
[`docs/learn-by-heart-plan.md`](learn-by-heart-plan.md). Left before release: the release
checks in Task 1.17, the owner's wording review
([`docs/wording-review-learn.md`](wording-review-learn.md)), and the privacy policy.

After it: daily prayer, more ways to learn, a quiz, then stories (same plan, Phases 2 to 5).

## Exploring

Nothing committed yet. Ideas are kept in `docs/superpowers/notes/` (local) until they are
designed and approved.

### Scripture stories in the app (idea, not designed, owner undecided)

Goal: let a devotee reading a song see which scripture story it alludes to. The research is
in `scriptures/` (start with `scriptures/HANDOFF.md`); none of it is bundled in the app yet.

Recommended shape (2026-11-15, not yet approved):

- **Phase 1: a "Story" note on the song page.** A collapsed section for songs that allude to
  a story: story title, a 2 to 3 sentence brief, the source references (for example Bhagavata
  8.2-3), and "also told in" other songs. No new tab; same on phones, tablets and in Tamil.
- **Phase 2: a Stories section to browse.** Grouped by deity, each story page lists its songs
  and links back. Waits for more narratives to be written (14 of 142 exist today).
- **Data:** a script turns `scriptures/*/master.json` into one bundled, read-only JSON asset.
  No database, schema or backup change, so user data is not at risk.
- **Opt-in and quiet:** collapsed by default, plus a Settings switch to hide it.
- **Content shown:** our own briefs and verse references only, with no quoted third-party text.

Open items before this can be designed or built:

1. Owner review of the briefs (`scriptures/HANDOFF.md` lists it as open). Start with the
   Vishnu and Shiva sets, whose songs were read one by one.
2. The newer sets (Murugan, Devi, saints, Sambandar, Ganesha, Tamil lore) are matched by
   keyword, so keep them out of the app until reviewed.
3. Source licences (Project Madurai needs its header page) and the unconfirmed Kaumaram.com
   credit wording. Showing only references and our own briefs avoids most of this.
4. Decide Phase 1 only, or both phases, and where Phase 2 would live (Library tab or a
   Discover card).
