# v2 "Calm" redesign: handoff

**Closed, 23 December 2026:** 1.9.0 has soaked; `main` was brought level with `next` and `v1.9.0`
tagged on `7e1bc3b`, both on GitHub. Kept for the decisions and the open wording points. For current
work see [`session-2026-12-25.md`](session-2026-12-25.md).

Last updated 2026-12-04, end of session 4: **1.9.0+11 was submitted to Google Play on
2026-12-04** from `next` (merge `d5e8633`). The redesign is finished; the `redesign` branch is
deleted (its commits live on in `next`).

## Where things stand (start here)

- **Session 4 (2026-12-04):** the owner checked the session 3 build on a phone ("all is fine"),
  then handed back the wording review (12 Tamil changes, applied in `f818fc2`, with the same
  highlights word in Discover and the privacy policy). Also fixed: the reminder time zone
  (Asia/Calcutta fell back to UTC; full tz database now), lists reload after an import, and
  Home's search box focuses the field (`8f026be`). Version `1.9.0+11`.
- Verified: analyze clean, 433 tests pass, upgrade matrix v1 to v5 with user data passes, the
  changed Tamil screens checked on the emulator, and the **signed release APK smoke-tested**
  (search, song, chanting, temples, categories, library, import of a real backup, reminder
  scheduled at local 08:00, version 1.9.0 (11)). The emulator is back on the debug build with
  its data restored (`design/comparison/app-data-backup-2026-12-04.tar`).
- **Next:** let 1.9.0 soak on the store. When the owner says it is good, merge `next` into
  `main` (it then equals the store again) and tag `v1.9.0`. **Done 23 December 2026.**
- Advised but not confirmed: an internal-testing update over a real 1.8.0 install (the one path
  not tested here), and a check of the Contact page's YouTube and X links.
- On update, Recent keeps the newest 6 songs (was 10); the oldest 4 and their chant positions
  drop. No other user data is touched (no schema change, dbVersion still 6).
- `next` still carries the 9 `scriptures/` commits (a copy lives in the multimedia repo);
  removing `scriptures/` from the app repo is a separate, later decision.
- Open wording points not taken in session 4 (sentence case, plainer errors, System = கணினி,
  Contact title, English-only notification channel name) stay in `docs/wording-review.*`.
  On More, the Appearance heading and the Theme row now both read தோற்றம் in Tamil.

## What this is

A complete visual redesign of the app that keeps every existing feature. It ships as one
release, **1.9.0**, the last release in the current format. The design reference is the
"v2 Calm" direction in `design/Thiruppugazh-design-handoff/` (open
`designs/Thiruppugazh-v2.html` in a browser; tokens and per-screen notes are in
`README-HANDOFF.md` and `source/versions/v2/`). The mockup is a guide, not a spec: it predates
1.8.0, and the owner changed several screens (decisions below).

- `next` still carries 9 `scriptures/` commits that now live in the multimedia repo. Decide how
  `redesign` reaches the store before release: the release flow is `next` → `main`, so either
  merge `redesign` into `next` (and keep or drop the scriptures there) or reset `next` to
  `redesign`. **Ask the owner.**

## Working rules for this redesign (owner's, binding)

1. **Hard stop before every screen.** Describe the exact design of the next screen (an ASCII
   sketch works well), list what changes, what stays, new strings and data impact, and wait
   for the owner's yes. A yes covers only that screen. Changes the owner asks for mid-way, in
   specific words, are a go-ahead for exactly those changes.
2. One step = one screen (or one small group), its own commit(s), after `flutter analyze`
   (clean), `flutter test` (all pass) and an emulator check. Commit when the owner says so; this
   session the owner said "commit" at the end of almost every step.
3. **Screenshots only when asked.** Late in this session the owner said "no screenshots and
   others" for small changes: build, install, reload on the emulator, and check with UI
   Automator labels (`tools/ui.sh`) instead.
4. Before/after comparisons stay **local only** (see "Tools"). Never commit them.
5. Every new or changed user-visible string goes in both ARB files. The owner reviews all
   Tamil and English wording by hand before release, from `docs/wording-review.*`.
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
| 7 Tablet | `1f0c8cf` | Reading pane: one bar via `SongDetailScreen.readerNavigation`; TalkBack can press Discover "Try it" |
| 8 Review files | `3352f3c`, `06acf2f` | `docs/wording-review.md` and `.csv`: every string, by screen, with suggestions and a Decision column |
| Home | `601fdac` | Today's song above the three buttons; Recent keeps 6 (was 10); new Add to categories sheet |
| Dialogs | `9c121d4` | One confirmation dialog (`showConfirmDialog`); note editor is a sheet; Add link names the song; category dialogs |
| Export | `8aa58c1` | Export → Save to a file (Android "Save to" screen) or Send with another app; no false "Export successful" |
| More | `3e3085b` | Contact page; About reordered; centred trust line; Credits dividers and a devotees credit |
| Lists | `c655335` | Favorite heart in temple, category and search lists; marker and pencil empty-state icons |
| More | `ef44b70` | Keep screen on row: switch level with its title, hint below |
| Colours | `8203698` | Original green palette on the v2 layout (contrast-tuned); selected pill filled with the accent |
| Test | `09fc1a5` | Home heart test scoped to list rows (it failed on days Today's song showed the same title) |
| Titles | `6ad64c1` | Favorites list and Privacy Policy titles follow the app language |
| Layers | `78b071e` | Sheets, dialogs and menus in the page colour, apart from cards; outlined menu; filled text boxes; Recent rows in a card |

Every step: analyze clean, tests passing, checked on the emulator (details per step in
`CHANGELOG.md` `[Unreleased]`). A signed release APK was built once (session 3, for the
owner's phone) but not smoke-tested on the emulator: the emulator holds the debug build,
whose key differs, and replacing it would wipe its test data.

## Decisions made with the owner

- **Theme (changed 2026-12-03):** the v2 layout with the app's **original colours** (1.8 and
  earlier): light `#D8EFD3` page, `#B3D8A8` cards, `#196519` accent; dark `#1F4529` page,
  `#255F38` cards, `#A3DDA3` accent. A few shades are tuned so all text reaches 4.5:1; the
  table and reasons are in `docs/color-guide.md`. (The v2 palette from step 1 is replaced.)
  Delete buttons in dialogs use `AppColors.destructiveFill` `#C62828` (white label readable).
- **Pill switches:** the selected option is filled with the accent (deep green with light text
  in light mode, light green with dark text in dark mode), for every `PillToggle`.
- **Layers:** sheets, dialogs and popup menus use the page colour; the lists inside them and
  behind them stay card green. Menus are outlined with a shadow; dialog and sheet titles are
  semibold; text boxes (all of them, set in the theme) are filled card green.
- **Song page:** one scroll (no tabs). App bar: Back and **Chanting mode** only, with the play
  icon. Top of the page: the v2 pill lyrics switch and A− / A+. Bottom bar: **Favorites**,
  **Add to Categories**, **Song Note**, icon above label. Tiles at the end: Add Link (full
  width), Share Text / Share Link, YouTube / Google, Kaumaram / Mayuragiri.
- **Chanting:** count beside the progress bar, tune in a labelled tonal box, Manual / Auto pill,
  wide labelled Previous / Next, pace as one button with a menu (all paces kept), ring on Pause,
  complete screen with Start again / Done.
- **Home:** hero, title, Discover card (until closed or used), search field, **Today's song**,
  then one row of **Favorites · Random song · Recent**, then "All songs (N)" with a heart on
  favorites. The Continue card is gone; resuming chanting lives in the Recent sheet.
- **Recent** remembers the last **6** songs (owner: 10 didn't fit the sheet). A longer list saved
  by an older version loads as its newest six; chant positions of dropped songs go too.
- **Add to categories sheet:** your categories in one card, box on the right, song named under
  the heading, an in-place "New category" row, one full-width **Save** (owner: keep the Save
  button; nothing stored before it). Favorites stays out (the heart does it).
- **Dialogs:** one style. Cancel left, the action right, filled and named for what it does
  (Exit, Delete, Open, Import; never "Yes"). Two "Open link" copies merged into `confirmOpenSite`.
- **Song note:** a sheet that closes only with ✕ or Back (a stray tap no longer loses a note).
- **Export:** a choice sheet. **Save to a file** writes through Android's "Save to" screen
  (`FilePicker.saveFile`, no permission) and says "Backup saved" only when written; **Send with
  another app** is the share sheet with no success message (Android cannot report whether the
  receiving app saved it; that was the "Export successful after cancel" bug).
- **More:** title **More**. Sections Language, Appearance, Reading, Reminder, Your data, About.
  About order (owner): **Discover features, Credits, Contact, Privacy Policy, Check for
  updates, Source code**. Under it, centred: "Your data stays on your device." (owner dropped
  "No ads, no tracking") and the version. Keep screen on: icon, title and switch on one line,
  hint below. The class is still `SettingsScreen`.
- **Contact page:** email (tap opens the mail app via `mailto:`, the owner's approved exception
  to "http(s) only"; copy button), website ayilavan.org, Follow us: Threads, Instagram, Facebook
  (`profile.php?id=61576495169699`, given by the owner), YouTube, X, all @teamayilavan. Each
  page asks first, naming the site. Credits no longer repeats the email.
- **Credits:** soft dividers; last credit "Muruga devotees worldwide" / "For their devotion,
  prayers and support" (the second line is Claude's wording, in the review).
- **Temples:** keep the 2×3 abode grid; names end in … when too long; "All temples (N)".
- **Categories:** Favorites first; "Your categories"; with none, an empty message and a Create
  button (no floating button); otherwise an extended **New category** button.
- **Song lists** (temple, category, Search): a small heart on favorites, kept current by
  `FavoriteIds`; none in the Favorites list itself.
- **Library:** `PillToggle` with `weighted` widths so Tamil fits; highlights grouped by song.
  Empty states: a marker for Highlights (`border_color_outlined`; Flutter has no highlighter
  icon), a pencil for Notes, the link icon for Links.
- **Search:** field in the app bar, one sideways chip row, "N results".
- **Tablet:** the reading pane's song page carries the pane bar itself (`ReaderNavigation`).
- The 90% fixed text scale stays. No custom fonts are bundled.

## Still to do

8. **Wording review** (owner): see "Where things stand". Points already flagged in the files:
   "Settings" → "More" in four Discover texts; `discoverContinueTitle` → "Recent songs"; Tamil
   for "System" (கணினி); three Tamil words for highlights (pick one, also in the privacy
   policy); "Daily notification" vs "Daily reminder"; sentence case for old Title Case labels;
   plainer error messages; English-only notification channel name (the privacy page title
   is done, `6ad64c1`);
   Contact title in Tamil (தொடர்பிற்கு → தொடர்பு?); 32 unused strings to remove.
9. **Release:** bump to `1.9.0+11`, move `[Unreleased]` in `CHANGELOG.md` under it, build and
   smoke-test the signed release APK (shrinking and lint only run there), upgrade test from
   every earlier DB version with user data (none of this changed the schema, but the rule
   stands), decide how `redesign` reaches `next`/`main` (above), tag `v1.9.0`.

Smaller open points:
- **YouTube and X links** on the Contact page come from ayilavan.org but could not be opened by
  automated checks; ask the owner to confirm both open their accounts.
- **Not checked on the emulator this session:** the Tamil look of the dialogs, the Export and
  Contact pages and the new Reading row; the delete and import dialogs (covered by tests); the
  share path of Export. Do a Tamil light/dark pass of these before release.
- Discover "Try it" for Daily reminder, Keep the screen on, Language and Backup opens More at the
  top; scrolling to the setting would be nicer (not asked for).
- `FilledButton.tonal` draws in full accent green; the owner may want it soft green (one line in
  `_buildTheme`).
- **Not checked on screen in session 3:** the rename dialog and Recent sheet in light mode, the
  Add link and Export sheets in either mode (same theme surfaces as the ones checked).
- The privacy policy's sections 3 (b) and 5 and its date (2 December 2026) changed this
  session; the owner should read them in both languages.

## Checks done in session 2

- TalkBack-style pass of every redesigned phone screen in English and Tamil (step 7): no
  unnamed tappables, nothing under 48 dp except selectable lyric text.
- All eight Discover "Try it" buttons open the right screen; TalkBack can now press them.
- Export: Save to a file → Android Save screen in Downloads; Back = no message; Save = "Backup
  saved" and the file in `/sdcard/Download`; Import found it, showed the counts, and finished.
- Contact: email opened Gmail; Instagram asked first, then opened Chrome.
- Hearts: a favorite shows its heart in a temple's list; Reading row reads as one switch.

## Tools (local only, `design/comparison/`, excluded through `.git/info/exclude`)

- `before/` (116 shots of 1.8.0), `after/` per step, `compare/step*/` pairs.
- `tools/ui.sh` helpers: `labels`, `tapt` (exact text; note it can hit a title that contains the
  same word, so tap by position when a dialog's button shares a word with its title), `tap`,
  `shot`, `swipeup`, `dump`, `back`. Per-step scripts: `home_shots.sh`, `more_shots.sh`,
  `step6_shots.sh`, `tablet_shots.sh`, `discover_tryit.sh`, `a11y_pass.sh` + `a11y_check.py`.
- **Wording review generators:** `tools/wording_strings.py` then `tools/wording_review.py`:
  ```
  python design/comparison/tools/wording_strings.py . strings.json
  python design/comparison/tools/wording_review.py strings.json .
  ```
  The first compares the ARB files with `main` and finds where each key is used; the second
  writes `docs/wording-review.md` and `.csv` (suggestions live in its `S` dict, the text outside
  the ARB files in `ext`; update both as decisions are applied).
- `app-data-backup.tar`: the emulator's app data from before the redesign (6 favorites, 2
  categories, highlights, notes, links). The emulator now also has a third category, a saved
  chanting position and an imported backup's data (import does not duplicate).
- Emulator: AVD `Medium_Phone_API_36`, tools under `%LOCALAPPDATA%\Android\Sdk`; launch it
  detached from PowerShell (`Start-Process`). In Git Bash use `MSYS_NO_PATHCONV=1` for device
  paths. After installing a new APK, wait about 10 s before tapping a tab, or the tap is lost.

## Lessons from this session

Session 3:
- Today's song depends on the date, so a test that finds a song title anywhere on Home can
  match twice on some days. Scope finders to the list rows (`find.widgetWithText(ListTile, …)`).
- A release APK will not install over the emulator's debug build (different keys). Smoke-testing
  it there means uninstalling first, which wipes the emulator's test data: ask first.
- Screenshots right after a tap can show the previous screen; wait 2 to 3 s, and confirm the
  screen with `labels` before tapping by position.

Session 2:

- Run `dart format` only on the files you changed.
- Widget tests that pump a screen need `theme: lightTheme`; the new widgets read
  `AppColorExtension` and fail without it.
- In the Bash tool, a heredoc passes `\\` to Python as `\`: escaped quotes and `\n` break.
  Write edit scripts to the scratchpad and run them, for any text with backslashes or Dart
  strings with apostrophes (`Team Ayilavan\'s`).
- When cutting Dart blocks by indentation, match the closing line with its leading newline
  (`"\n                ),\n"`): a deeper `),` contains the shallower one as a substring.
- `share_plus` on Android returns `success` as soon as an app is picked; it cannot tell whether
  that app saved anything. Use `FilePicker.saveFile` when the result matters.
- `Semantics(excludeSemantics: true)` drops the child's tap action; pass `onTap` to it too.
- Do not `pumpAndSettle` while chanting Auto is playing; pump a fixed 400 ms instead.
- Create `AnimationController`s in `initState`, not as `late final` fields.
- `PopupMenuButton` does not expose its tooltip to UI Automator; tap by position or label the
  child with `Semantics`.
- Social sites (Facebook, YouTube, X) block automated fetches; Threads and Instagram can be
  read. Confirm social links with the owner.
