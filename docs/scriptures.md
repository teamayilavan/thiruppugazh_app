# Scriptures in the app: plan

**On hold, 23 December 2026:** the owner no longer wants the Scriptures card, and it and the
"Coming soon" section are gone from the Learn tab. Ask before building any of this.

Planned 15 December 2026 (Opus planning pass, then the owner's decisions). **Nothing is built
yet.** Branch for the work: start from `feature/learn-and-play`.

## The idea (owner)

On the Learn tab, **Scriptures** opens the list of the 142 stories by title. A devotee opens one
and reads the story (about 400 words). At the end of the story, the songs where it appears are
listed. The song page links back to its story or stories. That is the whole feature.

The app must say plainly that **the stories were written with the help of AI and may contain
errors**, and ask readers to report them (wording below).

## Decisions

| # | Decision | Notes |
|---|---|---|
| 1 | Song links shipped: everything the books print, except Vishnu and Shiva **low**-confidence pairs (74), **but** keep the low links of the 6 stories that would otherwise have no song (`krishna-bhishma-shikhandi`, `krishna-krishna-general`, `ramayana-kumbhakarna`, `ramayana-birth`, `ramayana-sita-jewels`, `ramayana-sugriva-crown`). | The stricter rule ("keyword sets out until reviewed", in `roadmap.md`) would cut `m-krouncha` from 217 songs to 3 and empty 19 stories. Superseded by this decision. |
| 2 | Move song 161 to `ramayana-vibhishana-crown` in the research map now. Leave 835 and 1325 until the expert replies. | Each of the three is the only song of its story. Fix in `scriptures/`, not in the app build. |
| 3 | **No** Settings switch to hide the song-page section. | It sits at the end of the page and is quiet. |
| 4 | Story language: the **app language** by default, with a pill toggle on the story page (only when Tamil exists), remembered in a new preference key `story_language`. | Not tied to the lyrics-language setting, which is about script, not reading language. |
| 5 | Ship in v2 without waiting for the expert or a Tamil reader, **after the Phase 0 text fixes**. | Text can be corrected in any later release without touching user data. The release blocker in `CLAUDE.md` is unaffected; its wording of "v2" is unchanged until the owner says to add Scriptures to it. |
| 6 | The 4 held Tamil stories (`sam-jains`, `saints-sambandar`, `d-idumbai`, `avatar-pralaya`) ship in English with a quiet Tamil note. | Do not wait for the owner decisions in `scriptures/HANDOFF.md` section 0. |
| 7 | Rename the Tamil card title from `நூல்கள்` (books) to `புராணக் கதைகள்` (Puranic stories); body: `பாடல்கள் சொல்லும் கதைகள்`. | Tamil wording awaits the owner's review. |
| 8 | The app repo's `scriptures/` is the master; `thiruppugazh-multimedia` is a mirror. | Resolves open question 3 in `v2-content-plan.md`. The two copies' story data was identical when checked (`diff -rq`). |

## Data

### Where the content comes from

`scriptures/scripts/make_pdf.py` (`build_stories()`) reads `<set>/stories/<slug>.md` (142 files,
generated and committed). That is the single source for the slug, English title, domain, brief,
the ordered song list and each song's confidence. Vishnu and Shiva references come from
`master.json`. `song-story-map.txt` uses older slugs and is **not** usable. The new build script
imports `build_stories()` (run with `python -I -B`) and must not parse the files a second time.

Story texts: `scriptures/pdf/narratives/<slug>.txt` (English, 142) and
`pdf/narratives-ta/<slug>.txt` (Tamil, 138). **No Tamil titles exist yet** (see Phase 0).

Figures from the planning pass (the build script re-checks them): 142 stories; 1,494
story-song pairs; 788 distinct songs have a story, 552 have none. Songs per story: median 4,
maximum 217 (`m-krouncha`, 214 of them keyword-only), 39 stories have one song. Stories per
song: 1 for 369 songs, 2 for 238, 3 for 116, 4 or more for 65, most 9 (song 444). English text
306 to 482 words, about 323 KB; Tamil about 878 KB.

### Storage: a separate read-only content database (recommended), with a fallback

**Recommended:** one read-only SQLite file, `assets/scriptures.db`, built by
`scripts/build_stories.py`, never containing user data and never touching the main song DB
(no schema, version or migration change there). It is copied from the assets on first use and
replaced when the app version changes (the content is whole-file, so there is no migration).
Reasons: one file instead of about 285 loose ones; one story loads at a time; "which stories
has song N?" is an indexed lookup; story search can be added later cheaply.

Tables (sketch): `groups(id, en, ta, sort)`, `stories(slug, group_id, sort, title_en, title_ta,
has_ta)`, `story_texts(slug, lang, paragraphs_json)`, `story_songs(slug, song_id, sort)` with an
index on `song_id`.

**Fallback if the Phase 1 check finds a problem with the copy step or the size:** the plan
Opus drew up: `assets/stories/index.json` (about 40 KB: groups, titles, song ids per story,
loaded once; the inverse song to stories map built in memory) plus one
`assets/stories/<slug>.json` per story (`{"en": [...paragraphs], "ta": [...]}`, `ta` absent when
held), declared with one directory line in `pubspec.yaml`. About 1.25 MB raw, roughly 300 KB
compressed (estimated, not measured). A single big JSON was rejected: it would be decoded
before the song page could show anything.

Prayers and the Learning path stay bundled JSON as they are. Fold them into one content file
only if a fourth content feature appears.

### Build script and checks

`scripts/build_stories.py` (tests: `scripts/test_build_stories.py`) reads `build_stories()`,
the narratives, a new hand-written `scriptures/tamil/titles.tsv` and the song DB (read-only).
Constants: `GROUPS` (domain to group, with Tamil group names), `HELD_TA` (the four held
stories), and the song-link rule from decision 1.

Groups and their order: Ramayana (29), Krishna and Mahabharata (27), Avatars (12), Shiva (20),
Murugan (12), Sambandar (12), Saints (10), Devi (12), Ganesha (3), Tamil lore (5). Inside a
group: the episode-catalogue order where one exists (for example `ramayana_episodes.py` runs
birth to return), otherwise alphabetical.

The build **fails** if: a story has no English text or it is outside 250 to 550 words; a Tamil
file's paragraph count differs from the English; any text contains `film`, `http`, `this book`,
`for this book`, ` set)` or `I could read`; a song id is not in the DB or appears twice in one
story; a story has no song left after filtering; a Tamil title is missing for a story with
Tamil text; a held slug has a Tamil file, or Tamil is missing and the slug is not held.

## Phase 0: content, before anything is bundled

Done in `scriptures/` (research rule: fix the generators and texts, then rebuild), in both
languages, with one shared text (no app-only overrides):

1. Remove the "film" sentences from the 18 English files listed in `scriptures/HANDOFF.md` and
   the matching Tamil ones.
2. Reword the places written for the book or the research ("this book", "the sections read for
   this book", "(chapter 8)", "see the Devi set", "as far as I could read"): `d-matangi`,
   `d-thiruvathigai`, `krishna-exile-general`, `krishna-krishna-general`, `krishna-war-general`,
   `ramayana-sita-agni`, `n-cheraman-kailasa`, `n-sundarar-crocodile`, `deeds-annamalai`,
   `sam-thiruvalangadu`, `sam-jains`, `m-agastya`.
3. Fix or confirm the four known citation errors (`scriptures/HANDOFF.md` section 0, item 10:
   `krishna-bakasura` Peyalvar, `avatar-temple` 81, `sam-fever` "(Madurai)", Purananuru 151/161).
4. Write 142 Tamil titles and 10 Tamil group names in `scriptures/tamil/titles.tsv`, using
   glossary forms; extend `glossary_check.py` to check them. A Tamil reader reviews them with
   the pilot.
5. Move song 161 (decision 2).
6. Citations stay inline; they can be greyed later if they read too densely on the emulator.

## Screens

- **Learn tab:** the `learn_scriptures_soon` card becomes a normal card (`learn_scriptures`),
  like the Learning path. Nothing is left under "Coming soon", so that section and the `_soon`
  helper go; update `test/ui/screens/learning_flow_test.dart`.
- **`lib/ui/screens/scriptures_screen.dart`:** `ScripturesScreen`, one card group of the 10
  groups each with "N stories"; `StoryGroupScreen`, the group's stories each with its title and
  "N songs". No search in version 1.
- **`lib/ui/screens/story_screen.dart`:** app bar that shows the title once scrolled; tools row
  with the language pill (only when Tamil exists) and text-size buttons; muted group label,
  title, then the paragraphs as `SelectableText` (body, line height about 1.6, copy only) in
  `ContentWidth`. Text size reuses `LyricsFontSizeProvider`, so a reader keeps one reading
  size. No share in version 1. A held story shows English with the quiet Tamil note.
- **The AI note** (below) sits under the text, before the song list, with a **Report an error**
  row that opens the existing Contact screen (`lib/ui/screens/contact_screen.dart`). A one-line
  version sits under the list on the main Scriptures screen.
- **Songs with this story (N):** song number, title (following the lyrics script as on the
  Learning level screen) and place. The first 10 show; "Show all N songs" expands in place
  (needed for 217). A tap pushes the song, keeping the story underneath, so Back returns to the
  same scroll position (the "do not pull the user out" rule).
- **Song page:** after the meanings card and before the user's links, only when the song has
  stories: heading "Story in this song" or "Stories in this song" (up to 9), one tile per story
  (icon, title, group). Nothing for the 552 songs without a story. If the song was opened from
  that same story, the tap pops back instead of pushing a duplicate (`fromStorySlug`). On
  tablets it goes in the right column beside the meaning. The song page never loads story text.

## The AI note (wording, awaiting the owner's review)

| English | Tamil (draft) |
|---|---|
| These stories were written with the help of AI, from the sources named in them. They may contain mistakes. If you find one, please report it. | இந்தக் கதைகள் செயற்கை நுண்ணறிவின் (AI) உதவியுடன், அவற்றில் குறிப்பிடப்பட்ட மூலங்களிலிருந்து எழுதப்பட்டவை. பிழைகள் இருக்கலாம். கண்டால் தயவுசெய்து தெரிவியுங்கள். |
| Report an error | பிழையைத் தெரிவிக்க |

The one-line version for the list page: "Written with the help of AI; they may contain
mistakes." / "AI உதவியுடன் எழுதப்பட்டவை; பிழைகள் இருக்கலாம்."

## Strings (all in both `app_en.arb` and `app_ta.arb`)

`storyCount`, `storySongCount` (plurals), `storySongsHeading`, `storyShowAllSongs`,
`storyTamilPending` ("This story is not in Tamil yet; it is shown in English." /
"இந்தக் கதை இன்னும் தமிழில் இல்லை; ஆங்கிலத்தில் தரப்படுகிறது."), `storiesLoadFailed`,
`songStories` (plural), `storyTextSmaller`, `storyTextLarger`, `storySongSubtitle`,
`storyAiNote`, `storyAiNoteShort`, `storyReportError`. Changed: `learnScriptures`,
`learnScripturesBody` (decision 7). Colours only from the theme (`textMuted`, `card`, `line`).
New preference key: `story_language` (covered by Auto Backup; not in the backup file).

## Tests and verification

- Data integrity on the real asset against the real DB (as `learning_path_service_test.dart`):
  every story has English text and Tamil paragraphs equal the English where Tamil exists; every
  song id exists; no story is empty or lists a song twice; for each mapped song the inverse
  lookup contains the story and every story it returns lists the song back; forbidden words
  absent; titles and slugs unique; held stories have no Tamil.
- Service tests (caching, retry after failure, the inverse map), `test/support/fake_stories.dart`
  with three stories (one without Tamil) and a `stories:` argument on `pumpShell`.
- Widget tests: card, groups, stories, reading; Tamil UI shows Tamil, a held story shows English
  with the note; 10 songs then all; song and Back keep the scroll offset; the song-page section
  for one story, several, none; the same-story pop; the AI note and Report an error; Tamil at
  320 px and the tablet sizes without overflow.
- Emulator: Tamil wrapping and line height; scroll kept after song and Back; tablets; rotating
  while a song sits on a story inside the Learn tab; dark mode.
- Docs when built: this file, `CHANGELOG.md`, `scriptures/README.md` and `HANDOFF.md` (rebuild
  step).

## Phases and effort

| Phase | Work | Estimate |
|---|---|---|
| 0 | Content (above) | about 1 Claude session, plus the owner's and a Tamil reader's time |
| 1 | Build script, content DB, Python tests, the copy-step check | 0.5 day |
| 2 | Story service, list, group and story screens, AI note, tests | 1 day |
| 3 | Song-page section and tests | 0.5 day |
| 4 | Docs and emulator pass | 0.5 day |
| 5 (optional) | Tap "song 928" inside the text, using paragraph segments from the build | 0.5 day |

No change to the main database, its schema, the backup format or user data in any phase.

## Risks

- No expert has reviewed the mapping and no Tamil reader has read the stories; parts were
  written from memory. This is why the AI note exists. The 597 keyword-only pairs (newer sets)
  are weak.
- Very long song lists (handled by "Show all").
- A version could ship with stale text if `build_stories.py` is not re-run; the integrity test
  catches drift against the song DB, not text edits.
- Third-party credit wording (Kaumaram) is still unconfirmed; the stories quote no third-party
  text, only references.

## Rejected

Stories in the main song DB (a schema bump and migration risk for read-only content); one big
JSON asset; a WebView or HTML; the old "short brief on the song page" idea in `roadmap.md`
(all narratives exist now, so the full story is better).
