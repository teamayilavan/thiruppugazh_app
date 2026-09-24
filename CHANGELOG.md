# Changelog

Notable changes to this project. Format loosely follows [Keep a Changelog](https://keepachangelog.com/).

## [1.6.0+8] — Phase 2 of the gamification plan: "Vow & Abode"

Everything below landed after `1.5.0+7` (Phase 1, "The Daily Loop"). Implements Phase 2 of
[`docs/gamification-implementation-plan.md`](docs/gamification-implementation-plan.md) — see
[`docs/gamification-strategy.md`](docs/gamification-strategy.md) for the *why*. Same opt-in
guarantee as Phase 1: everything here sits behind `PracticeSettingsProvider.enabled` (off by
default), and turning the practice layer off restores the exact pre-gamification experience —
no observer, no timer, no notification, no writes.

### Added
- **Opt-in daily verse notification** — offered once, via the app's own explanatory sheet, once a
  devotee has been active for at least 3 days (never on first run). The OS permission prompt is
  only requested after "Turn on"; "not now" or a dismiss is recorded and never asked again. Exactly
  one notification a day, always that day's deterministic verse — never a "come back" nudge — with
  its content generated and scheduled entirely on-device from the bundled database. Denial is fully
  supported: the app works identically whether or not the OS permission is ever granted.
- **Arupadai Veedu collection screen** — reached from the Library tab, a six-panel grid, one per
  sacred abode of Murugan, each showing a determinate progress ring of completed songs out of that
  abode's total. Panels are distinguished by icon, label and a Tamil-numeral ordinal glyph, never by
  color, so the grid stays legible under Material You's dynamic theming. Tapping a panel opens the
  existing temple-songs list for that abode.
- **Per-temple reading progress** on the Temples tab — each row now shows a `completed / total`
  count and a thin progress bar alongside the existing temple name, fetched once per screen load
  rather than per row. Falls back to the original plain song count when the practice layer is off.
- **Milestones engine** — eight Tamil-numbered corpus-wide thresholds (6, 21, 48, 108, 216, 540,
  1008, 1334 completed songs — never called "levels") and six Arupadai-abode-completion milestones,
  each acknowledged once, ever, via a plain modal sheet with culturally-framed copy — no generic
  "level up," no invented points or XP, only a real count of hymns actually read.
- **Mandalam completion ceremony** — reaching the 48th distinct practice day ever (a *mandalam*,
  the traditional length of a devotional vow) gets a genuine full-screen moment instead of the usual
  sheet, restrained and color-neutral, naming a completed practice rather than a raw day count, with
  an optional text-only share. Counts days shown up for, not songs finished, and is independent of
  the corpus milestone that happens to share the number 48.
- **Offline festival calendar** — a quiet, extra line on the daily practice card on days it applies:
  Skanda Sashti, Thai Poosam, Vaikasi Visakam, Karthigai Deepam, the monthly Karthigai nakshatram,
  and Tuesdays (a day of the week traditionally associated with Murugan). Sourced from a bundled,
  offline table covering 2026–2036 — every date individually looked up against drikpanchang.com and
  cited in `lib/services/festival_service.dart` — never computed, since Tamil festival dates are
  lunisolar and cannot be derived from Gregorian-calendar arithmetic. Genuinely absent on every other
  day, not a blank placeholder.

### Privacy
- Nothing new leaves the device — same offline-only posture as Phase 1. The daily verse notification
  in particular does not change the Play Store **Data Safety** declaration (still *no data
  collected, no data shared*): its content and schedule are generated entirely on-device from the
  bundled database, with no network call anywhere in the notification path.

## [1.5.0+7] — Phase 1 of the gamification plan: "The Daily Loop"

Everything below landed after `1.4.0+6` (the mayuragiri word-separated lyrics release). Implements
Phase 1 of [`docs/gamification-implementation-plan.md`](docs/gamification-implementation-plan.md) —
see [`docs/gamification-strategy.md`](docs/gamification-strategy.md) for the *why*. The whole layer
is opt-in: off by default, and `PracticeSettingsProvider.enabled == false` restores the exact
pre-1.5.0 experience with no observer, no timer, no writes.

### Added
- **Daily practice toggle** in Settings — the master opt-out, first item in the list, off by default.
- **Sankalpam onboarding** — shown once on first run, before the normal app UI: a four-option intent
  picker (daily practice / meanings / temples / just looking), then immediately the corpus framed as
  heritage ("Arunagirinathar composed over 16,000 hymns, 1,334 survived") plus one verse and its
  meaning — value before any ask.
- **Daily practice card** on the home screen — a flat, divider-bounded row (no card chrome) showing
  today's hymn ("இன்றைய பாடல்" — the lowest uncompleted song, tap to open) with a quiet
  completed-today state. Pinned for the whole calendar day: finishing it does not advance the pick
  to a new song, only the next local date does.
- **Practice stats section** below the daily practice card — days practiced and songs read side by
  side, each with an icon, plus a small caption naming the corpus size (1334 total).
- **Reading dwell tracking** on the song detail screen — a song is marked read after 90 seconds of
  genuine foreground reading, or after scrolling to the end once at least 20 real seconds have
  passed (a bare scroll-to-end with no minimum time let a quick flick through a short song complete
  it in a handful of seconds — credit on tap in disguise). Time does not accrue while the app is
  backgrounded.
- **Practice data in backup export/import** (`BackupService` version 1 → 2) — a reinstall no longer
  loses reading history. A v1 backup file still imports cleanly.
- New `reading_log`, `practice_days`, `milestones` tables (DB schema v5 — v4 was already claimed by
  the mayuragiri merge; see the revision note at the top of the implementation plan).

### Privacy
- Nothing new leaves the device. No network call transmits reading history, streaks, or the
  onboarding choice — same offline-only posture as the rest of the app.

## [1.4.0+6] — Mayuragiri word-separated lyrics

Everything below landed after `1.3.0+5`.

### Added
- **Word-separated (padham) lyrics** for all 1,334 songs, sourced from mayuragiri.info and scraped
  offline at build time (`scripts/mayuragiri_scraper.py`, patched into the DB by
  `scripts/build_db.py` via `assets/mayuragiri_data.json`). Shown on the song detail screen ahead of
  the meaning section, with a link back to the source page; credited on the Settings screen.
- New `mayuragiri_lyrics_separated` / `mayuragiri_english_lyrics_separated` columns on `songs`
  (DB schema v4).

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
