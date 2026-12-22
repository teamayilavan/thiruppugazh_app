# Mascot in the app: plan

Status: **built and pushed on `feature/learn-and-play`, 16 December 2026** (owner's go-ahead given).
The switch and provider, `MascotFace`, 10 pictures in `assets/mascot/`, and the placements below are
in. Not built: the practice reminder card (it is only a settings switch, no text card to put a face
beside) and a first-open moment. Wing-hands: the owner asked for the namaskaram face, so that one
panel is used; the other hand panels (thinking, yawn, happy tears, thumbs up, oops) are still held.

## What is in the app (as built)

| Place | Face |
|---|---|
| Empty Highlights / Notes / Links | calm / writing / listening |
| Empty Favorites / an empty category | waiting / reading |
| Categories with none of your own | reading |
| Search: nothing typed (and above recent searches) / no results | searching / worried |
| Songs I'm learning, empty | starry |
| Learn, Done for today | starry; namaskaram when a song became by heart; open fan when a level was completed |
| Learning path, first visit (nothing begun) | singing, above one line about the path |
| A completed level's page | open fan |
| Quiz result: all right / half or more / fewer | winning / laugh / wink |
| Credits (top) | namaskaram |
| Contact (top) | wink |
| Settings, between the About links and the lock line | open fan, 230 px, no bottom fade |

**In the course (16 December 2026, owner approved):** the rarer the moment, the more he makes of it.
The open fan is no longer only in Settings: it also marks a completed level (12 times at most).
He stays off practice and recitation cards, the Learn tab, level rows and the "Your current songs
come first" line.

The Settings row **Show the peacock** has no leading icon. Sizes: 170 to 190 px in empty states and
the quiz result. Home's "Today's prayer" card is not the mascot but shipped alongside: two words and
an ellipsis, with the folded-hands emoji.

A clickable demo of the placements below was made as a private artifact, "Mascot in the app".

## What he is, and what he is not

A young devotee peacock, a friend and fellow learner. A quiet companion, not a game character.

- **No points, streaks, counts or leaderboards.** The mascot brief mentions "streaks" and
  "milestones"; the app drops streaks (`CLAUDE.md`, Product principles).
- **Never scolds,** never blocks a screen, never interrupts reading or chanting.
- **Opt-out for everyone.** One switch in Settings hides him everywhere.
- **Never on the song page, the chanting screen or the quiz questions.** Those are for the text.
- Iconography rules from the mascot repo hold: horizontal vibhuti, Vel always respected, no text
  inside images, no human hands.

## Where he appears (original plan; see "What is in the app" above for what was built)

| # | Place | Image | Rule |
|---|---|---|---|
| 1 | Learn: "Done for today" (`learning_session_screen.dart`, `_finished`) | starry | once, when practice is finished |
| 2 | Empty states (`EmptyHint`: favourites, notes, highlights and similar) | calm | replaces the faint icon only when the mascot is on |
| 3 | Quiz result | laugh for a good score, a softer face for a low one | result screen only, never per answer |
| 4 | Practice reminder card (`practice_reminder_card.dart`) | singing | small, beside the text; the notification stays plain text |
| 5 | Settings: the switch row | wink | optional |
| 6 | First open and About | fan (open tail) | rare on purpose; the signature move |

Later, if wanted: Scriptures story pages, a Play Store listing and social posts (the last two
need no app code).

## The switch

- **Setting:** "Show the peacock" in Settings, on by default. Hint: "A friendly face in quiet
  moments. Turn off to hide him everywhere." (draft; Tamil to be written and reviewed.)
- **Provider:** `MascotProvider` modelled on `KeepScreenOnProvider` (loads in the constructor,
  saves on change, `notifyListeners()` never during build).
- **New preference key only:** `show_mascot` (`AppConstants.showMascotPrefsKey`). No existing key
  renamed or reused.
- **Off means off:** the widget returns the plain icon the screen used before; no layout shift
  beyond the icon's own size.
- **Backup:** the app's settings are not part of backup export today (only user data), so this key
  follows the other preferences and stays covered by Auto Backup. Confirm in
  `backup_service.dart` before building; if settings are exported, add the key additively
  (backup `version` stays 1).
- **No schema change, no DB migration.**

## How the pictures are made

Source: the approved sheets in `Ayilavan_Mascot/approved/` (`expressions-everyday.png`,
`expressions-devotion.png`, `fan-front.png`).

1. Cut each panel out of the sheet, make the white background transparent (the white mask and
   vibhuti stay, because only white connected to the border is removed), trim, export WebP or PNG.
2. Sizes: about 256 px for faces (shown at 80 to 160 dp), 640 px for the fan. Keep the pack under
   about 1 MB for 10 to 12 images.
3. The sheet panels are cropped at the chest. The widget fades the bottom edge (a short gradient
   mask) so the cut never shows.
4. Script lives in the mascot repo (`tools/`) so the pictures can be rebuilt; the app repo only
   holds the outputs in `assets/mascot/`.
5. Remove the Gemini sparkle watermark if it shows on any chosen panel (the brief notes it).

Image set, first slice: calm, starry, laugh, wink, singing, sparkle, surprised, worried, sad,
fan. Panels where a wing is drawn as a hand (thinking, yawn, namaskaram, happy tears, thumbs
up, oops) are **held until the owner decides** the wing-hands question, which is still open in
the mascot repo.

## Code sketch (for the go-ahead)

- `lib/providers/mascot_provider.dart`: the switch (above).
- `lib/ui/widgets/mascot_face.dart`: `MascotFace(face, size, fallbackIcon)`. Returns the image when
  the switch is on, otherwise the fallback icon. Decorative: `excludeFromSemantics: true`, since
  the screen's text carries the meaning. Uses `precacheImage` only for the Learn screen.
- `lib/ui/widgets/empty_hint.dart`: optional `mascot` parameter; falls back to the icon.
- `lib/ui/screens/settings_screen.dart`: the switch row (a `SwitchListTile` with a
  `MergeSemantics` hint, like keep-screen-on).
- `lib/main.dart`: register the provider.
- `lib/l10n/app_en.arb` and `app_ta.arb`: switch title and hint, then `flutter gen-l10n`.
- `assets/mascot/*.webp`, `pubspec.yaml` asset line.
- `CHANGELOG.md` `[Unreleased]`.
- No new package. No animation in this phase.

## Tests

- Provider: default on; saved and reloaded; off persists; no notify during build.
- Widget: `MascotFace` shows the image when on and the icon when off; `EmptyHint` both ways.
- Screens: Settings switch toggles the empty state in a favourites screen.
- Layout in Tamil and at large text is fixed at 90% (by design); check the 300 dp phone width.
- `flutter analyze` clean, `flutter test` passes; debug APK on `Medium_Phone_API_36`: light and
  dark, English and Tamil, switch on and off, plus the empty states and the Learn finish card.
  State plainly what was and was not checked.

## Order of work

1. Owner picks the first set of faces and decides the wing-hands question (or we use only
   feather-wing faces).
2. Cut and ship the pack in the mascot repo; review on a dark background.
3. Provider, widget, switch, strings, then placements 2, 1, 4, 3, 6 in that order (simplest
   first). Small commits.
4. Pre-release pass together with the Learn pre-release checks (see `session-2026-12-15.md`).

## Open questions for the owner

1. **Name.** He is unnamed. Until then the UI never names him ("the peacock").
2. **Wing-hands:** allow the cartoon wing-hand gestures, or use only strict feathered wings?
3. **Tamil wording** for the switch and captions (the demo's Tamil is a draft).
4. **Default:** on (proposed) or off until the user turns him on?
5. **Phase 2 animation** (Rive or Lottie, redrawn as layered vector art): out of scope here.
6. **Stickers and the pose sheet:** blocked on the Gemini credits in the mascot repo; not needed
   for this plan.

## Whole-body pictures and stickers (22 December 2026)

- Quiz result: `well-done` (half or more right), `dont-worry` (most missed); `winning` stays for all right.
- End of practice: `om-saravanabava` on an ordinary day, `arogara` when a song becomes by heart.
- Credits: `vanakkam`. Couldn't-load pages: `sorry`. Contact keeps the wink (owner's choice).
- `laugh` and `namaskaram` were removed.
- The app pictures are 600 px cuts from `Ayilavan_Mascot/inbox/06-stickers/sheet-*.png`
  (`key` and `split` from that folder's `tools/stickers.py`); `approved/app/full` is only 360 px.
- Stickers: Settings → Stickers (Android, hidden with the peacock). Pack in `assets/stickers/`.
  If the drawings change, bump `image_data_version` in `contents.json`.
  The owner tried it on a phone on 22 December: working as expected.
