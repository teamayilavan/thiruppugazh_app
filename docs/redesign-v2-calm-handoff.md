# v2 "Calm" redesign: handoff

Last updated 2026-12-02, step 7 (tablet pane and checks) implemented. Read this first when continuing.

## What this is

A complete visual redesign of the app that keeps every existing feature. It ships as one
release, **1.9.0**, the last release in the current format. The design reference is the
"v2 Calm" direction in `design/Thiruppugazh-design-handoff/` (open
`designs/Thiruppugazh-v2.html` in a browser; tokens and per-screen notes are in
`README-HANDOFF.md` and `source/versions/v2/`). The mockup is a guide, not a spec: it predates
1.8.0, and the owner changed several screens (decisions below).

- Branch: **`redesign`**, based on `main` (1.8.0). Not pushed.
- `next` still carries 9 `scriptures/` commits that now live in the multimedia repo. Decide how
  `redesign` reaches the store before release: the release flow is `next` → `main`, so either
  merge `redesign` into `next` (and keep or drop the scriptures there) or reset `next` to
  `redesign`. Ask the owner.

## Working rules for this redesign (owner's, binding)

1. **Hard stop before every screen.** Describe the exact design of the next screen (an ASCII
   sketch works well), list what changes, what stays, new strings and data impact, and wait
   for the owner's yes. A yes covers only that screen. Changes the owner asks for mid-way are
   a go-ahead for exactly those changes.
2. One step = one screen (or one small group), its own commit(s), after `flutter analyze`
   (clean), `flutter test` (all pass) and an emulator check.
3. **Screenshots only of the screens the step changes**, in Tamil and English, light and dark
   as needed. Do not re-shoot every screen.
4. Before/after comparisons stay **local only** (see "Screenshots" below). Never commit them.
5. Every new or changed user-visible string goes in both ARB files and on the wording-review
   list below. The owner reviews all Tamil and English wording by hand before release.
6. The usual `CLAUDE.md` rules apply: user data is sacred (none of this touches the schema or
   backups), strings in both languages, colours only from `app_theme.dart`, no hard-coded text,
   48 px tap targets (the accessibility tests enforce it), test layouts in Tamil.

## Done (commits on `redesign`)

| Step | Commit | What |
|---|---|---|
| Handoff | `7f28405` | `design/Thiruppugazh-design-handoff/`, trimmed to the README, the v2 HTML and v2 source |
| 1 Theme | `b95fd2a` | v2 palette; one `_buildTheme` sets every component for light and dark; theme test with contrast checks |
| 2 Song page | `d1124be` | App bar, bottom bar, pill switch, tiles at the end |
| 3 Chanting | `f49b25f` | New controls, pace menu, ring, complete screen |
| Fix | `e5b49e0` | Song page reads the current favorite state (was trusting a possibly stale `Song`) |
| 4 Home | `869ec5f` | Search field, Favorites / Random / Recent row, Continue card removed (resume moved into Recent) |
| 5 More | `95500d4` | Settings page renamed More; grouped cards, pill switches, theme cards, lyric size slider, Credits page |
| 6 Lists | `a26dd59` | Temples, Categories, Library, Search in the card style; shared `CardGroup`, `SliverCardList`, `SectionLabel`, `SongRow` |
| 7 Tablet | (uncommitted) | Reading pane: one bar (Previous song, title once scrolled, Chanting, Next song) via `SongDetailScreen.readerNavigation`; checks below |

All with `flutter analyze` clean and all tests passing (404 at the end of step 7). Each step was
checked on the emulator. The signed release APK has **not** been built yet.

## Decisions made with the owner

- **Theme:** the v2 palette, except dark mode uses a lifted deep forest green `#15281C`
  (not the mockup's near-black `#0F1C14`); cards `#1C3224`, tonal `#243B2D`, lines `#335040`.
  Light-mode primary buttons are forest green with white text. See `docs/color-guide.md`.
- **Song page:** one scroll (no tabs). App bar: Back and **Chanting mode** only, with the play
  icon (not the meditating figure). Top of the page: the v2 pill lyrics switch and A− / A+.
  Bottom bar: **Favorites**, **Add to Categories**, **Song Note** (a pencil; filled when a note
  exists), icon above label. Tiles at the end: Add Link (full width), Share Text / Share Link,
  YouTube / Google, Kaumaram / Mayuragiri.
- **Chanting:** count beside the progress bar at the top, tune in a labelled tonal box,
  Manual / Auto pill, wide labelled Previous / Next (Next on the last verse completes), auto
  pace as one button with a menu (all paces kept, including 25 s), ring on Pause, complete
  screen with Start again / Done.
- **Home:** hero, title, **Discover card right under the title**, search field, one row of
  **Favorites · Random song · Recent** (equal width, about 1.3 : 1), Today's song, "All songs
  (N)" grouped list with a heart on favorites. The **Continue card is removed**; resuming
  chanting moved into the Recent sheet ("Chanting: 3 of 8" plus a play button).
- **Shared widget:** `PillToggle` (`lib/ui/widgets/pill_toggle.dart`) is the v2 choice switch;
  use it for Settings choices too (it has an `expand` mode for full-width use).
- **More (Settings):** the page title is **More** (as the tab). Sections: Language (App
  language, Lyrics language as full-width `PillToggle`s), Appearance (theme cards Light / Dark /
  System with a small preview; Lyric text size slider over the 5 existing steps, with a live
  preview line from song 7 in the lyrics language), Reading, Reminder (time in a pill), Your data
  (Export / Import side by side, short labels), About (Discover, Privacy Policy, Check for
  updates, Source code, **Credits**). Credits moved to their own page (`credits_screen.dart`).
  The trust line "Your data stays on your phone. No ads, no tracking." sits above the version.
  The class is still `SettingsScreen`. `LyricsFontSizeProvider.setFontSize` accepts only the
  five steps.
- **Temples:** keep the 2×3 abode grid (owner), names end in … when too long; "All temples (N)" list in one card.
- **Categories:** Favorites always first; heading "Your categories"; with none, an empty message with Create Category
  (and no floating button); otherwise an extended **New category** button.
- **Library:** `PillToggle` (with `weighted`, widths by measured label, so Tamil "சிறப்பம்சங்கள்" fits);
  highlights stay grouped by song (owner).
- **Search:** field in the app bar, one sideways-scrolling chip row, "N results". "Showing results for…" was
  dropped: the fuzzy match has no single understood query to show.
- `paneSelectionColor` is now `primarySoft` (rows sit on white cards).
- **Tablet:** rail and list pane unchanged. The reading pane's song page carries the pane bar itself
  (`ReaderNavigation`), so there is one bar, not two; Chanting stays an icon as on the phone.
- The 90% fixed text scale stays. No custom fonts are bundled (system Noto Sans Tamil).

## Still to do (not yet designed with the owner; propose, then wait)

8. **Wording review:** give the owner every Tamil and English string side by side; apply their
   corrections.
9. **Release:** bump to `1.9.0+11`, move `[Unreleased]` in `CHANGELOG.md` under it, build and
   smoke-test the signed release APK, upgrade test from earlier DB versions, merge, tag
   `v1.9.0`.

Smaller open points:
- In the new theme, `FilledButton.tonal` draws in full forest green (the filled button theme
  applies to it). Used for the "on" state it reads well; the owner may want tonal buttons soft
  green instead (one line in `_buildTheme`).
- Several Discover texts still say "Settings" (for example `discoverKeepAwakeBody`,
  `discoverBackupBody`, `discoverLanguageBody`) while the page is now titled More. Settle in the
  wording review.
- The Discover card title `discoverContinueTitle` still says "Continue where you left off";
  consider "Recent" during the wording review.

## Wording-review list (strings added or changed in the redesign)

| Key | English | Tamil | Step |
|---|---|---|---|
| `discoverChantingBody` | changed: "…tap the play button at the top…" | "மேலே உள்ள ▶ பொத்தானைத் தொட்டால்…" | 2 |
| `discoverLanguageBody` | changed: "…in Settings or at the top of a song…" | "அமைப்புகளிலோ பாடலின் மேற்பகுதியிலோ…" | 2 |
| `chantDone` | Done | முடிந்தது | 3 |
| `homeRecent` | Recent | சமீபத்தியவை | 4 |
| `allSongsCount` | All songs ({count}) | அனைத்துப் பாடல்கள் ({count}) | 4 |
| `recentEmpty` | Songs you open will appear here. | நீங்கள் திறக்கும் பாடல்கள் இங்கே தோன்றும். | 4 |
| `discoverContinueBody` | changed: points to Recent | changed | 4 |
| `discoverContinueTitle` | unchanged, may need "Recent" | unchanged | 4 |
| `sectionAppearance` | Appearance | தோற்றம் | 5 |
| `sectionReading` | Reading | வாசிப்பு | 5 |
| `sectionReminder` | Reminder | நினைவூட்டல் | 5 |
| `sectionYourData` | Your data | உங்கள் தரவு | 5 |
| `sectionAbout` | About | பற்றி | 5 |
| `themeSystem` | System | கணினி | 5 |
| `lyricTextSize` | Lyric text size | பாடல் எழுத்து அளவு | 5 |
| `lyricSizePreviewTamil` / `lyricSizePreviewEnglish` | arukku mangaiyar malaradi varudiye | அருக்கு மங்கையர் மலரடி வருடியெ | 5 |
| `dataStaysOnPhone` | Your data stays on your phone. No ads, no tracking. | உங்கள் தரவு உங்கள் கைப்பேசியில் மட்டுமே இருக்கும். விளம்பரங்கள் இல்லை, கண்காணிப்பு இல்லை. | 5 |
| `exportData` / `importData` | changed: Export / Import | changed: ஏற்றுமதி / இறக்குமதி | 5 |
| `allTemplesCount` | All temples ({count}) | அனைத்துக் கோயில்கள் ({count}) | 6 |
| `songCount` | 1 song / {count} songs | 1 பாடல் / {count} பாடல்கள் | 6 |
| `newCategory` | New category | புதிய வகை | 6 |
| `noCustomCategoriesHint` | Create one to group songs your way, such as songs to learn this month. | (Tamil in `app_ta.arb`) | 6 |
| `searchResultCount` | 1 result / {count} results | 1 முடிவு / {count} முடிவுகள் | 6 |
| `customCategories` | changed: Your categories | changed: உங்கள் வகைகள் | 6 |
| `noCustomCategories` | changed: You haven't created any categories yet | changed | 6 |

## Step 7 checks (2026-12-02)

- **TalkBack-style pass** (`tools/a11y_pass.sh en|ta`, `tools/a11y_check.py`): every redesigned phone screen
  (Home, Recent, Search, song page, chanting, Temples, temple songs, Categories, Library x3, More, Credits) in
  English and Tamil. No tappable element without a spoken name; none under 48 dp except the song page's
  selectable lyric and meaning text, which UI Automator lists as clickable (long-press to select) but is not a button.
- **Discover "Try it"** (`tools/discover_tryit.sh`, plus a direct tap for the last card): all eight open the right
  screen: Favorites list, Categories, Library, Search, and More for Daily reminder, Keep the screen on, Language
  and Backup. Those four open More at the top; the setting may be further down (a possible later improvement:
  scroll to it).
- **Found and fixed (owner's go-ahead):** TalkBack could read "Try it" but not press it; the card's `Semantics`
  with `excludeSemantics` dropped the button's tap. It now passes `onTap` too (test in `discover_screen_test.dart`).
- **Tablet** shots: `tools/tablet_shots.sh` sets the emulator to 2560x1600 at density 280 (a 914 dp split view) and
  restores it. The emulator stays portrait; that is still wide enough for the split.

## Screenshots and emulator (local only)

- `design/comparison/` is excluded from git through `.git/info/exclude` (not `.gitignore`).
  `before/` has 116 shots of the 1.8.0 app (29 screens × Tamil/English × light/dark).
  `after/` has the redesign shots per step; `compare/step*/` has side-by-side pairs.
- `design/comparison/tools/` has the capture scripts: `ui.sh` (helpers: `labels`, `tapt`,
  `tap`, `shot`, `swipeup`), `capture.sh` (all screens), `song_shots.sh`, `chant_shots.sh`,
  `home_shots.sh`, `more_shots.sh`, `step6_shots.sh` (one screen or step each), `sheet.py` (contact sheet), `pairs.py` (before/after
  pairs). Run from Git Bash, for example
  `PHASE=after bash design/comparison/tools/home_shots.sh ta light step5`. They switch
  language and theme by editing the app's shared preferences through `run-as` (debug builds
  only), so stop the app first and expect a restart.
- `design/comparison/app-data-backup.tar` is the emulator's app data (databases and
  preferences) from before the redesign: 6 favorites, 2 categories, highlights, notes and links.
  Shots for every step used this same data. To restore:
  `adb exec-in run-as org.ayilavan.thiruppugazh tar -xf - -C /data/data/org.ayilavan.thiruppugazh < app-data-backup.tar`
  with the app stopped (or `adb push` the tar and extract it with `run-as`).
- The emulator data changed slightly since: the Discover card's "closed" flag was cleared so
  the card shows, and முத்தைத்தரு has a saved chanting position (3 of 8). Favorites are back
  to the original 6.
- Emulator: AVD `Medium_Phone_API_36`, tools under `%LOCALAPPDATA%\Android\Sdk`; launch it
  detached from PowerShell (`Start-Process`). In Git Bash use `MSYS_NO_PATHCONV=1` for device
  paths (the helpers set it).

## Lessons from this session

- Run `dart format` only on the files you changed. Running it over `lib/` and `test/`
  reformats about 40 unrelated files.
- Widget tests that pump a screen need `theme: lightTheme`; the new widgets read
  `AppColorExtension` and fail without it.
- Do not `pumpAndSettle` while chanting Auto is playing: the ring animates continuously. Pump a
  fixed 400 ms for a page turn instead.
- Create `AnimationController`s in `initState`, not as `late final` fields: a lazy field is first
  touched in `dispose` if the controller was never used.
- `PopupMenuButton` does not expose its tooltip to UI Automator; tap it by position or give its
  child a `Semantics` label (done for the pace button).
