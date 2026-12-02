# Thiruppugazh App — Color Guide

## Design Language

The v2 **"Calm"** palette (1.9 redesign): one forest green, soft mint surfaces, no decoration. Material 3, with full light/dark support. Every colour has a deliberate light and dark counterpart. Yellow appears only where a verse is highlighted.

Source of truth: `lib/theme/app_theme.dart`. `AppColors` holds the values, `_buildTheme` applies one palette to every component (so light and dark set exactly the same things), and `AppColorExtension` exposes the colours Material has no slot for. Design reference: `design/Thiruppugazh-design-handoff/` (v2 Calm).

The dark background is deliberately lifted from the mockup's near-black (`#0F1C14`) to a deep forest green, with the surfaces above it lifted to match (owner's decision, 2026-12-02).

---

## Core Palette

| Token (light / dark) | Light | Dark | Role |
|---|---|---|---|
| `background` / `dbackground` | `#F0F6EC` | `#15281C` | Scaffold, app bar |
| `container` / `dcontainer` | `#E2EDDD` | `#243B2D` | Navigation bar and rail, tiles, tonal fills |
| `card` / `dcard` | `#FFFFFF` | `#1C3224` | Cards, grouped lists, dialogs, sheets, menus |
| `line` / `dline` | `#D3DFCE` | `#335040` | Dividers, card and chip borders |
| `text` / `dtext` | `#14261A` | `#E8F0E6` | Body text |
| `textMedium` / `dtextMedium` | `#3E5143` | `#BCCABD` | Secondary text and icons (`onSurfaceVariant`), unselected nav |
| `textMuted` / `dtextMuted` | `#586B5D` | `#97A99A` | Timestamps, counts, hints, input borders |
| `textHigh` / `dtextHigh` | `#1E6B3B` | `#7FD08F` | Headings, text buttons, selected tab label |
| `accent` / `daccent` | `#1E6B3B` | `#7FD08F` | Primary: filled buttons, FABs, switches, sliders, progress |
| `onAccent` / `donAccent` | `#FFFFFF` | `#06200E` | Text and icons on the accent |
| `accentSoft` / `daccentSoft` | `#CFE6D2` | `#24543A` | Selected nav pill, chip, segment; primary container |
| `highlight` / `dhighlight` | `#FFE7A0` | `#6A5A14` | Highlighted verse background (opaque) |
| `destructive` | `#F44336` | `#F44336` | Delete actions and error text |

`AppColorExtension` fields: `container`, `card`, `textHigh`, `textMuted`, `line`, `primarySoft`, `highlight`.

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

Set explicitly in `_buildTheme`: app bar, cards (no elevation, 16 px radius, `line` border), dialogs, bottom sheets, popup menus, filled/elevated/text/outlined/icon buttons, FAB, chips, segmented buttons, switches, checkboxes, radios, sliders, progress indicators, tab bars (selected label `textHigh` with an `accent` indicator, unselected `textMuted`), list tiles, text fields, text selection, navigation bar and rail (`container` background, `accentSoft` pill, selected label bold `text`).

---

## Contrast

`test/theme/app_theme_test.dart` checks, for both themes, that `text`, `textMedium`, `textMuted` and `textHigh` reach 4.5:1 on `background`, `card` and `container`, and that text on the accent, on `accentSoft` and on the highlight is above 4.5:1. `test/ui/accessibility_test.dart` checks the real screens.

---

## Rules for New Apps

1. **Define all colors centrally** — never use raw `Color(0xFF...)` in UI widgets. Define in an `AppColors` class and expose via `ThemeExtension`.
2. **Always pair light/dark values** — every color token needs a counterpart for the opposite mode.
3. **Use `colorScheme.surface` for scaffold backgrounds**, not the raw hex.
4. **Red is reserved for destructive/error states only** — do not use it decoratively.
5. **Keep text at 4.5:1 or better** on every surface it sits on; add new pairs to the theme test.
6. **Follow the surface roles** — `background` for the page, `card` for content groups, `container` for tonal fills and navigation, `line` for edges.
