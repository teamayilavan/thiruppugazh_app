# Interaction map and bug audit, 26 December 2026

What a user can do on each page, what the app does, and what happens with bad input, hurried
taps and interruptions. Branch `feature/learn-and-play`, before v2. **All 14 bugs below were fixed the same day;** the map describes the app before the fixes.

**How each point was checked:** E = seen on the emulator (profile build). T = throwaway test on
the real code. D = checked in the song data. R = read in the code only, not run.
"OK" rows marked R are what the code says, not something seen.

## Bugs, most serious first

| # | What goes wrong | Checked | In 1.9.0? | Proposed fix |
|---|---|---|---|---|
| 1 | **Damaged database + home-screen widget: all user data is deleted.** The widget opens the database with Android's default error handler, which deletes a damaged file before the app can rescue it. Defeats release blocker 2. | E | same code | Open it with a handler that does nothing (`TodaysSongWidget.kt`) |
| 2 | **Import on a tablet: spinner never ends and the More page is gone.** The data is imported, but the app looks frozen until restarted. The spinner opens on the outer navigator; the close acts on the tab's own. | E, T | same code | Close the spinner's own route (`backup_service.dart`) |
| 3 | **Back during an import on a phone: blank app.** Back closes the spinner, then the finished import closes the whole app page. | T | same code | Same fix, and ignore Back while importing |
| 4 | **A note that cannot be saved is lost without a word** (for example, storage full). | T | same code | Keep the text, show a message (`song_detail_screen.dart`) |
| 5 | **Back or the X on a half-written note throws it away without asking.** | T | same code | Ask "Discard?" only when the text changed |
| 6 | **Search shows the wrong songs.** (a) A slow old search replaces a newer one. (b) Clearing the box within half a second still brings results. (c) After clearing, tapping a filter brings the old results back. | T | same code | Number the searches; clear the timer and the remembered query (`search_screen.dart`; (a) also in `pick_song_screen.dart`, R) |
| 7 | **Search spinner never ends if the database read fails.** | T | same code | Catch it and show a message |
| 8 | "No results" and the worried peacock flash while the first word is still being typed. | T | text yes | Show it only after a search has finished |
| 9 | **Home keeps yesterday's prayer and song** when the app stays open past midnight. The widget and reminder show the new ones. | E | not checked | Reload on return and on a new day (`today_card.dart`) |
| 10 | **A song link or widget tap from a closed app opens the song page twice.** | E | same code | Use only the link stream (`main_wrapper.dart`) |
| 11 | Favorites and category lists do not change after a song is removed from its own page, until pulled down. | T | same code | Reload when the repository changes (`song_list_screen.dart`) |
| 12 | A pasted link that ends in `)` is saved without it, so it opens the wrong page (common on Wikipedia). | T | same code | Drop `)` only when it has no partner (`link_utils.dart`) |
| 13 | Listen keeps playing through the speaker when headphones are pulled out. | R | new in v2 | Pause on Android's "becoming noisy" signal (`KuyilVoice.kt`) |
| 14 | Listen pauses for any short sound and does not start again; many quick taps on lines queue up, so the last one waits. | R | new in v2 | Resume after a short loss; drop queued lines |

**Needs an owner decision:** in 1,166 songs the English word-split is shorter than the Tamil; in
about 1,131 the first part is missing (D). It shows on the song page in English.

**Small, can wait (all R):** dates are in English style in the Tamil app; reminders already set
keep the old language until the app is next opened; the favorite message and shared link use the
Tamil title for English readers; the reminder switch can look on after moving to a phone where
notifications are not allowed; Listen goes on behind another page; if Home cannot read the songs
it says "no songs" instead of offering a retry; a failed highlight shows no message; "that
category exists" appears behind the open dialog.

## After the fixes

- On the emulator: a damaged database survives a widget refresh and the app then rescues it with
  every favorite and note; a link from closed opens one page; Home changes at the new day; import
  at tablet size returns to More; Listen waits for a ringing call, goes on after it, and stops for
  "headphones pulled out" (simulated).
- Tests: `import_progress_test`, `note_sheet_test`, `today_card_new_day_test`, and new cases in the
  search, song list, listen controller and link tests. The widget, link and headphone fixes are
  native or plugin behaviour and have no automatic test.

## The map

### Opening and leaving

| User does | App does | Bad or interrupted | Result |
|---|---|---|---|
| Opens the app | Home | Update from 1.9.0 with data | OK, all data the same (E) |
| | | Damaged database | App rescues it; with the widget, bug 1 |
| Taps a song link | Opens the song | App closed | Bug 10 |
| Taps the widget | Opens today's song | App closed | Bug 10 |
| Taps a reminder | Today's song, or practice | App closed or open | OK (R) |
| Back on a tab | Asks before leaving | | OK (E) |
| Turns the phone, changes theme or font | Page stays as it was | In the middle of anything | OK: Android does not restart the page (R); turned at random in the stress test (E) |
| Leaves it open overnight | | New day | Bug 9; practice does follow the new day (test suite) |

### Home, search and lists

| User does | App does | Bad or interrupted | Result |
|---|---|---|---|
| Taps a song | Opens it | Taps twice fast | OK, one page (T) |
| Random song | Opens one | Taps again while loading | OK, ignored (R) |
| Types a search | Results after half a second | Types on, clears, or changes a filter | Bugs 6 and 8 |
| | | `%`, `_`, quotes, very long text | OK, taken literally, cut at 100 letters (R) |
| | | All filters off | "No results" (R) |
| | | Read fails | Bug 7 |
| Opens a temple | Its songs | Read fails | OK, message and retry (R) |
| Opens Favorites or a category | Its songs | Removes one from the song page | Bug 11 |

### Categories

| User does | App does | Bad or interrupted | Result |
|---|---|---|---|
| Creates or renames | Saves | Empty, 1 letter, over 50, only signs, name already used | OK, refused with a reason (R) |
| | | Taps Save twice | OK, button is off while saving (R) |
| Deletes | Asks, then deletes; songs stay | | OK (R) |
| Adds a song to categories | Saves ticks and new names | Fails half-way | Message shown; ticks made before the failure stay (R) |

### Song page

| User does | App does | Bad or interrupted | Result |
|---|---|---|---|
| Heart | Adds or removes, with a message | Fails | OK, message (R) |
| Highlights | Marks the lines | Fails | No message (small list) |
| Writes a note | Saves; an empty note is deleted | Tap outside or swipe | OK, stays open (R) |
| | | Back or X | Bug 5 |
| | | Save fails | Bug 4 |
| Adds a link | Saves | Not a link, `javascript:`, a name and password in it, same link again | OK, refused with a reason (T, R) |
| | | Ends in `)` | Bug 12 |
| Opens a web link | Asks first, names the site | No browser | OK for saved links, message (R) |
| Shares a link into the app | Pick a song, saved once | Taps two songs | OK, second ignored (R) |

### Listen

| User does | App does | Bad or interrupted | Result |
|---|---|---|---|
| Plays with English lyrics | English lines, word follows | Song has no English | Tamil lines with a note (test suite) |
| Taps many lines fast | Plays the last | | Late (bug 14) |
| Call or other sound | Pauses | | Does not resume (bug 14) |
| Pulls headphones out | | | Bug 13 |

### Learn, practice and quiz

| User does | App does | Bad or interrupted | Result |
|---|---|---|---|
| Practises | Each verse is saved as it is answered | App killed or Back | OK, only the verse on screen is asked again (R) |
| Quick round | Mixed questions | Taps twice | OK, one round (R) |
| | | No songs can be read | OK, opens empty and says so (R) |
| Learn page | Loads | Read fails | OK, message and retry (R) |

### Settings, backup and reminders

| User does | App does | Bad or interrupted | Result |
|---|---|---|---|
| Reminder on | Asks permission | Refused | OK, stays off and says why (R) |
| Exports | "Save to" or share | Cancels | OK, says nothing (R) |
| Imports | Shows what is in it, asks, merges | Not a backup | OK, clear message, nothing changed (E) |
| | | Over 5 MB, wrong version, unknown songs | OK, refused, or skipped and counted (R) |
| | | Fails half-way | OK for data, all undone (R) |
| | | On a tablet | Bug 2 |
| | | Back while importing | Bug 3 |
| | | Backup older than the notes on the phone | Older notes replace newer ones; the dialog says so |

## Random-touch test

1,100 random touches, swipes, turns and app switches on the emulator: no crash, no freeze, no
error in the log (E). An earlier run stopped with "not responding" on three apps, one of them
Android itself, while the full test suite was using the computer and with trackball events
flooding in; it did not come back in the quiet run.

## Not checked

A real phone or tablet, a real call, headphones, full storage on a device, Android versions other
than API 36, a screen reader, and folding a phone while a page is open.
