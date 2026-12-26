# Thiruppugazh App — Color Guide

## Design Language

The app's **original green palette** (1.8 and earlier) on the v2 "Calm" layout (1.9 redesign): pale mint greens in light mode, deep forest greens in dark mode. Material 3, with full light/dark support. Every colour has a deliberate light and dark counterpart. Yellow appears only where a verse is highlighted.

Source of truth: `lib/theme/app_theme.dart`. `AppColors` holds the values, `_buildTheme` applies one palette to every component (so light and dark set exactly the same things), and `AppColorExtension` exposes the colours Material has no slot for. Layout reference: `design/Thiruppugazh-design-handoff/` (v2 Calm); its colours are not used.

The owner chose to keep the original colours with the new layout (2026-12-03). A few original values are adjusted so that every text colour reaches 4.5:1 on the surfaces it sits on; the table marks them.

---

## Core Palette

| Token (light / dark) | Light | Dark | Role |
|---|---|---|---|
| `background` / `dbackground` | `#D8EFD3` | `#1F4529` | Scaffold, app bar, sheets, dialogs, menus |
| `container` / `dcontainer` | `#CAE8BD` | `#214D2D` (*) | Navigation bar and rail, tiles, tonal fills |
| `card` / `dcard` | `#B3D8A8` | `#255F38` (*) | Cards, grouped lists (also inside sheets), filled text boxes |
| `line` / `dline` | `#9DC892` | `#357943` | Dividers, card and chip borders |
| `text` / `dtext` | `#0D3619` | `#ECECEC` | Body text |
| `textMedium` / `dtextMedium` | `#3A5442` (*) | `#D4D4D4` (*) | Secondary text and icons (`onSurfaceVariant`), unselected nav |
| `textMuted` / `dtextMuted` | `#3F5C48` (*) | `#C8C8C8` (*) | Timestamps, counts, hints, input borders |
| `textHigh` / `dtextHigh` | `#196519` | `#A3DDA3` (*) | Headings, text buttons, selected tab label |
| `accent` / `daccent` | `#196519` (*) | `#A3DDA3` (*) | Primary: icons, links, filled buttons, FABs, switches, sliders, progress, the selected pill in a `PillToggle` |
| `onAccent` / `donAccent` | `#D8EFD3` | `#1F4529` | Text and icons on the accent |
| `accentSoft` / `daccentSoft` | `#80AF81` | `#2F7340` | Selected nav pill, chip, segment; primary container (song page buttons) |
| `highlight` / `dhighlight` | `#E4EEA5` | `#506A2D` | Highlighted verse background (opaque) |
| `correct` / `dcorrect` | `#196519` | `#A3DDA3` | Quiz: a right answer's border, tick and words |
| `wrong` / `dwrong` | `#B71C1C` | `#FFB4AB` | Quiz: a wrong pick's border, cross and words |
| `correctSoft` / `dcorrectSoft` | `#C9F0A4` | `#27613A` | Quiz: behind a right answer (panel and choice) |
| `wrongSoft` / `dwrongSoft` | `#FFDAD6` | `#4F2323` | Quiz: behind a wrong answer |
| `edge` / `dedge` | `#80AF81` | `#3F8A50` | Lower edge of a raised card button (`RaisedTile`) |
| `primaryEdge` / `dprimaryEdge` | `#0D3F0D` | `#6BAA6E` | Lower edge of a raised main button (`RaisedAction`) |
| `destructive` | `#F44336` | `#F44336` | Delete actions and error text |

(*) Adjusted from the original for contrast:

- Light `textMuted` was `#476450` (4.2:1 on the card green); `textMedium` is new, a little deeper again.
- Light `accent` was `#80AF81`, about 2:1 as icon or link colour on the background; it is now the heading green, and `#80AF81` stays as `accentSoft` (selected fills, song page buttons).
- Dark `card` was `#357943`: no muted or green text could reach 4.5:1 on it, so cards use the original container green `#255F38` and `#357943` became the border colour. Tonal fills (`dcontainer`) moved to `#214D2D`, between the background and the cards, so pill tracks and tiles still show inside a card.
- Dark `textMuted` was `#A9A9A9` and `textHigh` / `accent` were `#63B467` (both near 3:1 on the cards); both are lifted.
- `highlight` is the original yellow `#FFEB3B` laid over the background (30% light, 22% dark) and made opaque, so the lyrics keep 4.5:1 or better.

`AppColorExtension` fields: `container`, `card`, `textHigh`, `textMuted`, `line`, `primarySoft`, `highlight`, `correct`, `wrong`, `correctSoft`, `wrongSoft`, `edge`, `primaryEdge`.

---

## Material 3 ColorScheme Mapping

| Slot | Maps to |
|---|---|
| `primary`, `secondary`, `tertiary` | `accent` (one colour; no teal fallback) |
| `onPrimary`, `onSecondary`, `onTertiary` | `onAccent` |
| `primaryContainer`, `secondaryContainer`, `tertiaryContainer` | `accentSoft` (text on them: `text`) |
| `surface` / `onSurface` | `background` / `text` |
| `onSurfaceVariant` | `textMedium` |
| `surfaceContainerLowest`, `Low`, `High` | `card` |
| `surfaceContainer`, `Highest` | `container` |
| `outline` / `outlineVariant` | `textMuted` / `line` |
| `surfaceTint` | transparent (no Material tint on raised surfaces) |
| `error` / `onError` | `Colors.red` / white |

---

## Components

**Raised or flat.** Raised cards and buttons (`RaisedTile` and the widgets built on it in `raised_tile.dart`) are flat by default. Only these are raised (`raised: true`), so that they stand out: today's prayer and today's song on Home, Favorites and **New category** on Categories, the button of the practice card on Learn, **Continue your path**, and **Listen** on the song page. Ask before raising anything else (owner's decision, 26 December 2026).

**Layers.** Sheets, dialogs and popup menus use `background`, one layer apart from the `card` groups inside them and the `card` lists behind them. Menus also get a `line` outline, 16 px corners and a shadow; dialog titles are semibold, as are sheet titles. Text boxes are filled `card` with an `accent` outline while typing.

Set explicitly in `_buildTheme`: app bar, cards (no elevation, 16 px radius, `line` border), dialogs, bottom sheets, popup menus, filled/elevated/text/outlined/icon buttons, FAB, chips, segmented buttons, switches, checkboxes, radios, sliders, progress indicators, tab bars (selected label `textHigh` with an `accent` indicator, unselected `textMuted`), list tiles, text fields, text selection, navigation bar and rail (`container` background, `accentSoft` pill, selected label bold `text`).

---

## Contrast

`test/theme/app_theme_test.dart` checks, for both themes, that `text`, `textMedium`, `textMuted` and `textHigh` reach 4.5:1 on `background`, `card` and `container`, and that text on the accent, on `accentSoft` and on the highlight is above 4.5:1. `test/ui/accessibility_test.dart` checks the real screens.

---

## Rules for New Apps

1. **Define all colors centrally** — never use raw `Color(0xFF...)` in UI widgets. Define in an `AppColors` class and expose via `ThemeExtension`.
2. **Always pair light/dark values** — every color token needs a counterpart for the opposite mode.
3. **Use `colorScheme.surface` for scaffold backgrounds**, not the raw hex.
4. **Red is reserved for destructive/error states and a wrong quiz answer** — do not use it decoratively.
5. **Keep text at 4.5:1 or better** on every surface it sits on; add new pairs to the theme test.
6. **Follow the surface roles** — `background` for the page, `card` for content groups, `container` for tonal fills and navigation, `line` for edges.
