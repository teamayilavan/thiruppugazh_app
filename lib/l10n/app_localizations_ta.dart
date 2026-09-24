// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Tamil (`ta`).
class AppLocalizationsTa extends AppLocalizations {
  AppLocalizationsTa([String locale = 'ta']) : super(locale);

  @override
  String get songs => 'பாடல்கள்';

  @override
  String get categories => 'வகைகள்';

  @override
  String get search => 'தேடு';

  @override
  String get settings => 'அமைப்புகள்';

  @override
  String get myLibrary => 'தொகுப்பு';

  @override
  String get temples => 'கோயில்கள்';

  @override
  String get more => 'மேலும்';

  @override
  String get exitAppTitle => 'செயலியை வெளியேற?';

  @override
  String get exitAppMessage => 'திருப்புகழ் செயலியை மூட விரும்புகிறீர்களா?';

  @override
  String get no => 'இல்லை';

  @override
  String get yes => 'ஆம்';

  @override
  String get thiruppugazhTitle => 'திருப்புகழ்';

  @override
  String get noSongsFound => 'தரவுத்தளத்தில் பாடல்கள் எதுவும் இல்லை.';

  @override
  String get tuneNotAvailable => 'சந்தம் கிடைக்கவில்லை';

  @override
  String get temple => 'திருத்தலம்';

  @override
  String get tune => 'சந்தம்';

  @override
  String get lyrics => 'பாடல்';

  @override
  String get wordSeparatedLyrics => 'பதம் பிரித்தது';

  @override
  String get meaning => 'பொருள்';

  @override
  String get shareSong => 'இந்த பாடலை பகிர்';

  @override
  String get searchOnYouTube => 'YouTube இல் தேடு';

  @override
  String get openKaumaramPage => 'கௌமாரம் பக்கத்தை திற';

  @override
  String get openMayuragiriPage => 'மயூரகிரி பக்கத்தை திற';

  @override
  String get share => 'பகிர்';

  @override
  String get addToCategories => 'வகைகளில் சேர்';

  @override
  String get createCategory => 'வகை உருவாக்கு';

  @override
  String get cancel => 'ரத்துசெய்';

  @override
  String get save => 'சேமி';

  @override
  String get delete => 'நீக்கு';

  @override
  String get deleteNote => 'குறிப்பை நீக்கு';

  @override
  String get deleteNoteConfirmation =>
      'இந்தக் குறிப்பை நிச்சயமாக நீக்க விரும்புகிறீர்களா?';

  @override
  String get favorites => 'பிடித்தவை';

  @override
  String songAddedToFavorites(Object songTitle) {
    return 'பாடல் $songTitle பிடித்தவையில் சேர்க்கப்பட்டது';
  }

  @override
  String songRemovedFromFavorites(Object songTitle) {
    return 'பாடல் $songTitle பிடித்தவையிலிருந்து அகற்றப்பட்டது';
  }

  @override
  String categoriesUpdated(Object songTitle) {
    return '$songTitle க்கான வகைகள் புதுப்பிக்கப்பட்டன';
  }

  @override
  String couldNotLaunchYouTube(Object songTitle) {
    return '$songTitle க்கு YouTube ஐ திறக்க முடியவில்லை';
  }

  @override
  String get couldNotLaunchUrl => 'தனிப்பயன் URL ஐ திறக்க முடியவில்லை';

  @override
  String get invalidUrl => 'தவறான URL';

  @override
  String get noCategoriesFound => 'வகைகள் எதுவும் இல்லை.';

  @override
  String get createNewCategory => 'புதிய வகையை உருவாக்கு';

  @override
  String get categoryName => 'வகையின் பெயர்';

  @override
  String get pleaseEnterCategoryName => 'தயவுசெய்து வகையின் பெயரை உள்ளிடவும்.';

  @override
  String get categoryMinLength =>
      'வகையின் பெயர் குறைந்தது 2 எழுத்துக்கள் இருக்க வேண்டும்.';

  @override
  String get categoryMaxLength =>
      'வகையின் பெயர் 50 எழுத்துக்களுக்கு மேல் இருக்கக்கூடாது.';

  @override
  String get enterValidCategoryName =>
      'தயவுசெய்து சரியான வகையின் பெயரை உள்ளிடவும்.';

  @override
  String get categoryExists => 'இந்த பெயரில் ஏற்கனவே ஒரு வகை உள்ளது.';

  @override
  String get errorCreatingCategory => 'வகையை உருவாக்குவதில் பிழை';

  @override
  String get create => 'உருவாக்கு';

  @override
  String get globalSearch => 'உலகளாவிய தேடல்';

  @override
  String get searchByTitleOrLyrics => 'தலைப்பு அல்லது பாடல்வரிகளால் தேடு...';

  @override
  String get startTypingToSearch => 'தேட தட்டச்சு செய்யவும்';

  @override
  String get noResultsFound => 'முடிவுகள் எதுவும் இல்லை.';

  @override
  String get theme => 'கருப்பொருள்';

  @override
  String get current => 'தற்போதுள்ளது';

  @override
  String get chooseTheme => 'கருப்பொருளைத் தேர்வுசெய்';

  @override
  String get light => 'ஒளி';

  @override
  String get dark => 'இருள்';

  @override
  String get systemDefault => 'கணினி இயல்புநிலை';

  @override
  String get creditsTitle => 'நன்றிகள்';

  @override
  String get sriGopalaSundaram => 'ஸ்ரீ கோபால சுந்தரம்';

  @override
  String get thiruppugazhExplanatoryText => 'திருப்புகழ் விளக்க உரை எழுதியவர்';

  @override
  String get thiruSendhan => 'திரு. சேந்தன்';

  @override
  String get kaumaramFounder => 'கௌமாரம் இணையதளம் நிறுவுனர்';

  @override
  String get kaumaramTeam => 'கௌமாரம் குழுவினர்';

  @override
  String get kaumaramCoFounders => 'கௌமாரம் இணையதளம் நிறுவுனர்';

  @override
  String get mayuragiriTeam => 'மயூரகிரி.காம் குழுவினர்';

  @override
  String get mayuragiriCredit => 'திரு. சுப்பிரமணியன், தேவகோட்டை';

  @override
  String get appDevelopment => 'செயலி உருவாக்கம்';

  @override
  String get ayilavanAni => 'அயிலவன் அணி';

  @override
  String get contact => 'தொடர்பிற்கு';

  @override
  String get contactEmail => 'teamayilvan@gmail.com';

  @override
  String get anErrorOccurred => 'ஒரு பிழை ஏற்பட்டது';

  @override
  String get failedToLoadSongs => 'பாடல்களை ஏற்றுவதில் தோல்வி';

  @override
  String get failedToLoadCategories => 'வகைகளை ஏற்றுவதில் தோல்வி';

  @override
  String get errorUpdatingFavorite => 'பிடித்தவையை புதுப்பிப்பதில் பிழை';

  @override
  String get errorUpdatingCategories => 'வகைகளை புதுப்பிப்பதில் பிழை';

  @override
  String get retry => 'மீண்டும் முயற்சி';

  @override
  String get openExternalLink => 'வெளிப்புற இணைப்பைத் திற';

  @override
  String openExternalLinkConfirmation(Object domain) {
    return 'நீங்கள் $domain க்குச் செல்லப்போகிறீர்கள். தொடரவா?';
  }

  @override
  String get open => 'திற';

  @override
  String get kaumaramDomain => 'கௌமாரம்';

  @override
  String get youTubeDomain => 'YouTube';

  @override
  String get language => 'மொழி';

  @override
  String get appLanguage => 'பயன்பாட்டு மொழி';

  @override
  String get lyricsLanguage => 'பாடல் மொழி';

  @override
  String get englishLyricsUnavailable =>
      'ஆங்கிலம் இல்லை — தமிழில் காட்டப்படுகிறது';

  @override
  String get tamil => 'தமிழ்';

  @override
  String get english => 'English';

  @override
  String get dataManagement => 'Data Management';

  @override
  String get exportData => 'Export Data';

  @override
  String get importData => 'Import Data';

  @override
  String get importConfirmationTitle => 'Import Backup';

  @override
  String get importConfirmationMessage =>
      'This will import data from a backup file.\n\n• Categories and Favorites will be merged.\n• Notes and Highlights will be overwritten for existing songs.\n\nDo you want to continue?';

  @override
  String get exportSuccess => 'Export successful';

  @override
  String get exportFailed => 'Export failed';

  @override
  String get importSuccess => 'Import completed successfully';

  @override
  String get importFailed => 'Import failed';

  @override
  String get songNote => 'பாடல் குறிப்பு';

  @override
  String get enterThoughts => 'உங்கள் எண்ணங்களை இங்கே உள்ளிடவும்!';

  @override
  String get shareText => 'உரையைப் பகிர்';

  @override
  String get shareLink => 'இணைப்பைப் பகிர்';

  @override
  String get searchInGoogle => 'Google இல் தேடு';

  @override
  String get removeFromFavorites => 'பிடித்தவையிலிருந்து நீக்கு';

  @override
  String get addToFavorites => 'பிடித்தவையில் சேர்';

  @override
  String get tapToToggleFavorite => 'பிடித்தவை நிலையை மாற்ற தட்டவும்';

  @override
  String get randomSong => 'சீரற்ற பாடல்';

  @override
  String get tapToViewRandomSong => 'ஒரு சீரற்ற பாடலைக் காண தட்டவும்';

  @override
  String get loading => 'ஏற்றப்படுகிறது';

  @override
  String get tapToAddCategories => 'வகைகளில் சேர்க்க தட்டவும்';

  @override
  String get renameCategory => 'வகையை மறுபெயரிடு';

  @override
  String get deleteCategoryTitle => 'வகையை நீக்கு';

  @override
  String deleteCategoryConfirmation(Object categoryName) {
    return '\"$categoryName\" வகையை நிச்சயமாக நீக்க விரும்புகிறீர்களா? இச்செயலை ரத்து செய்ய முடியாது.';
  }

  @override
  String get rename => 'மறுபெயரிடு';

  @override
  String get customCategories => 'தனிப்பயன் வகைகள்';

  @override
  String get noCustomCategories =>
      'தனிப்பயன் வகைகள் எதுவும் உருவாக்கப்படவில்லை';

  @override
  String get searchFilterTitle => 'தலைப்பு';

  @override
  String get searchFilterLyrics => 'பாடல் வரிகள்';

  @override
  String get searchFilterTemple => 'திருத்தலம்';

  @override
  String get searchFilterKaumaramId => 'கௌமாரம் எண்';

  @override
  String checkOutSong(Object songTitle) {
    return 'திருப்புகழ் செயலியில் \"$songTitle\" பாடலைப் பாருங்கள்!';
  }

  @override
  String get tapToOpenInApp => 'செயலியில் திறக்க தட்டவும்:';

  @override
  String get getTheAppHere => 'செயலியை இங்கே பெறவும்:';

  @override
  String get genericError => 'எதிர்பாராத பிழை ஏற்பட்டது.';

  @override
  String get networkError => 'பிணைய பிழை ஏற்பட்டது.';

  @override
  String get databaseError => 'தரவுத்தள பிழை ஏற்பட்டது.';

  @override
  String get fileNotFound => 'கோப்பு காணப்படவில்லை.';

  @override
  String get permissionDenied => 'அனுமதி மறுக்கப்பட்டது.';

  @override
  String get timeout => 'கோரிக்கை காலாவதியானது.';

  @override
  String get required => 'இலம் கட்டாயம் நிரப்பப்பட வேண்டும்.';

  @override
  String get emailInvalid => 'சரியான மின்னஞ்சல் முகவரியை உள்ளிடவும்.';

  @override
  String get passwordTooShort =>
      'கடவுச்சொல் குறைந்தது 8 எழுத்துக்கள் இருக்க வேண்டும்.';

  @override
  String get passwordMismatch => 'கடவுச்சொற்கள் பொருந்தவில்லை.';

  @override
  String get phoneInvalid => 'சரியான தொலைபேசி எண்ணை உள்ளிடவும்.';

  @override
  String get title => 'தலைப்பு';

  @override
  String get noTemplesFound => 'கோயில்கள் எதுவும் காணப்படவில்லை';

  @override
  String get noSongsFoundForTemple => 'இந்த கோயிலுக்கான பாடல்கள் எதுவும் இல்லை';

  @override
  String get thiruppugazhHeroImage => 'திருப்புகழ் முகப்பு படம்';

  @override
  String get tapToViewSongDetails => 'பாடல் விவரங்களைக் காண தட்டவும்';

  @override
  String get highlights => 'சிறப்பம்சங்கள்';

  @override
  String get notes => 'குறிப்புகள்';

  @override
  String get noHighlightsFound => 'சிறப்பம்சங்கள் எதுவும் இல்லை.';

  @override
  String get noNotesFound => 'குறிப்புகள் எதுவும் இல்லை.';

  @override
  String get highlight => 'வண்ணமிடு';

  @override
  String get privacyPolicy => 'தனியுரிமைக் கொள்கை';

  @override
  String get viewSourceCode => 'GitHub-இல் மூலக் குறியீட்டைக் காண்க';

  @override
  String get visitMayuragiriWebsite => 'மயூரகிரி.காம்-ஐப் பார்வையிடவும்';

  @override
  String get increaseLyricsFontSize => 'பாடல் வரிகளின் எழுத்துருவை பெரிதாக்கு';

  @override
  String get decreaseLyricsFontSize => 'பாடல் வரிகளின் எழுத்துருவை சிறிதாக்கு';

  @override
  String get dailyPractice => 'தினசரி பயிற்சி';

  @override
  String get dailyPracticeSubtitle =>
      'இன்றைய பாடல், படித்தவை மற்றும் தொகுப்புகள். எளிய நூலகத்திற்கு அணைக்கவும்.';

  @override
  String get todaysHymn => 'இன்றைய பாடல்';

  @override
  String get completedToday => 'இன்று நிறைவு';

  @override
  String get daysPracticedLabel => 'பயின்ற நாட்கள்';

  @override
  String get songsReadLabel => 'படித்த பாடல்கள்';

  @override
  String totalSongsCaption(Object total) {
    return 'மொத்தம் $total பாடல்கள்';
  }

  @override
  String get onboardingTitle => 'ஏன் இங்கு வந்தீர்கள்?';

  @override
  String get sankalpamDailyPractice => 'தினசரி பாராயணம்';

  @override
  String get sankalpamMeanings => 'பொருள் அறிய';

  @override
  String get sankalpamTemples => 'கோயில் தொடர்பு';

  @override
  String get sankalpamJustLooking => 'சும்மா பார்க்க';

  @override
  String get onboardingHeritageLine =>
      'அருணகிரிநாதர் இயற்றிய 16,000-க்கும் மேற்பட்ட திருப்புகழ் பாடல்களில் 1,334 மட்டுமே நமக்குக் கிடைத்துள்ளன. அவற்றைப் படித்துப் பாதுகாக்கும் ஒருவராக நீங்களும் இணைகிறீர்கள்.';

  @override
  String get onboardingContinue => 'தொடர்வோம்';

  @override
  String get reminderTimeLabel => 'நினைவூட்டல் நேரம்';

  @override
  String get notificationIntroTitle => 'நாளொரு பாடல்';

  @override
  String get notificationIntroBody =>
      'திருப்புகழ் செயலி, படிக்க ஒரு பாடல் வரியுடன் தினமும் ஒரு முறை அமைதியான அறிவிப்பு அனுப்ப முடியும். இது முழுவதுமாக உங்கள் சாதனத்திலேயே உருவாக்கப்படுகிறது — எதுவும் அனுப்பப்படுவதோ பெறப்படுவதோ இல்லை.';

  @override
  String get notificationIntroNotNow => 'இப்போது வேண்டாம்';

  @override
  String get notificationIntroTurnOn => 'இயக்கு';

  @override
  String get notificationTitle => 'இன்றைய அருள்';

  @override
  String get arupadaiVeedu => 'அறுபடை வீடு';

  @override
  String get arupadaiVeeduSubtitle => 'முருகப் பெருமானின் ஆறு படை வீடுகள்';

  @override
  String arupadaiSongsProgress(Object completed, Object total) {
    return '$total பாடல்களில் $completed நிறைவு';
  }

  @override
  String get milestoneContinueLabel => 'தொடர்வோம்';

  @override
  String get milestoneSongs6Title => 'ஆறு பாடல்கள்';

  @override
  String get milestoneSongs6Body =>
      'சஷ்டி முருகனுக்கு ஆறு நாட்களைக் காக்கிறது, ஆறு படை வீடுகள் அவனுடைய திருத்தலங்களைக் காக்கின்றன. நீங்கள் இப்போது ஆறு பாடல்களைப் படித்துவிட்டீர்கள்.';

  @override
  String get milestoneSongs21Title => 'இருபத்தியொரு பாடல்கள்';

  @override
  String get milestoneSongs21Body =>
      'இருபத்தியொரு நாட்கள் ஒரு பாரம்பரிய விரதத்தின் நீளம். நீங்கள் இருபத்தியொரு பாடல்களைப் படித்துவிட்டீர்கள்.';

  @override
  String get milestoneSongs48Title => 'நாற்பத்தெட்டு பாடல்கள்';

  @override
  String get milestoneSongs48Body =>
      'நாற்பத்தெட்டு — ஒரு மண்டலம், இந்தப் பயிற்சியின் தொன்மையான அலகு. நீங்கள் நாற்பத்தெட்டு பாடல்களைப் படித்துவிட்டீர்கள்.';

  @override
  String get milestoneSongs108Title => '108 பாடல்கள்';

  @override
  String get milestoneSongs108Body =>
      '108 — அந்த எண். ஜெப மாலையின் மணிகள், பிரார்த்தனையில் சொல்லப்படும் திருநாமங்கள். நீங்கள் அதை எட்டிவிட்டீர்கள்.';

  @override
  String get milestoneSongs216Title => '216 பாடல்கள்';

  @override
  String get milestoneSongs216Body =>
      '216 — 108-இன் இரு மடங்கு. எண்ணிக்கை தொடர்கிறது.';

  @override
  String get milestoneSongs540Title => '540 பாடல்கள்';

  @override
  String get milestoneSongs540Body => '540 — 108-இன் ஐந்து மடங்கு.';

  @override
  String get milestoneSongs1008Title => '1,008 பாடல்கள்';

  @override
  String get milestoneSongs1008Body =>
      '1,008 — சஹஸ்ரநாமத்தின் நீளமான பெருங்கணக்கு. நீங்கள் அத்தனை பாடல்களைப் படித்துவிட்டீர்கள்.';

  @override
  String get milestoneSongs1334Title => '1,334 பாடல்கள்';

  @override
  String get milestoneSongs1334Body =>
      'அருணகிரிநாதர் பதினாறாயிரத்திற்கும் மேற்பட்ட பாடல்களை இயற்றினார். அவற்றுள் 1,334 மட்டுமே நமக்குக் கிடைத்துள்ளன. நீங்கள் இப்போது ஒவ்வொன்றையும் படித்துவிட்டீர்கள்.';

  @override
  String milestoneArupadaiTitle(Object abode) {
    return '$abode நிறைவு';
  }

  @override
  String milestoneArupadaiBody(Object abode) {
    return 'முருகப் பெருமானின் ஆறு படை வீடுகளில் ஒன்றான $abode-இல் உள்ள அனைத்துப் பாடல்களையும் நீங்கள் படித்துவிட்டீர்கள்.';
  }

  @override
  String mandalamCompleteTitle(Object count) {
    return 'மண்டலம் $count நிறைவு';
  }

  @override
  String get mandalamCompleteBody =>
      'நாற்பத்தெட்டு நாட்கள் நிலையான பயிற்சி, ஒவ்வொரு நாளும் எப்படி இருந்தாலும் — மண்டலம், ஒரு நோன்பின் தொன்மையான அளவு. இது நீங்கள் திரும்பி வந்த நாட்களை எண்ணுகிறது, படித்த பாடல்களை அல்ல.';

  @override
  String get mandalamCompleteShareText =>
      'திருப்புகழ் பயிற்சியில் ஒரு மண்டலத்தை நிறைவு செய்தேன் — நாற்பத்தெட்டு நாட்கள் நிலையான திரும்புதல்.';

  @override
  String get festivalSkandaSashti => 'கந்த சஷ்டி';

  @override
  String get festivalThaiPoosam => 'தைப்பூசம்';

  @override
  String get festivalVaikasiVisakam => 'வைகாசி விசாகம்';

  @override
  String get festivalKarthigaiDeepam => 'கார்த்திகை தீபம்';

  @override
  String get festivalKarthigaiNakshatram => 'கார்த்திகை நட்சத்திரம்';

  @override
  String get festivalTuesday => 'முருகன் நாள்';
}
