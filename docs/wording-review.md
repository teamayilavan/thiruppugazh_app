# Wording review (release 1.9.0)

Updated 2 December 2026, after the dialogs, Export, Contact and Credits changes: every string in the app today, so the review can be done in one pass. 

Every piece of text the app shows, in English and Tamil, for the step 8 review of the v2 Calm redesign. Generated from `lib/l10n/app_en.arb` and `app_ta.arb` (compared with `main`), plus the text that lives outside them. Nothing here has been changed in the app yet.

**How to review:** read each table; where something should change, write it in the **Decision** column (for example `ok`, `use suggestion`, or your own wording in either language). Rows you leave empty stay as they are.

- 259 strings in use, grouped by screen. **Status:** New = added by the redesign, Changed = reworded by the redesign (old text shown), empty = unchanged since 1.8.
- 58 suggestions from Claude, mostly: the page is now "More" not "Settings", one word per idea (reminder, highlights), and sentence case like the redesigned screens.
- 32 strings no longer shown anywhere (end of the file), plus the privacy policy, the home-screen widget and the notification text, which are not in the ARB files.

## Contents

- [App shell](#app-shell) (12)
- [Home](#home) (19)
- [Song page](#song-page) (40)
- [Links](#links) (4)
- [Chanting](#chanting) (17)
- [Temples](#temples) (6)
- [Categories](#categories) (25)
- [Library](#library) (13)
- [Search](#search) (9)
- [Share into app](#share-into-app) (3)
- [More](#more) (34)
- [Contact](#contact) (8)
- [Credits](#credits) (13)
- [Discover](#discover) (34)
- [Backup](#backup) (13)
- [Reminder](#reminder) (2)
- [Errors](#errors) (2)
- [Used on several screens](#used-on-several-screens) (5)
- [Text outside the ARB files](#text-outside-the-arb-files)
- [Privacy policy](#privacy-policy)
- [Not used any more](#not-used-any-more) (32)

## App shell

| Key | English | Tamil | Status | Suggestion | Decision |
|---|---|---|---|---|---|
| `songs` | Songs | பாடல்கள் |  |  | |
| `categories` | Categories | வகைகள் |  |  | |
| `myLibrary` | Library | தொகுப்பு |  |  | |
| `temples` | Temples | கோயில்கள் |  |  | |
| `more` | More | மேலும் |  |  | |
| `exitAppTitle` | Exit App? | செயலியை வெளியேற? |  | Sentence case: "Exit app?" | |
| `exitAppMessage` | Are you sure you want to close Thiruppugazh? | திருப்புகழ் செயலியை மூட விரும்புகிறீர்களா? |  |  | |
| `exitApp` | Exit | வெளியேறு | New | New (Exit app? dialog button) | |
| `linkAddedToSong` | Link added to {song} | {song} பாடலில் இணைப்பு சேர்க்கப்பட்டது |  |  | |
| `sharedLinkNotFound` | No web link found in what you shared. | நீங்கள் பகிர்ந்ததில் இணைய இணைப்பு எதுவும் இல்லை. |  |  | |
| `linkAlreadyAdded` | This song already has that link. | இந்தப் பாடலில் அந்த இணைப்பு ஏற்கனவே உள்ளது. |  |  | |
| `selectSongToRead` | Choose a song to read it here | இங்கே படிக்க ஒரு பாடலைத் தேர்ந்தெடுக்கவும் |  |  | |

## Home

| Key | English | Tamil | Status | Suggestion | Decision |
|---|---|---|---|---|---|
| `thiruppugazhTitle` | Thiruppugazh | திருப்புகழ் |  |  | |
| `noSongsFound` | No songs found in the database. | தரவுத்தளத்தில் பாடல்கள் எதுவும் இல்லை. |  | Users don't know about a database: "No songs found." | |
| `tuneNotAvailable` | Tune not available | சந்தம் கிடைக்கவில்லை |  |  | |
| `globalSearch` | Global Search | உலகளாவிய தேடல் |  | Shown as the search button's label: just "Search" / தேடல் ("Global" / உலகளாவிய adds nothing) | |
| `searchByTitleOrLyrics` | Search by title or lyrics... | தலைப்பு அல்லது பாடல்வரிகளால் தேடு... |  | Use one ellipsis character "…" instead of "..." | |
| `randomSong` | Random song | சீரற்ற பாடல் |  |  | |
| `tapToViewRandomSong` | Tap to view a random song | ஒரு சீரற்ற பாடலைக் காண தட்டவும் |  |  | |
| `todaysSong` | Today's Song | இன்றைய பாடல் |  | Sentence case: "Today's song" (the widget already says this) | |
| `tapToViewTodaysSong` | Tap to view today's song | இன்றைய பாடலைக் காண தட்டவும் |  |  | |
| `loading` | Loading | ஏற்றப்படுகிறது |  |  | |
| `thiruppugazhHeroImage` | Thiruppugazh hero image | திருப்புகழ் முகப்பு படம் |  |  | |
| `tapToViewSongDetails` | Tap to view song details | பாடல் விவரங்களைக் காண தட்டவும் |  |  | |
| `continueWhereLeftOff` | Continue where you left off | விட்ட இடத்திலிருந்து தொடரவும் |  |  | |
| `continueChantingAt` | Chanting: {current} of {total} | பாராயணம்: {total} இல் {current} |  |  | |
| `errorLoadingRandomSong` | Couldn't load a song. Please try again. | பாடலை ஏற்ற முடியவில்லை. மீண்டும் முயலவும். |  |  | |
| `recentlyRead` | Recently read | சமீபத்தில் படித்தவை |  |  | |
| `homeRecent` | Recent | சமீபத்தியவை | New |  | |
| `allSongsCount` | All songs ({count}) | அனைத்துப் பாடல்கள் ({count}) | New |  | |
| `recentEmpty` | Songs you open will appear here. | நீங்கள் திறக்கும் பாடல்கள் இங்கே தோன்றும். | New |  | |

## Song page

| Key | English | Tamil | Status | Suggestion | Decision |
|---|---|---|---|---|---|
| `temple` | Temple | திருத்தலம் |  |  | |
| `lyrics` | Lyrics | பாடல் |  |  | |
| `wordSeparatedLyrics` | Word-separated Lyrics | பதம் பிரித்தது |  | Sentence case: "Word-separated lyrics" | |
| `meaning` | Meaning | பொருள் |  |  | |
| `searchOnYouTube` | Search on YouTube | YouTube இல் தேடு |  |  | |
| `openKaumaramPage` | Open Kaumaram Page | கௌமாரம் பக்கத்தை திற |  | Sentence case: "Open Kaumaram page" | |
| `openMayuragiriPage` | Open Mayuragiri Page | மயூரகிரி பக்கத்தை திற |  | Sentence case: "Open Mayuragiri page" | |
| `addToCategories` | Add to Categories | வகைகளில் சேர் |  | Sentence case: "Add to categories" | |
| `songAddedToFavorites` | Song {songTitle} added to Favorites | பாடல் {songTitle} பிடித்தவையில் சேர்க்கப்பட்டது |  | "Added {songTitle} to Favorites" | |
| `songRemovedFromFavorites` | Song {songTitle} removed from Favorites | பாடல் {songTitle} பிடித்தவையிலிருந்து அகற்றப்பட்டது |  | "Removed {songTitle} from Favorites" | |
| `categoriesUpdated` | Categories updated for {songTitle} | {songTitle} க்கான வகைகள் புதுப்பிக்கப்பட்டன |  |  | |
| `couldNotLaunchYouTube` | Could not launch YouTube for {songTitle} | {songTitle} க்கு YouTube ஐ திறக்க முடியவில்லை |  | Match the newer style: "Couldn't open YouTube" | |
| `couldNotLaunchUrl` | Could not launch the custom URL | தனிப்பயன் URL ஐ திறக்க முடியவில்லை |  | "Couldn't open this link" (same as linkCouldNotOpen) | |
| `invalidUrl` | Invalid URL | தவறான URL |  |  | |
| `errorUpdatingFavorite` | Error updating favorite | பிடித்தவையை புதுப்பிப்பதில் பிழை |  | "Couldn't update Favorites. Please try again." | |
| `errorUpdatingCategories` | Error updating categories | வகைகளை புதுப்பிப்பதில் பிழை |  | "Couldn't update categories. Please try again." | |
| `englishLyricsUnavailable` | English not available — showing Tamil | ஆங்கிலம் இல்லை — தமிழில் காட்டப்படுகிறது |  |  | |
| `songNote` | Song Note | பாடல் குறிப்பு |  | Sentence case: "Song note" | |
| `enterThoughts` | Enter your thoughts here! | உங்கள் எண்ணங்களை இங்கே உள்ளிடவும்! |  | Calmer: "Write your note here" | |
| `shareText` | Share Text | உரையைப் பகிர் |  | Sentence case: "Share text" | |
| `shareLink` | Share Link | இணைப்பைப் பகிர் |  | Sentence case: "Share link" | |
| `searchInGoogle` | Search in Google | Google இல் தேடு |  |  | |
| `removeFromFavorites` | Remove from favorites | பிடித்தவையிலிருந்து நீக்கு |  |  | |
| `addToFavorites` | Add to favorites | பிடித்தவையில் சேர் |  |  | |
| `tapToToggleFavorite` | Tap to toggle favorite status | பிடித்தவை நிலையை மாற்ற தட்டவும் |  |  | |
| `tapToAddCategories` | Tap to add song to categories | வகைகளில் சேர்க்க தட்டவும் |  |  | |
| `checkOutSong` | Check out "{songTitle}" on the Thiruppugazh App! | திருப்புகழ் செயலியில் "{songTitle}" பாடலைப் பாருங்கள்! |  |  | |
| `tapToOpenInApp` | Tap to open in app: | செயலியில் திறக்க தட்டவும்: |  |  | |
| `getTheAppHere` | Get the app here: | செயலியை இங்கே பெறவும்: |  |  | |
| `title` | Title | தலைப்பு |  |  | |
| `addLink` | Add Link | இணைப்பைச் சேர் |  | Sentence case: "Add link" (Discover and hints quote it, update those too) | |
| `linkUrl` | Link (URL) | இணைப்பு (URL) |  |  | |
| `linkLabelOptional` | Label (optional) | பெயர் (விருப்பம்) |  |  | |
| `pasteLink` | Paste | ஒட்டு |  |  | |
| `linkInvalid` | Enter a valid web link starting with http:// or https:// | http:// அல்லது https:// உடன் தொடங்கும் சரியான இணைய இணைப்பை உள்ளிடவும் |  |  | |
| `chantingMode` | Chanting mode | பாராயண முறை |  |  | |
| `couldNotLaunchGoogle` | Could not launch Google for {songTitle} | {songTitle} க்காக Google ஐத் திறக்க முடியவில்லை |  | Match the newer style: "Couldn't open Google" | |
| `couldNotLaunchMayuragiri` | Could not launch Mayuragiri | Mayuragiri ஐத் திறக்க முடியவில்லை |  | Match the newer style: "Couldn't open Mayuragiri" | |
| `previousSong` | Previous song | முந்தைய பாடல் |  |  | |
| `nextSong` | Next song | அடுத்த பாடல் |  |  | |

## Links

| Key | English | Tamil | Status | Suggestion | Decision |
|---|---|---|---|---|---|
| `openExternalLink` | Open External Link | வெளிப்புற இணைப்பைத் திற |  | Sentence case: "Open link?" | |
| `openExternalLinkConfirmation` | You are about to visit {domain}. Continue? | நீங்கள் {domain} க்குச் செல்லப்போகிறீர்கள். தொடரவா? |  |  | |
| `open` | Open | திற |  |  | |
| `deleteLinkConfirmation` | Are you sure you want to remove this link? | இந்த இணைப்பை நிச்சயமாக நீக்க விரும்புகிறீர்களா? |  |  | |

## Chanting

| Key | English | Tamil | Status | Suggestion | Decision |
|---|---|---|---|---|---|
| `tune` | Tune | சந்தம் |  |  | |
| `increaseLyricsFontSize` | Increase lyrics font size | பாடல் வரிகளின் எழுத்துருவை பெரிதாக்கு |  | Match the More slider: "Larger lyric text" | |
| `decreaseLyricsFontSize` | Decrease lyrics font size | பாடல் வரிகளின் எழுத்துருவை சிறிதாக்கு |  | Match the More slider: "Smaller lyric text" | |
| `chantManual` | Manual | கைமுறை |  |  | |
| `chantAuto` | Auto | தானியங்கி |  |  | |
| `chantPace` | Time per verse | ஒவ்வொரு பகுதிக்கும் நேரம் |  |  | |
| `chantSeconds` | {seconds}s | {seconds} வி |  |  | |
| `chantPlay` | Play | இயக்கு |  |  | |
| `chantPause` | Pause | நிறுத்து |  |  | |
| `chantPrevious` | Previous verse | முந்தைய பகுதி |  |  | |
| `chantNext` | Next verse | அடுத்த பகுதி |  |  | |
| `chantProgress` | {current} of {total} | {total} இல் {current} |  |  | |
| `chantFinished` | Song complete | பாடல் நிறைவு |  |  | |
| `chantStartAgain` | Start again | மீண்டும் தொடங்கு |  |  | |
| `chantDone` | Done | முடிந்தது | New |  | |
| `chantShowTune` | Show tune | சந்தம் காட்டு |  |  | |
| `chantOneMinute` | 1 min | 1 நிமி |  |  | |

## Temples

| Key | English | Tamil | Status | Suggestion | Decision |
|---|---|---|---|---|---|
| `noTemplesFound` | No temples found | கோயில்கள் எதுவும் காணப்படவில்லை |  |  | |
| `arupadaiVeedu` | Arupadai Veedu | அறுபடை வீடு |  |  | |
| `arupadaiVeeduSubtitle` | The six sacred abodes of Lord Murugan | முருகப் பெருமானின் ஆறு படை வீடுகள் |  |  | |
| `noSongsFoundForTemple` | No songs found for this temple | இந்த கோயிலுக்கான பாடல்கள் எதுவும் இல்லை |  |  | |
| `failedToLoadTemples` | Failed to load temples | கோயில்களை ஏற்றுவதில் தோல்வி |  |  | |
| `allTemplesCount` | All temples ({count}) | அனைத்துக் கோயில்கள் ({count}) | New |  | |

## Categories

| Key | English | Tamil | Status | Suggestion | Decision |
|---|---|---|---|---|---|
| `createCategory` | Create Category | வகை உருவாக்கு |  | Sentence case: "Create category" | |
| `save` | Save | சேமி |  |  | |
| `noCategoriesFound` | No categories found. | வகைகள் எதுவும் இல்லை. |  |  | |
| `createNewCategory` | Create New Category | புதிய வகையை உருவாக்கு |  | Sentence case: "New category" (same as the button) | |
| `categoryName` | Category Name | வகையின் பெயர் |  | Sentence case: "Category name" | |
| `pleaseEnterCategoryName` | Please enter a category name. | தயவுசெய்து வகையின் பெயரை உள்ளிடவும். |  |  | |
| `categoryMinLength` | Category name must be at least 2 characters. | வகையின் பெயர் குறைந்தது 2 எழுத்துக்கள் இருக்க வேண்டும். |  |  | |
| `categoryMaxLength` | Category name must not exceed 50 characters. | வகையின் பெயர் 50 எழுத்துக்களுக்கு மேல் இருக்கக்கூடாது. |  |  | |
| `enterValidCategoryName` | Please enter a valid category name. | தயவுசெய்து சரியான வகையின் பெயரை உள்ளிடவும். |  |  | |
| `categoryExists` | A category with this name already exists. | இந்த பெயரில் ஏற்கனவே ஒரு வகை உள்ளது. |  |  | |
| `errorCreatingCategory` | Error creating category | வகையை உருவாக்குவதில் பிழை |  | "Couldn't create the category. Please try again." | |
| `create` | Create | உருவாக்கு |  |  | |
| `failedToLoadSongs` | Failed to load songs | பாடல்களை ஏற்றுவதில் தோல்வி |  |  | |
| `failedToLoadCategories` | Failed to load categories | வகைகளை ஏற்றுவதில் தோல்வி |  |  | |
| `errorUpdatingCategory` | Error updating category | வகையை புதுப்பிப்பதில் பிழை |  | "Couldn't update the category. Please try again." | |
| `renameCategory` | Rename Category | வகையை மறுபெயரிடு |  | Sentence case: "Rename category" | |
| `deleteCategoryTitle` | Delete Category | வகையை நீக்கு |  | Sentence case: "Delete category" | |
| `deleteCategoryConfirmation` | Are you sure you want to delete "{categoryName}"? This action cannot be undone. | "{categoryName}" வகையை நிச்சயமாக நீக்க விரும்புகிறீர்களா? இச்செயலை ரத்து செய்ய முடியாது. |  |  | |
| `rename` | Rename | மறுபெயரிடு |  |  | |
| `customCategories` | Your categories | உங்கள் வகைகள் | Changed<br><sub>EN was: Custom Categories \| TA was: தனிப்பயன் வகைகள்</sub> |  | |
| `noCustomCategories` | You haven't created any categories yet | நீங்கள் இன்னும் எந்த வகையையும் உருவாக்கவில்லை | Changed<br><sub>EN was: No custom categories created \| TA was: தனிப்பயன் வகைகள் எதுவும் உருவாக்கப்படவில்லை</sub> |  | |
| `noSongsInCategory` | No songs found in "{name}". | "{name}" இல் பாடல்கள் எதுவும் இல்லை. |  |  | |
| `songCount` | {count, plural, =1{1 song} other{{count} songs}} | {count, plural, =1{1 பாடல்} other{{count} பாடல்கள்}} | New |  | |
| `newCategory` | New category | புதிய வகை | New |  | |
| `noCustomCategoriesHint` | Create one to group songs your way, such as songs to learn this month. | பாடல்களை உங்கள் விருப்பப்படி தொகுக்க ஒரு வகையை உருவாக்குங்கள்; எடுத்துக்காட்டாக, இந்த மாதம் கற்க வேண்டிய பாடல்கள். | New |  | |

## Library

| Key | English | Tamil | Status | Suggestion | Decision |
|---|---|---|---|---|---|
| `deleteNote` | Delete Note | குறிப்பை நீக்கு |  | Sentence case: "Delete note" | |
| `deleteNoteConfirmation` | Are you sure you want to delete this note? | இந்தக் குறிப்பை நிச்சயமாக நீக்க விரும்புகிறீர்களா? |  |  | |
| `highlights` | Highlights | சிறப்பம்சங்கள் |  | Tamil: சிறப்பம்சங்கள் here, வண்ணமிடல் in Discover, சிறப்பிடங்கள் in the privacy policy. Pick one | |
| `notes` | Notes | குறிப்புகள் |  |  | |
| `noHighlightsFound` | No highlights yet. | சிறப்பம்சங்கள் எதுவும் இல்லை. |  |  | |
| `noNotesFound` | No notes yet. | குறிப்புகள் எதுவும் இல்லை. |  |  | |
| `highlight` | Highlight | வண்ணமிடு |  |  | |
| `links` | Links | இணைப்புகள் |  |  | |
| `noLinksFound` | No links yet. | இணைப்புகள் எதுவும் இல்லை. |  |  | |
| `highlightsHint` | On a song, select some lines and choose Highlight. They will be gathered here. | ஒரு பாடலில் சில வரிகளைத் தேர்ந்தெடுத்து “வண்ணமிடு” என்பதைத் தொடவும். அவை இங்கே சேரும். |  |  | |
| `notesHint` | Use Song Note on any song to write a reflection. Your notes will be gathered here. | எந்தப் பாடலிலும் “பாடல் குறிப்பு” மூலம் உங்கள் எண்ணங்களை எழுதலாம். அவை இங்கே சேரும். |  |  | |
| `linksHint` | Use Add Link on a song, or share a link from YouTube or any app and choose Thiruppugazh. | ஒரு பாடலில் “இணைப்பைச் சேர்” என்பதைப் பயன்படுத்தவும்; அல்லது YouTube அல்லது வேறு செயலியிலிருந்து இணைப்பைப் பகிர்ந்து திருப்புகழைத் தேர்ந்தெடுக்கவும். |  |  | |
| `filterLibraryHint` | Filter by song or text | பாடல் அல்லது உரையால் வடிகட்டு |  |  | |

## Search

| Key | English | Tamil | Status | Suggestion | Decision |
|---|---|---|---|---|---|
| `startTypingToSearch` | Start typing to search | தேட தட்டச்சு செய்யவும் |  |  | |
| `searchFilterTitle` | Title | தலைப்பு |  |  | |
| `searchFilterLyrics` | Lyrics | பாடல் வரிகள் |  |  | |
| `searchFilterTemple` | Temple | திருத்தலம் |  |  | |
| `searchFilterKaumaramId` | Kaumaram ID | கௌமாரம் எண் |  |  | |
| `recentSearches` | Recent searches | சமீபத்திய தேடல்கள் |  |  | |
| `clearRecentSearches` | Clear | அழி |  |  | |
| `clearSearch` | Clear search | தேடலை அழி |  |  | |
| `searchResultCount` | {count, plural, =1{1 result} other{{count} results}} | {count, plural, =1{1 முடிவு} other{{count} முடிவுகள்}} | New |  | |

## Share into app

| Key | English | Tamil | Status | Suggestion | Decision |
|---|---|---|---|---|---|
| `linkSaveFailed` | Couldn't save the link. Please try again. | இணைப்பை சேமிக்க முடியவில்லை. மீண்டும் முயலவும். |  |  | |
| `pickSongForLink` | Pick a song for this link | இந்த இணைப்பிற்கான பாடலைத் தேர்ந்தெடுக்கவும் |  |  | |
| `searchSongsHint` | Search songs | பாடல்களைத் தேடு |  |  | |

## More

| Key | English | Tamil | Status | Suggestion | Decision |
|---|---|---|---|---|---|
| `theme` | Theme | கருப்பொருள் |  |  | |
| `light` | Light | ஒளி |  |  | |
| `dark` | Dark | இருள் |  |  | |
| `dailyReminder` | Daily notification | தினசரி அறிவிப்பு |  | Discover and the section say "reminder": "Daily reminder" / தினசரி நினைவூட்டல் | |
| `reminderTimeLabel` | Reminder time | நினைவூட்டல் நேரம் |  |  | |
| `reminderPermissionDenied` | Notifications are blocked for this app, so the reminder can't turn on. Allow notifications in system Settings and try again. | இந்த செயலிக்கான அறிவிப்புகள் தடுக்கப்பட்டுள்ளன, எனவே நினைவூட்டலை இயக்க முடியவில்லை. கணினி அமைப்புகளில் அறிவிப்புகளை அனுமதித்து மீண்டும் முயற்சிக்கவும். |  |  | |
| `language` | Language | மொழி |  |  | |
| `appLanguage` | App Language | பயன்பாட்டு மொழி |  | Sentence case: "App language" | |
| `lyricsLanguage` | Lyrics Language | பாடல் மொழி |  | Sentence case: "Lyrics language" | |
| `tamil` | Tamil | தமிழ் |  |  | |
| `english` | English | English |  |  | |
| `exportData` | Export | ஏற்றுமதி | Changed<br><sub>EN was: Export Data \| TA was: தரவை ஏற்றுமதி செய்</sub> |  | |
| `lastAutoBackupLabel` | Last automatic backup: {time} | கடைசி தானியங்கி காப்புப்பிரதி: {time} |  |  | |
| `lastAutoBackupNever` | Last automatic backup: not yet | கடைசி தானியங்கி காப்புப்பிரதி: இன்னும் இல்லை |  |  | |
| `exportSaveToFile` | Save to a file | கோப்பாகச் சேமி | New |  | |
| `exportSendCopy` | Send with another app | வேறு செயலி மூலம் அனுப்பு | New |  | |
| `privacyPolicy` | Privacy Policy | தனியுரிமைக் கொள்கை |  |  | |
| `checkForUpdates` | Check for updates | புதுப்பிப்புகளைச் சரிபார்க்க |  |  | |
| `couldNotOpenPlayStore` | Couldn't open Google Play | Google Play-ஐத் திறக்க முடியவில்லை |  |  | |
| `appVersion` | Version {version} ({build}) | பதிப்பு {version} ({build}) |  |  | |
| `viewSourceCode` | View Source Code on GitHub | GitHub-இல் மூலக் குறியீட்டைக் காண்க |  | Sentence case, shorter: "Source code on GitHub" | |
| `couldNotOpenGithub` | Couldn't open the GitHub repository | GitHub களஞ்சியத்தைத் திறக்க முடியவில்லை |  |  | |
| `keepScreenOnReading` | Keep the screen on while reading | படிக்கும்போது திரையை எரியவிடு |  |  | |
| `keepScreenOnReadingHint` | Stops the screen from dimming on a song page. Chanting mode always does this. | பாடல் பக்கத்தில் திரை மங்காமல் இருக்கும். பாராயண முறையில் எப்போதும் இவ்வாறே இருக்கும். |  |  | |
| `sectionAppearance` | Appearance | தோற்றம் | New |  | |
| `sectionReading` | Reading | வாசிப்பு | New |  | |
| `sectionReminder` | Reminder | நினைவூட்டல் | New |  | |
| `sectionYourData` | Your data | உங்கள் தரவு | New |  | |
| `sectionAbout` | About | பற்றி | New |  | |
| `themeSystem` | System | கணினி | New | Tamil கணினி reads as "computer"; maybe "கைப்பேசி அமைப்பு" (phone setting), if it fits the card | |
| `lyricTextSize` | Lyric text size | பாடல் எழுத்து அளவு | New |  | |
| `lyricSizePreviewTamil` | அருக்கு மங்கையர் மலரடி வருடியெ | அருக்கு மங்கையர் மலரடி வருடியெ | New |  | |
| `lyricSizePreviewEnglish` | arukku mangaiyar malaradi varudiye | arukku mangaiyar malaradi varudiye | New |  | |
| `dataStaysOnPhone` | Your data stays on your device. | உங்கள் தரவு உங்கள் சாதனத்தில் மட்டுமே இருக்கும். | New |  | |

## Contact

| Key | English | Tamil | Status | Suggestion | Decision |
|---|---|---|---|---|---|
| `contact` | Contact | தொடர்பிற்கு |  | Tamil தொடர்பிற்கு reads "for contact"; as a page title தொடர்பு may read better | |
| `emailLabel` | Email | மின்னஞ்சல் | New |  | |
| `websiteLabel` | Website | இணையதளம் | New |  | |
| `followUs` | Follow us | எங்களைப் பின்தொடருங்கள் | New |  | |
| `copyEmail` | Copy email | மின்னஞ்சலை நகலெடு | New |  | |
| `emailCopied` | Email copied | மின்னஞ்சல் நகலெடுக்கப்பட்டது | New |  | |
| `couldNotOpenEmail` | Couldn't open an email app | மின்னஞ்சல் செயலியைத் திறக்க முடியவில்லை | New |  | |
| `linkCouldNotOpen` | Couldn't open this link | இந்த இணைப்பைத் திறக்க முடியவில்லை |  |  | |

## Credits

| Key | English | Tamil | Status | Suggestion | Decision |
|---|---|---|---|---|---|
| `creditsTitle` | Credits | நன்றிகள் |  |  | |
| `sriGopalaSundaram` | Sri Gopala Sundaram | ஸ்ரீ கோபால சுந்தரம் |  |  | |
| `thiruppugazhExplanatoryText` | Thiruppugazh explanatory text author | திருப்புகழ் விளக்க உரை எழுதியவர் |  | "Author of the explanations (meanings)" | |
| `thiruSendhan` | Thiru. Sendhan | திரு. சேந்தன் |  |  | |
| `kaumaramFounder` | Kaumaram Website founder | கௌமாரம் இணையதளம் நிறுவுனர் |  | "Founder of the Kaumaram website" | |
| `kaumaramTeam` | Kaumaram Team | கௌமாரம் குழுவினர் |  | Sentence case: "Kaumaram team" | |
| `kaumaramCoFounders` | Kaumaram website founders | கௌமாரம் இணையதளம் நிறுவுனர் |  | "Founders of the Kaumaram website" | |
| `mayuragiriTeam` | Mayuragiri.com Team | மயூரகிரி.காம் குழுவினர் |  | Sentence case: "Mayuragiri.com team" | |
| `mayuragiriCredit` | Thiru. Subramaniyan, Devakottai | திரு. சுப்பிரமணியன், தேவகோட்டை |  |  | |
| `appDevelopment` | App Development | செயலி உருவாக்கம் |  | Sentence case: "App development" | |
| `ayilavanAni` | Team Ayilavan | அயிலவன் அணி |  |  | |
| `murugaDevotees` | Muruga devotees worldwide | உலகெங்கும் உள்ள முருக பக்தர்கள் | New |  | |
| `murugaDevoteesCredit` | For their devotion, prayers and support | அவர்களின் பக்திக்கும் பிரார்த்தனைக்கும் ஆதரவுக்கும் | New |  | |

## Discover

| Key | English | Tamil | Status | Suggestion | Decision |
|---|---|---|---|---|---|
| `discoverTitle` | Discover features | வசதிகளைக் கண்டறிக |  |  | |
| `discoverIntro` | A short look at what the app can do. Open anything that interests you. Nothing here changes your data. | செயலியில் என்னென்ன செய்யலாம் என்பதன் சுருக்கம். விரும்பியதைத் திறந்து பாருங்கள். இங்கு எதுவும் உங்கள் தரவை மாற்றாது. |  |  | |
| `discoverTryIt` | Try it | முயன்று பார் |  |  | |
| `discoverChantingTitle` | Chanting mode | பாராயண முறை |  |  | |
| `discoverChantingBody` | On any song, tap the play button at the top to read one verse at a time, in large text, with the tune as a cue. | எந்தப் பாடலிலும் மேலே உள்ள ▶ பொத்தானைத் தொட்டால், ஒரு நேரத்தில் ஒரு பத்தி பெரிய எழுத்தில், சந்தக் குறிப்புடன் தெரியும். | Changed<br><sub>EN was: On any song, tap the meditating figure beside “Lyrics” to read one verse at a time, in large text, with the tune as a cue. \| TA was: எந்தப் பாடலிலும் “பாடல்” அருகிலுள்ள தியான உருவத்தைத் தொட்டால், ஒரு நேரத்தில் ஒரு பத்தி பெரிய எழுத்தில், சந்தக் குறிப்புடன் தெரியும்.</sub> |  | |
| `discoverContinueTitle` | Continue where you left off | விட்ட இடத்திலிருந்து தொடரவும் |  | Card now describes Recent: "Recent songs" / சமீபத்திய பாடல்கள் | |
| `discoverContinueBody` | Recent, on the Songs tab, lists the songs you opened. If you stopped chanting part way, tap the play button there to carry on from that verse. | பாடல்கள் பக்கத்தில் உள்ள "சமீபத்தியவை" நீங்கள் திறந்த பாடல்களைக் காட்டும். பாராயணத்தை இடையில் நிறுத்தியிருந்தால், அங்குள்ள ▶ பொத்தானைத் தொட்டு அதே பத்தியிலிருந்து தொடரலாம். | Changed<br><sub>EN was: The Songs tab remembers the last song you opened, and the verse you were chanting. \| TA was: பாடல்கள் பக்கம், நீங்கள் கடைசியாகத் திறந்த பாடலையும், பாராயணம் செய்த பத்தியையும் நினைவில் வைத்திருக்கும்.</sub> |  | |
| `discoverFavoritesTitle` | Favorites | பிடித்தவை |  |  | |
| `discoverFavoritesBody` | Tap the heart on a song to keep it in your Favorites. | ஒரு பாடலில் இதய வடிவைத் தொட்டால் அது பிடித்தவையில் சேரும். |  |  | |
| `discoverCategoriesTitle` | Your own categories | உங்கள் சொந்த வகைகள் |  |  | |
| `discoverCategoriesBody` | Group songs your own way, such as one list for each day of the week. | வாரத்தின் ஒவ்வொரு நாளுக்கும் ஒரு பட்டியல் என, பாடல்களை உங்கள் விருப்பப்படி தொகுக்கலாம். |  |  | |
| `discoverLibraryTitle` | Highlights, notes and links | வண்ணமிடல், குறிப்புகள், இணைப்புகள் |  | Tamil: see highlights (one word for highlights) | |
| `discoverLibraryBody` | Highlight verses, write a note or attach a link on any song. They are all gathered in your Library. | எந்தப் பாடலிலும் வரிகளுக்கு வண்ணமிடலாம், குறிப்பு எழுதலாம், இணைப்பைச் சேர்க்கலாம். அனைத்தும் தொகுப்பில் சேரும். |  |  | |
| `discoverLinksTitle` | Links on songs | பாடலில் இணைப்புகள் |  |  | |
| `discoverLinksBody` | On a song, tap Add Link to keep a kirtan video or discourse with it. | ஒரு பாடலில் “இணைப்பைச் சேர்” என்பதைத் தொட்டு, கீர்த்தன வீடியோ அல்லது சொற்பொழிவை அதனுடன் வைத்துக்கொள்ளலாம். |  |  | |
| `discoverShareTitle` | Share a link into the app | இணைப்பைச் செயலிக்குப் பகிர்தல் |  |  | |
| `discoverShareBody` | Share a link from YouTube or a browser and choose Thiruppugazh. Pick the song and it is saved. | YouTube அல்லது உலாவியிலிருந்து இணைப்பைப் பகிர்ந்து திருப்புகழைத் தேர்ந்தெடுங்கள். பாடலைத் தேர்ந்தெடுத்தால் அது சேமிக்கப்படும். |  |  | |
| `discoverWidgetTitle` | Today's song widget | இன்றைய பாடல் விட்ஜெட் |  |  | |
| `discoverWidgetBody` | Add Thiruppugazh from your phone's widget picker to see today's song on your home screen. | உங்கள் தொலைபேசியின் விட்ஜெட் பட்டியலிலிருந்து திருப்புகழைச் சேர்த்தால், முகப்புத் திரையில் இன்றைய பாடல் தெரியும். |  |  | |
| `discoverReminderTitle` | Daily reminder | தினசரி நினைவூட்டல் |  |  | |
| `discoverReminderBody` | Turn on a daily notification in Settings. Tapping it opens today's song. | அமைப்புகளில் தினசரி அறிவிப்பை இயக்கலாம். அதைத் தொட்டால் இன்றைய பாடல் திறக்கும். |  | Page is now "More": "Turn on a daily reminder in More. Tapping it opens today's song." / அமைப்புகளில் → "மேலும்" பக்கத்தில் | |
| `discoverSearchTitle` | Search by title or lyrics | தலைப்பு அல்லது வரிகளால் தேடல் |  |  | |
| `discoverSearchBody` | Search shows the line that matched, and remembers your last few searches. | தேடலில் பொருந்திய வரி காட்டப்படும்; சமீபத்திய சில தேடல்களும் நினைவில் இருக்கும். |  |  | |
| `discoverKeepAwakeTitle` | Keep the screen on | திரையை எரியவிடுதல் |  |  | |
| `discoverKeepAwakeBody` | Stop the screen dimming while you read. Switch it on in Settings. | படிக்கும்போது திரை மங்காமல் இருக்க, அமைப்புகளில் இதை இயக்கலாம். |  | Page is now "More": "…Switch it on in More." / அமைப்புகளில் → "மேலும்" பக்கத்தில் | |
| `discoverLanguageTitle` | Language and text size | மொழியும் எழுத்தளவும் |  |  | |
| `discoverLanguageBody` | Choose Tamil or English lyrics in Settings or at the top of a song. There, the text-size buttons make lyrics larger or smaller. | அமைப்புகளிலோ பாடலின் மேற்பகுதியிலோ தமிழ் அல்லது ஆங்கிலப் பாடல் வரிகளைத் தேர்ந்தெடுக்கலாம். அங்குள்ள எழுத்தளவு பொத்தான்கள் வரிகளைப் பெரிதாக்கும் அல்லது சிறிதாக்கும். | Changed<br><sub>EN was: Choose Tamil or English lyrics in Settings. On a song, the text-size buttons make lyrics larger or smaller. \| TA was: அமைப்புகளில் தமிழ் அல்லது ஆங்கிலப் பாடல் வரிகளைத் தேர்ந்தெடுக்கலாம். பாடலில் உள்ள எழுத்தளவு பொத்தான்கள் வரிகளைப் பெரிதாக்கும் அல்லது சிறிதாக்கும்.</sub> | "Choose Tamil or English lyrics in More or at the top of a song. Both places change the lyric text size too." / அமைப்புகளிலோ → "மேலும்" பக்கத்திலோ | |
| `discoverBackupTitle` | Backup and restore | காப்புப்பிரதி, மீட்டமைத்தல் |  |  | |
| `discoverBackupBody` | Export your favorites, categories, notes, highlights and links, and import them on another phone. Settings also shows your last automatic backup. | பிடித்தவை, வகைகள், குறிப்புகள், வண்ணமிடல்கள், இணைப்புகளை ஏற்றுமதி செய்து, வேறு தொலைபேசியில் இறக்குமதி செய்யலாம். கடைசி தானியங்கி காப்புப்பிரதியும் அமைப்புகளில் தெரியும். |  | "…More also shows your last automatic backup." / அமைப்புகளில் → "மேலும்" பக்கத்தில். Also: Tamil says வண்ணமிடல்கள் here but சிறப்பம்சங்கள் on the Library tab (pick one word for highlights) | |
| `discoverTabletTitle` | Reading pane on tablets | டேப்லெட்டில் வாசிப்புப் பலகை |  |  | |
| `discoverTabletBody` | Keep the song list on the left and the open song on the right. Use the previous and next buttons, or the Left and Right arrow keys, to move between songs. | இடதுபுறம் பாடல் பட்டியல், வலதுபுறம் திறந்த பாடல். முந்தைய, அடுத்த பொத்தான்கள் அல்லது இடது, வலது அம்புக்குறி விசைகளால் பாடல்களுக்கு இடையே செல்லலாம். |  |  | |
| `discoverCardTitle` | New here? See what the app can do | புதியவரா? செயலியின் வசதிகளைப் பாருங்கள் |  |  | |
| `discoverCardBody` | A short look at the features, whenever you like. | விரும்பும்போது வசதிகளின் சுருக்கமான பார்வை. |  |  | |
| `discoverCardDismiss` | Close | மூடு |  |  | |

## Backup

| Key | English | Tamil | Status | Suggestion | Decision |
|---|---|---|---|---|---|
| `importData` | Import | இறக்குமதி | Changed<br><sub>EN was: Import Data \| TA was: தரவை இறக்குமதி செய்</sub> |  | |
| `importConfirmationTitle` | Import Backup | காப்புப்பிரதியை இறக்குமதி செய் |  | Sentence case: "Import backup" | |
| `importConfirmationDetailedMessage` | This backup has {favorites} favorites, {categories} categories, {notes} notes, {highlights} highlights and {links} links, from {date}.<br><br>Categories, Favorites and Links will be merged. Notes and Highlights will be overwritten for existing songs.<br><br>Continue? | இந்தக் காப்புப்பிரதியில் {favorites} பிடித்தவை, {categories} வகைகள், {notes} குறிப்புகள், {highlights} சிறப்பிடங்கள், {links} இணைப்புகள் உள்ளன ({date}).<br><br>வகைகள், பிடித்தவை, இணைப்புகள் ஏற்கெனவே உள்ளவற்றுடன் இணைக்கப்படும். ஏற்கெனவே உள்ள பாடல்களின் குறிப்புகளும் சிறப்பிடங்களும் மாற்றப்படும்.<br><br>தொடரவா? |  |  | |
| `importResultSuccess` | Import completed successfully | இறக்குமதி வெற்றிகரமாக முடிந்தது |  | Shorter: "Import complete" | |
| `importResultWithSkips` | Import completed. {skipped} item(s) skipped (song no longer available). | இறக்குமதி முடிந்தது. {skipped} உருப்படி(கள்) தவிர்க்கப்பட்டன (பாடல் இனி இல்லை). |  | Use a plural instead of "item(s)" | |
| `importFileInvalid` | This file isn't a valid Thiruppugazh backup. | இது செல்லுபடியாகும் திருப்புகழ் காப்புப்பிரதிக் கோப்பு அல்ல. |  |  | |
| `importFileReadError` | Couldn't read that file. | அந்தக் கோப்பைப் படிக்க முடியவில்லை. |  |  | |
| `exportSaved` | Backup saved | காப்புப்பிரதி சேமிக்கப்பட்டது | New |  | |
| `exportFailedGeneric` | Export failed. Please try again. | ஏற்றுமதி தோல்வியடைந்தது. மீண்டும் முயலவும். |  |  | |
| `importFailedGeneric` | Import failed. Please try again. | இறக்குமதி தோல்வியடைந்தது. மீண்டும் முயலவும். |  |  | |
| `backupShareSubject` | Thiruppugazh Backup | திருப்புகழ் காப்புப்பிரதி |  | Sentence case: "Thiruppugazh backup" | |
| `backupShareText` | Backup of Thiruppugazh app data created on {date} | {date} அன்று உருவாக்கப்பட்ட திருப்புகழ் செயலித் தரவின் காப்புப்பிரதி |  |  | |
| `importUnknownDate` | an unknown date | தெரியாத தேதி |  |  | |

## Reminder

| Key | English | Tamil | Status | Suggestion | Decision |
|---|---|---|---|---|---|
| `reminderNotificationTitle` | Thiruppugazh | திருப்புகழ் |  |  | |
| `reminderNotificationBody` | Time for your daily Thiruppugazh reading. | இன்றைய திருப்புகழ் பாராயணத்திற்கான நேரம். |  |  | |

## Errors

| Key | English | Tamil | Status | Suggestion | Decision |
|---|---|---|---|---|---|
| `anErrorOccurred` | An error occurred | ஒரு பிழை ஏற்பட்டது |  |  | |
| `retry` | Retry | மீண்டும் முயற்சி |  |  | |

## Used on several screens

| Key | English | Tamil | Status | Suggestion | Decision |
|---|---|---|---|---|---|
| `cancel` | Cancel | ரத்துசெய் |  |  | |
| `delete` | Delete | நீக்கு |  |  | |
| `favorites` | Favorites | பிடித்தவை |  |  | |
| `noResultsFound` | No results found. | முடிவுகள் எதுவும் இல்லை. |  |  | |
| `deleteLink` | Delete Link | இணைப்பை நீக்கு |  | Sentence case: "Delete link" | |

## Text outside the ARB files

| Where | English | Tamil | Suggestion | Decision |
|---|---|---|---|---|
| Widget picker name (`strings_widget.xml`) | Today's song | இன்றைய பாடல் |  | |
| Widget picker description | Shows the Thiruppugazh song of the day. Tap to read it. | இன்றைய திருப்புகழ்ப் பாடலைக் காட்டும். படிக்கத் தொடவும். |  | |
| Widget label | Today's song | இன்றைய பாடல் |  | |
| Widget when no song yet | Open Thiruppugazh | திருப்புகழைத் திற |  | |
| App name (launcher, `AndroidManifest.xml`) | Thiruppugazh | (same) |  | |
| Notification channel name (phone's notification settings) | Daily reminder | (English only) | Shown in the phone's settings in English even for Tamil users; could follow the app language | |
| Notification channel description | A daily reminder to open Thiruppugazh, generated entirely on this device. | (English only) | Same as above | |
| Contact page: social page names (`contact_screen.dart`) | Threads, Instagram, Facebook, YouTube, X | (same, brand names) |  | |
| Contact page: Facebook name shown | அயிலவன் | அயிலவன் | Shown in Tamil in both languages, as on the page itself | |
| Contact page: handles | @teamayilavan, ayilavan.org, teamayilavan@gmail.com | (same) |  | |
| Privacy policy page title (`privacy_policy_screen.dart`) | Privacy Policy | (English only) | Use the existing `privacyPolicy` string so it shows தனியுரிமைக் கொள்கை in Tamil | |
| Lyrics-language pill on More | Tamil pill shows தமிழ் in both languages |  | Intentional (the script names itself) | |
| Text-size slider ends | A (small) and A (large) |  |  | |

## Privacy policy

Hard-coded in `lib/ui/screens/privacy_policy_screen.dart` (Tamil first, then English, on one page). Last updated 2 December 2026.

**Suggestions:**
- Sections 3 (b) and 5 were updated on 2 December 2026 for Save to a file and the Contact page; please read them in both languages.
- It says சிறப்பிடங்கள் for highlights; the app says சிறப்பம்சங்கள் (see Library).

| Part | English | Tamil | Decision |
|---|---|---|---|
| Intro | Thiruppugazh is built as an Open Source app. This service is provided by Team Ayilavan at no cost and is intended for use as is. | திருப்புகழ் செயலி ஒரு ஓப்பன் சோர்ஸ் (Open Source) பயன்பாடாக உருவாக்கப்பட்டுள்ளது. இந்தச் சேவையை டீம் அயிலவன் (Team Ayilavan) இலவசமாக வழங்குகிறது மற்றும் இது "உள்ளபடியே" (as is) பயன்படுத்துவதற்காக அமைக்கப்பட்டுள்ளது. | |
| 1. Information Collection and Use | We do not collect, store, or share any personal information. The app has no accounts, no ads, no analytics, no crash-reporting service and no third-party software that collects information. The release version of the app has no Internet permission, so it cannot send data to us or to anyone else on its own. | **1. தகவல் சேகரிப்பு மற்றும் பயன்பாடு**<br>நாங்கள் எந்தவொரு தனிப்பட்ட தகவலையும் சேகரிக்கவோ, சேமிக்கவோ அல்லது பகிரவோ மாட்டோம். கணக்குகள், விளம்பரங்கள், பகுப்பாய்வு (analytics), பிழை அறிக்கை சேவைகள் அல்லது தகவல் சேகரிக்கும் மூன்றாம் தரப்பு மென்பொருள் எதுவும் இந்தச் செயலியில் இல்லை. செயலியின் வெளியீட்டுப் பதிப்புக்கு இணைய அனுமதியே இல்லை; எனவே இது தானாகவே எங்களுக்கோ வேறு யாருக்கோ தரவை அனுப்ப முடியாது. | |
| 2. Data Kept on Your Device | Only what you create is stored: your favorite songs, the names of categories you make, notes, highlights, saved links (the web address and an optional title), and settings (language, theme, text size, daily reminder, recently opened songs, and the time of the last automatic backup). This stays in the app's private storage on your device and we cannot see it. It is removed when you uninstall the app or clear its data, and you can delete each item inside the app. | **2. உங்கள் சாதனத்தில் சேமிக்கப்படும் தரவு**<br>நீங்கள் உருவாக்குபவை மட்டுமே சேமிக்கப்படும்: பிடித்த பாடல்கள், நீங்கள் உருவாக்கிய வகைகளின் பெயர்கள், குறிப்புகள், சிறப்பிடங்கள் (highlights), சேமித்த இணைப்புகள் (இணைய முகவரியும் விருப்பமான தலைப்பும்), மற்றும் அமைப்புகள் (மொழி, கருப்பொருள், எழுத்தின் அளவு, தினசரி அறிவிப்பு, சமீபத்தில் திறந்த பாடல்கள், கடைசி தானியங்கி காப்புப்பிரதி நேரம்). இவை செயலியின் தனிப்பட்ட சேமிப்பிடத்தில் உங்கள் சாதனத்திலேயே இருக்கும்; எங்களால் பார்க்க முடியாது. செயலியை நீக்கினாலோ (uninstall), செயலியின் தரவை அழித்தாலோ இவை நீங்கும்; செயலியிலேயே ஒவ்வொன்றையும் நீக்கவும் முடியும். | |
| 3. Backups | a) Android Auto Backup: if Google backup is turned on for your device, Android may save a small file containing your favorites, categories, notes, highlights, links and settings to your Google account. Google handles it under its own terms; Team Ayilavan cannot see or access it. It lets your data come back on a new device or after reinstalling. You can turn it off or delete it in Android settings (Google > Backup). The song texts themselves are not part of the backup.<br><br>b) Export / Import: "Export" offers two choices. "Save to a file" opens Android's own "Save to" screen, and the file with the same data is written only where you choose (for example Downloads or Google Drive); no storage permission is needed. "Send with another app" opens Android's share sheet, and where the file goes depends on the app you choose; a temporary copy stays in the app's cache and is removed automatically later. "Import" reads only the file you pick. Backups can contain your personal notes, so keep them safe. | **3. காப்புப்பிரதிகள்**<br>அ) ஆண்ட்ராய்டு தானியங்கி காப்புப்பிரதி (Auto Backup): உங்கள் சாதனத்தில் Google காப்புப்பிரதி இயக்கப்பட்டிருந்தால், பிடித்தவை, வகைகள், குறிப்புகள், சிறப்பிடங்கள், இணைப்புகள் மற்றும் அமைப்புகள் அடங்கிய சிறிய கோப்பை ஆண்ட்ராய்டு உங்கள் Google கணக்கில் சேமிக்கலாம். இது Google-ஆல் அதன் விதிமுறைகளின்படி கையாளப்படுகிறது; டீம் அயிலவனால் இதைப் பார்க்கவோ அணுகவோ முடியாது. புதிய சாதனத்தில் அல்லது மீண்டும் நிறுவும்போது தரவை மீட்க இது உதவும். ஆண்ட்ராய்டு அமைப்புகளில் (Google > காப்புப்பிரதி) இதை நிறுத்தலாம் அல்லது நீக்கலாம். பாடல் உரைகள் காப்புப்பிரதியில் சேர்க்கப்படுவதில்லை.<br><br>ஆ) ஏற்றுமதி / இறக்குமதி: "ஏற்றுமதி" இரண்டு வழிகளைத் தரும். "கோப்பாகச் சேமி" ஆண்ட்ராய்டின் "சேமிக்கும் இடம்" திரையைத் திறக்கும்; இதே தரவு அடங்கிய கோப்பு நீங்கள் தேர்ந்தெடுக்கும் இடத்தில் மட்டுமே (எடுத்துக்காட்டாக Downloads அல்லது Google Drive) எழுதப்படும்; சேமிப்பக அனுமதி தேவையில்லை. "வேறு செயலி மூலம் அனுப்பு" ஆண்ட்ராய்டின் பகிர்வுத் திரையைத் திறக்கும்; அந்தக் கோப்பு எங்கே செல்லும் என்பது நீங்கள் தேர்ந்தெடுக்கும் செயலியைப் பொறுத்தது; ஒரு தற்காலிகப் பிரதி செயலியின் தற்காலிக சேமிப்பில் இருக்கும்; அது பின்னர் தானாக அகற்றப்படும். "இறக்குமதி" நீங்கள் தேர்ந்தெடுக்கும் கோப்பை மட்டுமே படிக்கும். காப்புப்பிரதிகளில் உங்கள் தனிப்பட்ட குறிப்புகள் இருக்கக்கூடும் என்பதால் அவற்றைப் பாதுகாப்பாக வைத்திருங்கள். | |
| 4. Permissions | The notification permission is requested only when you turn on the daily reminder, and the reminder runs entirely on your device. A normal "run at startup" permission (RECEIVE_BOOT_COMPLETED) lets the reminder be set again after the device restarts, and a normal vibrate permission is used by notifications. The app does not request access to your camera, location, contacts, microphone, storage or the Internet. | **4. அனுமதிகள்**<br>தினசரி அறிவிப்பை நீங்கள் இயக்கும்போது மட்டுமே அறிவிப்பு அனுமதி கேட்கப்படும்; அந்த அறிவிப்பு முழுமையாக உங்கள் சாதனத்திலேயே இயங்குகிறது. சாதனம் மறுதொடக்கம் செய்யப்பட்ட பின் அறிவிப்பை மீண்டும் அமைக்க "தொடக்கத்தில் இயக்கு" (RECEIVE_BOOT_COMPLETED) என்ற சாதாரண அனுமதியும், அறிவிப்புக்கான அதிர்வு (vibrate) அனுமதியும் பயன்படுத்தப்படுகின்றன. கேமரா, இருப்பிடம், தொடர்புகள், மைக்ரோஃபோன், சேமிப்பகம் அல்லது இணையம் ஆகியவற்றுக்கான அனுமதிகளை இந்தச் செயலி கோருவதில்லை. | |
| 5. Sharing and Links | Sharing into the app: when you share a link or text from another app to Thiruppugazh, the app reads only that text so you can attach the link to a song. It is saved only if you choose a song.<br><br>Sharing out: the Android share sheet opens only when you tap to share a song's text or link.<br><br>Opening websites: the buttons for YouTube, Google, Kaumaram.com, Mayuragiri.com and GitHub, Team Ayilavan's pages on the Contact page (ayilavan.org, Threads, Instagram, Facebook, YouTube and X), and the links you saved, open in your browser or the matching app only after you confirm. Tapping the email address on the Contact page opens your email app. Those sites are run by others and have their own privacy policies. They may learn that you visited them (and, for the search buttons, the song title used as the search term). We do not control them. | **5. பகிர்தலும் இணைப்புகளும்**<br>செயலிக்குப் பகிர்தல்: வேறொரு செயலியிலிருந்து ஒரு இணைப்பை அல்லது உரையை "திருப்புகழ்" செயலிக்குப் பகிரும்போது, அந்த இணைப்பைப் பாடலுடன் சேர்க்க உதவ, அந்த உரையை மட்டும் செயலி படிக்கும். நீங்கள் பாடலைத் தேர்ந்தெடுத்தால் மட்டுமே அது சேமிக்கப்படும்.<br><br>செயலியிலிருந்து பகிர்தல்: பாடல் உரை அல்லது இணைப்பை நீங்கள் தொட்டுப் பகிரும்போது மட்டுமே ஆண்ட்ராய்டின் பகிர்வுத் திரை திறக்கும்.<br><br>இணையதளங்களைத் திறத்தல்: YouTube, Google, Kaumaram.com, Mayuragiri.com, GitHub ஆகியவற்றுக்கான பொத்தான்களும், தொடர்பு பக்கத்தில் உள்ள டீம் அயிலவனின் பக்கங்களும் (ayilavan.org, Threads, Instagram, Facebook, YouTube, X), நீங்கள் சேமித்த இணைப்புகளும், நீங்கள் உறுதிசெய்த பின்னரே உங்கள் உலாவியில் அல்லது தொடர்புடைய செயலியில் திறக்கும். தொடர்பு பக்கத்தில் உள்ள மின்னஞ்சல் முகவரியைத் தொட்டால் உங்கள் மின்னஞ்சல் செயலி திறக்கும். அந்த இணையதளங்கள் வேறு அமைப்புகளால் நடத்தப்படுபவை; அவற்றுக்குத் தனி தனியுரிமைக் கொள்கைகள் உண்டு. நீங்கள் அவற்றைப் பார்வையிட்டதை (தேடல் பொத்தான்களில் பாடலின் தலைப்பைத் தேடல் சொல்லாக) அவை அறியக்கூடும். இவற்றை நாங்கள் கட்டுப்படுத்துவதில்லை. | |
| 6. Cookies and Tracking | This app does not use "cookies," "web beacons," or any other tracking technologies. No analytics or performance metrics are collected. | **6. குக்கீகள் மற்றும் ட்ராக்கிங்**<br>இந்தச் செயலி "குக்கீகள்", "வெப் பீக்கன்கள்" அல்லது வேறு எந்த ட்ராக்கிங் தொழில்நுட்பங்களையும் பயன்படுத்துவதில்லை. எந்தவிதமான பகுப்பாய்வு (analytics) அல்லது செயல்திறன் அளவீடுகளும் சேகரிக்கப்படுவதில்லை. | |
| 7. Changes to This Privacy Policy | We may update this Privacy Policy from time to time. You are advised to review this page periodically for any changes. | **7. தனியுரிமைக் கொள்கையில் மாற்றங்கள்**<br>நாங்கள் அவ்வப்போது இந்த தனியுரிமைக் கொள்கையை புதுப்பிக்கலாம். எனவே, மாற்றங்களை அறிய அவ்வப்போது இந்தப் பக்கத்தை மதிப்பாய்வு செய்யுமாறு அறிவுறுத்தப்படுகிறீர்கள். | |
| Contact | If you have any questions or suggestions about this Privacy Policy, do not hesitate to contact us at teamayilavan@gmail.com | எங்கள் தனியுரிமைக் கொள்கை குறித்து ஏதேனும் கேள்விகள் அல்லது பரிந்துரைகள் இருந்தால், teamayilavan@gmail.com என்ற முகவரியில் எங்களைத் தொடர்பு கொள்ள தயங்க வேண்டாம். | |

## Not used any more

These are in the ARB files but no screen shows them (checked by searching `lib/`). Suggestion: remove them all, which makes the files smaller and this review shorter. Removing a string changes no user data.

| Key | English | Tamil | Decision |
|---|---|---|---|
| `search` | Search | தேடு | |
| `settings` | Settings | அமைப்புகள் | |
| `no` | No | இல்லை | |
| `yes` | Yes | ஆம் | |
| `shareSong` | Share this Song | இந்த பாடலை பகிர் | |
| `share` | Share | பகிர் | |
| `current` | Current | தற்போதுள்ளது | |
| `chooseTheme` | Choose Theme | கருப்பொருளைத் தேர்வுசெய் | |
| `systemDefault` | System Default | கணினி இயல்புநிலை | |
| `contactEmail` | teamayilavan@gmail.com | teamayilavan@gmail.com | |
| `kaumaramDomain` | Kaumaram | கௌமாரம் | |
| `youTubeDomain` | YouTube | YouTube | |
| `dataManagement` | Data Management | தரவு மேலாண்மை | |
| `importConfirmationMessage` | This will import data from a backup file.<br><br>• Categories and Favorites will be merged.<br>• Notes and Highlights will be overwritten for existing songs.<br><br>Do you want to continue? | இது காப்புப்பிரதிக் கோப்பிலிருந்து தரவை இறக்குமதி செய்யும்.<br><br>• வகைகளும் பிடித்தவையும் இணைக்கப்படும்.<br>• ஏற்கெனவே உள்ள பாடல்களின் குறிப்புகளும் சிறப்பிடங்களும் மாற்றப்படும்.<br><br>தொடரவா? | |
| `exportSuccess` | Export successful | ஏற்றுமதி வெற்றிகரமாக முடிந்தது | |
| `exportFailed` | Export failed | ஏற்றுமதி தோல்வியடைந்தது | |
| `importSuccess` | Import completed successfully | இறக்குமதி வெற்றிகரமாக முடிந்தது | |
| `importFailed` | Import failed | இறக்குமதி தோல்வியடைந்தது | |
| `genericError` | An unexpected error occurred. | எதிர்பாராத பிழை ஏற்பட்டது. | |
| `networkError` | Network error occurred. | பிணைய பிழை ஏற்பட்டது. | |
| `databaseError` | Database error occurred. | தரவுத்தள பிழை ஏற்பட்டது. | |
| `fileNotFound` | File not found. | கோப்பு காணப்படவில்லை. | |
| `permissionDenied` | Permission denied. | அனுமதி மறுக்கப்பட்டது. | |
| `timeout` | Request timed out. | கோரிக்கை காலாவதியானது. | |
| `required` | This field is required. | இலம் கட்டாயம் நிரப்பப்பட வேண்டும். | |
| `emailInvalid` | Please enter a valid email address. | சரியான மின்னஞ்சல் முகவரியை உள்ளிடவும். | |
| `passwordTooShort` | Password must be at least 8 characters. | கடவுச்சொல் குறைந்தது 8 எழுத்துக்கள் இருக்க வேண்டும். | |
| `passwordMismatch` | Passwords do not match. | கடவுச்சொற்கள் பொருந்தவில்லை. | |
| `phoneInvalid` | Please enter a valid phone number. | சரியான தொலைபேசி எண்ணை உள்ளிடவும். | |
| `visitMayuragiriWebsite` | Visit Mayuragiri.com | மயூரகிரி.காம்-ஐப் பார்வையிடவும் | |
| `linkAdded` | Link added | இணைப்பு சேர்க்கப்பட்டது | |
| `continueLastOpened` | Last opened | கடைசியாகத் திறந்தது | |

Already removed by the redesign: `songCountLabel`.
