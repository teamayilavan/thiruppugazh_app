# Application Architecture & Navigation

The application follows a standard Flutter navigation pattern using a `BottomNavigationBar` within a `Scaffold` controlled by `MainWrapper`. It also supports deep linking for direct access to song details.

## Screen Hierarchy

### Onboarding (`OnboardingScreen`)
Shown by `MainWrapper` **in place of** its normal `Scaffold` whenever `PracticeSettingsProvider.onboardingComplete` is false — a first-run gate, not a tab. One screen, one in-place state transition (picker → value-first reveal), no carousel: a sankalpam picker (four options: daily practice, meanings, temples, just looking), then immediately the corpus framed as heritage ("16,000 composed, 1,334 survived") plus one date-seeded verse and its meaning. The chosen sankalpam is persisted only on the final "continue" tap (`PracticeSettingsProvider.setSankalpam` + `markFirstRunIfUnset`) — committing on tile-tap instead would flip `onboardingComplete` immediately and `MainWrapper` (which watches it) would swap the screen away before the reveal ever showed. No explicit navigation call dismisses it; `MainWrapper` reacts to the provider flipping. See `docs/gamification-implementation-plan.md` T1.9.

### Main Wrapper (`MainWrapper`)
The root widget for the authenticated/main flow (once onboarding is complete). It manages the bottom navigation state and switches between the following tabs:

1.  **Home (`HomeScreen`)**
    -   Displays the list of all songs.
    -   Key Features: Search bar, Filter options, Pull-to-refresh.
    -   **Random song**: a small FAB (shuffle icon) stacked above the search FAB opens a uniformly random song, queried DB-wide (`SELECT * FROM songs ORDER BY RANDOM() LIMIT 1` — `DatabaseHelper.getRandomSong()`), not just from whatever page happens to be loaded.
    -   **Daily practice card** (`DailyPracticeCard`): sits below the hero image and title, above the song list; entirely absent (`SizedBox.shrink()`) when `PracticeSettingsProvider.enabled` is false. A flat, divider-bounded row (no card chrome, matching the song list's own style) showing today's hymn — pinned for the whole calendar day via `PracticeProvider.resolveTodaysHymnId()`, so finishing it does not advance the pick to a new song; only the next local date does. Tap opens `SongDetailScreen`; a leading book icon and a trailing check/chevron carry the visual weight instead of elevation. No date, no daily verse — deliberately minimal, reworked down from an earlier version that also showed the local date and a "today's grace" verse+meaning, both dropped as clutter.
        -   **Festival/Tuesday line** (Phase 2): a small, quiet line under the hymn, shown only on the days `FestivalService.festivalFor(DateTime.now())` resolves to a value — genuinely absent every other day, not a blank placeholder. Sourced from a bundled, offline lookup table covering 2026–2036 (never computed — Tamil festival dates are lunisolar and can't be derived from Gregorian arithmetic), cited in `lib/services/festival_service.dart` against drikpanchang.com for Chennai. No color or icon distinguishes a festival day from an ordinary one (standing rule against hardcoded/celebratory color coding); the label alone carries the meaning.
    -   **Practice stats section** (`PracticeStatsSection`): sits below the daily practice card, same absent-when-disabled rule. Two flat stats side by side — days practiced, songs read — each with a leading icon, separated by a thin vertical divider, with a small caption underneath naming the corpus size (1334). Replaces an earlier inline progress bar that lived inside the daily practice card itself.
    -   **Navigation**: Tapping a song navigates to `SongDetailScreen`.

2.  **Temples (`TemplesScreen`)**
    -   Lists temples based on song metadata.
    -   **Per-temple reading progress** (Phase 2): while the practice layer is on, each row's trailing plain song-count is replaced by a `completed / song_count` subtitle plus a thin `LinearProgressIndicator`. Both the temple list and the completed-count-by-temple map are fetched once per screen load (`Future.wait`) rather than one progress query per row. When `PracticeSettingsProvider.enabled` is false, the row falls back to the original plain count with no subtitle or bar — the temples list is unchanged from Phase 1 for anyone with the layer off.
    -   **Navigation**: Tapping a temple navigates to a filtered list of songs for that temple (`TempleSongsScreen`).

3.  **Categories (`CategoriesScreen`)**
    -   Displays system (Favorites) and user-defined categories.
    -   **Navigation**: Tapping a category navigates to `SongListScreen` filtered by that category.

4.  **Library (`HighlightsNotesScreen`)**
    -   Aggregates user-generated content: Highlights and Notes.
    -   **Arupadai Veedu entry point** (Phase 2): a `ListTile` above the Highlights/Notes `TabBar` (not a bottom-navigation tab of its own) opens `ArupadaiScreen`, a six-panel grid — one panel per abode of the Arupadai Veedu (the six sacred abodes of Murugan), each with a determinate progress ring showing completed songs out of that abode's total. Panels are told apart by icon, label and a small Tamil-numeral ordinal glyph rather than by color, so the grid holds up under Material You's dynamic theming. Tapping a panel opens the same `TempleSongsScreen` used from the Temples tab, filtered to that abode's temple name.
    -   **Navigation**: Tapping an item navigates to the respective `SongDetailScreen`.

5.  **Settings (`SettingsScreen`)**
    -   App configuration: **Daily practice** (master opt-out for the whole gamification layer, first item, off by default — see below), Theme, App Language (UI), Lyrics Language (content — Tamil or, where available, English), Privacy Policy, Credits.
    -   **Daily verse notification** (Phase 2): while daily practice is on, a `ListTile` lets the devotee change the notification's fire time (a `TimeOfDay` picker). The opt-in ask itself is not on this screen — see `MainWrapper` below — but once opted in, `NotificationService.scheduleDaily` is re-run whenever the time changes here.
    -   **Navigation**: 
        -   Privacy Policy -> `PrivacyPolicyScreen`
        -   Data Import/Export -> `BackupService` (also covers `reading_log`/`practice_days`/`milestones` as of backup version 2 — T1.8)

### Detail Screens

#### `SongDetailScreen`
The core view for reading a song.
-   **Features**: 
    -   View Lyrics, Meaning, and Words (Tamil, or English where available — follows the app-wide Lyrics Language setting).
    -   Add/Remove Favorites.
    -   Create Highlights (text selection).
    -   Add/Edit Notes.
    -   Share content.
    -   **Dwell tracking** (T1.6, only when `PracticeSettingsProvider.enabled`): a `WidgetsBindingObserver` pauses a wall-clock accumulator on `inactive`/`hidden`/`paused`/`detached` and resumes it on `resumed` — never a `Timer.periodic`, which overcounts. Completes on either 90s of accumulated foreground time or the lyrics scroll controller reaching `maxScrollExtent`, whichever comes first. Two guards keep this honest: `maxScrollExtent <= 0` (a song short enough to need no scrolling) falls through to the dwell timer instead of completing on open, and scroll-to-end additionally requires `AppConstants.minSecondsBeforeScrollCompletion` (20s) of real foreground time — without it, a quick flick to the bottom of a short song completed it in a handful of seconds, observed on-device as 6–13s dwell times. Flushes to `PracticeProvider.recordCompletion` on completion and in `dispose`.

#### `AddToCategoryDialog`
Shown from `SongDetailScreen`'s "add to categories" FAB.
-   Checkbox list of existing categories (Favorites excluded — that's a separate FAB).
-   **Create inline**: a text field + "+" button lets you type a new category name without leaving the dialog. It's staged locally (removable via an ✕ icon) until the dialog's Save button is tapped — Cancel discards it, same as unchecking an existing category. On Save, staged names are created (`SongRepository.createCategory`) and the song is linked to them in the same pass. Added to remove the friction of having no categories to pick from on first use.

#### `PrivacyPolicyScreen`
Displays the privacy policy in Tamil and English.

### Daily verse notification opt-in (Phase 2)

While daily practice is on, `MainWrapper._handleNotificationLifecycle` runs once per app session (deferred to a post-frame callback, since it may open a sheet). The first time the devotee has been active for at least 3 days (`daysSinceFirstRun >= 3`) and hasn't been asked before, it shows `NotificationIntroSheet` — the app's own explanatory sheet — *before* ever touching the OS permission prompt. "Not now" and a dismiss are both recorded as declined and the sheet never reappears; only "Turn on" triggers the actual OS permission request (`NotificationService.requestPermission`) and schedules the reminder (`NotificationService.scheduleDaily`). There is exactly one notification per day, always that day's deterministic verse (the same date-seeded pick used elsewhere in the app) — never a "come back" nudge — and its content is generated entirely on-device from the bundled database; nothing about scheduling or content involves a network call. On later app opens, once already asked, the same method instead just tops up the rolling notification window (`shouldTopUpNotificationSchedule`), gated on the devotee's own persisted opt-in answer rather than on ambient OS permission state, since some Android versions report notifications as enabled by default even when never explicitly granted.

### Milestones and the mandalam ceremony (Phase 2)

Two acknowledgment surfaces sit outside the normal tab flow, both driven by `PracticeProvider.pendingMilestones` and shown by `MainWrapper` — the same always-alive host that already handles the day-3 notification ask — watching that list and popping its `.first` once per rebuild, one at a time, via a post-frame callback.

-   **Milestone sheet** (`MilestoneSheet`, shown via `showMilestoneSheet`): a plain modal bottom sheet for a corpus-count milestone (reaching one of eight Tamil-numbered thresholds — 6, 21, 48, 108, 216, 540, 1008, 1334 completed songs — each with its own culturally-framed copy, never a generic "level up" and never a manufactured points/XP score) or an Arupadai-abode-completion milestone (finishing all songs for one of the six abodes). Dismissed by its own button or by tapping outside; it is purely an acknowledgment, nothing to decide.
-   **Mandalam ceremony** (`MandalamCompleteScreen`): reaching the 48th distinct practice day ever (a *mandalam* — the traditional length of a devotional vow; `AppConstants.mandalamDays`) is treated as the layer's key retention checkpoint, so instead of the modal sheet above, `MainWrapper` routes it to a full-screen page push (`fullscreenDialog: true`). Mandalam detection counts **days**, not songs — it fires from a partial, uncompleted dwell just as readily as a completed one, and is entirely independent of the `songs_48` song-count milestone even though both can reach the number 48 in the same session. The screen is deliberately restrained (no confetti, no animation, no per-milestone color), names a completed *practice* rather than a raw progress fraction ("a mandalam of practice", never "day 48 of 1334"), and is a one-time, permanent record — reaching `mandalam_2` at day 96 shows the same ceremony again, but `mandalam_1` itself never re-fires. It offers one optional action: a text-only share (`share_plus`, no rendered image, no new dependency).

Both surfaces rely on the same underlying guarantee: `DatabaseHelper.recordMilestoneIfNew` inserts a `milestones` row with `ConflictAlgorithm.ignore` and reports whether *this* call was the one that inserted it, so a milestone is queued into `pendingMilestones` — and therefore shown — exactly once, ever, even if two dwell-flush code paths race to detect the same crossing.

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
-   `PracticeSettingsProvider`: Master opt-out (`enabled`, default `false`) and onboarding state (`sankalpam`, `daysSinceFirstRun`) for the practice-tracking layer. Every practice feature checks `enabled` and renders/does nothing when it's false.
-   `PracticeProvider`: Caches `completedCount` / `totalDays` / `continuity` / `todayComplete` for the home screen, loaded on construction and refreshed after `recordCompletion` — never scans `reading_log` on build. The constructor's initial load is exposed as `ready` (a `Future<void>`) so callers — tests especially — can join that exact load instead of racing a second one. `resolveTodaysHymnId()` picks today's hymn once per local date (lowest uncompleted song id) and pins it in `SharedPreferences`, so completing it mid-day doesn't advance the pick — only a new calendar date does. `recordCompletion` also runs milestone detection (Phase 2, `MilestoneService`'s pure `detectCorpusMilestones`/`detectArupadaiMilestones`/`detectMandalamMilestones`) against the before/after state and queues any newly-crossed, newly-persisted milestone into `pendingMilestones`, which `MainWrapper` watches to show the acknowledgment sheet or mandalam ceremony — see below.
