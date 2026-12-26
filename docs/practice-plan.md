# Practice on demand: plan

**Status:** Approved (approach A, all defaults) on 18 December 2026. Stages 1 and 2 built the same
day; 3 to 5 wait for the owner's test-phone feedback.
**Note, 23 December 2026:** "Learn these verses" was removed from the prayer feed, so scenario 15 and
Stage 5 need a new starting point if they are taken up.
**Written:** 18 December 2026 on `feature/learn-and-play` at `8fb90ce`, after the owner's test-phone
feedback.
**Read with:** `learn-by-heart-design.md`, `learning-path.md`, `learning-path-programme-proposal.md`,
`learning-review-2026-12-16.md`.

How it was checked: by reading the code and the design documents. No emulator or device run, no
simulation. The line numbers are at `8fb90ce`.

## 0. The owner's feedback

1. "Decouple the structured learning path from the daily practice session."
2. "Once the review for the day is over the user has no way to resume practising." Someone with
   two hours cannot keep going.
3. "A single song which I need to practise on demand several times till mastery: I am not able to
   do that."
4. "Iron out all learning expectations" for the different ways people want to practise.

All three are real and come from the design. They are not bugs in the code.

---

## 1. How it works today, and why each complaint happens

### 1.1 The model in one paragraph

There is **one** way to practise: the daily session. `LearningSessionScreen` takes no arguments
(`learning_session_screen.dart:47-52`). It always asks the provider for "today's plan" over **every**
song on the list (`learning_session_screen.dart:106`, `learning_provider.dart:113-123`). That plan
(`planSession`, `learning_planner.dart:124-246`) contains only:

- verses whose due date is today or earlier (`learning_planner.dart:145`), at most 10 at a time
  (`:129`), and
- a few new verses: the daily allowance (default 2, at most 4: `learning_provider.dart:60-61,
  176`) minus those already introduced today (`learning_provider.dart:247-249`,
  `learning_planner.dart:213`). They come from the oldest-added song first (`:137`, `:214`), none
  from a song with a shaky verse (`:218-221`), and none at all while more than 20 are due (`:130`,
  `:212`).

Every rating moves the verse to tomorrow or later (`learning_scheduler.dart:25`, `:50`). So once a
verse is practised it leaves the plan until its date comes round. The Learning path has no practice
of its own. "Begin" puts the song on the same list (`learning_path_screen.dart:194`), and from then
on the daily plan feeds its verses in at the daily rate.

### 1.2 Complaint 1: the path is tied to the daily session

- **Begin** on the path and a tap on a level's song both just add the song to the learning list
  (`learning_path_screen.dart:189-216`, `:477` → `showLearningSheet` → `setRange`). Neither starts
  any practice.
- A path song then waits its turn behind every song added before it. New verses come from the
  oldest-added song first, 2 a day (`learning_planner.dart:214-228`). Three 8-verse songs at 2 a day
  means the third song's first verse appears on about day 8.
- The path knows this and asks the learner to wait. "Your current songs come first" and **Begin
  anyway** (`learning_path_screen.dart:254-258`, `hasUnstartedVerses` in `path_progress.dart:99-100`)
  appear, and the Learn tab hides "Next: Level n" (`learn_screen.dart:323`). This was approved on
  16 December (proposal 4.2, commit `1f3a597`), and it is exactly the coupling the owner now
  objects to.
- The proposal said so in plain words: "New verses a day, backlog hold, per-song gate: unchanged.
  The path never adds verses itself … the planner feeds them in at the chosen pace"
  (`learning-path-programme-proposal.md`, section 5).

### 1.3 Complaint 2: nothing to do after the day's review

- The Learn card shows **Start** only while the plan has cards (`learn_screen.dart:359-376`).
  Otherwise it shows "Done for today" and a date, **with no button at all** (`learn_screen.dart:377-382`).
- The plan is empty as soon as (a) nothing more is due today (`learning_planner.dart:145`) and (b) the
  new-verse allowance is used up (`learning_planner.dart:213`). Allowance used means 2 verses by
  default, 4 at most. That is half of one song a day, whatever time the learner has.
- The end of the session offers **Revise more** only when more reviews are due
  (`learning_session_screen.dart:742-747`). Its title is always "Done for today" (`:700`).
- The only workaround is to raise "New verses a day" to 4 in a settings sheet behind a small button
  (`learn_screen.dart:113-149`). That still caps the day at 4.

### 1.4 Complaint 3: one song, again and again

- There is no "practise this song" anywhere:
  - Song page: the Learn button only opens the range sheet (`song_detail_screen.dart:461-472`).
    After a song is added it says "Added. Practise it from the Learn tab." (`app_en.arb:133`), but
    the Learn tab may then say "Done for today" and offer nothing from that song (1.3).
  - My songs: the row options are Open song, Change verses, Pause and Remove
    (`learning_songs_screen.dart:126-135`).
  - The design's "Start now" after adding (`learn-by-heart-design.md` 7.2) was never built.
- Inside a session a verse rated Again comes back **once**, unsaved (`learning_session_screen.dart:159-167`).
  A verse rated Hard or Got it never comes back that day.
- The whole-song recitation is offered only once every verse is in box 3 or more and the recitation
  is due (`learning_planner.dart:44-52`, `:156-168`; `reciteBox = 3`, `learning_scheduler.dart:60`).
  Box 3 takes two successful reviews on separate days (1 day, then 3 days). So the earliest
  whole-song attempt for an 8-verse song at 2 new verses a day is about day 7. It cannot be done
  on demand after that either.
- The only way to focus on one song is to **pause every other song**. That song's verses then still
  come only when due.

### 1.5 Other places that block or surprise

| # | Where | What the learner meets |
|---|---|---|
| a | `song_detail_screen.dart:461-472`, `app_en.arb:133` | A song added today can be impossible to practise today ("Done for today") |
| b | `learning_path_screen.dart:194-215` | Begin says "Added to your songs" and nothing starts |
| c | `learning_planner.dart:218-221` | One honest **Hard** at a verse's first review holds back **all** of that song's later verses until that verse moves up (at least a day), and nothing says why |
| d | `learning_planner.dart:212` | After a break (more than 20 due), no new verses at all, with only "Revise first. New verses wait." to explain |
| e | `learning_session_screen.dart:700` | Every session ends "Done for today", even after a partial "Revise more" |
| f | `learning_planner.dart:136` | A paused song cannot be practised at all, not even by choice |
| g | `learning_planner.dart:183-195` | The session's song order is fixed (oldest added first); the learner cannot choose a song |
| h | `learning_session_screen.dart:159-167` | Again gives one unsaved retry; no "go over the ones I missed" |
| i | `learning_planner.dart:156-168` | After the first pass, the whole song can be recited only when the schedule says so |
| j | Chanting screen | Chanting is not linked to learning. "Read along" exists but is not offered from practice |
| k | `learning_provider.dart:343-355` | `saveRating` applies a full review to any verse it is given, due or not. Safe today only because the planner offers due verses alone. Any new "practise freely" entry that reused it would corrupt the schedule (section 3) |
| l | `learn_screen.dart:66-70` | The Learn tab reloads on resume; an open session does not. Practice that runs past 3 am keeps the old day (review finding 9, still open) |
| m | `main_wrapper.dart:116-121` | The reminder opens the daily review. Correct, and should stay that way |

Not verified: how the owner's phone behaved on the day (which songs and settings). The analysis is
from the code alone.

### 1.6 Root causes

1. **One door.** Practice exists only as "today's plan for every song", so practice is a quota.
2. **The schedule is also the permission.** A due date decides both *when the app suggests* a verse
   and *whether the learner may practise it*.
3. **New verses are rationed globally** (2 to 4 a day, oldest song first, with gates). That is a
   sensible pace for a five-minute habit, but it is the only way in.
4. **The path has no practice of its own.** It is a list that feeds the same ration.

---

## 2. Who wants what: scenarios

| # | Who | What they want | Today | Should happen |
|---|---|---|---|---|
| 1 | **Five minutes a day** | Open, do what is due, leave | Works well | Unchanged: the daily review stays the first card |
| 2 | **Two hours free** | Revise, then learn several songs | Stops after the review and 2 new verses (1.3) | "Practise more" after the review; any song, any number of verses, as long as they like |
| 3 | **Cramming one song** (class tomorrow) | Go over one song until they can recite it | Impossible (1.4) | "Practise" on the song: learn all its verses now, go through verse by verse, repeat the missed ones, recite the whole song, again and again. Their schedule stays honest (section 3) |
| 4 | **A set for a festival** (Skanda Sashti) or a bhajan evening | Keep 5 or 6 particular songs fresh for three weeks | Only by pausing everything else | Make a category (existing feature) and choose **Practise a category**. The daily review still covers everything |
| 5 | **An already mastered song**, before reciting it in the temple | Go through it once more today | Not offered until due (1.5 i) | Practise it whenever they like; the review it was due for later stays put |
| 6 | **One hard verse** | Repeat verse 5 ten times | Impossible | Choose verses 5 to 5 (or tap a verse) and go over it until happy |
| 7 | **Away from the screen** (walking, cooking) | Hear or glance at the song | Chanting auto-advance exists, unlinked | "Read along" opens chanting for the song. Audio is not in this app (see TTS plan); flagged, not planned here |
| 8 | **Back after weeks** | Not be buried | Oldest 10 first, new verses held, no explanation | Unchanged order, plus a line that says why new verses wait. They may also practise one song at a time; due verses practised that way count as their reviews |
| 9 | **Without the path** | Choose their own songs | Works, at 2 a day | Works, and they can practise any song at once |
| 10 | **Only the path** | Go level by level at their own speed | Tied to the daily ration, told to wait (1.2) | The path has **Continue**: it opens practice of the next song directly. No "current songs come first" |
| 11 | **Several songs in parallel** | Two songs this week | Fed one after the other, oldest first | Practise each when they choose; the daily allowance is only for those who want a drip |
| 12 | **Favorites or a category** | "Go through my favorites" | Not possible | Practise favorites or a category: a run through the verses already started, with the new ones offered |
| 13 | **Stopped mid-song** | Come back to verse 5 | Nothing to resume; saved ratings are kept, the order is replanned | "Continue" on the Practise card returns to that song and verse |
| 14 | **Read without grading** | Just read along, no buttons | Chanting mode, unlinked | "Read along" in the practice choices, no rating, nothing saved |
| 15 | **Learning a prayer** | The prayer's verses only | Adds the range, then waits for the drip | "Learn these verses" offers "Practise now" for that range |
| 16 | **Just added a song** | Start it now | "Practise it from the Learn tab", which may have nothing (1.5 a) | The sheet offers **Practise now** beside **Add for later** |
| 17 | **Wants to slow down** | Fewer new verses, a pause | Works (pause, 1 a day) | Unchanged; also "new verses only when I choose" |
| 18 | **Shaky on a part of a song they "have"** | Work on that half | Only by changing the learning range | Practise verses a to b without changing what they are learning |

---

## 3. The model: three things, kept apart

```
  LEARNING PATH        a map: which songs, in what order; progress marks
        │ "Continue" / "Practise" opens ↓
  PRACTICE             on demand, unlimited, any song, part or set
        │ every first-time verse is saved, and so is any verse that was due ↓
  DAILY REVIEW         the schedule: what is due today, suggested, never a lock
```

- **The Learning path** is a curriculum and a map. It shows levels, songs and by-heart marks
  (unchanged). It never decides when a learner may practise. It offers a way in: Continue, or
  Practise on any song.
- **Practice** is free. The learner chooses the song, part or set, and how long. It is never limited
  by the day, the allowance, the backlog or the gates. It is the same cards (read, first letters,
  cue, Show, rating, whole song).
- **The daily review** is the spaced schedule. It suggests what is due and, if the learner wants a
  drip, a few new verses. When it is done it says so and offers **Practise more**.

There is **one** schedule per verse (`verse_progress`) and per song (`song_recitations`). Practice
and review are two ways of reaching the same verses. They differ only in what a rating is allowed to
change.

### 3.1 The rules (precise)

Terms: `today` = `learningDay(now)` (the day turns at 3 am). A verse is **due** when
`dueOn <= today` or it is marked corrected. A verse is **new** when it has no `verse_progress` row.

**R1. A due verse: the first rating counts, wherever it happens.** If the verse is due, any rating,
in the daily review or in practice, is a normal review (`applyRating`, unchanged). That review sets
`dueOn` to tomorrow or later, so the verse is no longer due. That makes "once per learning day"
automatic. A learner who practises one song in the morning has done those verses' reviews; the daily
review will not ask for them again.

**R2. A verse that is not due: practice never pushes it later.**
- **Got it / Hard:** nothing is saved. The box, due date, `reviews` and `lapses` stay as they were.
  Ten Got it in a row leave the verse exactly where it was. Reason: the boxes measure surviving a gap,
  and recalling something you saw two minutes ago says nothing about the gap.
- **Again:** the verse comes back sooner. `dueOn = min(dueOn, tomorrow)`, `lastReviewedAt = now` (so
  a backup merge keeps this newer row). The box, `reviews` and `lapses` are unchanged. Tomorrow's
  real review decides: Got it promotes, Again drops two boxes as now. Reason: a failure is real
  information, but in cramming a failure that is then fixed is normal and should not cost a
  month-old verse two boxes. It only means "check this tomorrow".
- It never moves a review **later** and never raises a box.

**R3. A new verse in practice is introduced as today.** It goes through read, first letters and
recall (unchanged stages). When the recall step is rated, it is saved with `introduceVerse` (box 1,
due tomorrow). More practice of it today follows R2. In practice there is **no daily limit** on new
verses. They still count towards today's introduced total (`countIntroducedOn`), so the daily drip
gives no extra new verses on a day the learner has already learned plenty.

**R4. Whole song in practice.**
- When the song's recitation would be offered by the schedule (`canRecite` and its recitation is
  due), the first recitation counts exactly as now (`applyRecitation`, the stumbled verses
  `slipVerse`). This includes setting `passedOn`.
- Otherwise it is practice: nothing is saved for the song. Each verse tapped as stumbled follows R2
  "Again" (due tomorrow, box unchanged).
- So **"by heart" keeps its 16 December meaning**: the whole song recited when the schedule asked,
  and every verse in box 4 or more. Cramming cannot make a song "by heart" in a day. It can make the
  first scheduled recitation come sooner, because each verse reaches box 3 on its normal dates.

**R5. Retries inside practice are unlimited.** Again puts the verse back a few cards later in the
round, every time, not only once. Only the first rating in the session can count (R1). The end of
a round offers "Only the ones I missed".

**R6. Gates and limits apply only to the daily drip.** The allowance (1 to 4), the per-song shaky
gate (`learning_planner.dart:218-221`) and the backlog hold (`:212`) decide what the daily review
*suggests*. They never stop practice.

**R7. Paused songs** are left out of the daily review (unchanged) but can be practised on purpose.
R1 to R4 apply.

**R8. The path marks** (`learned_marks`) are written only when a song becomes by heart (unchanged).
Practice does not write marks.

### 3.2 Worked examples

| Case | Result |
|---|---|
| Verse in box 3, due in 5 days; practised, Got it ×10 | No change. Due in 5 days, box 3 |
| Same verse; practised, Again, then Got it ×5 | Due tomorrow, box 3. Tomorrow: Got it → box 4, 14 days |
| Verse due today; Got it in practice at 9 am; the daily review at 7 pm | Promoted at 9 am; not in the evening review |
| Verse due today; Again in practice, then Got it ×3 | One review: Again (box −2, due tomorrow). The rest are practice |
| New song, all 8 verses learned in one sitting | 8 verses in box 1, all due tomorrow; the drip offers no new verses today |
| Cramming a song for 2 hours on day 0 | All verses box 1, due day 1; recitation from about day 4 (box 3 after reviews on days 1 and 4); by heart from about day 11 at the earliest, as now |
| 5 songs learned in one sitting (40 verses) | Tomorrow 40 due. The daily review takes them 10 at a time with "Revise more". The practice end screen says so beforehand ("40 verses come back tomorrow") |

### 3.3 What this does not change

The boxes and intervals, Hard keeping the full wait, the 3 am day, the recitation rules, by heart,
marks, verse identity and correction handling, the daily cap of 10 with Revise more, the reminder
rule.

---

## 4. Screens

Sketches at 360 dp, English for width; Tamil wraps and must be checked at 320 dp. Wording is draft.

### 4.1 Learn tab

```
┌────────────────────────────────────────┐
│ Learn                                  │
│ ── Today ───────────────────────────── │
│ ┌────────────────────────────────────┐ │
│ │ 6 to revise · 2 new · about 8 min  │ │
│ │ [            Start             ]   │ │
│ └────────────────────────────────────┘ │
│ ┌────────────────────────────────────┐ │
│ │ ▷ Practise                       › │ │
│ │ Any song, as often as you like     │ │
│ │ Continue: கைத்தல நிறைகனி · verse 5   │ │
│ └────────────────────────────────────┘ │
│ ┌ My songs · 5                       › │
│ ┌ Learning path · 5 of 110 by heart  › │
│ │   Continue: Level 3                │ │
│ ┌ Prayers                            › │
│ ┌ Quick round                        › │
└────────────────────────────────────────┘
```

When the review is done:

```
│ │ Today's review is done             │ │
│ │ Next: 20 Dec, 4 to revise          │ │
│ │ [         Practise more        ]   │ │
```

- The daily card keeps its states. "Done" gains **Practise more**, which opens the picker (4.2).
- The Practise card is always there once a song is on the list. With an empty list it reads
  "Choose a song".
- "Continue" shows only when a practice was left in the middle (scenario 13).

### 4.2 Practice picker (bottom sheet)

```
┌────────────────────────────────────────┐
│ Practise                               │
│ ▷ Continue  கைத்தல நிறைகனி · verse 5    │
│ ♪ A song I'm learning               ›  │
│ ! Verses that need work · 7         ›  │
│ ↻ All my songs, once through        ›  │
│ ♡ Favorites or a category           ›  │
│ ⌕ Any song                          ›  │
└────────────────────────────────────────┘
```

- **Verses that need work:** box 1 or 2, or a lapse in their last review. Derived, no storage.
- **All my songs / a category / favorites:** a run through the verses already started, song by
  song, in verse order. Then one line offers the songs' new verses.
- **Any song:** the existing chooser (`ChooseSongScreen`), then 4.3.

### 4.3 Practise one song (bottom sheet)

```
┌────────────────────────────────────────┐
│ கைத்தல நிறைகனி                          │
│ Verses  [ 1 ▾ ] to [ 8 ▾ ]             │
│ ┌────────────────────────────────────┐ │
│ │ Learn the new verses · 4        ›  │ │
│ │ Verse by verse                  ›  │ │
│ │ Whole song from memory          ›  │ │
│ │ Read along                      ›  │ │
│ └────────────────────────────────────┘ │
└────────────────────────────────────────┘
```

- The range defaults to the learning range, or to the whole song. Changing it here does **not**
  change what is being learned. A tap on one verse number gives "5 to 5" (scenario 6).
- "Learn the new verses" shows only when the range has unstarted verses.
- "Whole song from memory" is offered when every verse in the range is started.
- "Read along" opens `ChantingScreen` at the first verse of the range. No rating, nothing saved.
- For a song not on the list, the first two choices add it with the chosen range (open decision 3).

### 4.4 Practice session and its end

The cards are the existing ones. Differences:

- The title is the song (or set), not "Learn by heart"; the counter is per round.
- Again re-queues every time (R5).
- The bar and ✕ are as now. Every saved rating is saved at once, so leaving loses nothing, and the
  place is remembered for Continue.

End of a round:

```
┌────────────────────────────────────────┐
│              (peacock, small)          │
│            Round complete              │
│     8 verses · 2 to go over again      │
│                                        │
│ [ Once more ]   [ The 2 I missed ]     │
│ [      Whole song from memory     ]    │
│ [              Done               ]    │
│                                        │
│ This song comes back for review        │
│ tomorrow (8 verses).                   │
└────────────────────────────────────────┘
```

No score and no "x of y correct". "2 to go over again" counts the verses rated Again in this round,
as words, so the learner can choose to repeat them. A clean whole-song recitation in practice says
"Recited without a stumble" once, with no mark (R4).

The daily review's end is as now, but titled **Today's review is done**, with **Practise more**
beside Done.

### 4.5 Song page

The Learn button in the bottom bar:

- **Not on the list:** the range sheet, now with two buttons: **Practise now** (adds and opens
  practice) and **Add for later** (today's behaviour). The "Practise it from the Learn tab" message
  goes.
- **On the list:** a small sheet: **Practise**, Change verses, Pause or Resume. Remove stays in My
  songs.

### 4.6 My songs

Each row gets a ▷ button that opens 4.3. The options sheet gains **Practise** at the top. Paused
songs can be practised too (R7).

### 4.7 Learning path

```
┌────────────────────────────────────────┐
│ ← Learning path                        │
│ ┌────────────────────────────────────┐ │
│ │ Continue · Level 3                 │ │
│ │ முத்தைத்தரு                         │ │
│ │ [ Practise ]                       │ │
│ └────────────────────────────────────┘ │
│ Level 1  ✓ 8 of 8 by heart          ›  │
│ Level 2    3 of 11 · 2 learning     ›  │
│ Level 3    0 of 10 · 1 learning     ›  │
└────────────────────────────────────────┘
```

- **Continue** is the song being learned in the current level, else the next not begun
  (`nextStep`, extended). **Practise** opens 4.3 for it. There is no "current songs come first" and
  no Begin anyway (reverses `1f3a597`).
- A level's song row opens 4.3 (Practise now / Add for later), not the range sheet alone.
- Level counts, marks, Quiz this level and the peacock moments are unchanged.
- **Follow / Stop following** (`learn_path_following`): the Continue card replaces it. Open
  decision 5.

### 4.8 Reminder

Unchanged: it rings only on days when the daily review has something. Practice can only make that
sooner. A morning practice that covered the due verses removes that day's reminder the next time
the plan is synced (`practice_reminder_provider.dart:118`). Its tap still opens the daily review
(`main_wrapper.dart:116-121`).

Not verified: whether a sync happens soon enough after a morning practice to cancel an evening
reminder already handed to Android. The provider re-plans whenever learning changes. Check this on a
device in Stage 1.

### 4.9 Settings sheet (Learn ⚙)

"New verses a day" gains **Only when I choose**, which turns the drip off. The daily review then
holds reviews only, and the learner brings in new verses through Practice.

---

## 5. Approaches considered

| | Approach | For | Against |
|---|---|---|---|
| **A** | **Practice overlay on one schedule** (sections 3 and 4) | One truth per verse; no schema change; the rules are small, pure and testable; daily review unchanged for five-minute users | Cramming never shows up as "by heart" the same day; the learner has to accept "comes back tomorrow" |
| B | Separate practice track: a `practice_log` table and a per-song "practice mastery" alongside the schedule | Can show "practised 12 times today" and a same-day mastery | Two truths about one verse; a new user table to back up and merge; drifts towards counts and stats (against the product principles) |
| C | Credit early reviews partly (FSRS- or Anki-style: credit grows with time since the last review) | Uses every rating | Opaque; changes tuned behaviour two days after the review; hard to explain or test; cramming still needs R2-like caps |
| D | Only loosen the quota: unlimited new verses and a "learn more today" button | Smallest change | Does not give on-demand repetition, one-song focus or a decoupled path |

**Recommendation: A.** It fixes all three complaints, keeps "by heart" honest, adds no user data,
and is reached in small stages. B's same-day feedback is given within the session instead ("Round
complete · 2 to go over again", "Recited without a stumble"), with nothing stored.

---

## 6. Data, schema, backup, preferences

- **Schema: none** for the recommended plan. R1 to R4 use the existing columns. "Once a day" falls
  out of `dueOn` (R1), and R2 sets only `dueOn` and `lastReviewedAt`. No DB version bump.
- **Backup:** no change. R2 sets `lastReviewedAt`, so the existing "later practice wins" merge
  for verses (`database_helper.dart:989-990`) keeps a pulled-forward date.
- **Preferences (new keys only):**

| Key | Type | Default | Purpose | Stage |
|---|---|---|---|---|
| `learn_practice_resume` | string (JSON: scope, song, range, mode, verse, day) | absent | Continue (scenario 13). A setting, not user data: it is not in the JSON backup; Android Auto Backup carries it | 4 |
| `learn_daily_new_off` | bool | false | "Only when I choose" (4.9). Not a new value in `learn_new_verses_per_day`, which stays 1 to 4 so older versions read it correctly | 2 |

  `learn_path_following` is kept and still read. It is not reused for anything else.
- **Reused logic:** `applyRating`, `introduceVerse`, `applyRecitation`, `slipVerse`, `canRecite`,
  `learningVerses`, `verseFingerprint`, the reconciler, `nextStep`, `levelProgress`,
  `showLearningSheet` (gains a second button), `ChooseSongScreen`, categories and favorites
  (`SongRepository`) for sets, `ChantingScreen` for Read along, and every card widget in
  `learning_session_screen.dart`.
- **New pure code:**
  - `applyPractice(row, rating, {now, currentHash, corrected})` returns the new row or null for
    "save nothing". It goes in `learning_scheduler.dart`.
  - `practiceRecitation(...)`.
  - `planPractice(scope, states, now)` returns the cards for a song, range or set, in verse order.
    It goes in `learning_planner.dart`. `planSession` is unchanged.
  - A `PracticeScope` value (song ids, optional range, mode).
- **Provider:** `savePractice`, `savePracticeRecitation`, and `startPractising(songId, range)`
  (adds the song when absent). The guard for finding 1.5 k: `saveRating` stays for the daily
  review only, and practice never calls it.
- **Session screen:** an optional `scope` argument. Null keeps today's daily review exactly.
- Not needed, so not proposed: a practice log, sets as a new table, target dates.

---

## 7. Delivery in stages

Each stage is usable alone and ends with `flutter analyze` clean, `flutter test` passing, new strings
in `app_en.arb` and `app_ta.arb`, `CHANGELOG.md`, and an emulator check (Tamil and English, light and
dark). Effort is rough working days, including tests.

| Stage | What | Fixes | Tests | Effort |
|---|---|---|---|---|
| **1. Practise a song** | R1 to R5, R7 (`applyPractice`, `planPractice`, provider methods); session `scope`; the one-song sheet (4.3 without Read along); the end of a round (4.4); "Practise more" on the done card and at the end of the review; Practise on the song page (4.5) and My songs (4.6) | **Complaints 2 and 3**; 1.5 a, e, f, h, i, k | Pure: ten Got it change nothing; Again pulls forward, never later; a due verse counts once; a new verse is introduced once; corrected verses. Provider: paused song; reload. Widgets: practise one song, Once more, The ones I missed, the done card button. Reminder: still none on a day with nothing due | 3 to 4 |
| **2. Path decoupled** | Continue card with Practise (4.7); a level's song opens 4.3; the "current songs come first" gate and Begin anyway removed; the Learn card's path line follows Continue; "Only when I choose" for the drip (4.9); a line for why new verses wait (1.5 c, d) | **Complaint 1** | `nextStep` with songs being learned; path widget tests updated (gate gone); drip off gives reviews only; the old key is still honoured | 1.5 to 2 |
| **3. Sets** | The picker (4.2): a song I'm learning, verses that need work, all my songs, favorites or a category, any song | Scenarios 4, 8, 11, 12 | `planPractice` for sets (order, started verses only, new verses offered after); the empty category | 2 |
| **4. Continue and Read along** | `learn_practice_resume`; the Continue row; Read along to chanting at the range's start; the session reloads when the day turns at 3 am (finding 9) | Scenarios 7, 13, 14; 1.5 j, l | Resume after the app is killed; the resume point from another day; chanting opens at the right verse | 1.5 |
| **5. Prayers** | "Learn these verses" offers Practise now | Scenario 15 | The prayer range is practised without widening the learning range | 0.5 |

Stage 1 alone answers the owner's two sharpest complaints on the phone. Stage 2 finishes the
decoupling. Total about 9 to 10 days.

Before Stage 1: the owner's answers to the open decisions below, and the wording review of the new
strings (Tamil drafts in the same pass as `wording-review-learn.md`).

---

## 8. Decisions this reverses or changes

| Earlier decision | Where | Now |
|---|---|---|
| "Practise now outside the schedule" left out | `learn-by-heart-design.md` 15 | Built (Practice) |
| New verses only through the daily allowance (1 to 4) | design 6.8, 6.9 | The allowance is a drip for the daily review; Practice introduces any number |
| Path: "the planner feeds them in at the chosen pace" | programme proposal 5 | The path opens Practice directly |
| "Current songs come first / Begin anyway" (proposal 4.2, built in `1f3a597`, approved 16 Dec) | `learning-path.md` | Removed |
| Begin adds and does nothing else | proposal 5 | Continue → Practise |
| Again: one unsaved retry | design 6.6 | Unchanged in the daily review; unlimited in Practice |
| "Start now" after adding (designed, never built) | design 7.2 | Built as "Practise now" |

Kept on purpose: the boxes and intervals, Hard (review change 2), the 3 am day (change 5), the
recitation and "by heart" (change 6), marks, the reminder rule (change 4), no points or streaks.

---

## 9. Open decisions for the owner

| # | Question | Recommended default |
|---|---|---|
| 1 | Does a due verse rated in Practice count as that day's review? | **Yes** (R1). Otherwise a morning practice is followed by the same verses again in the evening |
| 2 | Again in Practice on a verse not due | **Due tomorrow, box unchanged** (R2). Alternatives: ignore it; or drop a box as in the review |
| 3 | Practising a song not on the list | **It joins My songs** with the range practised (its progress needs that row). Read along stays an option that saves nothing |
| 4 | The daily drip | **Keep 2 a day by default; add "Only when I choose"** |
| 5 | "Follow / Stop following" on the path | **Replace with the Continue card**; keep the preference key, unused |
| 6 | Can a whole song recited in Practice count as the first pass (by heart)? | **Only when the schedule would offer it** (R4), so "by heart" still means kept over time |
| 7 | Sets for festivals | **Reuse categories and favorites**; no new table, no target date for now |
| 8 | After a big sitting, warn about tomorrow's load? | **One plain line** at the end of a round ("40 verses come back tomorrow"); no limit |
| 9 | Order of delivery | **Stage 1, then 2**; 3 to 5 after test-phone feedback |
| 10 | Does this go into the v2 release, or after it? | **Stages 1 and 2 before v2**, because the owner found the flaw on the test build; 3 to 5 can follow |

## 10. Not verified

- Behaviour on the owner's phone (songs, settings, which day). The complaints were reproduced by
  reading the code, not on a device.
- Whether a reminder already scheduled with Android for the same evening is cancelled soon enough
  after a morning practice (4.8).
- Tamil wording and layout of every new sheet at 320 dp.
- The workload effect of large sittings over months. No simulation was run for this plan; the
  16 December simulations assume one session a day.
