import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ta.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ta'),
  ];

  /// No description provided for @songs.
  ///
  /// In en, this message translates to:
  /// **'Songs'**
  String get songs;

  /// No description provided for @categories.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get categories;

  /// No description provided for @myLibrary.
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get myLibrary;

  /// No description provided for @temples.
  ///
  /// In en, this message translates to:
  /// **'Temples'**
  String get temples;

  /// No description provided for @more.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get more;

  /// No description provided for @exitAppTitle.
  ///
  /// In en, this message translates to:
  /// **'Exit App?'**
  String get exitAppTitle;

  /// No description provided for @exitAppMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to close Thiruppugazh?'**
  String get exitAppMessage;

  /// Button in the Exit app? dialog that closes the app
  ///
  /// In en, this message translates to:
  /// **'Exit'**
  String get exitApp;

  /// No description provided for @thiruppugazhTitle.
  ///
  /// In en, this message translates to:
  /// **'Thiruppugazh'**
  String get thiruppugazhTitle;

  /// No description provided for @noSongsFound.
  ///
  /// In en, this message translates to:
  /// **'No songs found in the database.'**
  String get noSongsFound;

  /// No description provided for @tuneNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'Tune not available'**
  String get tuneNotAvailable;

  /// No description provided for @temple.
  ///
  /// In en, this message translates to:
  /// **'Temple'**
  String get temple;

  /// No description provided for @tune.
  ///
  /// In en, this message translates to:
  /// **'Tune'**
  String get tune;

  /// No description provided for @lyrics.
  ///
  /// In en, this message translates to:
  /// **'Lyrics'**
  String get lyrics;

  /// No description provided for @wordSeparatedLyrics.
  ///
  /// In en, this message translates to:
  /// **'Word-separated Lyrics'**
  String get wordSeparatedLyrics;

  /// No description provided for @meaning.
  ///
  /// In en, this message translates to:
  /// **'Meaning'**
  String get meaning;

  /// No description provided for @searchOnYouTube.
  ///
  /// In en, this message translates to:
  /// **'Search on YouTube'**
  String get searchOnYouTube;

  /// No description provided for @openKaumaramPage.
  ///
  /// In en, this message translates to:
  /// **'Open Kaumaram Page'**
  String get openKaumaramPage;

  /// No description provided for @openMayuragiriPage.
  ///
  /// In en, this message translates to:
  /// **'Open Mayuragiri Page'**
  String get openMayuragiriPage;

  /// No description provided for @addToCategories.
  ///
  /// In en, this message translates to:
  /// **'Add to Categories'**
  String get addToCategories;

  /// No description provided for @createCategory.
  ///
  /// In en, this message translates to:
  /// **'Create Category'**
  String get createCategory;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @favorites.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get favorites;

  /// No description provided for @songAddedToFavorites.
  ///
  /// In en, this message translates to:
  /// **'Song {songTitle} added to Favorites'**
  String songAddedToFavorites(Object songTitle);

  /// No description provided for @songRemovedFromFavorites.
  ///
  /// In en, this message translates to:
  /// **'Song {songTitle} removed from Favorites'**
  String songRemovedFromFavorites(Object songTitle);

  /// No description provided for @categoriesUpdated.
  ///
  /// In en, this message translates to:
  /// **'Categories updated for {songTitle}'**
  String categoriesUpdated(Object songTitle);

  /// No description provided for @couldNotLaunchYouTube.
  ///
  /// In en, this message translates to:
  /// **'Could not launch YouTube for {songTitle}'**
  String couldNotLaunchYouTube(Object songTitle);

  /// No description provided for @couldNotLaunchUrl.
  ///
  /// In en, this message translates to:
  /// **'Could not launch the custom URL'**
  String get couldNotLaunchUrl;

  /// No description provided for @invalidUrl.
  ///
  /// In en, this message translates to:
  /// **'Invalid URL'**
  String get invalidUrl;

  /// No description provided for @noCategoriesFound.
  ///
  /// In en, this message translates to:
  /// **'No categories found.'**
  String get noCategoriesFound;

  /// No description provided for @createNewCategory.
  ///
  /// In en, this message translates to:
  /// **'Create New Category'**
  String get createNewCategory;

  /// No description provided for @categoryName.
  ///
  /// In en, this message translates to:
  /// **'Category Name'**
  String get categoryName;

  /// No description provided for @pleaseEnterCategoryName.
  ///
  /// In en, this message translates to:
  /// **'Please enter a category name.'**
  String get pleaseEnterCategoryName;

  /// No description provided for @categoryMinLength.
  ///
  /// In en, this message translates to:
  /// **'Category name must be at least 2 characters.'**
  String get categoryMinLength;

  /// No description provided for @categoryMaxLength.
  ///
  /// In en, this message translates to:
  /// **'Category name must not exceed 50 characters.'**
  String get categoryMaxLength;

  /// No description provided for @enterValidCategoryName.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid category name.'**
  String get enterValidCategoryName;

  /// No description provided for @categoryExists.
  ///
  /// In en, this message translates to:
  /// **'A category with this name already exists.'**
  String get categoryExists;

  /// No description provided for @errorCreatingCategory.
  ///
  /// In en, this message translates to:
  /// **'Error creating category'**
  String get errorCreatingCategory;

  /// No description provided for @create.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get create;

  /// No description provided for @globalSearch.
  ///
  /// In en, this message translates to:
  /// **'Global Search'**
  String get globalSearch;

  /// No description provided for @searchByTitleOrLyrics.
  ///
  /// In en, this message translates to:
  /// **'Search by title or lyrics...'**
  String get searchByTitleOrLyrics;

  /// No description provided for @startTypingToSearch.
  ///
  /// In en, this message translates to:
  /// **'Start typing to search'**
  String get startTypingToSearch;

  /// No description provided for @noResultsFound.
  ///
  /// In en, this message translates to:
  /// **'No results found.'**
  String get noResultsFound;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @light.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get light;

  /// No description provided for @dark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get dark;

  /// No description provided for @dailyReminder.
  ///
  /// In en, this message translates to:
  /// **'Daily notification'**
  String get dailyReminder;

  /// No description provided for @reminderTimeLabel.
  ///
  /// In en, this message translates to:
  /// **'Reminder time'**
  String get reminderTimeLabel;

  /// No description provided for @reminderPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Notifications are blocked for this app, so the reminder can\'t turn on. Allow notifications in system Settings and try again.'**
  String get reminderPermissionDenied;

  /// No description provided for @reminderNotificationTitle.
  ///
  /// In en, this message translates to:
  /// **'Thiruppugazh'**
  String get reminderNotificationTitle;

  /// No description provided for @reminderNotificationBody.
  ///
  /// In en, this message translates to:
  /// **'Time for your daily Thiruppugazh reading.'**
  String get reminderNotificationBody;

  /// No description provided for @practiceReminder.
  ///
  /// In en, this message translates to:
  /// **'Practice reminder'**
  String get practiceReminder;

  /// No description provided for @practiceReminderHint.
  ///
  /// In en, this message translates to:
  /// **'Only on days you haven\'t practised yet'**
  String get practiceReminderHint;

  /// No description provided for @practiceReminderBody.
  ///
  /// In en, this message translates to:
  /// **'Time to practise the verses you are learning.'**
  String get practiceReminderBody;

  /// No description provided for @creditsTitle.
  ///
  /// In en, this message translates to:
  /// **'Credits'**
  String get creditsTitle;

  /// No description provided for @creditMuruga.
  ///
  /// In en, this message translates to:
  /// **'Thirumuruga Peruman'**
  String get creditMuruga;

  /// No description provided for @creditArunagirinathar.
  ///
  /// In en, this message translates to:
  /// **'Arunagirinathar'**
  String get creditArunagirinathar;

  /// No description provided for @creditUmaMaheswariTitle.
  ///
  /// In en, this message translates to:
  /// **'Senthil Aandavan Adimai'**
  String get creditUmaMaheswariTitle;

  /// No description provided for @creditUmaMaheswari.
  ///
  /// In en, this message translates to:
  /// **'Uma Maheswari'**
  String get creditUmaMaheswari;

  /// No description provided for @creditLakshmiNarasimanTitle.
  ///
  /// In en, this message translates to:
  /// **'Thiruppugazh Adimai'**
  String get creditLakshmiNarasimanTitle;

  /// No description provided for @creditLakshmiNarasiman.
  ///
  /// In en, this message translates to:
  /// **'Lakshmi Narasiman'**
  String get creditLakshmiNarasiman;

  /// No description provided for @creditMagendranTitle.
  ///
  /// In en, this message translates to:
  /// **'Arunagirichelvar'**
  String get creditMagendranTitle;

  /// No description provided for @creditMagendran.
  ///
  /// In en, this message translates to:
  /// **'Magendran Balakisten'**
  String get creditMagendran;

  /// No description provided for @sriGopalaSundaram.
  ///
  /// In en, this message translates to:
  /// **'Sri Gopala Sundaram'**
  String get sriGopalaSundaram;

  /// No description provided for @thiruppugazhExplanatoryText.
  ///
  /// In en, this message translates to:
  /// **'Thiruppugazh explanatory text author'**
  String get thiruppugazhExplanatoryText;

  /// No description provided for @thiruSendhan.
  ///
  /// In en, this message translates to:
  /// **'Thiru. Sendhan'**
  String get thiruSendhan;

  /// No description provided for @kaumaramFounder.
  ///
  /// In en, this message translates to:
  /// **'Kaumaram Website founder'**
  String get kaumaramFounder;

  /// No description provided for @kaumaramTeam.
  ///
  /// In en, this message translates to:
  /// **'Kaumaram Team'**
  String get kaumaramTeam;

  /// No description provided for @kaumaramCoFounders.
  ///
  /// In en, this message translates to:
  /// **'Kaumaram website founders'**
  String get kaumaramCoFounders;

  /// No description provided for @mayuragiriTeam.
  ///
  /// In en, this message translates to:
  /// **'Mayuragiri.com Team'**
  String get mayuragiriTeam;

  /// No description provided for @mayuragiriCredit.
  ///
  /// In en, this message translates to:
  /// **'Thiru. Subramaniyan, Devakottai'**
  String get mayuragiriCredit;

  /// No description provided for @appDevelopment.
  ///
  /// In en, this message translates to:
  /// **'App Development'**
  String get appDevelopment;

  /// No description provided for @ayilavanAni.
  ///
  /// In en, this message translates to:
  /// **'Team Ayilavan'**
  String get ayilavanAni;

  /// No description provided for @murugaDevotees.
  ///
  /// In en, this message translates to:
  /// **'Muruga devotees worldwide'**
  String get murugaDevotees;

  /// Credits page: the last credit, thanking Muruga devotees around the world
  ///
  /// In en, this message translates to:
  /// **'For their devotion, prayers and support'**
  String get murugaDevoteesCredit;

  /// No description provided for @contact.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get contact;

  /// No description provided for @anErrorOccurred.
  ///
  /// In en, this message translates to:
  /// **'An error occurred'**
  String get anErrorOccurred;

  /// No description provided for @failedToLoadSongs.
  ///
  /// In en, this message translates to:
  /// **'Failed to load songs'**
  String get failedToLoadSongs;

  /// No description provided for @failedToLoadCategories.
  ///
  /// In en, this message translates to:
  /// **'Failed to load categories'**
  String get failedToLoadCategories;

  /// No description provided for @errorUpdatingFavorite.
  ///
  /// In en, this message translates to:
  /// **'Error updating favorite'**
  String get errorUpdatingFavorite;

  /// No description provided for @errorUpdatingCategory.
  ///
  /// In en, this message translates to:
  /// **'Error updating category'**
  String get errorUpdatingCategory;

  /// No description provided for @noteSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save the note. Your text is still here; please try again.'**
  String get noteSaveFailed;

  /// No description provided for @discardNoteTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard changes?'**
  String get discardNoteTitle;

  /// No description provided for @discardNoteMessage.
  ///
  /// In en, this message translates to:
  /// **'What you have written has not been saved.'**
  String get discardNoteMessage;

  /// No description provided for @discardNote.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get discardNote;

  /// No description provided for @searchFailed.
  ///
  /// In en, this message translates to:
  /// **'The search did not finish.'**
  String get searchFailed;

  /// No description provided for @linkSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save the link. Please try again.'**
  String get linkSaveFailed;

  /// No description provided for @errorUpdatingCategories.
  ///
  /// In en, this message translates to:
  /// **'Error updating categories'**
  String get errorUpdatingCategories;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @openExternalLink.
  ///
  /// In en, this message translates to:
  /// **'Open External Link'**
  String get openExternalLink;

  /// No description provided for @openExternalLinkConfirmation.
  ///
  /// In en, this message translates to:
  /// **'You are about to visit {domain}. Continue?'**
  String openExternalLinkConfirmation(Object domain);

  /// No description provided for @open.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get open;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @appLanguage.
  ///
  /// In en, this message translates to:
  /// **'App Language'**
  String get appLanguage;

  /// No description provided for @lyricsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Lyrics Language'**
  String get lyricsLanguage;

  /// No description provided for @englishLyricsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'English not available — showing Tamil'**
  String get englishLyricsUnavailable;

  /// No description provided for @tamil.
  ///
  /// In en, this message translates to:
  /// **'Tamil'**
  String get tamil;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @exportData.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get exportData;

  /// No description provided for @importData.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get importData;

  /// No description provided for @importConfirmationTitle.
  ///
  /// In en, this message translates to:
  /// **'Import Backup'**
  String get importConfirmationTitle;

  /// No description provided for @importConfirmationDetailedMessage.
  ///
  /// In en, this message translates to:
  /// **'This backup has {favorites} favorites, {categories} categories, {notes} notes, {highlights} highlights and {links} links, from {date}.\n\nCategories, Favorites and Links will be merged. Notes and Highlights will be overwritten for existing songs.\n\nContinue?'**
  String importConfirmationDetailedMessage(
    int favorites,
    int categories,
    int notes,
    int highlights,
    int links,
    String date,
  );

  /// No description provided for @importConfirmationLearning.
  ///
  /// In en, this message translates to:
  /// **'It also has {count, plural, =1{1 song} other{{count} songs}} you are learning. For each verse, the most recent practice is kept.'**
  String importConfirmationLearning(int count);

  /// No description provided for @learn.
  ///
  /// In en, this message translates to:
  /// **'Learn'**
  String get learn;

  /// No description provided for @practice.
  ///
  /// In en, this message translates to:
  /// **'Practice'**
  String get practice;

  /// No description provided for @learnSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save. Please try again.'**
  String get learnSaveFailed;

  /// No description provided for @learnLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Your learning list couldn\'t be read. Nothing has been removed.'**
  String get learnLoadFailed;

  /// No description provided for @learnAdded.
  ///
  /// In en, this message translates to:
  /// **'Added. Practise it from Songs I\'m learning.'**
  String get learnAdded;

  /// No description provided for @learnByHeart.
  ///
  /// In en, this message translates to:
  /// **'Learn by heart'**
  String get learnByHeart;

  /// No description provided for @learnTodayPlan.
  ///
  /// In en, this message translates to:
  /// **'{review} to revise, {fresh} new'**
  String learnTodayPlan(int review, int fresh);

  /// No description provided for @learnAboutMinutes.
  ///
  /// In en, this message translates to:
  /// **'About {minutes} min'**
  String learnAboutMinutes(int minutes);

  /// No description provided for @learnStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get learnStart;

  /// No description provided for @learnDoneForToday.
  ///
  /// In en, this message translates to:
  /// **'Done for today'**
  String get learnDoneForToday;

  /// No description provided for @learnNextDue.
  ///
  /// In en, this message translates to:
  /// **'Next: {date}, {count} to revise'**
  String learnNextDue(String date, int count);

  /// No description provided for @learnAllPaused.
  ///
  /// In en, this message translates to:
  /// **'All your songs are paused.'**
  String get learnAllPaused;

  /// No description provided for @learnMySongs.
  ///
  /// In en, this message translates to:
  /// **'Songs I\'m learning'**
  String get learnMySongs;

  /// No description provided for @learnAddSong.
  ///
  /// In en, this message translates to:
  /// **'Add a song'**
  String get learnAddSong;

  /// No description provided for @learnEmpty.
  ///
  /// In en, this message translates to:
  /// **'Choose a song and learn it a few lines at a time.'**
  String get learnEmpty;

  /// No description provided for @learnChooseSong.
  ///
  /// In en, this message translates to:
  /// **'Choose a song'**
  String get learnChooseSong;

  /// No description provided for @learnWholeSong.
  ///
  /// In en, this message translates to:
  /// **'Whole song ({count} verses)'**
  String learnWholeSong(int count);

  /// No description provided for @learnFirstHalf.
  ///
  /// In en, this message translates to:
  /// **'First half (verses {from}–{to})'**
  String learnFirstHalf(int from, int to);

  /// No description provided for @learnSecondHalf.
  ///
  /// In en, this message translates to:
  /// **'Second half (verses {from}–{to})'**
  String learnSecondHalf(int from, int to);

  /// No description provided for @learnChosenVerses.
  ///
  /// In en, this message translates to:
  /// **'Chosen verses'**
  String get learnChosenVerses;

  /// No description provided for @learnFrom.
  ///
  /// In en, this message translates to:
  /// **'From verse'**
  String get learnFrom;

  /// No description provided for @learnTo.
  ///
  /// In en, this message translates to:
  /// **'To verse'**
  String get learnTo;

  /// No description provided for @learnStartLearning.
  ///
  /// In en, this message translates to:
  /// **'Start learning'**
  String get learnStartLearning;

  /// No description provided for @learnNotReady.
  ///
  /// In en, this message translates to:
  /// **'The text of this song is being checked. It cannot be learned yet.'**
  String get learnNotReady;

  /// No description provided for @learnOptions.
  ///
  /// In en, this message translates to:
  /// **'Options'**
  String get learnOptions;

  /// No description provided for @learnChangeVerses.
  ///
  /// In en, this message translates to:
  /// **'Change verses'**
  String get learnChangeVerses;

  /// No description provided for @learnPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get learnPause;

  /// No description provided for @learnResume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get learnResume;

  /// No description provided for @learnPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get learnPaused;

  /// No description provided for @learnOpenSong.
  ///
  /// In en, this message translates to:
  /// **'Open song'**
  String get learnOpenSong;

  /// No description provided for @learnRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get learnRemove;

  /// No description provided for @learnRemoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Stop learning this song?'**
  String get learnRemoveTitle;

  /// No description provided for @learnRemoveMessage.
  ///
  /// In en, this message translates to:
  /// **'Its practice progress will be deleted.'**
  String get learnRemoveMessage;

  /// No description provided for @learnProgress.
  ///
  /// In en, this message translates to:
  /// **'{started} of {total} verses started · {known} by heart'**
  String learnProgress(int started, int total, int known);

  /// No description provided for @learnSongsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 song} other{{count} songs}}'**
  String learnSongsCount(int count);

  /// No description provided for @learnSettings.
  ///
  /// In en, this message translates to:
  /// **'Learning settings'**
  String get learnSettings;

  /// No description provided for @learnPath.
  ///
  /// In en, this message translates to:
  /// **'Learning path'**
  String get learnPath;

  /// No description provided for @learnLevel.
  ///
  /// In en, this message translates to:
  /// **'Level {n}'**
  String learnLevel(int n);

  /// No description provided for @learnGroupVinayagar.
  ///
  /// In en, this message translates to:
  /// **'Vinayagar Thuthi'**
  String get learnGroupVinayagar;

  /// No description provided for @learnGroupFourLines.
  ///
  /// In en, this message translates to:
  /// **'4 Lines Thiruppugazh'**
  String get learnGroupFourLines;

  /// No description provided for @learnGroupArupadai.
  ///
  /// In en, this message translates to:
  /// **'Arupadai Thiruppugazh'**
  String get learnGroupArupadai;

  /// No description provided for @learnGroupPanchaBootha.
  ///
  /// In en, this message translates to:
  /// **'Pancha Bootha Sthalam'**
  String get learnGroupPanchaBootha;

  /// No description provided for @learnGroupSthalam.
  ///
  /// In en, this message translates to:
  /// **'Thiruppugazh Sthalams'**
  String get learnGroupSthalam;

  /// No description provided for @learnGroupPothu.
  ///
  /// In en, this message translates to:
  /// **'Pothu Paadalgal'**
  String get learnGroupPothu;

  /// No description provided for @learnGroupPart.
  ///
  /// In en, this message translates to:
  /// **'{name} - Part {n}'**
  String learnGroupPart(String name, int n);

  /// No description provided for @learnPathLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'The levels couldn\'t be read.'**
  String get learnPathLoadFailed;

  /// No description provided for @learnLevelAdded.
  ///
  /// In en, this message translates to:
  /// **'Already in your songs'**
  String get learnLevelAdded;

  /// No description provided for @learnLevelByHeart.
  ///
  /// In en, this message translates to:
  /// **'By heart'**
  String get learnLevelByHeart;

  /// No description provided for @learnPathNextBody.
  ///
  /// In en, this message translates to:
  /// **'Level {n} · {name}\n{title}'**
  String learnPathNextBody(int n, String name, String title);

  /// No description provided for @learnPathIntro.
  ///
  /// In en, this message translates to:
  /// **'Short songs in {levels} levels. Go at your own pace, and begin any song at any time.'**
  String learnPathIntro(int levels);

  /// No description provided for @learnLevelQuiz.
  ///
  /// In en, this message translates to:
  /// **'Quiz this level'**
  String get learnLevelQuiz;

  /// No description provided for @learnLevelQuizBody.
  ///
  /// In en, this message translates to:
  /// **'Questions from the verses you have learned'**
  String get learnLevelQuizBody;

  /// No description provided for @learnNowByHeart.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 song is now by heart} other{{count} songs are now by heart}}'**
  String learnNowByHeart(int count);

  /// No description provided for @learnLevelComplete.
  ///
  /// In en, this message translates to:
  /// **'Level {n} is complete. Every song in it is by heart.'**
  String learnLevelComplete(int n);

  /// No description provided for @learnPathDone.
  ///
  /// In en, this message translates to:
  /// **'You have been through every song of the path.'**
  String get learnPathDone;

  /// No description provided for @learnPathNextLine.
  ///
  /// In en, this message translates to:
  /// **'Next: Level {n} · {name}'**
  String learnPathNextLine(int n, String name);

  /// Under a level of the Learning path once a song in it is begun.
  ///
  /// In en, this message translates to:
  /// **'{byHeart} of {total} by heart'**
  String learnLevelCount(int byHeart, int total);

  /// No description provided for @learnLevelLearning.
  ///
  /// In en, this message translates to:
  /// **'{n} learning'**
  String learnLevelLearning(int n);

  /// Under the Learning path card on the Learn tab once a song is begun.
  ///
  /// In en, this message translates to:
  /// **'{byHeart} of {total} songs by heart'**
  String learnPathSummary(int byHeart, int total);

  /// No description provided for @learnNewPerDay.
  ///
  /// In en, this message translates to:
  /// **'New verses a day'**
  String get learnNewPerDay;

  /// No description provided for @learnVerseOf.
  ///
  /// In en, this message translates to:
  /// **'Verse {number} of {total}'**
  String learnVerseOf(int number, int total);

  /// No description provided for @learnCardOf.
  ///
  /// In en, this message translates to:
  /// **'{number}/{total}'**
  String learnCardOf(int number, int total);

  /// No description provided for @learnPreviousEnding.
  ///
  /// In en, this message translates to:
  /// **'End of the previous verse'**
  String get learnPreviousEnding;

  /// No description provided for @learnSayNext.
  ///
  /// In en, this message translates to:
  /// **'Say the next verse aloud.'**
  String get learnSayNext;

  /// No description provided for @learnSayFirst.
  ///
  /// In en, this message translates to:
  /// **'Say the first verse aloud.'**
  String get learnSayFirst;

  /// No description provided for @learnReadAloud.
  ///
  /// In en, this message translates to:
  /// **'Read it aloud three times.'**
  String get learnReadAloud;

  /// No description provided for @learnSayWithHints.
  ///
  /// In en, this message translates to:
  /// **'Say it with the help of the first letters.'**
  String get learnSayWithHints;

  /// No description provided for @learnHint.
  ///
  /// In en, this message translates to:
  /// **'Hint'**
  String get learnHint;

  /// No description provided for @learnShow.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get learnShow;

  /// No description provided for @learnNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get learnNext;

  /// No description provided for @learnAgain.
  ///
  /// In en, this message translates to:
  /// **'Again'**
  String get learnAgain;

  /// No description provided for @learnHard.
  ///
  /// In en, this message translates to:
  /// **'Hard'**
  String get learnHard;

  /// No description provided for @learnGotIt.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get learnGotIt;

  /// No description provided for @learnRecite.
  ///
  /// In en, this message translates to:
  /// **'Whole song'**
  String get learnRecite;

  /// No description provided for @learnReciteAll.
  ///
  /// In en, this message translates to:
  /// **'Say the whole song aloud.'**
  String get learnReciteAll;

  /// No description provided for @learnReciteStumbled.
  ///
  /// In en, this message translates to:
  /// **'Tap any verse you stumbled on.'**
  String get learnReciteStumbled;

  /// No description provided for @learnStumbled.
  ///
  /// In en, this message translates to:
  /// **'Stumbled'**
  String get learnStumbled;

  /// No description provided for @learnCorrected.
  ///
  /// In en, this message translates to:
  /// **'This verse was corrected in an app update. Check it below.'**
  String get learnCorrected;

  /// No description provided for @learnWordsSplit.
  ///
  /// In en, this message translates to:
  /// **'Words separated'**
  String get learnWordsSplit;

  /// No description provided for @learnMeaning.
  ///
  /// In en, this message translates to:
  /// **'Meaning'**
  String get learnMeaning;

  /// No description provided for @learnSummary.
  ///
  /// In en, this message translates to:
  /// **'{review} revised · {fresh} new'**
  String learnSummary(int review, int fresh);

  /// No description provided for @learnReviseMore.
  ///
  /// In en, this message translates to:
  /// **'Revise more'**
  String get learnReviseMore;

  /// No description provided for @learnPractiseIn.
  ///
  /// In en, this message translates to:
  /// **'Practise in'**
  String get learnPractiseIn;

  /// No description provided for @importResultSuccess.
  ///
  /// In en, this message translates to:
  /// **'Import completed successfully'**
  String get importResultSuccess;

  /// No description provided for @importResultWithSkips.
  ///
  /// In en, this message translates to:
  /// **'Import completed. {skipped} item(s) skipped (song no longer available).'**
  String importResultWithSkips(int skipped);

  /// No description provided for @importFileInvalid.
  ///
  /// In en, this message translates to:
  /// **'This file isn\'t a valid Thiruppugazh backup.'**
  String get importFileInvalid;

  /// No description provided for @importFileReadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t read that file.'**
  String get importFileReadError;

  /// No description provided for @lastAutoBackupLabel.
  ///
  /// In en, this message translates to:
  /// **'Last automatic backup: {time}'**
  String lastAutoBackupLabel(String time);

  /// No description provided for @lastAutoBackupNever.
  ///
  /// In en, this message translates to:
  /// **'Last automatic backup: not yet'**
  String get lastAutoBackupNever;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailLabel;

  /// No description provided for @websiteLabel.
  ///
  /// In en, this message translates to:
  /// **'Website'**
  String get websiteLabel;

  /// No description provided for @followUs.
  ///
  /// In en, this message translates to:
  /// **'Follow us'**
  String get followUs;

  /// No description provided for @copyEmail.
  ///
  /// In en, this message translates to:
  /// **'Copy email'**
  String get copyEmail;

  /// No description provided for @emailCopied.
  ///
  /// In en, this message translates to:
  /// **'Email copied'**
  String get emailCopied;

  /// Contact page: tapping the email found no mail app
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open an email app'**
  String get couldNotOpenEmail;

  /// Export choice: Android's Save to screen (Downloads, phone storage, Drive)
  ///
  /// In en, this message translates to:
  /// **'Save to a file'**
  String get exportSaveToFile;

  /// Export choice: the Android share sheet (WhatsApp, email...)
  ///
  /// In en, this message translates to:
  /// **'Send with another app'**
  String get exportSendCopy;

  /// Shown only after the backup file was actually written
  ///
  /// In en, this message translates to:
  /// **'Backup saved'**
  String get exportSaved;

  /// No description provided for @exportFailedGeneric.
  ///
  /// In en, this message translates to:
  /// **'Export failed. Please try again.'**
  String get exportFailedGeneric;

  /// No description provided for @importFailedGeneric.
  ///
  /// In en, this message translates to:
  /// **'Import failed. Please try again.'**
  String get importFailedGeneric;

  /// No description provided for @songNote.
  ///
  /// In en, this message translates to:
  /// **'Song Note'**
  String get songNote;

  /// No description provided for @enterThoughts.
  ///
  /// In en, this message translates to:
  /// **'Enter your thoughts here!'**
  String get enterThoughts;

  /// No description provided for @shareText.
  ///
  /// In en, this message translates to:
  /// **'Share Text'**
  String get shareText;

  /// No description provided for @shareLink.
  ///
  /// In en, this message translates to:
  /// **'Share Link'**
  String get shareLink;

  /// No description provided for @searchInGoogle.
  ///
  /// In en, this message translates to:
  /// **'Search in Google'**
  String get searchInGoogle;

  /// No description provided for @removeFromFavorites.
  ///
  /// In en, this message translates to:
  /// **'Remove from favorites'**
  String get removeFromFavorites;

  /// No description provided for @addToFavorites.
  ///
  /// In en, this message translates to:
  /// **'Add to favorites'**
  String get addToFavorites;

  /// No description provided for @tapToToggleFavorite.
  ///
  /// In en, this message translates to:
  /// **'Tap to toggle favorite status'**
  String get tapToToggleFavorite;

  /// No description provided for @randomSong.
  ///
  /// In en, this message translates to:
  /// **'Random song'**
  String get randomSong;

  /// No description provided for @tapToViewRandomSong.
  ///
  /// In en, this message translates to:
  /// **'Tap to view a random song'**
  String get tapToViewRandomSong;

  /// No description provided for @todaysSong.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Song'**
  String get todaysSong;

  /// No description provided for @tapToViewTodaysSong.
  ///
  /// In en, this message translates to:
  /// **'Tap to view today\'s song'**
  String get tapToViewTodaysSong;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get loading;

  /// No description provided for @tapToAddCategories.
  ///
  /// In en, this message translates to:
  /// **'Tap to add song to categories'**
  String get tapToAddCategories;

  /// No description provided for @renameCategory.
  ///
  /// In en, this message translates to:
  /// **'Rename Category'**
  String get renameCategory;

  /// No description provided for @deleteCategoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Category'**
  String get deleteCategoryTitle;

  /// No description provided for @deleteCategoryConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete \"{categoryName}\"? This action cannot be undone.'**
  String deleteCategoryConfirmation(Object categoryName);

  /// No description provided for @rename.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get rename;

  /// No description provided for @customCategories.
  ///
  /// In en, this message translates to:
  /// **'Your categories'**
  String get customCategories;

  /// No description provided for @noCustomCategories.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t created any categories yet'**
  String get noCustomCategories;

  /// No description provided for @searchFilterTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get searchFilterTitle;

  /// No description provided for @searchFilterLyrics.
  ///
  /// In en, this message translates to:
  /// **'Lyrics'**
  String get searchFilterLyrics;

  /// No description provided for @searchFilterTemple.
  ///
  /// In en, this message translates to:
  /// **'Temple'**
  String get searchFilterTemple;

  /// No description provided for @searchFilterKaumaramId.
  ///
  /// In en, this message translates to:
  /// **'Kaumaram ID'**
  String get searchFilterKaumaramId;

  /// No description provided for @checkOutSong.
  ///
  /// In en, this message translates to:
  /// **'Check out \"{songTitle}\" on the Thiruppugazh App!'**
  String checkOutSong(Object songTitle);

  /// No description provided for @tapToOpenInApp.
  ///
  /// In en, this message translates to:
  /// **'Tap to open in app:'**
  String get tapToOpenInApp;

  /// No description provided for @getTheAppHere.
  ///
  /// In en, this message translates to:
  /// **'Get the app here:'**
  String get getTheAppHere;

  /// No description provided for @title.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get title;

  /// No description provided for @noTemplesFound.
  ///
  /// In en, this message translates to:
  /// **'No temples found'**
  String get noTemplesFound;

  /// No description provided for @arupadaiVeedu.
  ///
  /// In en, this message translates to:
  /// **'Arupadai Veedu'**
  String get arupadaiVeedu;

  /// No description provided for @arupadaiVeeduSubtitle.
  ///
  /// In en, this message translates to:
  /// **'The six sacred abodes of Lord Murugan'**
  String get arupadaiVeeduSubtitle;

  /// No description provided for @noSongsFoundForTemple.
  ///
  /// In en, this message translates to:
  /// **'No songs found for this temple'**
  String get noSongsFoundForTemple;

  /// No description provided for @thiruppugazhHeroImage.
  ///
  /// In en, this message translates to:
  /// **'Thiruppugazh hero image'**
  String get thiruppugazhHeroImage;

  /// No description provided for @tapToViewSongDetails.
  ///
  /// In en, this message translates to:
  /// **'Tap to view song details'**
  String get tapToViewSongDetails;

  /// No description provided for @notes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notes;

  /// No description provided for @noHighlightsFound.
  ///
  /// In en, this message translates to:
  /// **'No highlights yet.'**
  String get noHighlightsFound;

  /// No description provided for @noNotesFound.
  ///
  /// In en, this message translates to:
  /// **'No notes yet.'**
  String get noNotesFound;

  /// No description provided for @deleteNote.
  ///
  /// In en, this message translates to:
  /// **'Delete Note'**
  String get deleteNote;

  /// No description provided for @deleteNoteConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this note?'**
  String get deleteNoteConfirmation;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @highlight.
  ///
  /// In en, this message translates to:
  /// **'Highlight'**
  String get highlight;

  /// No description provided for @highlights.
  ///
  /// In en, this message translates to:
  /// **'Highlights'**
  String get highlights;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicy;

  /// No description provided for @checkForUpdates.
  ///
  /// In en, this message translates to:
  /// **'Check for updates'**
  String get checkForUpdates;

  /// No description provided for @couldNotOpenPlayStore.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open Google Play'**
  String get couldNotOpenPlayStore;

  /// No description provided for @appVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version} ({build})'**
  String appVersion(String version, String build);

  /// No description provided for @viewSourceCode.
  ///
  /// In en, this message translates to:
  /// **'View Source Code on GitHub'**
  String get viewSourceCode;

  /// No description provided for @increaseLyricsFontSize.
  ///
  /// In en, this message translates to:
  /// **'Increase lyrics font size'**
  String get increaseLyricsFontSize;

  /// No description provided for @decreaseLyricsFontSize.
  ///
  /// In en, this message translates to:
  /// **'Decrease lyrics font size'**
  String get decreaseLyricsFontSize;

  /// No description provided for @links.
  ///
  /// In en, this message translates to:
  /// **'Links'**
  String get links;

  /// No description provided for @addLink.
  ///
  /// In en, this message translates to:
  /// **'Add Link'**
  String get addLink;

  /// No description provided for @linkUrl.
  ///
  /// In en, this message translates to:
  /// **'Link (URL)'**
  String get linkUrl;

  /// No description provided for @linkLabelOptional.
  ///
  /// In en, this message translates to:
  /// **'Label (optional)'**
  String get linkLabelOptional;

  /// No description provided for @pasteLink.
  ///
  /// In en, this message translates to:
  /// **'Paste'**
  String get pasteLink;

  /// No description provided for @linkInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid web link starting with http:// or https://'**
  String get linkInvalid;

  /// No description provided for @linkCouldNotOpen.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open this link'**
  String get linkCouldNotOpen;

  /// No description provided for @noLinksFound.
  ///
  /// In en, this message translates to:
  /// **'No links yet.'**
  String get noLinksFound;

  /// No description provided for @deleteLink.
  ///
  /// In en, this message translates to:
  /// **'Delete Link'**
  String get deleteLink;

  /// No description provided for @deleteLinkConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to remove this link?'**
  String get deleteLinkConfirmation;

  /// No description provided for @linkAddedToSong.
  ///
  /// In en, this message translates to:
  /// **'Link added to {song}'**
  String linkAddedToSong(String song);

  /// No description provided for @pickSongForLink.
  ///
  /// In en, this message translates to:
  /// **'Pick a song for this link'**
  String get pickSongForLink;

  /// No description provided for @searchSongsHint.
  ///
  /// In en, this message translates to:
  /// **'Search songs'**
  String get searchSongsHint;

  /// No description provided for @sharedLinkNotFound.
  ///
  /// In en, this message translates to:
  /// **'No web link found in what you shared.'**
  String get sharedLinkNotFound;

  /// No description provided for @linkAlreadyAdded.
  ///
  /// In en, this message translates to:
  /// **'This song already has that link.'**
  String get linkAlreadyAdded;

  /// No description provided for @chantingMode.
  ///
  /// In en, this message translates to:
  /// **'Chanting mode'**
  String get chantingMode;

  /// No description provided for @chantManual.
  ///
  /// In en, this message translates to:
  /// **'Manual'**
  String get chantManual;

  /// No description provided for @chantAuto.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get chantAuto;

  /// No description provided for @chantPace.
  ///
  /// In en, this message translates to:
  /// **'Time per verse'**
  String get chantPace;

  /// No description provided for @chantSeconds.
  ///
  /// In en, this message translates to:
  /// **'{seconds}s'**
  String chantSeconds(int seconds);

  /// No description provided for @chantPlay.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get chantPlay;

  /// No description provided for @chantPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get chantPause;

  /// No description provided for @chantPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous verse'**
  String get chantPrevious;

  /// No description provided for @chantNext.
  ///
  /// In en, this message translates to:
  /// **'Next verse'**
  String get chantNext;

  /// No description provided for @chantProgress.
  ///
  /// In en, this message translates to:
  /// **'{current} of {total}'**
  String chantProgress(int current, int total);

  /// No description provided for @chantFinished.
  ///
  /// In en, this message translates to:
  /// **'Song complete'**
  String get chantFinished;

  /// No description provided for @chantStartAgain.
  ///
  /// In en, this message translates to:
  /// **'Start again'**
  String get chantStartAgain;

  /// Button on the chanting screen after the song is complete; goes back to the song.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get chantDone;

  /// No description provided for @chantShowTune.
  ///
  /// In en, this message translates to:
  /// **'Show tune'**
  String get chantShowTune;

  /// No description provided for @continueWhereLeftOff.
  ///
  /// In en, this message translates to:
  /// **'Continue where you left off'**
  String get continueWhereLeftOff;

  /// No description provided for @continueChantingAt.
  ///
  /// In en, this message translates to:
  /// **'Chanting: {current} of {total}'**
  String continueChantingAt(int current, int total);

  /// No description provided for @chantOneMinute.
  ///
  /// In en, this message translates to:
  /// **'1 min'**
  String get chantOneMinute;

  /// No description provided for @noSongsInCategory.
  ///
  /// In en, this message translates to:
  /// **'No songs found in \"{name}\".'**
  String noSongsInCategory(String name);

  /// No description provided for @couldNotLaunchGoogle.
  ///
  /// In en, this message translates to:
  /// **'Could not launch Google for {songTitle}'**
  String couldNotLaunchGoogle(String songTitle);

  /// No description provided for @couldNotLaunchMayuragiri.
  ///
  /// In en, this message translates to:
  /// **'Could not launch Mayuragiri'**
  String get couldNotLaunchMayuragiri;

  /// No description provided for @errorLoadingRandomSong.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load a song. Please try again.'**
  String get errorLoadingRandomSong;

  /// No description provided for @backupShareSubject.
  ///
  /// In en, this message translates to:
  /// **'Thiruppugazh Backup'**
  String get backupShareSubject;

  /// No description provided for @backupShareText.
  ///
  /// In en, this message translates to:
  /// **'Backup of Thiruppugazh app data created on {date}'**
  String backupShareText(String date);

  /// No description provided for @importUnknownDate.
  ///
  /// In en, this message translates to:
  /// **'an unknown date'**
  String get importUnknownDate;

  /// No description provided for @couldNotOpenGithub.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the GitHub repository'**
  String get couldNotOpenGithub;

  /// No description provided for @selectSongToRead.
  ///
  /// In en, this message translates to:
  /// **'Choose a song to read it here'**
  String get selectSongToRead;

  /// No description provided for @previousSong.
  ///
  /// In en, this message translates to:
  /// **'Previous song'**
  String get previousSong;

  /// No description provided for @nextSong.
  ///
  /// In en, this message translates to:
  /// **'Next song'**
  String get nextSong;

  /// No description provided for @failedToLoadTemples.
  ///
  /// In en, this message translates to:
  /// **'Failed to load temples'**
  String get failedToLoadTemples;

  /// No description provided for @recentlyRead.
  ///
  /// In en, this message translates to:
  /// **'Recently read'**
  String get recentlyRead;

  /// No description provided for @highlightsHint.
  ///
  /// In en, this message translates to:
  /// **'On a song, select some lines and choose Highlight. They will be gathered here.'**
  String get highlightsHint;

  /// No description provided for @notesHint.
  ///
  /// In en, this message translates to:
  /// **'Use Song Note on any song to write a reflection. Your notes will be gathered here.'**
  String get notesHint;

  /// No description provided for @linksHint.
  ///
  /// In en, this message translates to:
  /// **'Use Add Link on a song, or share a link from YouTube or any app and choose Thiruppugazh.'**
  String get linksHint;

  /// No description provided for @keepScreenOnReading.
  ///
  /// In en, this message translates to:
  /// **'Keep the screen on while reading'**
  String get keepScreenOnReading;

  /// No description provided for @keepScreenOnReadingHint.
  ///
  /// In en, this message translates to:
  /// **'Stops the screen from dimming on a song page. Chanting mode always does this.'**
  String get keepScreenOnReadingHint;

  /// Switch on the More page. Turns the peacock mascot on or off everywhere.
  ///
  /// In en, this message translates to:
  /// **'Show the peacock'**
  String get showMascot;

  /// No description provided for @showMascotHint.
  ///
  /// In en, this message translates to:
  /// **'A friendly face in quiet moments. Turn off to hide him everywhere.'**
  String get showMascotHint;

  /// No description provided for @recentSearches.
  ///
  /// In en, this message translates to:
  /// **'Recent searches'**
  String get recentSearches;

  /// No description provided for @clearRecentSearches.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clearRecentSearches;

  /// No description provided for @filterLibraryHint.
  ///
  /// In en, this message translates to:
  /// **'Filter by song or text'**
  String get filterLibraryHint;

  /// No description provided for @clearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get clearSearch;

  /// No description provided for @discoverTitle.
  ///
  /// In en, this message translates to:
  /// **'Discover features'**
  String get discoverTitle;

  /// No description provided for @discoverIntro.
  ///
  /// In en, this message translates to:
  /// **'A short look at what the app can do. Open anything that interests you. Nothing here changes your data.'**
  String get discoverIntro;

  /// No description provided for @discoverTryIt.
  ///
  /// In en, this message translates to:
  /// **'Try it'**
  String get discoverTryIt;

  /// No description provided for @discoverLearnBody.
  ///
  /// In en, this message translates to:
  /// **'Learn a song a verse at a time, and revise it over the following days. Add songs in the Learn tab, or with the cap at the top of a song.'**
  String get discoverLearnBody;

  /// No description provided for @discoverChantingTitle.
  ///
  /// In en, this message translates to:
  /// **'Chanting mode'**
  String get discoverChantingTitle;

  /// No description provided for @discoverChantingBody.
  ///
  /// In en, this message translates to:
  /// **'On any song, tap the play button at the top to read one verse at a time, in large text, with the tune as a cue.'**
  String get discoverChantingBody;

  /// No description provided for @discoverListenTitle.
  ///
  /// In en, this message translates to:
  /// **'Listen to the lyrics'**
  String get discoverListenTitle;

  /// No description provided for @discoverListenBody.
  ///
  /// In en, this message translates to:
  /// **'On a song, tap Listen. A voice reads the word-separated lyrics line by line and marks each word, so you can follow. It works without internet. A few songs do not have it yet.'**
  String get discoverListenBody;

  /// No description provided for @discoverContinueTitle.
  ///
  /// In en, this message translates to:
  /// **'Recent songs'**
  String get discoverContinueTitle;

  /// No description provided for @discoverContinueBody.
  ///
  /// In en, this message translates to:
  /// **'Recent, on the Songs tab, lists the songs you opened. If you stopped chanting part way, tap the play button there to carry on from that verse.'**
  String get discoverContinueBody;

  /// No description provided for @discoverFavoritesTitle.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get discoverFavoritesTitle;

  /// No description provided for @discoverFavoritesBody.
  ///
  /// In en, this message translates to:
  /// **'Tap the heart on a song to keep it in your Favorites.'**
  String get discoverFavoritesBody;

  /// No description provided for @discoverCategoriesTitle.
  ///
  /// In en, this message translates to:
  /// **'Your own categories'**
  String get discoverCategoriesTitle;

  /// No description provided for @discoverCategoriesBody.
  ///
  /// In en, this message translates to:
  /// **'Group songs your own way, such as one list for each day of the week.'**
  String get discoverCategoriesBody;

  /// No description provided for @discoverLibraryTitle.
  ///
  /// In en, this message translates to:
  /// **'Highlights, notes and links'**
  String get discoverLibraryTitle;

  /// No description provided for @discoverLibraryBody.
  ///
  /// In en, this message translates to:
  /// **'Highlight verses, write a note or attach a link on any song. They are all gathered in your Library.'**
  String get discoverLibraryBody;

  /// No description provided for @discoverLinksTitle.
  ///
  /// In en, this message translates to:
  /// **'Links on songs'**
  String get discoverLinksTitle;

  /// No description provided for @discoverLinksBody.
  ///
  /// In en, this message translates to:
  /// **'On a song, tap Add Link to keep a kirtan video or discourse with it.'**
  String get discoverLinksBody;

  /// No description provided for @discoverShareTitle.
  ///
  /// In en, this message translates to:
  /// **'Share a link into the app'**
  String get discoverShareTitle;

  /// No description provided for @discoverShareBody.
  ///
  /// In en, this message translates to:
  /// **'Share a link from YouTube or a browser and choose Thiruppugazh. Pick the song and it is saved.'**
  String get discoverShareBody;

  /// No description provided for @discoverWidgetTitle.
  ///
  /// In en, this message translates to:
  /// **'Today\'s song widget'**
  String get discoverWidgetTitle;

  /// No description provided for @discoverWidgetBody.
  ///
  /// In en, this message translates to:
  /// **'Add Thiruppugazh from your phone\'s widget picker to see today\'s song on your home screen.'**
  String get discoverWidgetBody;

  /// No description provided for @discoverReminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily reminder'**
  String get discoverReminderTitle;

  /// No description provided for @discoverReminderBody.
  ///
  /// In en, this message translates to:
  /// **'Turn on a daily notification in More. Tapping it opens today\'s song.'**
  String get discoverReminderBody;

  /// No description provided for @discoverSearchTitle.
  ///
  /// In en, this message translates to:
  /// **'Search by title or lyrics'**
  String get discoverSearchTitle;

  /// No description provided for @discoverSearchBody.
  ///
  /// In en, this message translates to:
  /// **'Search shows the line that matched, and remembers your last few searches.'**
  String get discoverSearchBody;

  /// No description provided for @discoverKeepAwakeTitle.
  ///
  /// In en, this message translates to:
  /// **'Keep the screen on'**
  String get discoverKeepAwakeTitle;

  /// No description provided for @discoverKeepAwakeBody.
  ///
  /// In en, this message translates to:
  /// **'Stop the screen dimming while you read. Switch it on in More.'**
  String get discoverKeepAwakeBody;

  /// No description provided for @discoverLanguageTitle.
  ///
  /// In en, this message translates to:
  /// **'Language and text size'**
  String get discoverLanguageTitle;

  /// No description provided for @discoverLanguageBody.
  ///
  /// In en, this message translates to:
  /// **'Choose Tamil or English lyrics in More or at the top of a song. Both places change the lyric text size too.'**
  String get discoverLanguageBody;

  /// No description provided for @discoverBackupTitle.
  ///
  /// In en, this message translates to:
  /// **'Backup and restore'**
  String get discoverBackupTitle;

  /// No description provided for @discoverBackupBody.
  ///
  /// In en, this message translates to:
  /// **'Export your favorites, categories, notes, highlights and links, and import them on another phone. More also shows your last automatic backup.'**
  String get discoverBackupBody;

  /// No description provided for @discoverTabletTitle.
  ///
  /// In en, this message translates to:
  /// **'Reading pane on tablets'**
  String get discoverTabletTitle;

  /// No description provided for @discoverTabletBody.
  ///
  /// In en, this message translates to:
  /// **'Keep the song list on the left and the open song on the right. Use the previous and next buttons, or the Left and Right arrow keys, to move between songs.'**
  String get discoverTabletBody;

  /// No description provided for @discoverCardTitle.
  ///
  /// In en, this message translates to:
  /// **'New here? See what the app can do'**
  String get discoverCardTitle;

  /// No description provided for @discoverCardBody.
  ///
  /// In en, this message translates to:
  /// **'A short look at the features, whenever you like.'**
  String get discoverCardBody;

  /// No description provided for @discoverCardDismiss.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get discoverCardDismiss;

  /// Home button that lists the songs opened most recently.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get homeRecent;

  /// Heading above the full song list on Home.
  ///
  /// In en, this message translates to:
  /// **'All songs ({count})'**
  String allSongsCount(int count);

  /// Shown in the Recent sheet before any song has been opened.
  ///
  /// In en, this message translates to:
  /// **'Songs you open will appear here.'**
  String get recentEmpty;

  /// Heading on the More page above theme and lyric text size.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get sectionAppearance;

  /// Heading on the More page above the keep-screen-on switch.
  ///
  /// In en, this message translates to:
  /// **'Reading'**
  String get sectionReading;

  /// Heading on the More page above the daily reminder.
  ///
  /// In en, this message translates to:
  /// **'Reminder'**
  String get sectionReminder;

  /// Heading on the More page above Export / Import and the last backup.
  ///
  /// In en, this message translates to:
  /// **'Your data'**
  String get sectionYourData;

  /// Heading on the More page above Discover, privacy policy, updates, source code and credits.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get sectionAbout;

  /// Short label on the theme card that follows the phone setting.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// Label of the lyric text size slider on the More page.
  ///
  /// In en, this message translates to:
  /// **'Lyric text size'**
  String get lyricTextSize;

  /// A real lyric line (song 7, first line) shown under the size slider when lyrics are in Tamil. Same in both languages.
  ///
  /// In en, this message translates to:
  /// **'அருக்கு மங்கையர் மலரடி வருடியெ'**
  String get lyricSizePreviewTamil;

  /// The same lyric line in English letters, shown when lyrics are in English. Same in both languages.
  ///
  /// In en, this message translates to:
  /// **'arukku mangaiyar malaradi varudiye'**
  String get lyricSizePreviewEnglish;

  /// Quiet line near the bottom of the More page.
  ///
  /// In en, this message translates to:
  /// **'Your data stays on your device.'**
  String get dataStaysOnPhone;

  /// Heading above the full temple list.
  ///
  /// In en, this message translates to:
  /// **'All temples ({count})'**
  String allTemplesCount(int count);

  /// Number of songs at a temple or in a category.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 song} other{{count} songs}}'**
  String songCount(int count);

  /// Button on Categories that creates a category.
  ///
  /// In en, this message translates to:
  /// **'New category'**
  String get newCategory;

  /// Under "no categories yet" on Categories, above the Create Category button.
  ///
  /// In en, this message translates to:
  /// **'Create one to group songs your way, such as songs to learn this month.'**
  String get noCustomCategoriesHint;

  /// Heading above the search results.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 result} other{{count} results}}'**
  String searchResultCount(int count);

  /// No description provided for @todaysPrayer.
  ///
  /// In en, this message translates to:
  /// **'Today\'s prayer'**
  String get todaysPrayer;

  /// No description provided for @prayer.
  ///
  /// In en, this message translates to:
  /// **'Prayer'**
  String get prayer;

  /// No description provided for @prayers.
  ///
  /// In en, this message translates to:
  /// **'Prayers'**
  String get prayers;

  /// No description provided for @allPrayers.
  ///
  /// In en, this message translates to:
  /// **'All prayers'**
  String get allPrayers;

  /// No description provided for @prayersCardBody.
  ///
  /// In en, this message translates to:
  /// **'Prayers from the songs, to read any day'**
  String get prayersCardBody;

  /// No description provided for @prayerSongNumber.
  ///
  /// In en, this message translates to:
  /// **'Song {number}'**
  String prayerSongNumber(int number);

  /// No description provided for @prayerLearn.
  ///
  /// In en, this message translates to:
  /// **'Learn these verses'**
  String get prayerLearn;

  /// No description provided for @prayersLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'The prayers couldn\'t be opened.'**
  String get prayersLoadFailed;

  /// No description provided for @play.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get play;

  /// No description provided for @playQuickRound.
  ///
  /// In en, this message translates to:
  /// **'Quick round'**
  String get playQuickRound;

  /// No description provided for @playQuickRoundBody.
  ///
  /// In en, this message translates to:
  /// **'10 questions from songs you know'**
  String get playQuickRoundBody;

  /// No description provided for @playNextLine.
  ///
  /// In en, this message translates to:
  /// **'Which line comes next?'**
  String get playNextLine;

  /// No description provided for @playOrderLines.
  ///
  /// In en, this message translates to:
  /// **'Tap the lines in order'**
  String get playOrderLines;

  /// No description provided for @playMissingWord.
  ///
  /// In en, this message translates to:
  /// **'Which word is missing?'**
  String get playMissingWord;

  /// No description provided for @playMeaning.
  ///
  /// In en, this message translates to:
  /// **'What does this mean?'**
  String get playMeaning;

  /// No description provided for @playCheck.
  ///
  /// In en, this message translates to:
  /// **'Check'**
  String get playCheck;

  /// No description provided for @playNext.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get playNext;

  /// No description provided for @playBlank.
  ///
  /// In en, this message translates to:
  /// **'blank'**
  String get playBlank;

  /// No description provided for @playCorrect.
  ///
  /// In en, this message translates to:
  /// **'Right'**
  String get playCorrect;

  /// No description provided for @playWrong.
  ///
  /// In en, this message translates to:
  /// **'Not this one'**
  String get playWrong;

  /// No description provided for @playResult.
  ///
  /// In en, this message translates to:
  /// **'{right} of {total}'**
  String playResult(int right, int total);

  /// No description provided for @playAllRight.
  ///
  /// In en, this message translates to:
  /// **'All right. Well learned.'**
  String get playAllRight;

  /// No description provided for @playMissed.
  ///
  /// In en, this message translates to:
  /// **'Look at these again'**
  String get playMissed;

  /// No description provided for @playAgain.
  ///
  /// In en, this message translates to:
  /// **'Play again'**
  String get playAgain;

  /// No description provided for @playThisSong.
  ///
  /// In en, this message translates to:
  /// **'Play this song'**
  String get playThisSong;

  /// No description provided for @playDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get playDone;

  /// No description provided for @playNoQuestions.
  ///
  /// In en, this message translates to:
  /// **'No questions could be made.'**
  String get playNoQuestions;

  /// No description provided for @learnPractise.
  ///
  /// In en, this message translates to:
  /// **'Practise'**
  String get learnPractise;

  /// No description provided for @learnRead.
  ///
  /// In en, this message translates to:
  /// **'Read'**
  String get learnRead;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @sharePrayer.
  ///
  /// In en, this message translates to:
  /// **'Share prayer'**
  String get sharePrayer;

  /// No description provided for @learnPractiseNow.
  ///
  /// In en, this message translates to:
  /// **'Practise now'**
  String get learnPractiseNow;

  /// No description provided for @learnAddForLater.
  ///
  /// In en, this message translates to:
  /// **'Add for later'**
  String get learnAddForLater;

  /// No description provided for @learnPractiseMore.
  ///
  /// In en, this message translates to:
  /// **'Practise more'**
  String get learnPractiseMore;

  /// No description provided for @learnReviewDone.
  ///
  /// In en, this message translates to:
  /// **'Today\'s review is done'**
  String get learnReviewDone;

  /// No description provided for @learnPractiseNewVerses.
  ///
  /// In en, this message translates to:
  /// **'Learn the new verses'**
  String get learnPractiseNewVerses;

  /// No description provided for @learnPractiseVerses.
  ///
  /// In en, this message translates to:
  /// **'Verse by verse'**
  String get learnPractiseVerses;

  /// No description provided for @learnPractiseWhole.
  ///
  /// In en, this message translates to:
  /// **'Recite from memory'**
  String get learnPractiseWhole;

  /// No description provided for @learnPractiseWholeHint.
  ///
  /// In en, this message translates to:
  /// **'After every chosen verse has been learned'**
  String get learnPractiseWholeHint;

  /// No description provided for @learnRoundDone.
  ///
  /// In en, this message translates to:
  /// **'Round complete'**
  String get learnRoundDone;

  /// No description provided for @learnRoundSummary.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 verse} other{{count} verses}} practised'**
  String learnRoundSummary(int count);

  /// No description provided for @learnToGoOver.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 to go over again} other{{count} to go over again}}'**
  String learnToGoOver(int count);

  /// No description provided for @learnRecitedClean.
  ///
  /// In en, this message translates to:
  /// **'Recited without a stumble'**
  String get learnRecitedClean;

  /// No description provided for @learnOnceMore.
  ///
  /// In en, this message translates to:
  /// **'Once more'**
  String get learnOnceMore;

  /// No description provided for @learnMissedOnes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{The one I missed} other{The {count} I missed}}'**
  String learnMissedOnes(int count);

  /// No description provided for @learnDueTomorrow.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 verse comes back for review tomorrow} other{{count} verses come back for review tomorrow}}'**
  String learnDueTomorrow(int count);

  /// No description provided for @learnDailyNew.
  ///
  /// In en, this message translates to:
  /// **'New verses in the daily review'**
  String get learnDailyNew;

  /// No description provided for @learnDailyNewOffBody.
  ///
  /// In en, this message translates to:
  /// **'Off: you start new verses yourself, in practice.'**
  String get learnDailyNewOffBody;

  /// No description provided for @learnNewWaitBacklog.
  ///
  /// In en, this message translates to:
  /// **'More than 20 verses are due, so new verses wait.'**
  String get learnNewWaitBacklog;

  /// No description provided for @learnNewWaitHard.
  ///
  /// In en, this message translates to:
  /// **'New verses wait until a hard verse settles. You can still practise any song.'**
  String get learnNewWaitHard;

  /// No description provided for @learnPathHere.
  ///
  /// In en, this message translates to:
  /// **'You are here'**
  String get learnPathHere;

  /// No description provided for @learnStepHints.
  ///
  /// In en, this message translates to:
  /// **'With hints'**
  String get learnStepHints;

  /// No description provided for @learnStepRecall.
  ///
  /// In en, this message translates to:
  /// **'From memory'**
  String get learnStepRecall;

  /// No description provided for @learnPathContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue your path'**
  String get learnPathContinue;

  /// No description provided for @listen.
  ///
  /// In en, this message translates to:
  /// **'Listen'**
  String get listen;

  /// No description provided for @listenNote.
  ///
  /// In en, this message translates to:
  /// **'A computer voice reads the words slowly, for you to follow. It does not sing the tune. Tap a line to hear it.'**
  String get listenNote;

  /// No description provided for @listenVoiceFemale.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get listenVoiceFemale;

  /// No description provided for @listenVoiceMale.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get listenVoiceMale;

  /// No description provided for @listenPace.
  ///
  /// In en, this message translates to:
  /// **'Reading speed'**
  String get listenPace;

  /// No description provided for @listenPaceFast.
  ///
  /// In en, this message translates to:
  /// **'Faster'**
  String get listenPaceFast;

  /// No description provided for @listenPaceSteady.
  ///
  /// In en, this message translates to:
  /// **'Steady'**
  String get listenPaceSteady;

  /// No description provided for @listenPaceSlow.
  ///
  /// In en, this message translates to:
  /// **'Slower'**
  String get listenPaceSlow;

  /// No description provided for @listenPreviousLine.
  ///
  /// In en, this message translates to:
  /// **'Previous line'**
  String get listenPreviousLine;

  /// No description provided for @listenNextLine.
  ///
  /// In en, this message translates to:
  /// **'Next line'**
  String get listenNextLine;

  /// No description provided for @listenFailed.
  ///
  /// In en, this message translates to:
  /// **'The voice could not start. Please try again.'**
  String get listenFailed;

  /// No description provided for @creditIndicTtsTitle.
  ///
  /// In en, this message translates to:
  /// **'IIT Madras, IndicTTS project'**
  String get creditIndicTtsTitle;

  /// No description provided for @creditIndicTts.
  ///
  /// In en, this message translates to:
  /// **'The Tamil voice recordings behind Listen'**
  String get creditIndicTts;

  /// No description provided for @creditKuyilTitle.
  ///
  /// In en, this message translates to:
  /// **'Zhagaram Labs'**
  String get creditKuyilTitle;

  /// No description provided for @creditKuyil.
  ///
  /// In en, this message translates to:
  /// **'The Kuyil voice in Listen (CC BY 4.0), adapted here for slow reading. Its vocoder is PiVo, by Empero AI'**
  String get creditKuyil;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ta'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ta':
      return AppLocalizationsTa();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
