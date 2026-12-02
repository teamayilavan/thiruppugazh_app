# Application Architecture & Navigation

The application follows a standard Flutter navigation pattern using a `BottomNavigationBar` within a `Scaffold` controlled by `MainWrapper`. It also supports deep linking for direct access to song details.

## Screen Hierarchy

### Main Wrapper (`MainWrapper`)
The root widget for the authenticated/main flow. It manages the bottom navigation state and switches between the following tabs:

1.  **Home (`HomeScreen`)** (v2 Calm redesign, 1.9)
    -   Top to bottom: the hero image (a `SliverAppBar`; once it scrolls away a slim bar with the title and a search button stays pinned), the title, `DiscoverCard`, a search field that opens `SearchScreen`, one row of three equal buttons (**Favorites**, **Random song**, **Recent**), `TodaysSongCard`, then "All songs (N)" (`SongListProvider.totalCount`) and the paginated song list in one grouped card. Pull-to-refresh. No floating buttons.
    -   **Today's Song card**: a deterministic, date-seeded pick — the same song for every install for the whole calendar day, changing at the next local date.
    -   **Random song** opens a uniformly random song chosen DB-wide (`DatabaseHelper.getRandomSong()`), not just from whatever page happens to be loaded.
    -   **Recent** opens a bottom sheet of `ReadingStateProvider.recentSongIds` (up to 10, newest first). A song with a saved chanting position (`chantIndexFor`) shows "Chanting: 3 of 8" and a play button that opens `ChantingScreen` at that verse. This replaced the Continue card (removed in 1.9).
    -   **Favorite hearts**: the list shows a small heart on favorite songs. Home keeps a set of favorite ids from `SongRepository.getFavoriteSongs()` and reloads it whenever the repository notifies, because the paginated `Song` objects are not refreshed when a favorite changes.
    -   **Navigation**: Tapping a song navigates to `SongDetailScreen`.

2.  **Temples (`TemplesScreen`)**
    -   **Arupadai Veedu grid**: a fixed 2×3 grid of the six Arupadai Veedu abodes at the top of the screen, with song counts, as quick shortcuts into each abode's song list.
    -   Below that, the full alphabetical list of temples derived from song metadata.
    -   **Navigation**: Tapping a temple (grid or list) navigates to a filtered list of songs for that temple.

3.  **Categories (`CategoriesScreen`)**
    -   Displays system (Favorites) and user-defined categories.
    -   **Navigation**: Tapping a category navigates to `SongListScreen` filtered by that category.

4.  **Library (`HighlightsNotesScreen`)**
    -   Aggregates user-generated content: Highlights and Notes.
    -   **Navigation**: Tapping an item navigates to the respective `SongDetailScreen`.

5.  **Settings (`SettingsScreen`)**
    -   App configuration: Theme, App Language (UI), Lyrics Language (content — Tamil or, where available, English), Privacy Policy, Credits.
    -   **Daily Reminder**: opt-in toggle + time picker scheduling a single recurring local notification (`ReminderNotificationService`, `flutter_local_notifications`) — fully offline, no server. Denying the OS permission leaves the toggle off with an explanation.
    -   **Data Management**: manual Export/Import buttons (`BackupService`) plus a read-only "Last automatic backup: …" line reflecting `AutoBackupStatusProvider`. See `docs/automated-backup-plan.md` for the automated side (Android Auto Backup) that runs invisibly alongside the manual buttons.
    -   **Navigation**: 
        -   Privacy Policy -> `PrivacyPolicyScreen`
        -   Data Import/Export -> `BackupService` (`pickAndPreviewBackup` → confirmation dialog with the real file contents → `applyImport`, transactional)

### Detail Screens

#### `SongDetailScreen`
The core view for reading a song (v2 Calm layout, 1.9). One scroll, nothing floating over the lyrics.
-   **App bar**: Back and **Chanting mode** (play icon). The song title appears in the bar once the page title scrolls away.
-   **Top of the page**: the lyrics script switch (`PillToggle`, `lib/ui/widgets/pill_toggle.dart`, changes the app-wide Lyrics Language setting) and the A− / A+ text-size buttons.
-   **Scroll**: title, temple and tune, lyrics (text selection creates Highlights), word-separated lyrics, meanings, saved links, then tiles: Add Link, Share Text / Share Link, Search on YouTube / Google, Kaumaram / Mayuragiri pages.
-   **Bottom bar**: **Favorites**, **Add to Categories**, **Song Note** (pencil; filled when the song has a note), each an icon above a label. Favorites and the note show a soft-green pill when on.
-   The favorite state is read from the repository when the page opens (`getSongById`), not trusted from the `Song` passed in, which can be an older copy.
-   On a wide tablet, lyrics and meanings sit side by side in two scroll views.

#### `ChantingScreen`
One verse at a time (`splitIntoVerses`) in large text, screen kept awake. Progress bar with "3 of 8" at the top, the tune in a labelled tonal box (toggle in the app bar), text size in the app bar. Manual / Auto (`PillToggle`). Manual: wide **Previous verse** / **Next verse** buttons; Next on the last verse completes the song. Auto: one pace button with a menu (`paceOptions`), a large Pause/Play with a ring showing the verse's time left, small previous/next. Complete: Start again / Done. Swipe still moves between verses. Saves position, pace, auto and tune preferences.

#### `AddToCategoryDialog`
Shown from the **Add to Categories** button in `SongDetailScreen`'s bottom bar, as a **modal bottom sheet** (drag handle, scrollable list, Cancel/Save pinned in a fixed footer) — replaced a centered `AlertDialog` that got cramped once the keyboard opened for the new-category field.
-   Checkbox list of existing categories (Favorites excluded — that's its own button in the bottom bar).
-   **Create inline**: a text field + "+" button lets you type a new category name without leaving the sheet. It's staged locally, shown as a `CheckboxListTile` matching the existing-category rows (checked by default; unchecking removes it from the pending list) until the sheet's Save button is tapped — Cancel discards it. On Save, staged names are created (`SongRepository.createCategory`) and the song is linked to them in the same pass. Added to remove the friction of having no categories to pick from on first use.

#### `DiscoverScreen`
-   A quiet page of short feature cards (`discoverFeatures()` lists them). Each card has an icon, a title, one line, and a **Try it** button that pushes an existing screen on the current navigator, so on tablets the navigation rail stays. Cards with no screen of their own (widget, share into the app, chanting) show a how-to line instead; the tablet reading-pane card is listed only on large screens.
-   Reached from the **Discover features** row in Settings and from `DiscoverCard`, a dismissible card on Home just under the title. Opening Discover from the card, or closing it, hides the card for good.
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
-   `ThemeProvider`: Manages light/dark mode.
-   `LanguageProvider`: Manages the app's UI localization (English/Tamil).
-   `LyricsLanguageProvider`: Manages which language *song content* (lyrics, meanings, tune) displays in — independent of the UI language above; falls back to Tamil for the 7 songs without English content.
-   `DiscoverProvider`: Whether the Home card pointing to Discover was closed (`discover_card_dismissed` preference; hidden until the saved value is read).
-   `ReminderSettingsProvider`: Manages the Daily Reminder toggle/time, and requests/tracks the OS notification permission.
-   `AutoBackupStatusProvider`: Exposes the "Last automatic backup" timestamp shown in Settings — updated by `AutoBackupService`, not the UI, whenever a debounced backup write succeeds.
-   `AutoBackupService` (not a `Provider` — a plain service wired up in `main.dart`): hooks `DatabaseHelper.onMutation` to debounce a backup snapshot write after any data change, does the one-shot silent restore check on a freshly-copied database, and an opportunistic staleness check on startup. See `docs/automated-backup-plan.md`.
