// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get songs => 'Songs';

  @override
  String get categories => 'Categories';

  @override
  String get myLibrary => 'Library';

  @override
  String get temples => 'Temples';

  @override
  String get more => 'More';

  @override
  String get exitAppTitle => 'Exit App?';

  @override
  String get exitAppMessage => 'Are you sure you want to close Thiruppugazh?';

  @override
  String get exitApp => 'Exit';

  @override
  String get thiruppugazhTitle => 'Thiruppugazh';

  @override
  String get noSongsFound => 'No songs found in the database.';

  @override
  String get tuneNotAvailable => 'Tune not available';

  @override
  String get temple => 'Temple';

  @override
  String get tune => 'Tune';

  @override
  String get lyrics => 'Lyrics';

  @override
  String get wordSeparatedLyrics => 'Word-separated Lyrics';

  @override
  String get meaning => 'Meaning';

  @override
  String get searchOnYouTube => 'Search on YouTube';

  @override
  String get openKaumaramPage => 'Open Kaumaram Page';

  @override
  String get openMayuragiriPage => 'Open Mayuragiri Page';

  @override
  String get addToCategories => 'Add to Categories';

  @override
  String get createCategory => 'Create Category';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get favorites => 'Favorites';

  @override
  String songAddedToFavorites(Object songTitle) {
    return 'Song $songTitle added to Favorites';
  }

  @override
  String songRemovedFromFavorites(Object songTitle) {
    return 'Song $songTitle removed from Favorites';
  }

  @override
  String categoriesUpdated(Object songTitle) {
    return 'Categories updated for $songTitle';
  }

  @override
  String couldNotLaunchYouTube(Object songTitle) {
    return 'Could not launch YouTube for $songTitle';
  }

  @override
  String get couldNotLaunchUrl => 'Could not launch the custom URL';

  @override
  String get invalidUrl => 'Invalid URL';

  @override
  String get noCategoriesFound => 'No categories found.';

  @override
  String get createNewCategory => 'Create New Category';

  @override
  String get categoryName => 'Category Name';

  @override
  String get pleaseEnterCategoryName => 'Please enter a category name.';

  @override
  String get categoryMinLength =>
      'Category name must be at least 2 characters.';

  @override
  String get categoryMaxLength =>
      'Category name must not exceed 50 characters.';

  @override
  String get enterValidCategoryName => 'Please enter a valid category name.';

  @override
  String get categoryExists => 'A category with this name already exists.';

  @override
  String get errorCreatingCategory => 'Error creating category';

  @override
  String get create => 'Create';

  @override
  String get globalSearch => 'Global Search';

  @override
  String get searchByTitleOrLyrics => 'Search by title or lyrics...';

  @override
  String get startTypingToSearch => 'Start typing to search';

  @override
  String get noResultsFound => 'No results found.';

  @override
  String get theme => 'Theme';

  @override
  String get light => 'Light';

  @override
  String get dark => 'Dark';

  @override
  String get dailyReminder => 'Daily notification';

  @override
  String get reminderTimeLabel => 'Reminder time';

  @override
  String get reminderPermissionDenied =>
      'Notifications are blocked for this app, so the reminder can\'t turn on. Allow notifications in system Settings and try again.';

  @override
  String get reminderNotificationTitle => 'Thiruppugazh';

  @override
  String get reminderNotificationBody =>
      'Time for your daily Thiruppugazh reading.';

  @override
  String get practiceReminder => 'Practice reminder';

  @override
  String get practiceReminderHint => 'Only on days you haven\'t practised yet';

  @override
  String get practiceReminderBody =>
      'Time to practise the verses you are learning.';

  @override
  String get creditsTitle => 'Credits';

  @override
  String get creditMuruga => 'Thirumuruga Peruman';

  @override
  String get creditArunagirinathar => 'Arunagirinathar';

  @override
  String get creditUmaMaheswariTitle => 'Senthil Aandavan Adimai';

  @override
  String get creditUmaMaheswari => 'Uma Maheswari';

  @override
  String get creditLakshmiNarasimanTitle => 'Thiruppugazh Adimai';

  @override
  String get creditLakshmiNarasiman => 'Lakshmi Narasiman';

  @override
  String get creditMagendranTitle => 'Arunagirichelvar';

  @override
  String get creditMagendran => 'Magendran Balakisten';

  @override
  String get sriGopalaSundaram => 'Sri Gopala Sundaram';

  @override
  String get thiruppugazhExplanatoryText =>
      'Thiruppugazh explanatory text author';

  @override
  String get thiruSendhan => 'Thiru. Sendhan';

  @override
  String get kaumaramFounder => 'Kaumaram Website founder';

  @override
  String get kaumaramTeam => 'Kaumaram Team';

  @override
  String get kaumaramCoFounders => 'Kaumaram website founders';

  @override
  String get mayuragiriTeam => 'Mayuragiri.com Team';

  @override
  String get mayuragiriCredit => 'Thiru. Subramaniyan, Devakottai';

  @override
  String get appDevelopment => 'App Development';

  @override
  String get ayilavanAni => 'Team Ayilavan';

  @override
  String get murugaDevotees => 'Muruga devotees worldwide';

  @override
  String get murugaDevoteesCredit => 'For their devotion, prayers and support';

  @override
  String get contact => 'Contact';

  @override
  String get anErrorOccurred => 'An error occurred';

  @override
  String get failedToLoadSongs => 'Failed to load songs';

  @override
  String get failedToLoadCategories => 'Failed to load categories';

  @override
  String get errorUpdatingFavorite => 'Error updating favorite';

  @override
  String get errorUpdatingCategory => 'Error updating category';

  @override
  String get noteSaveFailed =>
      'Couldn\'t save the note. Your text is still here; please try again.';

  @override
  String get discardNoteTitle => 'Discard changes?';

  @override
  String get discardNoteMessage => 'What you have written has not been saved.';

  @override
  String get discardNote => 'Discard';

  @override
  String get searchFailed => 'The search did not finish.';

  @override
  String get linkSaveFailed => 'Couldn\'t save the link. Please try again.';

  @override
  String get errorUpdatingCategories => 'Error updating categories';

  @override
  String get retry => 'Retry';

  @override
  String get openExternalLink => 'Open External Link';

  @override
  String openExternalLinkConfirmation(Object domain) {
    return 'You are about to visit $domain. Continue?';
  }

  @override
  String get open => 'Open';

  @override
  String get language => 'Language';

  @override
  String get appLanguage => 'App Language';

  @override
  String get lyricsLanguage => 'Lyrics Language';

  @override
  String get englishLyricsUnavailable =>
      'English not available — showing Tamil';

  @override
  String get tamil => 'Tamil';

  @override
  String get english => 'English';

  @override
  String get exportData => 'Export';

  @override
  String get importData => 'Import';

  @override
  String get importConfirmationTitle => 'Import Backup';

  @override
  String importConfirmationDetailedMessage(
    int favorites,
    int categories,
    int notes,
    int highlights,
    int links,
    String date,
  ) {
    return 'This backup has $favorites favorites, $categories categories, $notes notes, $highlights highlights and $links links, from $date.\n\nCategories, Favorites and Links will be merged. Notes and Highlights will be overwritten for existing songs.\n\nContinue?';
  }

  @override
  String importConfirmationLearning(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count songs',
      one: '1 song',
    );
    return 'It also has $_temp0 you are learning. For each verse, the most recent practice is kept.';
  }

  @override
  String get learn => 'Learn';

  @override
  String get practice => 'Practice';

  @override
  String get learnSaveFailed => 'Couldn\'t save. Please try again.';

  @override
  String get learnLoadFailed =>
      'Your learning list couldn\'t be read. Nothing has been removed.';

  @override
  String get learnAdded => 'Added. Practise it from Songs I\'m learning.';

  @override
  String get learnByHeart => 'Learn by heart';

  @override
  String learnTodayPlan(int review, int fresh) {
    return '$review to revise, $fresh new';
  }

  @override
  String learnAboutMinutes(int minutes) {
    return 'About $minutes min';
  }

  @override
  String get learnStart => 'Start';

  @override
  String get learnDoneForToday => 'Done for today';

  @override
  String learnNextDue(String date, int count) {
    return 'Next: $date, $count to revise';
  }

  @override
  String get learnAllPaused => 'All your songs are paused.';

  @override
  String get learnMySongs => 'Songs I\'m learning';

  @override
  String get learnAddSong => 'Add a song';

  @override
  String get learnEmpty => 'Choose a song and learn it a few lines at a time.';

  @override
  String get learnChooseSong => 'Choose a song';

  @override
  String learnWholeSong(int count) {
    return 'Whole song ($count verses)';
  }

  @override
  String learnFirstHalf(int from, int to) {
    return 'First half (verses $from–$to)';
  }

  @override
  String learnSecondHalf(int from, int to) {
    return 'Second half (verses $from–$to)';
  }

  @override
  String get learnChosenVerses => 'Chosen verses';

  @override
  String get learnFrom => 'From verse';

  @override
  String get learnTo => 'To verse';

  @override
  String get learnStartLearning => 'Start learning';

  @override
  String get learnNotReady =>
      'The text of this song is being checked. It cannot be learned yet.';

  @override
  String get learnOptions => 'Options';

  @override
  String get learnChangeVerses => 'Change verses';

  @override
  String get learnPause => 'Pause';

  @override
  String get learnResume => 'Resume';

  @override
  String get learnPaused => 'Paused';

  @override
  String get learnOpenSong => 'Open song';

  @override
  String get learnRemove => 'Remove';

  @override
  String get learnRemoveTitle => 'Stop learning this song?';

  @override
  String get learnRemoveMessage => 'Its practice progress will be deleted.';

  @override
  String learnProgress(int started, int total, int known) {
    return '$started of $total verses started · $known by heart';
  }

  @override
  String learnSongsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count songs',
      one: '1 song',
    );
    return '$_temp0';
  }

  @override
  String get learnSettings => 'Learning settings';

  @override
  String get learnPath => 'Learning path';

  @override
  String learnLevel(int n) {
    return 'Level $n';
  }

  @override
  String get learnGroupVinayagar => 'Vinayagar Thuthi';

  @override
  String get learnGroupFourLines => '4 Lines Thiruppugazh';

  @override
  String get learnGroupArupadai => 'Arupadai Thiruppugazh';

  @override
  String get learnGroupPanchaBootha => 'Pancha Bootha Sthalam';

  @override
  String get learnGroupSthalam => 'Thiruppugazh Sthalams';

  @override
  String get learnGroupPothu => 'Pothu Paadalgal';

  @override
  String learnGroupPart(String name, int n) {
    return '$name - Part $n';
  }

  @override
  String get learnPathLoadFailed => 'The levels couldn\'t be read.';

  @override
  String get learnLevelAdded => 'Already in your songs';

  @override
  String get learnLevelByHeart => 'By heart';

  @override
  String learnPathNextBody(int n, String name, String title) {
    return 'Level $n · $name\n$title';
  }

  @override
  String learnPathIntro(int levels) {
    return 'Short songs in $levels levels. Go at your own pace, and begin any song at any time.';
  }

  @override
  String get learnLevelQuiz => 'Quiz this level';

  @override
  String get learnLevelQuizBody => 'Questions from the verses you have learned';

  @override
  String learnNowByHeart(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count songs are now by heart',
      one: '1 song is now by heart',
    );
    return '$_temp0';
  }

  @override
  String learnLevelComplete(int n) {
    return 'Level $n is complete. Every song in it is by heart.';
  }

  @override
  String get learnPathDone => 'You have been through every song of the path.';

  @override
  String learnPathNextLine(int n, String name) {
    return 'Next: Level $n · $name';
  }

  @override
  String learnLevelCount(int byHeart, int total) {
    return '$byHeart of $total by heart';
  }

  @override
  String learnLevelLearning(int n) {
    return '$n learning';
  }

  @override
  String learnPathSummary(int byHeart, int total) {
    return '$byHeart of $total songs by heart';
  }

  @override
  String get learnNewPerDay => 'New verses a day';

  @override
  String learnVerseOf(int number, int total) {
    return 'Verse $number of $total';
  }

  @override
  String learnCardOf(int number, int total) {
    return '$number/$total';
  }

  @override
  String get learnPreviousEnding => 'End of the previous verse';

  @override
  String get learnSayNext => 'Say the next verse aloud.';

  @override
  String get learnSayFirst => 'Say the first verse aloud.';

  @override
  String get learnReadAloud => 'Read it aloud three times.';

  @override
  String get learnSayWithHints => 'Say it with the help of the first letters.';

  @override
  String get learnHint => 'Hint';

  @override
  String get learnShow => 'Show';

  @override
  String get learnNext => 'Next';

  @override
  String get learnAgain => 'Again';

  @override
  String get learnHard => 'Hard';

  @override
  String get learnGotIt => 'Got it';

  @override
  String get learnRecite => 'Whole song';

  @override
  String get learnReciteAll => 'Say the whole song aloud.';

  @override
  String get learnReciteStumbled => 'Tap any verse you stumbled on.';

  @override
  String get learnStumbled => 'Stumbled';

  @override
  String get learnCorrected =>
      'This verse was corrected in an app update. Check it below.';

  @override
  String get learnWordsSplit => 'Words separated';

  @override
  String get learnMeaning => 'Meaning';

  @override
  String learnSummary(int review, int fresh) {
    return '$review revised · $fresh new';
  }

  @override
  String get learnReviseMore => 'Revise more';

  @override
  String get learnPractiseIn => 'Practise in';

  @override
  String get importResultSuccess => 'Import completed successfully';

  @override
  String importResultWithSkips(int skipped) {
    return 'Import completed. $skipped item(s) skipped (song no longer available).';
  }

  @override
  String get importFileInvalid =>
      'This file isn\'t a valid Thiruppugazh backup.';

  @override
  String get importFileReadError => 'Couldn\'t read that file.';

  @override
  String lastAutoBackupLabel(String time) {
    return 'Last automatic backup: $time';
  }

  @override
  String get lastAutoBackupNever => 'Last automatic backup: not yet';

  @override
  String get emailLabel => 'Email';

  @override
  String get websiteLabel => 'Website';

  @override
  String get followUs => 'Follow us';

  @override
  String get copyEmail => 'Copy email';

  @override
  String get emailCopied => 'Email copied';

  @override
  String get couldNotOpenEmail => 'Couldn\'t open an email app';

  @override
  String get exportSaveToFile => 'Save to a file';

  @override
  String get exportSendCopy => 'Send with another app';

  @override
  String get exportSaved => 'Backup saved';

  @override
  String get exportFailedGeneric => 'Export failed. Please try again.';

  @override
  String get importFailedGeneric => 'Import failed. Please try again.';

  @override
  String get songNote => 'Song Note';

  @override
  String get enterThoughts => 'Enter your thoughts here!';

  @override
  String get shareText => 'Share Text';

  @override
  String get shareLink => 'Share Link';

  @override
  String get searchInGoogle => 'Search in Google';

  @override
  String get removeFromFavorites => 'Remove from favorites';

  @override
  String get addToFavorites => 'Add to favorites';

  @override
  String get tapToToggleFavorite => 'Tap to toggle favorite status';

  @override
  String get randomSong => 'Random song';

  @override
  String get tapToViewRandomSong => 'Tap to view a random song';

  @override
  String get todaysSong => 'Today\'s Song';

  @override
  String get tapToViewTodaysSong => 'Tap to view today\'s song';

  @override
  String get loading => 'Loading';

  @override
  String get tapToAddCategories => 'Tap to add song to categories';

  @override
  String get renameCategory => 'Rename Category';

  @override
  String get deleteCategoryTitle => 'Delete Category';

  @override
  String deleteCategoryConfirmation(Object categoryName) {
    return 'Are you sure you want to delete \"$categoryName\"? This action cannot be undone.';
  }

  @override
  String get rename => 'Rename';

  @override
  String get customCategories => 'Your categories';

  @override
  String get noCustomCategories => 'You haven\'t created any categories yet';

  @override
  String get searchFilterTitle => 'Title';

  @override
  String get searchFilterLyrics => 'Lyrics';

  @override
  String get searchFilterTemple => 'Temple';

  @override
  String get searchFilterKaumaramId => 'Kaumaram ID';

  @override
  String checkOutSong(Object songTitle) {
    return 'Check out \"$songTitle\" on the Thiruppugazh App!';
  }

  @override
  String get tapToOpenInApp => 'Tap to open in app:';

  @override
  String get getTheAppHere => 'Get the app here:';

  @override
  String get title => 'Title';

  @override
  String get noTemplesFound => 'No temples found';

  @override
  String get arupadaiVeedu => 'Arupadai Veedu';

  @override
  String get arupadaiVeeduSubtitle => 'The six sacred abodes of Lord Murugan';

  @override
  String get noSongsFoundForTemple => 'No songs found for this temple';

  @override
  String get thiruppugazhHeroImage => 'Thiruppugazh hero image';

  @override
  String get tapToViewSongDetails => 'Tap to view song details';

  @override
  String get notes => 'Notes';

  @override
  String get noHighlightsFound => 'No highlights yet.';

  @override
  String get noNotesFound => 'No notes yet.';

  @override
  String get deleteNote => 'Delete Note';

  @override
  String get deleteNoteConfirmation =>
      'Are you sure you want to delete this note?';

  @override
  String get delete => 'Delete';

  @override
  String get highlight => 'Highlight';

  @override
  String get highlights => 'Highlights';

  @override
  String get privacyPolicy => 'Privacy Policy';

  @override
  String get checkForUpdates => 'Check for updates';

  @override
  String get couldNotOpenPlayStore => 'Couldn\'t open Google Play';

  @override
  String appVersion(String version, String build) {
    return 'Version $version ($build)';
  }

  @override
  String get viewSourceCode => 'View Source Code on GitHub';

  @override
  String get increaseLyricsFontSize => 'Increase lyrics font size';

  @override
  String get decreaseLyricsFontSize => 'Decrease lyrics font size';

  @override
  String get links => 'Links';

  @override
  String get addLink => 'Add Link';

  @override
  String get linkUrl => 'Link (URL)';

  @override
  String get linkLabelOptional => 'Label (optional)';

  @override
  String get pasteLink => 'Paste';

  @override
  String get linkInvalid =>
      'Enter a valid web link starting with http:// or https://';

  @override
  String get linkCouldNotOpen => 'Couldn\'t open this link';

  @override
  String get noLinksFound => 'No links yet.';

  @override
  String get deleteLink => 'Delete Link';

  @override
  String get deleteLinkConfirmation =>
      'Are you sure you want to remove this link?';

  @override
  String linkAddedToSong(String song) {
    return 'Link added to $song';
  }

  @override
  String get pickSongForLink => 'Pick a song for this link';

  @override
  String get searchSongsHint => 'Search songs';

  @override
  String get sharedLinkNotFound => 'No web link found in what you shared.';

  @override
  String get linkAlreadyAdded => 'This song already has that link.';

  @override
  String get chantingMode => 'Chanting mode';

  @override
  String get chantManual => 'Manual';

  @override
  String get chantAuto => 'Auto';

  @override
  String get chantPace => 'Time per verse';

  @override
  String chantSeconds(int seconds) {
    return '${seconds}s';
  }

  @override
  String get chantPlay => 'Play';

  @override
  String get chantPause => 'Pause';

  @override
  String get chantPrevious => 'Previous verse';

  @override
  String get chantNext => 'Next verse';

  @override
  String chantProgress(int current, int total) {
    return '$current of $total';
  }

  @override
  String get chantFinished => 'Song complete';

  @override
  String get chantStartAgain => 'Start again';

  @override
  String get chantDone => 'Done';

  @override
  String get chantShowTune => 'Show tune';

  @override
  String get continueWhereLeftOff => 'Continue where you left off';

  @override
  String continueChantingAt(int current, int total) {
    return 'Chanting: $current of $total';
  }

  @override
  String get chantOneMinute => '1 min';

  @override
  String noSongsInCategory(String name) {
    return 'No songs found in \"$name\".';
  }

  @override
  String couldNotLaunchGoogle(String songTitle) {
    return 'Could not launch Google for $songTitle';
  }

  @override
  String get couldNotLaunchMayuragiri => 'Could not launch Mayuragiri';

  @override
  String get errorLoadingRandomSong =>
      'Couldn\'t load a song. Please try again.';

  @override
  String get backupShareSubject => 'Thiruppugazh Backup';

  @override
  String backupShareText(String date) {
    return 'Backup of Thiruppugazh app data created on $date';
  }

  @override
  String get importUnknownDate => 'an unknown date';

  @override
  String get couldNotOpenGithub => 'Couldn\'t open the GitHub repository';

  @override
  String get selectSongToRead => 'Choose a song to read it here';

  @override
  String get previousSong => 'Previous song';

  @override
  String get nextSong => 'Next song';

  @override
  String get failedToLoadTemples => 'Failed to load temples';

  @override
  String get recentlyRead => 'Recently read';

  @override
  String get highlightsHint =>
      'On a song, select some lines and choose Highlight. They will be gathered here.';

  @override
  String get notesHint =>
      'Use Song Note on any song to write a reflection. Your notes will be gathered here.';

  @override
  String get linksHint =>
      'Use Add Link on a song, or share a link from YouTube or any app and choose Thiruppugazh.';

  @override
  String get keepScreenOnReading => 'Keep the screen on while reading';

  @override
  String get keepScreenOnReadingHint =>
      'Stops the screen from dimming on a song page. Chanting mode always does this.';

  @override
  String get showMascot => 'Show the peacock';

  @override
  String get showMascotHint =>
      'A friendly face in quiet moments. Turn off to hide him everywhere.';

  @override
  String get recentSearches => 'Recent searches';

  @override
  String get clearRecentSearches => 'Clear';

  @override
  String get filterLibraryHint => 'Filter by song or text';

  @override
  String get clearSearch => 'Clear search';

  @override
  String get discoverTitle => 'Discover features';

  @override
  String get discoverIntro =>
      'A short look at what the app can do. Open anything that interests you. Nothing here changes your data.';

  @override
  String get discoverTryIt => 'Try it';

  @override
  String get discoverLearnBody =>
      'Learn a song a verse at a time, and revise it over the following days. Add songs in the Learn tab, or with the cap at the top of a song.';

  @override
  String get discoverChantingTitle => 'Chanting mode';

  @override
  String get discoverChantingBody =>
      'On any song, tap the play button at the top to read one verse at a time, in large text, with the tune as a cue.';

  @override
  String get discoverListenTitle => 'Listen to the lyrics';

  @override
  String get discoverListenBody =>
      'On a song, tap Listen. A voice reads the word-separated lyrics line by line and marks each word, so you can follow. It works without internet. A few songs do not have it yet.';

  @override
  String get discoverContinueTitle => 'Recent songs';

  @override
  String get discoverContinueBody =>
      'Recent, on the Songs tab, lists the songs you opened. If you stopped chanting part way, tap the play button there to carry on from that verse.';

  @override
  String get discoverFavoritesTitle => 'Favorites';

  @override
  String get discoverFavoritesBody =>
      'Tap the heart on a song to keep it in your Favorites.';

  @override
  String get discoverCategoriesTitle => 'Your own categories';

  @override
  String get discoverCategoriesBody =>
      'Group songs your own way, such as one list for each day of the week.';

  @override
  String get discoverLibraryTitle => 'Highlights, notes and links';

  @override
  String get discoverLibraryBody =>
      'Highlight verses, write a note or attach a link on any song. They are all gathered in your Library.';

  @override
  String get discoverLinksTitle => 'Links on songs';

  @override
  String get discoverLinksBody =>
      'On a song, tap Add Link to keep a kirtan video or discourse with it.';

  @override
  String get discoverShareTitle => 'Share a link into the app';

  @override
  String get discoverShareBody =>
      'Share a link from YouTube or a browser and choose Thiruppugazh. Pick the song and it is saved.';

  @override
  String get discoverWidgetTitle => 'Today\'s song widget';

  @override
  String get discoverWidgetBody =>
      'Add Thiruppugazh from your phone\'s widget picker to see today\'s song on your home screen.';

  @override
  String get discoverReminderTitle => 'Daily reminder';

  @override
  String get discoverReminderBody =>
      'Turn on a daily notification in More. Tapping it opens today\'s song.';

  @override
  String get discoverSearchTitle => 'Search by title or lyrics';

  @override
  String get discoverSearchBody =>
      'Search shows the line that matched, and remembers your last few searches.';

  @override
  String get discoverKeepAwakeTitle => 'Keep the screen on';

  @override
  String get discoverKeepAwakeBody =>
      'Stop the screen dimming while you read. Switch it on in More.';

  @override
  String get discoverLanguageTitle => 'Language and text size';

  @override
  String get discoverLanguageBody =>
      'Choose Tamil or English lyrics in More or at the top of a song. Both places change the lyric text size too.';

  @override
  String get discoverBackupTitle => 'Backup and restore';

  @override
  String get discoverBackupBody =>
      'Export your favorites, categories, notes, highlights and links, and import them on another phone. More also shows your last automatic backup.';

  @override
  String get discoverTabletTitle => 'Reading pane on tablets';

  @override
  String get discoverTabletBody =>
      'Keep the song list on the left and the open song on the right. Use the previous and next buttons, or the Left and Right arrow keys, to move between songs.';

  @override
  String get discoverCardTitle => 'New here? See what the app can do';

  @override
  String get discoverCardBody =>
      'A short look at the features, whenever you like.';

  @override
  String get discoverCardDismiss => 'Close';

  @override
  String get homeRecent => 'Recent';

  @override
  String allSongsCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'All songs ($countString)';
  }

  @override
  String get recentEmpty => 'Songs you open will appear here.';

  @override
  String get sectionAppearance => 'Appearance';

  @override
  String get sectionReading => 'Reading';

  @override
  String get sectionReminder => 'Reminder';

  @override
  String get sectionYourData => 'Your data';

  @override
  String get sectionAbout => 'About';

  @override
  String get themeSystem => 'System';

  @override
  String get lyricTextSize => 'Lyric text size';

  @override
  String get lyricSizePreviewTamil => 'அருக்கு மங்கையர் மலரடி வருடியெ';

  @override
  String get lyricSizePreviewEnglish => 'arukku mangaiyar malaradi varudiye';

  @override
  String get dataStaysOnPhone => 'Your data stays on your device.';

  @override
  String allTemplesCount(int count) {
    return 'All temples ($count)';
  }

  @override
  String songCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count songs',
      one: '1 song',
    );
    return '$_temp0';
  }

  @override
  String get newCategory => 'New category';

  @override
  String get noCustomCategoriesHint =>
      'Create one to group songs your way, such as songs to learn this month.';

  @override
  String searchResultCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count results',
      one: '1 result',
    );
    return '$_temp0';
  }

  @override
  String get todaysPrayer => 'Today\'s prayer';

  @override
  String get prayer => 'Prayer';

  @override
  String get prayers => 'Prayers';

  @override
  String get allPrayers => 'All prayers';

  @override
  String get prayersCardBody => 'Prayers from the songs, to read any day';

  @override
  String prayerSongNumber(int number) {
    return 'Song $number';
  }

  @override
  String get prayerLearn => 'Learn these verses';

  @override
  String get prayersLoadFailed => 'The prayers couldn\'t be opened.';

  @override
  String get play => 'Play';

  @override
  String get playQuickRound => 'Quick round';

  @override
  String get playQuickRoundBody => '10 questions from songs you know';

  @override
  String get playNextLine => 'Which line comes next?';

  @override
  String get playOrderLines => 'Tap the lines in order';

  @override
  String get playMissingWord => 'Which word is missing?';

  @override
  String get playMeaning => 'What does this mean?';

  @override
  String get playCheck => 'Check';

  @override
  String get playNext => 'Continue';

  @override
  String get playBlank => 'blank';

  @override
  String get playCorrect => 'Right';

  @override
  String get playWrong => 'Not this one';

  @override
  String playResult(int right, int total) {
    return '$right of $total';
  }

  @override
  String get playAllRight => 'All right. Well learned.';

  @override
  String get playMissed => 'Look at these again';

  @override
  String get playAgain => 'Play again';

  @override
  String get playThisSong => 'Play this song';

  @override
  String get playDone => 'Done';

  @override
  String get playNoQuestions => 'No questions could be made.';

  @override
  String get learnPractise => 'Practise';

  @override
  String get learnRead => 'Read';

  @override
  String get share => 'Share';

  @override
  String get sharePrayer => 'Share prayer';

  @override
  String get learnPractiseNow => 'Practise now';

  @override
  String get learnAddForLater => 'Add for later';

  @override
  String get learnPractiseMore => 'Practise more';

  @override
  String get learnReviewDone => 'Today\'s review is done';

  @override
  String get learnPractiseNewVerses => 'Learn the new verses';

  @override
  String get learnPractiseVerses => 'Verse by verse';

  @override
  String get learnPractiseWhole => 'Recite from memory';

  @override
  String get learnPractiseWholeHint =>
      'After every chosen verse has been learned';

  @override
  String get learnRoundDone => 'Round complete';

  @override
  String learnRoundSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count verses',
      one: '1 verse',
    );
    return '$_temp0 practised';
  }

  @override
  String learnToGoOver(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count to go over again',
      one: '1 to go over again',
    );
    return '$_temp0';
  }

  @override
  String get learnRecitedClean => 'Recited without a stumble';

  @override
  String get learnOnceMore => 'Once more';

  @override
  String learnMissedOnes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'The $count I missed',
      one: 'The one I missed',
    );
    return '$_temp0';
  }

  @override
  String learnDueTomorrow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count verses come back for review tomorrow',
      one: '1 verse comes back for review tomorrow',
    );
    return '$_temp0';
  }

  @override
  String get learnDailyNew => 'New verses in the daily review';

  @override
  String get learnDailyNewOffBody =>
      'Off: you start new verses yourself, in practice.';

  @override
  String get learnNewWaitBacklog =>
      'More than 20 verses are due, so new verses wait.';

  @override
  String get learnNewWaitHard =>
      'New verses wait until a hard verse settles. You can still practise any song.';

  @override
  String get learnPathHere => 'You are here';

  @override
  String get learnStepHints => 'With hints';

  @override
  String get learnStepRecall => 'From memory';

  @override
  String get learnPathContinue => 'Continue your path';

  @override
  String get listen => 'Listen';

  @override
  String get listenNote =>
      'A computer voice reads the words slowly, for you to follow. It does not sing the tune. Tap a line to hear it.';

  @override
  String get listenVoiceFemale => 'Female';

  @override
  String get listenVoiceMale => 'Male';

  @override
  String get listenPace => 'Reading speed';

  @override
  String get listenPaceFast => 'Faster';

  @override
  String get listenPaceSteady => 'Steady';

  @override
  String get listenPaceSlow => 'Slower';

  @override
  String get listenPreviousLine => 'Previous line';

  @override
  String get listenNextLine => 'Next line';

  @override
  String get listenFailed => 'The voice could not start. Please try again.';

  @override
  String get creditIndicTtsTitle => 'IIT Madras, IndicTTS project';

  @override
  String get creditIndicTts => 'The Tamil voice recordings behind Listen';

  @override
  String get creditKuyilTitle => 'Zhagaram Labs';

  @override
  String get creditKuyil =>
      'The Kuyil voice in Listen (CC BY 4.0), adapted here for slow reading. Its vocoder is PiVo, by Empero AI';
}
