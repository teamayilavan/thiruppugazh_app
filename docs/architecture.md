# Application Architecture & Navigation

The application follows a standard Flutter navigation pattern using a `BottomNavigationBar` within a `Scaffold` controlled by `MainWrapper`. It also supports deep linking for direct access to song details.

## Screen Hierarchy

### Main Wrapper (`MainWrapper`)
The root widget for the authenticated/main flow. It manages the bottom navigation state and switches between the following tabs:

1.  **Home (`HomeScreen`)** (v2 Calm redesign, 1.9)
    -   Top to bottom: the picture (`HomePicture`: six in `assets/images/home/`, the next one each time the app starts; a `SliverAppBar`; once it scrolls away a slim bar with the title and a search button stays pinned), the title, `DiscoverCard`, a search field that opens `SearchScreen`, `TodayCard` (today's prayer, shown as its first two words and an ellipsis with a meditation icon, and today's song), two rows of two equal buttons, icon beside label (**Favorites**, **Temples**; **Random song**, **Recent**), then "All songs (N)" (`SongListProvider.totalCount`) and the paginated song list in one grouped card. Pull-to-refresh. No floating buttons.
    -   **Today's Song card**: a deterministic, date-seeded pick — the same song for every install for the whole calendar day, changing at the next local date, also when the app was left open past midnight.
    -   **Random song** opens a uniformly random song chosen DB-wide (`DatabaseHelper.getRandomSong()`), not just from whatever page happens to be loaded.
    -   **Recent** opens a bottom sheet of `ReadingStateProvider.recentSongIds` (up to 6, newest first). A song with a saved chanting position (`chantIndexFor`) shows "Chanting: 3 of 8" and a play button that opens `ChantingScreen` at that verse. This replaced the Continue card (removed in 1.9).
    -   **Favorite hearts**: the list shows a small heart on favorite songs. Home keeps a set of favorite ids from `SongRepository.getFavoriteSongs()` and reloads it whenever the repository notifies, because the paginated `Song` objects are not refreshed when a favorite changes.
    -   **Navigation**: Tapping a song navigates to `SongDetailScreen`.

2.  **Learn (`LearnScreen`)** (version 2)
    -   A **Practice** card (today's plan and Start, or done, with **Practise more**), then cards: **Songs I'm learning** (`LearningSongsScreen`: progress and options per song, **Add a song** through `ChooseSongScreen`), **Prayers** (`PrayersScreen`), **Quick round** (`PlayScreen`) and **Learning path** (`LearningPathScreen`, with a ring of how much is by heart once begun). The cards are flat `RaisedRow`s.
    -   A small settings button opens a sheet: new verses in the daily review (on or off, 1 to 4 a day) and the practice reminder.
    -   **Start** pushes `LearningSessionScreen` over the whole window (root navigator); only one session can be open. A new verse is read, recited from first letters, then recalled from the previous verse's last line; a due verse starts at recall. Ratings are Again, Hard and Got it. Once every verse is steady, the whole song is recited; that is what makes a song **by heart**.
    -   **Practice on demand** (`practice_sheet.dart`): any song and any of its verses, as often as wanted, from the song page, Songs I'm learning or the path. It never pushes a verse's next review later (`docs/practice-plan.md`).

3.  **Categories (`CategoriesScreen`)**
    -   Displays system (Favorites) and user-defined categories.
    -   **Navigation**: Tapping a category navigates to `SongListScreen` filtered by that category.

4.  **Library (`HighlightsNotesScreen`)**
    -   Aggregates user-generated content: Highlights and Notes.
    -   **Navigation**: Tapping an item navigates to the respective `SongDetailScreen`.

5.  **More (`SettingsScreen`, titled "More" since 1.9)**
    -   Sections (`SectionLabel` + `CardGroup`): Language (app and lyrics language, `PillToggle`), Appearance (theme cards Light / Dark / System, lyric text size slider over the five steps, then **Show the peacock**, a switch with no leading icon), Reading (Keep the screen on: icon, title and switch on one line, the hint below, one `MergeSemantics` switch), Reminder, Your data, About.
    -   **Daily Reminder**: opt-in toggle + time picker scheduling a single recurring local notification (`ReminderNotificationService`, `flutter_local_notifications`) — fully offline, no server. Denying the OS permission leaves the toggle off with an explanation.
    -   **Your data**: Export and Import side by side, plus a read-only "Last automatic backup: …" line (`AutoBackupStatusProvider`; see `docs/automated-backup-plan.md`). **Export** opens `showExportSheet` (`lib/ui/widgets/export_sheet.dart`) with two choices: **Save to a file** (`BackupService.exportToFile`: Android's "Save to" screen through `FilePicker.saveFile`, ACTION_CREATE_DOCUMENT, no storage permission, nothing left in the cache; "Backup saved" only when a file was written) and **Send with another app** (`BackupService.exportBySharing`: the share sheet; no success message, because Android only reports which app was picked; the cache copy is swept by `deleteStaleExports`). Import: `pickAndPreviewBackup` → confirmation dialog with the real file contents → `applyImport`, transactional.
    -   **About**, in this order: Discover features, Credits (`CreditsScreen`), Contact (`ContactScreen`), Privacy Policy, Check for updates, source code on GitHub. Under the card, centred: the open-tail peacock (only while the peacock is on), the lock icon with "Your data stays on your device." below it, and the version line.

### Temples (`TemplesScreen`)

Not a tab: it opens from the Temples button on Home. (Song lists from a temple, a category or Search use the shared `SongRow`; a small heart marks favorites, kept current by `FavoriteIds` (`lib/ui/widgets/favorite_ids.dart`), which reloads the favorite ids whenever `SongRepository` notifies; the Favorites list itself shows none)

-   **Arupadai Veedu grid**: a fixed 2×3 grid of the six Arupadai Veedu abodes at the top of the screen, with song counts, as quick shortcuts into each abode's song list.
-   Below that, the full alphabetical list of temples derived from song metadata.
-   **Navigation**: Tapping a temple (grid or list) navigates to a filtered list of songs for that temple.

### Detail Screens

#### `SongDetailScreen`
The core view for reading a song (v2 Calm layout, 1.9). One scroll; only the **Listen** button floats, at the bottom right (Android, songs with word-separated lyrics).
-   **App bar**: Back, **Play** (the quiz, for songs that have one), **Learn by heart** (cap icon, filled once the song is in Learn; `showLearningSheet` chooses the verses) and **Chanting mode** (play icon). The song title appears in the bar once the page title scrolls away.
-   **Top of the page**: the lyrics script switch (`PillToggle`, `lib/ui/widgets/pill_toggle.dart`, changes the app-wide Lyrics Language setting) and the A− / A+ text-size buttons.
-   **Scroll**: title, temple and tune, lyrics (text selection creates Highlights), word-separated lyrics, meanings (the words and their meanings use the lyrics text size, 1.75 line height, generous spacing), saved links, then tiles: Add Link, Share Text / Share Link, Search on YouTube / Google, Kaumaram / Mayuragiri pages.
-   **Bottom bar** (`BottomActionBar` and `BarButton`, shared with the prayer feed): **Favorites**, **Add to Categories**, **Song Note** (pencil; filled when the song has a note), each an icon above a label. Favorites and the note show a soft-green pill when on.
-   The favorite state is read from the repository when the page opens (`getSongById`), not trusted from the `Song` passed in, which can be an older copy.
-   On a wide tablet, lyrics and meanings sit side by side in two scroll views.

#### `PrayersScreen`
The prayers as a feed, from Home's prayer card (starting at today's prayer) or the Learn tab. A vertical `PageView`, one prayer a page: its lines, large and centred, with the asking word marked, then quietly the song's title, place and number. A **Prayer / Meaning** switch (`PillToggle`) or a swipe left shows the meaning. The bottom bar (`PrayerActionBar`) has **Open song**, **Favorites** and **Share**. The list button opens `PrayerListScreen`, favorites first. The prayers are read-only (`assets/prayers.json`, `PrayerService`); favorites are in `prayer_favorites`.

#### `LearningPathScreen` and `LearningLevelScreen`
14 named levels (`assets/learning_path.json`) along a trail (`_LevelStop`), with **Continue your path** on top. Each level has a ring (`ProgressRing`) filled as its songs are by heart; the level the path carries on in says **You are here**. No level is locked. A song in a level opens to read; its button practises it. Counts come from `path_progress.dart` and `learned_marks`. See `docs/learning-path.md`.

#### `LearningSessionScreen`
Practice: today's review, or a round chosen in the practice sheet. The quiz's thick bar (`ThickProgressBar`) and buttons; the verse on a `TextPanel`, covered by bars until Hint or Show. A new verse goes through three steps (`_LearnSteps`). The learner rates themselves, so there are no right or wrong colours and no score. Both ends share `_endPage`.

#### `PlayScreen`
The quiz: a round from one song (song page), a level, or a mix (**Quick round**, `quiz_pool.dart`). Nothing is saved. Choose, then **Check** (always at the bottom); the result rises in a panel with the full text and **Continue**. The picked word stands in the gap; tapped lines move into numbered places. The end shows a ring filled to the score around the peacock. Questions follow the lyrics language where a song's English matches (`isPlayableInEnglish`), else Tamil. Buttons are `RaisedTile` / `RaisedAction` (`raised_tile.dart`), flat here. Design: `docs/superpowers/specs/2026-12-25-quiz-look-design.md` (local, git-ignored).

#### `ChantingScreen`
One verse at a time (`splitIntoVerses`) in large text, screen kept awake. Progress bar with "3 of 8" at the top, the tune in a labelled tonal box (toggle in the app bar), text size in the app bar. Manual / Auto (`PillToggle`). Manual: wide **Previous verse** / **Next verse** buttons (`RaisedAction`); Next on the last verse completes the song. Auto: one pace button with a menu (`paceOptions`), a large Pause/Play with a ring showing the verse's time left, small previous/next. Complete: Start again / Done. Swipe still moves between verses. Saves position, pace, auto and tune preferences.

#### `ListenScreen`
-   Opened by the floating **Listen** button on the song page (Android, songs that have them). Reads the lines aloud with an on-device voice, marking the line and word. `ListenController` (`lib/speech/`) drives a `SpeechEngine`; the real one, `KuyilEngine`, calls `KuyilVoice.kt`. With English lyrics chosen the lines are in English letters. The screen stays on only while reading; the voice model is freed when the page closes. See [`listen.md`](listen.md).

#### `AddToCategoryDialog`
Shown from the **Add to Categories** button in `SongDetailScreen`'s bottom bar, as a modal bottom sheet (standard drag handle). Redesigned in 1.9:
-   The heading names the song ("title · temple", `songLabel`). The user's own categories are listed in one `CardGroup` with the box on the right; Favorites is excluded (the heart handles it).
-   A **New category** row at the end turns into a name field in place; a name added there joins the list already ticked (unticking drops it). Same name rules as before. With no categories yet, the card says so and still offers New category.
-   Nothing is stored until the full-width **Save**; swiping the sheet away or Back cancels. Categories load once (`initState`), so keyboard frames do not re-query.

#### Dialogs and sheets (1.9)
-   **Layers** (set in `_buildTheme`): sheets, dialogs and popup menus use the page colour (`background`), the lists inside them (`CardGroup`, the Recent panel) and the lists behind them use `card`. Menus have a `line` outline, 16 px corners and a shadow; dialog titles are semibold; text boxes are filled `card`. See `docs/color-guide.md`.
-   `showConfirmDialog` (`lib/ui/widgets/confirm_dialog.dart`) is the one confirmation dialog: Cancel on the left, the action on the right as a filled button named for what it does; `destructive` fills it `AppColors.destructiveFill` (#C62828, white label about 5.6:1). Used by Exit app, Delete category, Delete note, Delete link, Open link (`confirmOpenSite` in `link_actions.dart`, shared by every external link) and Import backup.
-   `showNoteSheet` (`lib/ui/widgets/note_sheet.dart`): the song note editor, a sheet that names the song and closes only with its close button or Back (`isDismissible` and `enableDrag` off), and asks first when something was changed. It hands the text to `onSave` (empty deletes the note) and stays open with a message if saving fails.
-   `showAddLinkSheet` names the song under its heading and has a full-width Add link button.

#### `ContactScreen`
A winking peacock on top (hidden with the peacock switch). The email (tap opens the mail app through `mailto:`, the owner's one exception to the https-only rule; a copy button copies it), the website ayilavan.org, and Follow us: Threads, Instagram, Facebook, YouTube, X (fixed https addresses in `ContactScreen.social`, checked against the links on ayilavan.org; a test pins them). Every page opens only after `confirmOpenSite` names the site.

#### `CreditsScreen`
The folded-wings peacock on top (hidden with the peacock switch). First Thirumuruga Peruman and Arunagirinathar, by name alone; then three devotees, each a small title above a bold name; then heading and line pairs. Soft dividers between all; the last credit thanks Muruga devotees worldwide.

#### `DiscoverScreen`
-   A quiet page of short feature cards (`discoverFeatures()` lists them). Each card has an icon, a title, one line, and a **Try it** button that pushes an existing screen on the current navigator, so on tablets the navigation rail stays. Cards with no screen of their own (widget, share into the app, chanting) show a how-to line instead; the tablet reading-pane card is listed only on large screens.
-   Reached from the **Discover features** row in More and from `DiscoverCard`, a dismissible card on Home just under the title. Opening Discover from the card, or closing it, hides the card for good.
-   Never changes user data. The only state is `DiscoverProvider`'s one device-side flag, preference key `discover_card_dismissed` (not in the database, not in backups).

#### `PrivacyPolicyScreen`
Displays the privacy policy in Tamil and English.

## Navigation Flow

-   **Deep Linking**:
    -   Protocol: `thiruppugazh://song/{id}` (custom scheme) or `https://thiruppugazh.ayilavan.org/song/{id}` (Android App Link / iOS Universal Link).
    -   Parsed and handled in `MainWrapper._handleDeepLink`, navigates directly to `SongDetailScreen` on launch or resume.
    -   `share_plus`-based sharing (`SongDetailScreen._shareSongLink`) generates the `https://` form.
    -   **Platform registration**: `android/app/src/main/AndroidManifest.xml` has `<intent-filter>`s for both the custom scheme and the `autoVerify="true"` App Link on `MainActivity`; iOS uses the Associated Domains entitlement in `ios/Runner/Runner.entitlements`. (These were missing entirely on Android until 2026-08-19 — the Dart-side handler existed but nothing on the platform side ever routed a tapped link into the app.)
    -   Android App Link auto-verification requires `https://thiruppugazh.ayilavan.org/.well-known/assetlinks.json` to be reachable and match the release signing cert — see `docs/web-app.md`.
    -   **Fallback when the app isn't installed**: `web_app/` is a static site (see `docs/web-app.md`) hosted at the same domain, rendering the actual song content plus a "get the app" prompt, so a shared link isn't a dead end for non-app users.

-   **Back Navigation**:
    -   Standard stack-based navigation (`Navigator.push`/`pop`).
    -   Hardware back button on Android is handled to confirm exit on the main tabs.

## State Management
-   **Provider Pattern**: Used for state management across the app.
-   `SongRepository`: Interacts with `DatabaseHelper`.
-   `SongListProvider`: Manages the list of songs and search filters.
-   `LearningProvider`: The songs being learned and their verse progress, read through `LearningStore` (SQLite tables `learning_songs`, `verse_progress`, `song_recitations` and `learned_marks`, see `docs/database.md`), and device preferences (new verses a day, new verses off, show tune, practice script). The rules live in pure services: `learning_scheduler.dart` (revision intervals 1, 3, 7, 14, 30, 60 days), `learning_planner.dart` (today's cards: at most 10 revisions a session and the chosen number of new verses a day) and `verse_reconciler.dart` (keeps progress on the right verse after a lyric correction).
-   `MascotProvider`: The "Show the peacock" choice (preference key `show_mascot`, on by default, not in the database or backup file). `MascotFace` (`lib/ui/widgets/mascot_face.dart`) draws one of the faces in `assets/mascot/` (WebP, cut from the approved sheets by `Ayilavan_Mascot/tools/cutout.py`) or its fallback when he is hidden; decorative, so screen readers skip him; the bottom edge fades only on pictures cut off at the chest. Whole-body pictures show on the quiz result, the end of practice, Credits and `ErrorDisplayWidget`. Placements: empty Highlights, Notes, Links, Favorites and category lists, Categories with none of your own, search, Songs I'm learning, the Learn done card, the quiz result, Credits, Contact and Settings. Never on the song page, chanting or a quiz question. Plan: `docs/mascot-plan.md`.
-   `ThemeProvider`: Manages light/dark mode.
-   `LanguageProvider`: Manages the app's UI localization (English/Tamil).
-   `LyricsLanguageProvider`: Manages which language *song content* (lyrics, meanings, tune) displays in — independent of the UI language above; falls back to Tamil for the few songs without English content (17 have no English title).
-   `DiscoverProvider`: Whether the Home card pointing to Discover was closed (`discover_card_dismissed` preference; hidden until the saved value is read).
-   `ReminderSettingsProvider`: Manages the Daily Reminder toggle/time, and requests/tracks the OS notification permission.
-   `PracticeReminderProvider`: The opt-in practice reminder. Follows `LearningProvider` and plans a week of notifications from the day something is due. Created when the app starts (`practiceReminderProvider`, not lazy), so the plan is renewed at every launch.
-   `AutoBackupStatusProvider`: Exposes the "Last automatic backup" timestamp shown in Settings — updated by `AutoBackupService`, not the UI, whenever a debounced backup write succeeds.
-   `AutoBackupService` (not a `Provider` — a plain service wired up in `main.dart`): hooks `DatabaseHelper.onMutation` to debounce a backup snapshot write after any data change, does the one-shot silent restore check on a freshly-copied database, and an opportunistic staleness check on startup. See `docs/automated-backup-plan.md`.
