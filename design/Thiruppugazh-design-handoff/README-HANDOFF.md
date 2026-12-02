# Thiruppugazh app: redesign exploration, handoff

Date: 23 November 2026. Subject: the open-source Thiruppugazh Android app (Flutter, Material 3), https://github.com/teamayilavan/thiruppugazh_app.

This package holds five design directions for the app, built as interactive HTML mockups, plus everything needed to continue the work: sources, real song data, screenshots, the reasoning behind each direction, and the feedback that shaped them. Nothing here changes the app's code. The mockups are a design exploration to be voted on, then ported to Flutter.

## 1. Start here

1. Open any file in `designs/` in a browser. They are single, standalone HTML files (they need internet only for fonts and icons).
2. On a computer you get a **gallery** (every screen, with a note on what it does), a **prototype** (one clickable phone) and a **version switcher** at the top. Controls: app language (Tamil/English), lyrics script (Tamil/English transliteration), theme (Light/Dark/Both).
3. **Open the same file on a phone** and it becomes the app itself, full screen, with no phone frame. This is the best way to judge feel and tap size.
4. Query-string shortcuts: `?view=proto`, `?theme=dark`, `?theme=both`, `?lang=en`, `?lyr=tr`.

## 2. The five designs

| File | Idea | Structure | Look | Best for | Main risk |
|---|---|---|---|---|---|
| `Thiruppugazh-v1.html` **v1 Manuscript** | A sandal-paper manuscript lit by a lamp. Refined from the first exploration. | Today, Songs, Temples, Library, Settings. Hero Today screen, a six-abode "route", a labelled dock on the song page. | Warm ivory, ink green, turmeric gold, serif lyrics | A devotional, bookish feel | Ivory plus gold is a common "premium" look; decorative |
| `Thiruppugazh-v2.html` **v2 Calm** | The same app, calmer and clearer. Maximum familiarity. | The app's existing five tabs, labels and order (Songs, Temples, Categories, Library, More) | Forest green, soft mint, Material 3, no decoration | Existing users; lowest relearning and lowest build cost | Least distinctive |
| `Thiruppugazh-v3.html` **v3 Serene** | Modern and devotional: warm paper, one kumkum-red accent, serif lyrics, no gestures | Today, Songs, Temples, Library, More with a floating, always-labelled nav | Paper white, kumkum red, "Night lamp" dark theme | A warmer, younger feel on a familiar structure | The owner judged it "the other two with a different colour" |
| `Thiruppugazh-v3-fab.html` **v3 Fab (archive)** | "Peacock iridescence": every interaction reimagined for a young audience | Floating glass nav, swipe rows, scrubber, flip cards, karaoke chanting, constellation of the six abodes | Dark glass, neon gradients | Reference for motion ideas only | Rejected: not devotional, too many gestures, gradients, "feels useless" |
| `Thiruppugazh-v4.html` **v4 Sannidhi** | The prayer comes first. A different structure, not a different paint job. | **Three** jobs: Pray, Find, Mine. Home is today's song. Find by temple, first letter, or number keypad. Meaning inline under each verse. Settings is a gear inside Mine. | "Peacock night" (deep teal, sandal text, lamp amber) and "Dawn" light | A distinct, purposeful product direction | Biggest change from today; needs user validation |

Order of creation: v1 (first exploration), v2 (calm, approved by the owner), v1 refined, v3 Fab (rejected), v3 Serene (felt too similar), v4 Sannidhi (latest, the structural one).

### What each direction taught us (use this when choosing or combining)

- **Familiarity is a feature.** The owner described the current app as "clean and simple" for a wide audience. v2 protects that.
- **Gestures are a cost.** The owner rejected swipes, scrubber rails, flip cards, slot reels and 3D tilt ("too many touch interactions"). Every action in v2, v3 Serene and v4 is a labelled tap.
- **Numbers are not the hero.** Songs are known by their opening words. v4 uses numbers only as input (a keypad).
- **Gradients and neon read as non-devotional.** All later versions use flat colour only.
- **Same skeleton, new paint is not a new design.** v1, v2 and v3 Serene share five tabs plus lists and cards. v4 is the only one that changes the structure.
- **A home that is a menu is a missed chance.** v4 and v3 Serene both put today's first verse on the home screen.

### Ideas worth keeping even if their parent version is not chosen

- Inline meaning under each verse (v4). Replaces the three-tab song page.
- Find by Tamil first letter, with real counts (v4). Find by number on a keypad (v4).
- A labelled bottom action bar on the song page (v2, v3, v4): nothing floats over lyrics.
- Verse-share card in three styles (v3 Serene, v4). Natural for WhatsApp and status.
- A lamp lit on song completion, with no counts or streaks (v3 Serene, v4).
- Time-remaining ring on the Pause button in Auto chanting (v2, v3, v4).
- "Showing results for ..." line that shows what the forgiving search understood (v2 to v4).
- Restyled home-screen widget (v3, v4; the widget already exists in the app).
- Reminder time wheel and colour worlds (v3 Fab only; likely too much).

## 3. Constraints from the real app (do not break these)

From the app's own `CLAUDE.md` and README (copies in `reference/`):

- No points, streaks or leaderboards. Features are opt-in and quiet.
- Offline first: no accounts, no tracking, no network features.
- External links open only after a confirm dialog that names the site. All five designs include this dialog.
- Tamil text wraps; always test layouts in Tamil, not just English.
- The app deliberately ignores the system font scale (fixed at 90%). The mockups give a separate lyric-size control (5 steps) and default lyrics to 18 to 21 px. Confirm with the owner before changing the 90% rule.
- User data is sacred: nothing here touches the database schema or backup format. Any new user-owned data (for example a "lamp lit" marker) would need a schema and backup change, so keep the lamp ephemeral unless the owner decides otherwise.
- Every user-visible string goes in both `app_en.arb` and `app_ta.arb`. New labels in the mockups (for example "Start chanting", "Find a song", "Show meaning") need Tamil and English strings.
- Not claimed by the product (do not design as if they exist): iOS, in-app audio, memorization or quiz features, Panchangam, cloud sync.

## 4. How the mockups are built

```
source/
  data.js                 real content extracted from the app's bundled SQLite DB
  assets/                 hero.webp (the app's own deity art), icon.png
  versions/
    board/                shared gallery + prototype + real-phone shell (board.js, board.css)
    v1/ v2/ v3/ v4/       one folder per design: phone.js (the UI), screens.js, cfg.js, style.css
    build.py              inlines css, js, data and images into one HTML per design -> dist/
    prep.py               one-time script that split the early v1/v2 into this structure (history only)
dist/                     the five built HTML files
```

- Plain HTML, CSS and vanilla JS. No framework, no build tool beyond `build.py` (Python 3 standard library).
- To rebuild: `python versions/build.py` from the `source/` folder (edit the path constants `B` and `V` at the top of `build.py` if you move the folder).
- Each design is a class `Phone` that renders HTML strings per route and handles clicks through `data-a` attributes. `CFG` in `cfg.js` defines the gallery text and the design-system panel. `SCREENS` in `screens.js` lists the gallery screens and their notes.
- Fonts and icons load from Google Fonts: Noto Sans Tamil, Noto Serif Tamil, Inter, Material Symbols (Outlined in v2, Rounded in v3 and v4). v1 draws its own icons as inline SVG.
- Real mode: if the viewport is 560 px wide or less, the board hides its chrome and shows the app full screen.

### Data

`data.js` holds `window.DATA`: song 642 in full (lyrics, tune, word split, meanings, transliteration), a 15-song list, the six abodes, 40 temples with counts, search samples, the real Tamil first-letter index (19 letters with counts) and 7 sample songs per letter and per major temple. All of it comes from `assets/thiruppugazh.db` in the app repository. Only a handful of songs are real in each list, so the mockups do not show all 1,340.

### Bugs found and fixed while building (avoid repeating)

1. Overlay buttons: a bottom sheet or dialog that calls `stopPropagation()` on its body also blocks its own Done/Cancel buttons. Fix: only close when the tap target is the dim background itself.
2. A `<button>` nested inside another `<button>` is auto-split by the HTML parser and breaks the layout. Use a `div role="button"` for outer targets.
3. Two `style` attributes on one element: the second is silently ignored (this removed padding on headers in an early v3).
4. A status-bar scrim or fade drawn over the top bar when the fake status bar is hidden (phone mode).
5. Re-rendering the whole phone on a theme or language change resets its place. The board now keeps the phone's state across refreshes.

## 5. Design tokens (for the Flutter port)

All five map to `ThemeData` plus the app's existing `AppColorExtension`. Set `secondary*`, `outlineVariant` and the Switch, Slider, TabBar and NavigationBar themes explicitly (the app's rule: never rely on Material defaults; unset secondaries render teal).

**v2 Calm** (forest green)

| Token | Light | Dark |
|---|---|---|
| background / surface / tonal / line | #F0F6EC / #FFFFFF / #E2EDDD / #D3DFCE | #0F1C14 / #17271D / #1F3326 / #2D4635 |
| text / text 2 / text 3 | #14261A / #3E5143 / #586B5D | #E8F0E6 / #BCCABD / #97A99A |
| primary / primary soft | #1E6B3B / #CFE6D2 | #7FD08F / #24543A |
| highlighter | #FFE7A0 | #6A5A14 |

**v3 Serene** (paper and kumkum)

| Token | Paper (light) | Night lamp (dark) |
|---|---|---|
| background / surface / soft / line | #F7F5F0 / #FFFFFF / #EFEBE2 / #E3DDD0 | #14110E / #1E1A16 / #272119 / #38302A |
| text / text 2 / text 3 | #1B1A17 / #47433C / #686358 | #F5EFE6 / #CFC6B8 / #A39A8C |
| accent / accent soft | #B3321D / #F5DFD8 | #FF8A6C / #3B221A |
| highlighter | #FFE39A | #6B5413 |

**v4 Sannidhi** (peacock night and lamp amber)

| Token | Dawn (light) | Peacock night (dark) |
|---|---|---|
| background / surface / soft / line | #F1F6F4 / #FFFFFF / #E3EEEC / #CFDFDC | #0C2229 / #12313A / #18404A / #24505B |
| text / text 2 / text 3 | #0B2B33 / #34535B / #54707A | #F3EDDF / #CDD8D4 / #97AFB3 |
| accent (fills) / accent ink (text) | #F2AE2E / #8F5600 | #F5B942 / #F5B942 |
| accent soft / highlighter | #FBE9C0 / #FFE39A | #3A3519 / #6A5614 |

v1 and v3 Fab tokens are in their `cfg.js` and `style.css`.

Checked contrast: secondary text is at least 4.5:1 against its background in the v2, v3 Serene and v4 palettes (computed by hand from the hex values, not with a tool: please re-verify in Figma or a contrast checker). Touch targets are 48 px or larger. Body text is 16 px and up.

Type: v2 Noto Sans Tamil plus Inter. v3 Serene and v4 use Noto Serif Tamil for lyrics (and titles in v3) with Noto Sans Tamil for the interface. v1 uses Noto Serif Tamil plus Source Serif 4. v3 Fab used Bricolage Grotesque plus Anek Tamil. Note the Flutter app currently bundles no custom fonts, so choosing a serif adds an asset (check the app size budget).

## 6. Porting notes by direction (rough effort)

- **v2 Calm: small.** Mostly theme and layout changes: labelled buttons, a pinned bottom action bar on the song page, tabs on the song page, grouped lists, empty states. No new data.
- **v3 Serene: small to medium.** v2 work plus: today's verse preview on Home, floating nav, verse-share card (image rendering), Night lamp theme, lamp animation.
- **v4 Sannidhi: medium to large.** New navigation (3 tabs, settings behind a gear), a new Find screen (first-letter index needs a query or a precomputed index of title initials; number keypad; temple browse), inline per-verse meaning (the DB stores meanings as a phrase list, so mapping phrases to verses needs a rule or a data change: the mockup uses an even split, which is only valid for some songs), the verse-share card, new strings.
- **v1 Manuscript: medium.** Serif theme, custom icons or a change to Material Symbols, gold accent handling.
- Chanting Auto mode: the existing timer exists; the "line brightens in turn" effect is a per-line color animation timed to pace divided by line count.

Dependencies to check before adding anything: the app is offline-first with a small dependency set. The share-card needs widget-to-image rendering (`RenderRepaintBoundary` is built in) and the existing share plugin.

## 7. Open questions for the owner and testers

Ask your friends and users these, in this order, after letting them try each file on their phone for two minutes:

1. Which one would you open every morning? Why?
2. Which one feels most like a temple and not a tech product?
3. Open a song you know. How long did it take you to find it?
4. (v4) Was it clear what "Pray, Find, Mine" means? Did you miss a Songs list?
5. (v4) Did "first letter" and "number" help, or confuse?
6. Which text size and lyric font was easiest to read?
7. Did anything feel too small, too busy, or too dark?
8. Would you share a verse card? To where?

Decisions still open:

- Keep the 90% fixed-text rule, or respect the system font size?
- Is a serif acceptable for lyrics (and titles)? It adds a font asset.
- Is the "lamp lit" completion moment acceptable, or too close to gamification?
- Should meaning move inline (v4) or stay a separate tab (v1 to v3)?
- Merge ideas across directions? A natural hybrid is v2 structure plus v4's Find and inline meaning plus v3's warmth.

## 8. History: the brief and the feedback, in order

1. Brief: build the app on an Android emulator, screenshot every screen, and suggest UI improvements. Found: Android SDK and an emulator existed; built the debug APK; captured the original screens (`screenshots/original-app/`). Findings: three unlabelled floating buttons covered content; no app bar on the song page; pure-black dividers; clipped temple names; the Library tab bar showed the selected tab as paler; heavy black switch outlines.
2. Brief: "reimagine the entire app" as HTML mockups. Result: first design (ivory and gold). Later archived as v1.
3. Feedback: "the current app is clean and simple and caters to a wide audience; keep it simple and intuitive; use UI skills." Result: **v2 Calm**, approved ("this looks good").
4. Brief: refine v1, make a bold v3 for a younger audience, ship all as single HTML files. Result: refined v1; **v3 Fab**.
5. Feedback on v3 Fab: "difficult to look at, not devotional, too many touch interactions and swipes, unnecessary importance on numbers, gradients are ugly, nav concept fine but not happy, the app feels useless." Result: **v3 Serene** (warm paper, kumkum red, no gradients, no gestures).
6. Feedback on v3 Serene: "just like the other two with a different colour; not what I wanted; try one more time." Result: **v4 Sannidhi**, a structural change. The owner then asked for this handoff.

## 9. Known limitations and what was not verified

- Mockups were checked in a desktop Chromium browser (light, dark, and a 390 by 844 viewport). They were not tested on a real phone, on other browsers, on tablets or in landscape.
- Only song 642 has full content; other songs open the same page.
- The six-abode order and a few Tamil UI strings were written for the mockups; have a Tamil speaker review all wording, especially new labels ("வழிபாடு", "என்னுடையவை", "பாராயணம் தொடங்கு", "வரி அட்டை").
- English transliteration word-split does not exist in the data, so the mockups fall back to showing transliteration.
- Reduced-motion is respected via a media query. Screen-reader behaviour was not tested; icon buttons carry aria-labels but this needs a real TalkBack pass.
- The deity artwork is the app's own `hero.webp`. Confirm its usage rights before using it outside the app.
- No analytics or user research has been done. All claims about "easier" or "clearer" are design judgement, not measured.

## 10. Folder map

```
README-HANDOFF.md        this file
designs/                 the five standalone HTML files
source/                  editable sources, data and build script (section 4)
archive/
  v1-original/           the first exploration (before refinement), source and screenshots
  early-v2-dev/          the multi-file development version of v2
  v3-fab/                source and notes of the rejected Fab version
screenshots/
  original-app/          screenshots of the live app that started this work
  designs/               screenshots of the new designs (various iterations)
reference/
  original-app-color-guide.md   from the app repo
  original-app-CLAUDE.md        the app's working agreements and product principles
  skills-research.md            notes on Android and Flutter agent skills that were researched
```
