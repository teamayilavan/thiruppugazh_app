# Changelog

Notable changes to this project. Format loosely follows [Keep a Changelog](https://keepachangelog.com/).

## [Unreleased]

### Changed
- **Redesign, step 1: calmer colours (v2 "Calm").** A lighter mint background with white cards, one deeper forest green for buttons and selections (white text on green buttons in light mode), soft green dividers instead of black lines, and a selected tab that is clearly marked. Dark mode moves to a deeper forest green with matching cards. A highlighted verse is now a soft yellow in light mode and a dim gold in dark mode, so the words stay readable. Every component colour is now set by the theme (no Material defaults). No data, setting or backup change.
- **Redesign, step 2: the song page.** A real app bar with Back and **Chanting mode** (the play button); the song title appears in the bar once you scroll past it. At the top of the page, a Tamil/English lyrics switch in the new pill style and the text-size buttons. The two floating buttons are gone: a bar at the bottom holds **Favorites**, **Add to Categories** and **Song Note** (a pencil, filled when the song has a note), so nothing covers the lyrics. The page is still one scroll; at the end are Add Link, Share Text, Share Link, Search on YouTube, Search in Google, Kaumaram and Mayuragiri. The Discover texts for chanting and lyrics language now point to the new places (English and Tamil). No data, setting or backup change.
- **Redesign, step 3: chanting mode.** The verse count ("3 of 8") sits beside the progress bar at the top, and the tune is in its own labelled box above the verse. Manual and Auto use the new pill switch. In Manual, **Previous verse** and **Next verse** are two wide labelled buttons; Next on the last verse completes the song. In Auto, one button shows the pace and opens the list (5 s to 1 min, as before), and a large Pause/Play button has a ring that fills over the verse's time. When the song is complete: a quiet check mark, the song name, **Start again** and **Done** (new string `chantDone`, English and Tamil). Swiping, the screen staying on, and your saved place, pace and tune setting are unchanged. No data, setting or backup change.
- **Redesign, step 4: Home.** The three floating buttons are gone. Under the title: the Discover card (until you close or use it), a search field that opens Search, then one row of three equal buttons, **Favorites**, **Random song** and the new **Recent**, then Today's song and the song list under an "All songs (1,340)" heading, in one card with soft dividers and a small heart on your favorite songs. **Recent** is a sheet with the songs you opened most recently, newest first; a song you stopped chanting part way shows "Chanting: 3 of 8" and a play button that carries on from that verse. It replaces the Continue card, which is removed. Once the picture scrolls away, a slim bar with the title and a search button stays at the top. New strings `homeRecent`, `allSongsCount`, `recentEmpty`; the Discover text for Continue now points to Recent (English and Tamil). No data, setting or backup change.
- **Redesign, step 5: More (formerly Settings).** The page is now titled **More**, like its tab, and is grouped into cards under small headings: Language, Appearance, Reading, Reminder, Your data, About. App language and lyrics language are pill switches on the page, and the theme is three cards with a small preview (Light, Dark, System), so there are no more dialogs. **Lyric text size** now also has a slider here, with a real lyric line as a live preview in your lyrics language. It's the same setting as the A− / A+ buttons on the song page. The reminder time shows in a small pill. Export and Import sit side by side with shorter labels. Discover features, Privacy Policy, Check for updates, Source code and the new **Credits** row are a list, and the credits moved to their own page. A quiet line says your data stays on your phone. New strings `sectionAppearance`, `sectionReading`, `sectionReminder`, `sectionYourData`, `sectionAbout`, `themeSystem`, `lyricTextSize`, `lyricSizePreviewTamil`, `lyricSizePreviewEnglish`, `dataStaysOnPhone`; `exportData` / `importData` shortened (English and Tamil). Every preference key is unchanged. No data, setting or backup change.

### Fixed
- **The favorite button on a song page shows the right state.** A song opened from a list or card that was loaded before you changed its favorite could show "Add to favorites" while it was already a favorite (the saved data was fine). The page now reads the current state when it opens.

## [1.8.0+10] — 2026-11-19

### Added
- **App version** shown quietly at the bottom of Settings ("Version 1.8.0 (10)"), so you can tell which version you have, for example when writing to support. Read from the installed app with the new `package_info_plus` dependency; no permission, no network. New string `appVersion` (English and Tamil).
- **Check for updates** (Settings, at the bottom). Opens the app's Google Play page after the usual "You are about to visit play.google.com" confirmation; the Play app shows an Update button when a newer version exists. The app itself still makes no network request and needs no new permission. Works in English and Tamil (new strings `checkForUpdates`, `couldNotOpenPlayStore`).
- **Discover features.** An opt-in page of short feature cards (chanting mode, Continue, Favorites, categories, highlights/notes/links, share into the app, the Today's song widget, the daily reminder, search, keep screen on, language and text size, backup, and the tablet reading pane on large screens). Cards for features that have a screen carry a **Try it** button; the rest explain how to use the feature. Reached from a new **Discover features** row in Settings, and from a small card on Home that opens nothing by itself and stays gone once closed or used. Works in English and Tamil, on phones and tablets (Try it stays inside the current tab, so the navigation rail remains). New device-side preference `discover_card_dismissed`; no database, schema or backup change.

### Fixed
- **Category names written only in Tamil are accepted.** Creating or renaming a category (and the new-category field in "Add to category") rejected any name without an English letter or digit, because the check only recognised ASCII. Any letter or digit in any script now counts.
- **The favorite heart stays right after you change a song's categories.** Saving categories on a favorited song used to empty the heart on screen (the song was still a favorite; reopening showed it again).
- **Recovering a damaged database no longer rolls your notes and highlights back.** If the song database had to be replaced and your data was rescued from the old file, the app then restored the automatic backup on top of it; an older snapshot overwrote newer notes and highlights. After a complete rescue the backup is no longer restored. A damaged database from before the Links feature also no longer leaves a 37 MB leftover file on the device.
- **Saving a link can no longer get stuck.** If saving a link (from the song page or from the share picker) failed, the Save button stayed disabled with no message; it now shows "Couldn't save the link. Please try again." (English and Tamil, new string `linkSaveFailed`). Opening a song from a link no longer misbehaves if the app is closing or the lookup fails.
- **A failed backup import no longer triggers a backup rewrite,** and two automatic backup writes can no longer overlap and clobber each other's temporary file.
- **Typing limits:** a song note is limited to 20,000 characters, a link to 2,048 and a link label to 200. Existing longer notes are kept untouched, and imports are not limited.
- **Links shared with a text type that includes a character set now arrive.** Some apps share as `text/plain; charset=utf-8`; the app only accepted the bare type, so those shares were silently dropped.
- **The Today's song widget no longer reads the database on the main thread,** so a slow disk or a locked file can't freeze the launcher or trigger an "app not responding".
- **Readable muted text on the light theme.** Unselected navigation icons and other muted text were a pale grey on pale green (about 1.7:1); they are now a dark green (about 4.9:1). The light and dark themes had their muted colours crossed over; fixed.
- **Fewer hard-coded bits.** "Tune not available", the new-category button's label and the category list's screen-reader text now follow the app language; delete buttons and the verse highlight use named theme colours. A saved link can no longer contain a user name or password (`https://youtube.com@evil.example`) or be longer than 2,048 characters.
- **Removed the unused `lib/generated/` folder.**
- **Backup files are checked more strictly.** An automatic backup that is too large or not a JSON object is ignored, a manual import that is not a JSON object reports a clear error instead of crashing, and a backup with an absurd number of category entries is refused. No format change.
- **Category errors no longer show raw error text.** A failure while creating, renaming or updating categories shows a plain message in your language; the details go to the log. New string `errorUpdatingCategory` (English and Tamil).

## [1.7.0+9] — 2026-11-12

### Added
- **Tablet and large-screen layout.** From 600 dp wide (tablets, and phones held sideways, where the bottom bar would use a fifth of the height) the bottom bar becomes a side navigation rail that stays clear of a camera cutout, and Home's hero image shrinks on short windows so songs stay in view. On the Songs tab, on tablets with room (about 840 dp wide, 600 dp on the short side), the song list sits on the left and the open song on the right, so reading never leaves the list; the current song is highlighted, and the Continue card, Today's song and the random button open into the same pane. Lists, settings and lyrics keep a comfortable reading width (720 dp) instead of stretching edge to edge, and the six-abodes grid shows three across. On tablets every tab keeps its own navigation, so a temple's songs, a category, Favorites, search and the Library all open songs in the same reading pane and the rail never disappears; the Back button and Esc step back inside the current tab. When the reader is wide enough, lyrics and word meanings sit side by side and scroll separately. Ctrl+F opens search for keyboard users. Phones are unchanged. No data, schema or backup changes.
- **Reading pane on tablets: starts where you left off, and moves between songs.** The pane opens with the song you read last time instead of an empty page (it is only shown; your Continue card and any saved chanting position are untouched). A small bar above the song has previous and next buttons, and the Left and Right arrow keys do the same unless you are typing in a search box. Songs follow each other in song-number order, whichever list you opened them from. Phones are unchanged.
- The song page's two floating buttons (favorite, add to category) now show a tooltip on hover, for mouse and stylus users.
- **Home-screen widget: today's song.** Add it from your launcher's widget picker (4x2, resizable). It shows the same song as the Home card, in your chosen language, and tapping it opens the song. It follows the day, works offline, and needs no new permission. See [`docs/widget.md`](docs/widget.md).
- **Tapping the daily reminder opens today's song,** whether the app was closed, in the background or open.
- **Search shows why a song matched.** A song found by its lyrics shows the matching line with the words in bold. Searches you open a result from are remembered (this device only, last 8, one tap to clear).
- **Keep the screen on while reading** (Settings, off by default). Chanting mode already did this.
- **The share picker offers the songs you read lately** before you type, so attaching a link to the song you just read is one tap.
- **Library:** a filter box appears once a list reaches 8 items, and the open song's row is highlighted on tablets. Empty Highlights, Notes and Links now say how they fill up.

### Fixed
- **Rotating a tablet no longer loses the open song.** Turning from landscape to portrait now keeps the song you were reading as a full page, and turning back moves it into the reading pane (it used to be squeezed into the list column).
- **A failed start-up of the song database is retried.** If opening the database failed once (a lock, a busy disk), every later query in that session failed too until the app was closed. The next request now tries again.
- **Temples and Temple songs no longer show raw error text.** A failure now shows a calm message with a Retry button.
- **Accessibility.** The Home random-song and search buttons and the search clear button had no label for screen readers; a full-screen "tap to dismiss the keyboard" area on search was announced as an unlabeled button. In dark theme, filled buttons, selected filter chips and the song page's action buttons had light text on mid green at 2.9:1 contrast; they use a darker green (`#2F7340`, 4.9:1). Empty-state text is darker.

### Testing
- Flutter's accessibility guidelines (tap-target size, labelled controls, text contrast) now run over every tab, the reading pane, search, the Library with data and chanting mode, in light and dark themes. The count is now over 320 tests. New tests for the app shell at phone and tablet sizes in both orientations (navigation, reading pane, previous/next, arrow keys, back button, rotation), a layout overflow sweep over every tab in English and Tamil, the song page's two-column layout, and the database retry. The auto-backup debounce test no longer depends on timing. CI now also builds a debug APK.

## [1.6.0+8] — 2026-10-24

### Added
- **Links.** Attach web links (a kirtan video, a discourse, a post) to any song. A **Add Link** button sits beside Note on the song detail screen; a song's links are listed inline just above the buttons, and tapping one opens it in the browser or the app that handles it. A new **Links** tab in My Library lists them all, grouped by song. Links store only the URL and an optional label, so everything works offline, and only `http`/`https` URLs are accepted.
- **Share into the app.** Share a link from YouTube, Instagram, a browser or any app and choose Thiruppugazh: the app asks which song it belongs to (with search) and saves it. Works whether the app is closed or already open. After you pick the song, a short toast confirms it ("Link added to <song>") and you are taken straight back to the app you shared from, so sharing never pulls you out of what you were doing. Implemented as a small native Android share target in `MainActivity` — no new plugin.
- Links are part of Export/Import and Auto Backup. Older backups without links still import, re-importing never duplicates a link, and a backup entry with a non-http(s) URL is skipped.
- DB v6: new `links` table (additive; see [`docs/database.md`](docs/database.md)).
- **Self-repairing links table:** the database now re-creates the `links` table on every open if it is ever missing, so a failed update step can never leave backups or song pages broken.
- **Chanting mode** (the figure-meditating icon beside "Lyrics" on a song). A distraction-free view: one verse at a time in large text, the tune pattern as a cue (can be hidden), the screen kept awake, and the existing font-size and lyrics-language settings. Move by hand (swipe or the next/previous buttons) or switch to **Auto**, which advances at a pace you choose (10 to 60 seconds per verse) with play/pause and a "song complete" end state. Verses are grouped by the tune pattern length, exactly as on the song page.
- **Continue where you left off** card on Home: the last song you opened and, if you were chanting it, the verse you were on. Stored on the device in preferences only (no database change).
- **Favorites shortcut**: a heart button on Home opens your Favorites list directly.
- Maintenance: removed an unused, discontinued build dependency (`intl_utils`), and moved the Settings radio-button dialogs to Flutter's current `RadioGroup` API (no visible change).
- **Opening a saved link asks first**, naming the site ("You are about to visit youtu.be. Continue?"), the same prompt the app already shows for its other external links.
- **Tamil for backup and import.** The Export/Import screens, confirmations and messages, and the last-automatic-backup line, were English-only; they are now in Tamil too. Other leftover English messages (song page, Home, Settings) moved to the language files.
- The **GitHub link in Settings** now asks first, naming the site, like every other external link.
- Safer, lighter backups: the automatic backup snapshot is written to a temporary file and then swapped in, so an interruption can't corrupt it; building a backup reads only favorite ids instead of every favorite's full text; and old export files are cleared from the cache folder (at startup and before each export). Home no longer decodes the full 2048 px hero image, and error messages no longer show technical details.
- **Privacy policy rewritten** (Tamil and English) to match what the app actually does: data kept on the device, Android Auto Backup and Export/Import, the notification permission, sharing into and out of the app, and the websites it can open after you confirm.
- **The daily reminder follows your time zone.** It used to repeat at a fixed UTC time, so outside India it could drift an hour when daylight saving started or ended. It now keeps the same local time (new small dependency `flutter_timezone`, offline, no new permission).
- **Library lists stay up to date.** Highlights, Notes and Links refresh when data changes elsewhere, and after a backup is restored at startup (they used to keep what they loaded first).
- **Search matches `%` and `_` literally** instead of treating them as wildcards.
- **Smaller and lighter:** the Home picture is now a 200 KB WebP instead of a 5.4 MB PNG (the app is about 5 MB smaller, and Home no longer decodes a 2048 px bitmap).
- **Readability:** text on outlined and text buttons (Export Data, View source, dialog buttons), the privacy-policy headings and the word-meaning phrases use the darker theme text colours instead of the faint accent green, in light and dark themes.
- The exit dialog now closes the app the normal way instead of killing the process. Text shared into the app is limited to 8 KB.
- **Android only, and about 4.4 MB smaller.** Removed the unused Windows, Linux and macOS project folders and the desktop start-up code, and the end-of-life `sqlite3_flutter_libs` package (it only added an unused copy of SQLite for three CPU types to the app). `sqflite_common_ffi` is now a dev-only dependency: it exists to run the database tests on the development computer (`flutter test` has no Android SQLite). The release APK went from 66.1 MB to 61.7 MB. The `ios/` folder is kept.
- Dependencies: updated `share_plus` 13, `file_picker` 13, `app_links` 7 and `flutter_lints` 6 (with the matching code changes); removed the unused `dynamic_color` and `cupertino_icons`; dropped the unneeded Jetifier build setting. The app's own backup export now uses the current share API.
- Maintenance (no visible change): the song page's web-lookup buttons and its info, meanings and word-separated-lyrics sections moved into their own files; temple lists go through the repository; unused constants and the unused `app_strings.dart` removed; importing a backup rewrites the automatic backup once instead of once per row; the logger does no work in release builds.
- CI now also runs on `next`, and the analyzer check is strict.
- **Safer database recovery.** If the song database file is ever found unusable, the app now sets it aside and copies your notes, highlights, categories, links and favorites into the fresh database, instead of discarding the file. The automatic backup can also restore again after such a recovery.
- **Sturdier import.** A backup with a damaged note, highlight or category no longer fails the whole import: that row is skipped and counted. Oversized backup files and absurdly long lists are refused, category names follow the same length rule as in the app, and the automatic restore uses the same checks as the manual import.
- **Fixes opening a very old (1.0.0) database.** An install that updated straight from 1.0.0 to this version would have failed to open its song database ("no such column: is_favorite") and shown every screen empty. The upgrade now completes the old schema first. Upgrade tests now cover v1 through v5.
- The Home "random song" button picks without sorting the whole song table.
- Maintenance (no visible change): the database file is split into `database_helper.dart`, `database_schema.dart` (tables and migrations) and `search_text.dart` (search text rules); the four "open on the web" buttons on a song share one checked code path; the temple song list goes through the repository; the unused `error_handler.dart` is removed; the deep-link listener is cancelled when the screen closes.
- Upgrade tests now run against the real bundled databases from earlier versions (v2 to v5), checking that notes, highlights, categories and favorites survive. Patch/minor updates to nine packages (share_plus, shared_preferences, path_provider, url_launcher, flutter_local_notifications, timezone, provider and related).
- **Chanting mode pace** now offers 5, 10, 15, 20, 25 and 30 seconds, and 1 minute. The chanting icon is a simple play button, and the Home heart is an outline.
- **Song page buttons** are now an even two-column grid of equal-height tiles (icon above a two-line label) instead of a mix of rows that wrapped and crowded; extra space at the bottom keeps the floating buttons from covering the last row.
- **Theme fix:** the app's green is now defined for the secondary colours too, so segmented buttons, chips (including the search filters) and tonal buttons are green instead of Material's default teal, in light and dark.
- The "no songs in this list" message is now translated.
- **Smarter search.** Results are now ranked: a song number finds that song first, then title matches, then opening-line matches, then the rest of the text. Spelling is forgiving in both scripts: casual English spellings and missing spaces now match (e.g. `muthaitharu`, `thirupugazh`, `dh`/`th`, `zh`/`l`, doubled letters), and Tamil letters that are easy to confuse (ன/ண/ந, ர/ற, ல/ள/ழ) match each other. Typing several words matches them in any order. On the bundled songs, typing a title or opening words with casual spelling or no spaces went from finding the song about 10% of the time to about 100%.

## [1.5.0+7] — 2026-09-30

Everything below landed after `1.4.0+6`.

### Added
- **Automated backup via Android Auto Backup**, on top of the existing manual Export/Import: favorites, categories, notes, highlights, and settings are now silently snapshotted on-device (debounced ~5s after any change, plus a catch-up write if the last one is over a day old) and handed to Android's own Auto Backup system — the user's own Google account, no server, no new permission prompt. On a reinstall or new device signed into the same account, it's restored automatically, once, before the app even finishes its first launch. A quiet "Last automatic backup: …" line was added to Settings for visibility. See [`docs/automated-backup-plan.md`](docs/automated-backup-plan.md).
- **Hardened the existing manual Export/Import** alongside the above, since both now share the same code path: import is transactional (an interrupted or invalid import no longer leaves the database half-written), a backup file with an unsupported format version is rejected with a clear message instead of silently mis-imported, a favorite/category/note/highlight referencing a song no longer present is skipped and counted instead of aborting the whole import, and the import confirmation dialog now shows the real contents of the picked file (counts, export date) instead of a generic message.
- **Daily reminder notification** — opt-in "Daily Reminder" toggle in Settings schedules a single recurring local notification at a devotee-chosen time (default 8:00 AM). Fully offline (`flutter_local_notifications`); denying the OS permission leaves the toggle off with an explanation.
- **Today's Song card** on the Home screen — a deterministic, date-seeded pick shown below the title; the same song for everyone for the whole calendar day.
- **Arupadai Veedu grid** at the top of the Temples screen — a fixed 2×3 grid of the six Arupadai Veedu abodes, with song counts, as quick shortcuts into each abode's song list.
- **Add-to-category dialog is now a modal bottom sheet** instead of a cramped centered `AlertDialog`, with a proper scrollable list and a pinned Cancel/Save footer — noticeably better once the keyboard opens for the inline new-category field.
- **A real vel icon for the daily reminder notification**, replacing a placeholder cropped from the launcher emblem that read as a raindrop rather than a vel. Ships as two tiers: a bold simplified version for the small mdpi/hdpi/xhdpi status-bar sizes (the full detail turns to illegible gray mush that small) and the full detailed artwork for xxhdpi/xxxhdpi.

### Fixed
- **Songs 1328 and 1338 showed their lyrics under "சந்தம்" (tune)** (DB v5). Upgraded installs are corrected in place by a data-only migration (`assets/song_fixes_v5.json`) that never touches favorites, notes, highlights or categories; fresh installs get the corrected rows from the rebuilt bundled database.
- **Songs 1–6 (including கைத்தல நிறைகனி and முத்தைத்தரு) were missing for everyone who installed since 1.2.0.** They were dropped when the bundled database was rebuilt from a source folder that started at song 7. Restored for fresh installs and, via the same v5 migration, for existing installs (never overwriting a song a user already has).
- **A corrupted or partially-copied bundled database silently showed every screen empty, with no error and no recovery**, on fresh installs and reinstalls alike (root-caused from a real user report on a Redmi 10/MIUI device). Three related issues, each independently verified live on-device: the first-run asset copy wasn't checked for actual usability before being trusted; an *existing* file at the DB path was assumed valid without the same check, so a bad file left over from any past failure was never self-corrected; and the v3/v4 migrations' `ALTER TABLE ADD COLUMN` calls were unguarded, so a "duplicate column name" exception from an unexpected DB state would poison the app's single cached database connection outside any try/catch. See [`docs/crash-reporting-decision.md`](docs/crash-reporting-decision.md) for the full incident writeup (also covers a still-open recommendation to add Crashlytics so incidents like this surface automatically next time, not decided yet).
- **Casual "Tanglish" spelling didn't match temple search** — e.g. searching "thiruchendur" (Temple filter) returned nothing, because the stored transliteration is the formal scholarly form ("thiruchchendhUr"). Added an additive, query-time-only normalization (both the query and the stored name run through the same substring rules) — no schema change.
- Filled checkbox (matching existing-category rows) instead of a close/✕ button for a pending new category in the add-to-category sheet.
- Reminder time row's left alignment under the toggle above it (was a guessed fixed padding that didn't quite line up).
- Daily reminder toggle's label simplified — dropped the offline-explanation subtitle, since the local/offline nature doesn't need spelling out on the toggle itself.

### Known issues
- See [`docs/database.md`](docs/database.md) → Known Data Issues for remaining incomplete records (missing word meanings / English data on a few newer songs).

## [1.4.0+6] — 2026-09-02 (shipped to Play Store)

Everything below landed after `1.3.0+5`.

### Added
- **Word-separated (padham) lyrics section** on the song detail screen, sourced from mayuragiri.com and shown after the lyrics and before the meaning, grouped into the same stanzas as the main lyrics; hidden for songs where no data was scraped. DB v4 adds the `mayuragiri_*` columns; a Mayuragiri credit block was added to Settings.

### Fixed
- Digital Asset Links now include the Play app-signing certificate, so App Link verification for `thiruppugazh.ayilavan.org` passes on Play-signed installs.

## [1.3.0+5] — 2026-08-25

Everything below landed after `1.2.0+4` (the last version bump, part of the Android 16 target SDK compliance fix).

### Added
- **Random song button** on the Home screen — a small shuffle FAB, stacked above the search FAB, opens a uniformly random song queried across the entire database (not just whatever page is currently loaded).
- **Inline category creation** in the "Add to categories" dialog — type a new category name and add it right there instead of needing to leave the dialog and use the Categories screen first. Staged locally until Save, consistent with how existing category checkboxes already behave.
- **Fallback web app** (`web_app/`) — a static site generator producing one page per song plus an index, hosted at `https://thiruppugazh.ayilavan.org`, so a shared song link shows real content (and a "get the app" prompt) instead of a dead end for people without the app installed. See [`docs/web-app.md`](docs/web-app.md).
- **Lyrics font size adjustment** — A-/A+ buttons next to the "Lyrics" header on the song detail screen step through 5 sizes (14–26sp), persisted via a new `LyricsFontSizeProvider`.
- **GitHub repo link** on the Settings screen — a "View Source Code on GitHub" button opening the project's repo in the external browser.

### Fixed
- **Android deep links were never registered.** The Dart-side handler (`MainWrapper._handleDeepLink`, via `app_links`) fully parsed both `thiruppugazh://song/{id}` and `https://thiruppugazh.ayilavan.org/song/{id}`, and the share feature generated the latter — but `AndroidManifest.xml` had no `<intent-filter>` for either scheme on `MainActivity`, so tapping a shared link never actually launched the app on Android. iOS was already correctly configured via the Associated Domains entitlement.
- **The deep link domain didn't resolve at all.** `thiruppugazh.ayilavan.org` had no DNS record — separate from the manifest bug above, and now resolved by the new web app (once hosted; see `docs/web-app.md`). Not to be confused with `thiruppugazhapp.ayilavan.org`, the existing marketing/banner site, which is unrelated to this repo.
- **`assets/thiruppugazh.db` had a missing `proguard-rules.pro`** referenced by `android/app/build.gradle.kts` — AGP 8 silently tolerated the missing file; upgrading to AGP 9 (below) failed the build on it until the (empty, as originally intended) file was added.
- **`ndkVersion` mismatch** — pinned to `27.0.12077973` while every installed Flutter plugin requested `28.2.13676358`; AGP 8 didn't surface this as a problem, AGP 9 does.
- **Netlify build for the web app failed** — `runtime.txt` used a Heroku-style `python-3.12.0` prefix, but mise (Netlify's toolchain manager) reads the whole line as the version identifier, so it looked for a nonexistent `python-build` definition. Corrected to the bare version format.

### Changed
- **Upgraded AGP `8.13.0` → `9.3.0`**, Gradle `8.13` → `9.7.0`, Kotlin `2.1.0` → `2.2.20`, and enabled `android.r8.optimizedResourceShrinking` — addresses two Play Console performance recommendations (bitmap downsampling was traced to an obfuscated third-party dependency, not app code, and left as-is; resource shrinking and the AGP version were actionable). Deliberately kept the legacy Kotlin-plugin DSL (`android.builtInKotlin=false`) rather than fully migrating to AGP 9's built-in Kotlin support, since several plugins haven't migrated yet — see the addendum in [`docs/android-16-target-sdk-upgrade.md`](docs/android-16-target-sdk-upgrade.md).
- Added AGPL-3.0 license, a CI workflow (`flutter analyze` + `flutter test` on every push/PR to `main`), and a contributing guide.

### Known issues
- **Song 1328** (`ஏறுமயிலேறி`) has a source data anomaly — its `tune` field contains the full lyrics/meaning text, and its actual lyrics are empty. Present in `assets/thiruppugazh.db` itself, so it shows the same way in both the app and the new web app. Not yet fixed — see [`docs/database.md`](docs/database.md) → Known Data Issues.

## [1.2.0+4] — 2026-08-19 (approx.)
- Target Android 16 (API level 36) for Play Store compliance.

## [1.2.0] and earlier
Not retroactively documented here — see git history for changes prior to this changelog's introduction.
