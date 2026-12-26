# Learning mechanics review, 16 December 2026

A review of Learn by heart, the Learning path, the quiz and the practice reminder on
`feature/learn-and-play` at `e1bd3af`, followed by the six changes the owner approved the same day.

**How it was checked:** reading the code, the bundled database, the test suite (678 passing,
`flutter analyze` clean), a Python copy of the scheduler and planner for the timelines, and one
throwaway widget test. No emulator or device run during the review.

## How the cycle worked at review time

- **Unit.** A "verse" is as many Tamil lyric lines as the tune has (`lib/utils/verses.dart`). 1,280
  of 1,340 songs have 8 verses of 2 or 3 lines. In the Learning path, 47 songs have 4 verses, 61
  have 8 and 2 have 2. Songs with a 1-line tune (68) are learned one line per card.
- **New verse.** Read, recite with first letters, recite from a cue, then tap Show. A first "Again"
  goes back to the hints once. Any rating then saves the verse to box 1, due tomorrow.
- **Review.** Cue is the last line of the previous verse (title and place for verse 1). "Again" also
  brings the verse back 3 cards later, as unsaved practice.
- **Queue.** Oldest due date first, then lowest box, at most 10 a session, then regrouped by song.
  "Revise more" takes another 10. New verses: 2 a day (1 to 4), earliest-added song first; none from
  a song with a reviewed verse still in box 1, and none while more than 20 are due.
- **By heart.** Whole song on the list and every verse in box 4 or more.

| Box | Wait after Got it | Hard (box stays) | Again |
|---|---|---|---|
| 1 | 1 d | 1 d | box 1, 1 d |
| 2 | 3 d | 2 d | box 1, 1 d |
| 3 | 7 d | 4 d | box 1, 1 d |
| 4 | 14 d | 7 d | box 2, 1 d |
| 5 | 30 d | 15 d | box 3, 1 d |
| 6 | 60 d | 30 d | box 4, 1 d |

### Timelines (simulated)

| Case | Result |
|---|---|
| Always right, 2 new a day, 8 verses | Introduced days 0 to 3; reviews days 1–7, 11–14, 25–28, 55–58, then every 60 days; by heart on day 14 (day 18 at 1 new a day, day 12 at 4) |
| One "Again" at the 30-day review (day 57) | Box 3, due next day, back in box 6 by day 102 |
| 14 days of practice, then 3 weeks away | 8 overdue cards on day 35, all promoted; by heart that day |
| Keeps adding songs, one session a day (85% right, 10% hard, 5% again) | 10-card cap reached from about day 60; 12 to 24 verses left due; new verses held on about 103 of days 180–365; 49 songs by heart in a year. With "Revise more": 18 reviews a day (about 13.5 min), 80 songs |
| Maturity | Each verse about 6 times a year: 50 songs is about 6.6 reviews a day |

The load stays manageable and late reviews do little harm.

## Problems found

| # | Severity | Problem | Status |
|---|---|---|---|
| 1 | High | **Undo after Begin could delete practised progress.** A SnackBar with an action does not time out in this Flutter version, so Undo stayed on screen through a practice session and then removed the song and its progress without asking. It also left "Follow the path" on. (`learning_path_screen.dart`) | Fixed |
| 2 | Medium | **Hard penalised a successful recall:** same box, half the wait. A learner who honestly pressed Hard never moved up. SM-2, Anki and FSRS never shorten after success. (`learning_scheduler.dart`) | Fixed |
| 3 | Medium | **"By heart" was generous and never checked the whole song:** permanent after one 7-day gap per verse, each cued, verses on staggered days. | Fixed |
| 4 | Medium | **The reminder could ring on days with nothing to do.** Only today was checked, then 7 days in a row were scheduled. (`practice_reminder_provider.dart`) | Fixed |
| 5 | Low–medium | **The day started at midnight:** a verse learned at 23:55 could be promoted at 00:05. | Fixed |
| 6 | Low | **"Quiz this level" with one begun song asked 1 question,** and asked about verses not yet learned. (`quiz_questions.dart`) | Fixed |
| 7 | Low | The path differs from its proposal: no "current songs come first / Begin anyway" gate; "Next: Level n" shows whenever following is on; no end-of-session "Level n complete". | Fixed later the same day |
| 8 | Low | The backup import count includes verses that were not taken (`backup_service.dart`, `_importLearning`). | Fixed 22 December |
| 9 | Low, not confirmed | A Learn card left open across the day change shows yesterday's plan until resume. A corrected verse keeps its box before it has been checked again. | Learn card fixed 22 December; the corrected verse is open |

**Checked and sound:** date arithmetic across daylight saving; double taps; app killed mid-session
(each rating saves at once); progress moving when verses shift; Remove asks first; narrowing the
range keeps progress; marks survive removal, backup and recovery; no song has 0 or 1 verse.

## Usefulness for chanting from memory

**Good.** It makes the learner produce the verse rather than recognise it (cued recall, first-letter
hints, read aloud, self-rating). The previous-line cue trains the join chanters lose. The workload
limits itself, and nothing uses points or streaks.

**Main gap (at review time).** It trained the joins between verses, never the whole chain.

**Less valuable.** The quiz is recognition only: fine as light play, little recall. The level counts,
marks and Begin/Follow were a lot of programme around a mark that was easy to earn.

**Still missing after the changes.** No link between the chanting screen and the schedule; no
explanation of why new verses wait, although a long-term learner sees that on many days.

## The six changes

1. **Undo** disappears after 6 seconds, does nothing once a verse of the song has been practised, and
   puts "Follow the path" back as it was.
2. **Hard** keeps the box and repeats that box's full wait.
3. **Quiz this level** asks only about verses already learned, and gives a full round from one song.
4. **Reminder** is planned from the first day something will actually be due, up to 70 days ahead.
5. **The learning day starts at 3 am.** Daily song and daily prayer still change at midnight.
6. **Whole-song recitation** (database v10, `song_recitations`):
   - Offered once the whole song is on the list, every verse is started and in box 3 or more, and no
     verse is waiting for a corrected-text check. Cue: title and place. Hint: first letters of each
     verse's first line.
   - After Show, the learner can tap the verses that stumbled. Those drop two boxes (to box 3 at
     most) and are due next day.
   - The song card has its own box, starting from 3. Got it moves it up, Hard repeats the wait, Again
     drops two and is due next day.
   - Only **Got it** counts as passing. "By heart" now means passed, with every verse in box 4 or more.
   - Once passed, verses in box 4 or more are no longer asked one by one: the song is one card. A
     slipped verse returns to individual practice until it is back in box 4.
   - Marks already earned are never removed.

## Built

All six, on `feature/learn-and-play`, tests first. Database v10. Tests: `test/services/recitation_test.dart`,
`test/data/recitation_data_test.dart` and additions to the existing learning tests.

Checked: `flutter analyze` clean, `flutter test` 704 passing, a debug build on the emulator (Tamil,
light): the v9 to v10 upgrade with learning data kept, the whole-song card, tapping a stumbled
verse, Got it (the song passed, the verse was due next day), and Undo going away by itself. Not
checked on a device: the reminder, the level quiz, English, dark mode, a tablet, TalkBack.

## Open ideas, not approved

- Pull a song's nearly due verses into the same sitting.
- Credit late successes (move up two boxes when the review was twice the wait late).
- A short line explaining why new verses wait.

## Not verified by the review

No device run; reminders actually firing; TalkBack; Tamil layout of the cards; real time-zone travel
or a manual clock change. The simulations assume one session a day with random ratings.
