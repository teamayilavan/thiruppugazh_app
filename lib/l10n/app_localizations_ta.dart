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
  String get exitApp => 'வெளியேறு';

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
  String get searchOnYouTube => 'YouTube இல் தேடு';

  @override
  String get openKaumaramPage => 'கௌமாரம் பக்கத்தை திற';

  @override
  String get openMayuragiriPage => 'மயூரகிரி பக்கத்தை திற';

  @override
  String get addToCategories => 'வகைகளில் சேர்';

  @override
  String get createCategory => 'வகை உருவாக்கு';

  @override
  String get cancel => 'ரத்துசெய்';

  @override
  String get save => 'சேமி';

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
  String get globalSearch => 'தேடல்';

  @override
  String get searchByTitleOrLyrics => 'தலைப்பு அல்லது பாடல்வரிகளால் தேடு...';

  @override
  String get startTypingToSearch => 'தேட தட்டச்சு செய்யவும்';

  @override
  String get noResultsFound => 'முடிவுகள் எதுவும் இல்லை.';

  @override
  String get theme => 'தோற்றம்';

  @override
  String get light => 'ஒளி';

  @override
  String get dark => 'இருள்';

  @override
  String get dailyReminder => 'தினசரி அறிவிப்பு';

  @override
  String get reminderTimeLabel => 'நினைவூட்டல் நேரம்';

  @override
  String get reminderPermissionDenied =>
      'இந்த செயலிக்கான அறிவிப்புகள் தடுக்கப்பட்டுள்ளன, எனவே நினைவூட்டலை இயக்க முடியவில்லை. கைபேசி அமைப்புகளில் அறிவிப்புகளை அனுமதித்து மீண்டும் முயற்சிக்கவும்.';

  @override
  String get reminderNotificationTitle => 'திருப்புகழ்';

  @override
  String get reminderNotificationBody =>
      'இன்றைய திருப்புகழ் பாராயணத்திற்கான நேரம்.';

  @override
  String get practiceReminder => 'பயிற்சி நினைவூட்டல்';

  @override
  String get practiceReminderHint =>
      'இன்னும் பயிற்சி செய்யாத நாட்களில் மட்டும்';

  @override
  String get practiceReminderBody =>
      'நீங்கள் கற்கும் அடிகளைப் பயிற்சி செய்யும் நேரம்.';

  @override
  String get creditsTitle => 'நன்றிகள்';

  @override
  String get creditMuruga => 'திருமுருகப் பெருமான்';

  @override
  String get creditArunagirinathar => 'அருணகிரிநாதர்';

  @override
  String get creditUmaMaheswariTitle => 'செந்தில் ஆண்டவன் அடிமை';

  @override
  String get creditUmaMaheswari => 'உமா மகேஸ்வரி';

  @override
  String get creditLakshmiNarasimanTitle => 'திருப்புகழ் அடிமை';

  @override
  String get creditLakshmiNarasiman => 'லட்சுமி நரசிம்மன்';

  @override
  String get creditMagendranTitle => 'அருணகிரிச்செல்வர்';

  @override
  String get creditMagendran => 'மகேந்திரன் பாலகிஸ்டன்';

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
  String get murugaDevotees => 'உலகெங்கும் உள்ள முருக பக்தர்கள்';

  @override
  String get murugaDevoteesCredit =>
      'அவர்களின் பக்திக்கும் பிரார்த்தனைக்கும் ஆதரவுக்கும்';

  @override
  String get contact => 'தொடர்பிற்கு';

  @override
  String get anErrorOccurred => 'ஒரு பிழை ஏற்பட்டது';

  @override
  String get failedToLoadSongs => 'பாடல்களை ஏற்றுவதில் தோல்வி';

  @override
  String get failedToLoadCategories => 'வகைகளை ஏற்றுவதில் தோல்வி';

  @override
  String get errorUpdatingFavorite => 'பிடித்தவையை புதுப்பிப்பதில் பிழை';

  @override
  String get errorUpdatingCategory => 'வகையை புதுப்பிப்பதில் பிழை';

  @override
  String get noteSaveFailed =>
      'குறிப்பைச் சேமிக்க முடியவில்லை. நீங்கள் எழுதியது இங்கேயே உள்ளது; மீண்டும் முயலவும்.';

  @override
  String get discardNoteTitle => 'மாற்றங்களை விட்டுவிடவா?';

  @override
  String get discardNoteMessage =>
      'நீங்கள் எழுதியது இன்னும் சேமிக்கப்படவில்லை.';

  @override
  String get discardNote => 'விட்டுவிடு';

  @override
  String get searchFailed => 'தேடலை முடிக்க இயலவில்லை.';

  @override
  String get linkSaveFailed =>
      'இணைப்பை சேமிக்க முடியவில்லை. மீண்டும் முயலவும்.';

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
  String get exportData => 'ஏற்றுமதி';

  @override
  String get importData => 'இறக்குமதி';

  @override
  String get importConfirmationTitle => 'காப்புப்பிரதியை இறக்குமதி செய்';

  @override
  String importConfirmationDetailedMessage(
    int favorites,
    int categories,
    int notes,
    int highlights,
    int links,
    String date,
  ) {
    return 'இந்தக் காப்புப்பிரதியில் $favorites பிடித்தவை, $categories வகைகள், $notes குறிப்புகள், $highlights சிறப்பிடங்கள், $links இணைப்புகள் உள்ளன ($date).\n\nவகைகள், பிடித்தவை, இணைப்புகள் ஏற்கெனவே உள்ளவற்றுடன் இணைக்கப்படும். ஏற்கெனவே உள்ள பாடல்களின் குறிப்புகளும் சிறப்பிடங்களும் மாற்றப்படும்.\n\nதொடரவா?';
  }

  @override
  String importConfirmationLearning(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count பாடல்களும்',
      one: '1 பாடலும்',
    );
    return 'நீங்கள் மனப்பாடம் செய்யும் $_temp0 இதில் உள்ளன. ஒவ்வொரு அடிக்கும் மிகச் சமீபத்திய பயிற்சி வைத்துக்கொள்ளப்படும்.';
  }

  @override
  String get learn => 'கற்க';

  @override
  String get practice => 'பயிற்சி';

  @override
  String get learnSaveFailed => 'சேமிக்க முடியவில்லை. மீண்டும் முயலுங்கள்.';

  @override
  String get learnLoadFailed =>
      'கற்கும் பட்டியலைப் படிக்க முடியவில்லை. எதுவும் நீக்கப்படவில்லை.';

  @override
  String get learnAdded =>
      'சேர்க்கப்பட்டது. ‘நான் கற்கும் பாடல்கள்’ பகுதியில் பயிலலாம்.';

  @override
  String get learnByHeart => 'மனப்பாடம்';

  @override
  String learnTodayPlan(int review, int fresh) {
    String _temp0 = intl.Intl.pluralLogic(
      fresh,
      locale: localeName,
      other: '$fresh புதியவை',
      one: '1 புதியது',
    );
    return '$review மீள்பார்வை, $_temp0';
  }

  @override
  String learnAboutMinutes(int minutes) {
    return 'சுமார் $minutes நிமிடம்';
  }

  @override
  String get learnStart => 'தொடங்கு';

  @override
  String get learnDoneForToday => 'இன்றைய பயிற்சி நிறைவு';

  @override
  String learnNextDue(String date, int count) {
    return 'அடுத்தது: $date, $count மீள்பார்வை';
  }

  @override
  String get learnAllPaused => 'எல்லாப் பாடல்களும் நிறுத்தத்தில் உள்ளன.';

  @override
  String get learnMySongs => 'நான் கற்கும் பாடல்கள்';

  @override
  String get learnAddSong => 'பாடல் சேர்';

  @override
  String get learnEmpty =>
      'ஒரு பாடலைத் தேர்ந்தெடுத்து, சில வரிகளாகக் கற்கலாம்.';

  @override
  String get learnChooseSong => 'பாடலைத் தேர்ந்தெடு';

  @override
  String learnWholeSong(int count) {
    return 'முழுப் பாடல் ($count அடிகள்)';
  }

  @override
  String learnFirstHalf(int from, int to) {
    return 'முதல் பாதி (அடி $from–$to)';
  }

  @override
  String learnSecondHalf(int from, int to) {
    return 'இரண்டாம் பாதி (அடி $from–$to)';
  }

  @override
  String get learnChosenVerses => 'தேர்ந்தெடுத்த அடிகள்';

  @override
  String get learnFrom => 'முதல் அடி';

  @override
  String get learnTo => 'கடைசி அடி';

  @override
  String get learnStartLearning => 'கற்கத் தொடங்கு';

  @override
  String get learnNotReady =>
      'இப்பாடலின் உரை சரிபார்க்கப்படுகிறது. இப்போது கற்க இயலாது.';

  @override
  String get learnOptions => 'விருப்பங்கள்';

  @override
  String get learnChangeVerses => 'அடிகளை மாற்று';

  @override
  String get learnPause => 'நிறுத்தி வை';

  @override
  String get learnResume => 'தொடர்';

  @override
  String get learnPaused => 'நிறுத்தத்தில்';

  @override
  String get learnOpenSong => 'பாடலைத் திற';

  @override
  String get learnRemove => 'நீக்கு';

  @override
  String get learnRemoveTitle => 'இப்பாடலைக் கற்பதை நீக்கவா?';

  @override
  String get learnRemoveMessage => 'இதன் பயிற்சி முன்னேற்றம் அழிக்கப்படும்.';

  @override
  String learnProgress(int started, int total, int known) {
    return '$total அடிகளில் $started தொடங்கியது · $known மனப்பாடம்';
  }

  @override
  String learnSongsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count பாடல்கள்',
      one: '1 பாடல்',
    );
    return '$_temp0';
  }

  @override
  String get learnSettings => 'கற்றல் அமைப்புகள்';

  @override
  String get learnPath => 'கற்றல் பாதை';

  @override
  String learnLevel(int n) {
    return 'நிலை $n';
  }

  @override
  String get learnGroupVinayagar => 'விநாயகர் துதி';

  @override
  String get learnGroupFourLines => '4 அடித் திருப்புகழ்';

  @override
  String get learnGroupArupadai => 'அறுபடைவீட்டுத் திருப்புகழ்';

  @override
  String get learnGroupPanchaBootha => 'பஞ்சபூதத் தலங்கள்';

  @override
  String get learnGroupSthalam => 'திருப்புகழ்த் தலங்கள்';

  @override
  String get learnGroupPothu => 'பொதுப்பாடல்கள்';

  @override
  String learnGroupPart(String name, int n) {
    return '$name - பகுதி $n';
  }

  @override
  String get learnPathLoadFailed => 'நிலைகளைப் படிக்க முடியவில்லை.';

  @override
  String get learnLevelAdded => 'ஏற்கனவே உங்கள் பாடல்களில் உள்ளது';

  @override
  String get learnLevelByHeart => 'மனப்பாடம்';

  @override
  String learnPathNextBody(int n, String name, String title) {
    return 'நிலை $n · $name\n$title';
  }

  @override
  String learnPathIntro(int levels) {
    return '$levels நிலைகளில் சிறிய பாடல்கள். உங்கள் வேகத்தில் கற்கலாம்; எந்தப் பாடலையும் எப்போதும் தொடங்கலாம்.';
  }

  @override
  String get learnLevelQuiz => 'இந்த நிலையின் வினாடி வினா';

  @override
  String get learnLevelQuizBody => 'நீங்கள் கற்ற அடிகளிலிருந்து கேள்விகள்';

  @override
  String learnNowByHeart(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count பாடல்கள் இப்போது மனப்பாடம்',
      one: '1 பாடல் இப்போது மனப்பாடம்',
    );
    return '$_temp0';
  }

  @override
  String learnLevelComplete(int n) {
    return 'நிலை $n நிறைவு. இதிலுள்ள எல்லாப் பாடல்களும் மனப்பாடம்.';
  }

  @override
  String get learnPathDone =>
      'பாதையின் எல்லாப் பாடல்களையும் கடந்துவிட்டீர்கள்.';

  @override
  String learnPathNextLine(int n, String name) {
    return 'அடுத்தது: நிலை $n · $name';
  }

  @override
  String learnLevelCount(int byHeart, int total) {
    return '$total பாடல்களில் $byHeart மனப்பாடம்';
  }

  @override
  String learnLevelLearning(int n) {
    return '$n கற்கிறீர்கள்';
  }

  @override
  String learnPathSummary(int byHeart, int total) {
    return '$total பாடல்களில் $byHeart மனப்பாடம்';
  }

  @override
  String get learnNewPerDay => 'நாளுக்குப் புதிய அடிகள்';

  @override
  String learnVerseOf(int number, int total) {
    return 'அடி $number / $total';
  }

  @override
  String learnCardOf(int number, int total) {
    return '$number/$total';
  }

  @override
  String get learnPreviousEnding => 'முந்தைய அடியின் முடிவு';

  @override
  String get learnSayNext => 'அடுத்த அடியைச் சொல்லிப் பாருங்கள்.';

  @override
  String get learnSayFirst => 'முதல் அடியைச் சொல்லிப் பாருங்கள்.';

  @override
  String get learnReadAloud => 'மூன்று முறை உரக்கப் படியுங்கள்.';

  @override
  String get learnSayWithHints => 'முதல் எழுத்துகளின் துணையுடன் சொல்லுங்கள்.';

  @override
  String get learnHint => 'உதவி';

  @override
  String get learnShow => 'காட்டு';

  @override
  String get learnNext => 'அடுத்து';

  @override
  String get learnAgain => 'மீண்டும்';

  @override
  String get learnHard => 'தடுமாற்றம்';

  @override
  String get learnGotIt => 'சரியாக';

  @override
  String get learnRecite => 'முழுப் பாடல்';

  @override
  String get learnReciteAll => 'முழுப் பாடலையும் சொல்லிப் பாருங்கள்.';

  @override
  String get learnReciteStumbled => 'தடுமாறிய அடியைத் தொடுங்கள்.';

  @override
  String get learnStumbled => 'தடுமாறியது';

  @override
  String get learnCorrected =>
      'செயலி புதுப்பிப்பில் இந்த அடி திருத்தப்பட்டது. கீழே சரிபாருங்கள்.';

  @override
  String get learnWordsSplit => 'பதம் பிரித்தது';

  @override
  String get learnMeaning => 'பொருள்';

  @override
  String learnSummary(int review, int fresh) {
    String _temp0 = intl.Intl.pluralLogic(
      fresh,
      locale: localeName,
      other: '$fresh புதியவை',
      one: '1 புதியது',
    );
    return '$review மீள்பார்வை · $_temp0';
  }

  @override
  String get learnReviseMore => 'இன்னும் பயில';

  @override
  String get learnPractiseIn => 'பயிற்சி எழுத்து';

  @override
  String get importResultSuccess => 'இறக்குமதி வெற்றிகரமாக முடிந்தது';

  @override
  String importResultWithSkips(int skipped) {
    return 'இறக்குமதி முடிந்தது. $skipped உருப்படி(கள்) தவிர்க்கப்பட்டன (பாடல் இனி இல்லை).';
  }

  @override
  String get importFileInvalid =>
      'இது செல்லுபடியாகும் திருப்புகழ் காப்புப்பிரதிக் கோப்பு அல்ல.';

  @override
  String get importFileReadError => 'அந்தக் கோப்பைப் படிக்க முடியவில்லை.';

  @override
  String lastAutoBackupLabel(String time) {
    return 'கடைசி தானியங்கி காப்புப்பிரதி: $time';
  }

  @override
  String get lastAutoBackupNever =>
      'கடைசி தானியங்கி காப்புப்பிரதி: இன்னும் இல்லை';

  @override
  String get emailLabel => 'மின்னஞ்சல்';

  @override
  String get websiteLabel => 'இணையதளம்';

  @override
  String get followUs => 'எங்களைப் பின்தொடருங்கள்';

  @override
  String get copyEmail => 'மின்னஞ்சலை நகலெடு';

  @override
  String get emailCopied => 'மின்னஞ்சல் நகலெடுக்கப்பட்டது';

  @override
  String get couldNotOpenEmail => 'மின்னஞ்சல் செயலியைத் திறக்க முடியவில்லை';

  @override
  String get exportSaveToFile => 'கோப்பாகச் சேமி';

  @override
  String get exportSendCopy => 'வேறு செயலி மூலம் அனுப்பு';

  @override
  String get exportSaved => 'காப்புப்பிரதி சேமிக்கப்பட்டது';

  @override
  String get exportFailedGeneric =>
      'ஏற்றுமதி தோல்வியடைந்தது. மீண்டும் முயலவும்.';

  @override
  String get importFailedGeneric =>
      'இறக்குமதி தோல்வியடைந்தது. மீண்டும் முயலவும்.';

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
  String get randomSong => 'ஏதேனும் ஒரு பாடல்';

  @override
  String get tapToViewRandomSong => 'ஏதேனும் ஒரு பாடலைக் காண தட்டவும்';

  @override
  String get todaysSong => 'இன்றைய பாடல்';

  @override
  String get tapToViewTodaysSong => 'இன்றைய பாடலைக் காண தட்டவும்';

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
  String get customCategories => 'உங்கள் வகைகள்';

  @override
  String get noCustomCategories =>
      'நீங்கள் இன்னும் எந்த வகையையும் உருவாக்கவில்லை';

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
  String get title => 'தலைப்பு';

  @override
  String get noTemplesFound => 'கோயில்கள் எதுவும் காணப்படவில்லை';

  @override
  String get arupadaiVeedu => 'அறுபடை வீடு';

  @override
  String get arupadaiVeeduSubtitle => 'முருகப் பெருமானின் ஆறு படை வீடுகள்';

  @override
  String get noSongsFoundForTemple => 'இந்த கோயிலுக்கான பாடல்கள் எதுவும் இல்லை';

  @override
  String get thiruppugazhHeroImage => 'திருப்புகழ் முகப்பு படம்';

  @override
  String get tapToViewSongDetails => 'பாடல் விவரங்களைக் காண தட்டவும்';

  @override
  String get notes => 'குறிப்புகள்';

  @override
  String get noHighlightsFound => 'அடிக்கோடுகள் எதுவும் இல்லை.';

  @override
  String get noNotesFound => 'குறிப்புகள் எதுவும் இல்லை.';

  @override
  String get deleteNote => 'குறிப்பை நீக்கு';

  @override
  String get deleteNoteConfirmation =>
      'இந்தக் குறிப்பை நிச்சயமாக நீக்க விரும்புகிறீர்களா?';

  @override
  String get delete => 'நீக்கு';

  @override
  String get highlight => 'வண்ணமிடு';

  @override
  String get highlights => 'அடிக்கோடுகள்';

  @override
  String get privacyPolicy => 'தனியுரிமைக் கொள்கை';

  @override
  String get checkForUpdates => 'புதுப்பிப்புகளைக் காண';

  @override
  String get couldNotOpenPlayStore => 'Google Play-ஐத் திறக்க முடியவில்லை';

  @override
  String appVersion(String version, String build) {
    return 'பதிப்பு $version ($build)';
  }

  @override
  String get viewSourceCode => 'GitHub-இல் காண்க';

  @override
  String get increaseLyricsFontSize => 'பாடல் வரிகளின் எழுத்துருவை பெரிதாக்கு';

  @override
  String get decreaseLyricsFontSize => 'பாடல் வரிகளின் எழுத்துருவை சிறிதாக்கு';

  @override
  String get links => 'இணைப்புகள்';

  @override
  String get addLink => 'இணைப்பைச் சேர்';

  @override
  String get linkUrl => 'இணைப்பு (URL)';

  @override
  String get linkLabelOptional => 'பெயர் (விருப்பம்)';

  @override
  String get pasteLink => 'ஒட்டு';

  @override
  String get linkInvalid =>
      'http:// அல்லது https:// உடன் தொடங்கும் சரியான இணைய இணைப்பை உள்ளிடவும்';

  @override
  String get linkCouldNotOpen => 'இந்த இணைப்பைத் திறக்க முடியவில்லை';

  @override
  String get noLinksFound => 'இணைப்புகள் எதுவும் இல்லை.';

  @override
  String get deleteLink => 'இணைப்பை நீக்கு';

  @override
  String get deleteLinkConfirmation =>
      'இந்த இணைப்பை நிச்சயமாக நீக்க விரும்புகிறீர்களா?';

  @override
  String linkAddedToSong(String song) {
    return '$song பாடலில் இணைப்பு சேர்க்கப்பட்டது';
  }

  @override
  String get pickSongForLink => 'இந்த இணைப்பிற்கான பாடலைத் தேர்ந்தெடுக்கவும்';

  @override
  String get searchSongsHint => 'பாடல்களைத் தேடு';

  @override
  String get sharedLinkNotFound =>
      'நீங்கள் பகிர்ந்ததில் இணைய இணைப்பு எதுவும் இல்லை.';

  @override
  String get linkAlreadyAdded => 'இந்தப் பாடலில் அந்த இணைப்பு ஏற்கனவே உள்ளது.';

  @override
  String get chantingMode => 'பாராயண முறை';

  @override
  String get chantManual => 'கை இயக்கம்';

  @override
  String get chantAuto => 'தானியங்கி';

  @override
  String get chantPace => 'ஒவ்வொரு பகுதிக்கும் நேரம்';

  @override
  String chantSeconds(int seconds) {
    return '$seconds வி';
  }

  @override
  String get chantPlay => 'இயக்கு';

  @override
  String get chantPause => 'நிறுத்து';

  @override
  String get chantPrevious => 'முந்தைய பகுதி';

  @override
  String get chantNext => 'அடுத்த பகுதி';

  @override
  String chantProgress(int current, int total) {
    return '$total இல் $current';
  }

  @override
  String get chantFinished => 'பாடல் நிறைவு';

  @override
  String get chantStartAgain => 'மீண்டும் தொடங்கு';

  @override
  String get chantDone => 'முடிந்தது';

  @override
  String get chantShowTune => 'சந்தம் காட்டு';

  @override
  String get continueWhereLeftOff => 'விட்ட இடத்திலிருந்து தொடரவும்';

  @override
  String continueChantingAt(int current, int total) {
    return 'பாராயணம்: $total இல் $current';
  }

  @override
  String get chantOneMinute => '1 நிமி';

  @override
  String noSongsInCategory(String name) {
    return '\"$name\" இல் பாடல்கள் எதுவும் இல்லை.';
  }

  @override
  String couldNotLaunchGoogle(String songTitle) {
    return '$songTitle க்காக Google ஐத் திறக்க முடியவில்லை';
  }

  @override
  String get couldNotLaunchMayuragiri => 'Mayuragiri ஐத் திறக்க முடியவில்லை';

  @override
  String get errorLoadingRandomSong =>
      'பாடலை ஏற்ற முடியவில்லை. மீண்டும் முயலவும்.';

  @override
  String get backupShareSubject => 'திருப்புகழ் காப்புப்பிரதி';

  @override
  String backupShareText(String date) {
    return '$date அன்று உருவாக்கப்பட்ட திருப்புகழ் செயலித் தரவின் காப்புப்பிரதி';
  }

  @override
  String get importUnknownDate => 'தெரியாத தேதி';

  @override
  String get couldNotOpenGithub => 'GitHub திறக்க முடியவில்லை';

  @override
  String get selectSongToRead => 'இங்கே படிக்க ஒரு பாடலைத் தேர்ந்தெடுக்கவும்';

  @override
  String get previousSong => 'முந்தைய பாடல்';

  @override
  String get nextSong => 'அடுத்த பாடல்';

  @override
  String get failedToLoadTemples => 'கோயில்களை ஏற்றுவதில் தோல்வி';

  @override
  String get recentlyRead => 'சமீபத்தில் படித்தவை';

  @override
  String get highlightsHint =>
      'ஒரு பாடலில் சில வரிகளைத் தேர்ந்தெடுத்து “வண்ணமிடு” என்பதைத் தொடவும். அவை இங்கே சேரும்.';

  @override
  String get notesHint =>
      'எந்தப் பாடலிலும் “பாடல் குறிப்பு” மூலம் உங்கள் எண்ணங்களை எழுதலாம். அவை இங்கே சேரும்.';

  @override
  String get linksHint =>
      'ஒரு பாடலில் “இணைப்பைச் சேர்” என்பதைப் பயன்படுத்தவும்; அல்லது YouTube அல்லது வேறு செயலியிலிருந்து இணைப்பைப் பகிர்ந்து திருப்புகழைத் தேர்ந்தெடுக்கவும்.';

  @override
  String get keepScreenOnReading => 'படிக்கும்போது திரையை எரியவிடு';

  @override
  String get keepScreenOnReadingHint =>
      'பாடல் பக்கத்தில் திரை மங்காமல் இருக்கும். பாராயண முறையில் எப்போதும் இவ்வாறே இருக்கும்.';

  @override
  String get showMascot => 'மயிலைக் காட்டு';

  @override
  String get showMascotHint =>
      'அமைதியான தருணங்களில் ஒரு நட்பு முகம். அணைத்தால் எங்கும் தோன்றாது.';

  @override
  String get recentSearches => 'சமீபத்திய தேடல்கள்';

  @override
  String get clearRecentSearches => 'அழி';

  @override
  String get filterLibraryHint => 'பாடல் அல்லது உரையால் வடிகட்டு';

  @override
  String get clearSearch => 'தேடலை அழி';

  @override
  String get discoverTitle => 'வசதிகளைக் கண்டறிக';

  @override
  String get discoverIntro =>
      'செயலியில் என்னென்ன செய்யலாம் என்பதன் சுருக்கம். விரும்பியதைத் திறந்து பாருங்கள். இங்கு எதுவும் உங்கள் தரவை மாற்றாது.';

  @override
  String get discoverTryIt => 'முயன்று பார்';

  @override
  String get discoverLearnBody =>
      'பாடலை அடி அடியாகக் கற்று, அடுத்த நாட்களில் மீள்பார்வை செய்யலாம். ‘கற்க’ பகுதியிலோ, பாடலின் மேலுள்ள தொப்பிக் குறியிலோ பாடலைச் சேர்க்கலாம்.';

  @override
  String get discoverChantingTitle => 'பாராயண முறை';

  @override
  String get discoverChantingBody =>
      'எந்தப் பாடலிலும் மேலே உள்ள ▶ பொத்தானைத் தொட்டால், ஒரு நேரத்தில் ஒரு பத்தி பெரிய எழுத்தில், சந்தக் குறிப்புடன் தெரியும்.';

  @override
  String get discoverListenTitle => 'பாடல் வரிகளைக் கேட்க';

  @override
  String get discoverListenBody =>
      'பாடலில் ‘கேட்க’ பொத்தானைத் தட்டவும். ஒரு குரல், பதம் பிரித்த பாடலை வரி வரியாக வாசிக்கும்; வாசிக்கும் சொல் குறிக்கப்படுவதால் எளிதாகப் பின்தொடரலாம். இணையம் தேவையில்லை. சில பாடல்களுக்கு இது இன்னும் இல்லை.';

  @override
  String get discoverContinueTitle => 'சமீபத்திய பாடல்கள்';

  @override
  String get discoverContinueBody =>
      'பாடல்கள் பக்கத்தில் உள்ள \"சமீபத்தியவை\" நீங்கள் திறந்த பாடல்களைக் காட்டும். பாராயணத்தை இடையில் நிறுத்தியிருந்தால், அங்குள்ள ▶ பொத்தானைத் தொட்டு அதே பத்தியிலிருந்து தொடரலாம்.';

  @override
  String get discoverFavoritesTitle => 'பிடித்தவை';

  @override
  String get discoverFavoritesBody =>
      'ஒரு பாடலில் இதய வடிவைத் தொட்டால் அது பிடித்தவையில் சேரும்.';

  @override
  String get discoverCategoriesTitle => 'உங்கள் சொந்த வகைகள்';

  @override
  String get discoverCategoriesBody =>
      'வாரத்தின் ஒவ்வொரு நாளுக்கும் ஒரு பட்டியல் என, பாடல்களை உங்கள் விருப்பப்படி தொகுக்கலாம்.';

  @override
  String get discoverLibraryTitle => 'அடிக்கோடுகள், குறிப்புகள், இணைப்புகள்';

  @override
  String get discoverLibraryBody =>
      'எந்தப் பாடலிலும் வரிகளுக்கு வண்ணமிடலாம், குறிப்பு எழுதலாம், இணைப்பைச் சேர்க்கலாம். அனைத்தும் தொகுப்பில் சேரும்.';

  @override
  String get discoverLinksTitle => 'பாடலில் இணைப்புகள்';

  @override
  String get discoverLinksBody =>
      'ஒரு பாடலில் “இணைப்பைச் சேர்” என்பதைத் தொட்டு, கீர்த்தன வீடியோ அல்லது சொற்பொழிவை அதனுடன் வைத்துக்கொள்ளலாம்.';

  @override
  String get discoverShareTitle => 'இணைப்பைச் செயலிக்குப் பகிர்தல்';

  @override
  String get discoverShareBody =>
      'YouTube அல்லது உலாவியிலிருந்து இணைப்பைப் பகிர்ந்து திருப்புகழைத் தேர்ந்தெடுங்கள். பாடலைத் தேர்ந்தெடுத்தால் அது சேமிக்கப்படும்.';

  @override
  String get discoverWidgetTitle => 'இன்றைய பாடல் விட்ஜெட்';

  @override
  String get discoverWidgetBody =>
      'உங்கள் தொலைபேசியின் விட்ஜெட் பட்டியலிலிருந்து திருப்புகழைச் சேர்த்தால், முகப்புத் திரையில் இன்றைய பாடல் தெரியும்.';

  @override
  String get discoverReminderTitle => 'தினசரி நினைவூட்டல்';

  @override
  String get discoverReminderBody =>
      '“மேலும்” பக்கத்தில் தினசரி அறிவிப்பை இயக்கலாம். அதைத் தொட்டால் இன்றைய பாடல் திறக்கும்.';

  @override
  String get discoverSearchTitle => 'தலைப்பு அல்லது வரிகளால் தேடல்';

  @override
  String get discoverSearchBody =>
      'தேடலில் பொருந்திய வரி காட்டப்படும்; சமீபத்திய சில தேடல்களும் நினைவில் இருக்கும்.';

  @override
  String get discoverKeepAwakeTitle => 'திரையை எரியவிடுதல்';

  @override
  String get discoverKeepAwakeBody =>
      'படிக்கும்போது திரை மங்காமல் இருக்க, “மேலும்” பக்கத்தில் இதை இயக்கலாம்.';

  @override
  String get discoverLanguageTitle => 'மொழியும் எழுத்தளவும்';

  @override
  String get discoverLanguageBody =>
      '“மேலும்” பக்கத்திலோ பாடலின் மேற்பகுதியிலோ தமிழ் அல்லது ஆங்கிலப் பாடல் வரிகளைத் தேர்ந்தெடுக்கலாம். இரண்டு இடங்களிலும் வரிகளின் எழுத்தளவையும் மாற்றலாம்.';

  @override
  String get discoverBackupTitle => 'காப்புப்பிரதி, மீட்டமைத்தல்';

  @override
  String get discoverBackupBody =>
      'பிடித்தவை, வகைகள், குறிப்புகள், அடிக்கோடுகள், இணைப்புகளை ஏற்றுமதி செய்து, வேறு தொலைபேசியில் இறக்குமதி செய்யலாம். கடைசி தானியங்கி காப்புப்பிரதியும் “மேலும்” பக்கத்தில் தெரியும்.';

  @override
  String get discoverTabletTitle => 'டேப்லெட்டில் வாசிப்புப் பலகை';

  @override
  String get discoverTabletBody =>
      'இடதுபுறம் பாடல் பட்டியல், வலதுபுறம் திறந்த பாடல். முந்தைய, அடுத்த பொத்தான்கள் அல்லது இடது, வலது அம்புக்குறி விசைகளால் பாடல்களுக்கு இடையே செல்லலாம்.';

  @override
  String get discoverCardTitle => 'புதியவரா? செயலியின் வசதிகளைப் பாருங்கள்';

  @override
  String get discoverCardBody => 'விரும்பும்போது வசதிகளின் சுருக்கமான பார்வை.';

  @override
  String get discoverCardDismiss => 'மூடு';

  @override
  String get homeRecent => 'சமீபத்தியவை';

  @override
  String allSongsCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'அனைத்துப் பாடல்கள் ($countString)';
  }

  @override
  String get recentEmpty => 'நீங்கள் திறக்கும் பாடல்கள் இங்கே தோன்றும்.';

  @override
  String get sectionAppearance => 'தோற்றம்';

  @override
  String get sectionReading => 'வாசிப்பு';

  @override
  String get sectionReminder => 'நினைவூட்டல்';

  @override
  String get sectionYourData => 'உங்கள் தரவு';

  @override
  String get sectionAbout => 'பற்றி';

  @override
  String get themeSystem => 'கணினி';

  @override
  String get lyricTextSize => 'பாடல் எழுத்து அளவு';

  @override
  String get lyricSizePreviewTamil => 'அருக்கு மங்கையர் மலரடி வருடியெ';

  @override
  String get lyricSizePreviewEnglish => 'arukku mangaiyar malaradi varudiye';

  @override
  String get dataStaysOnPhone =>
      'உங்கள் தரவு உங்கள் சாதனத்தில் மட்டுமே இருக்கும்.';

  @override
  String allTemplesCount(int count) {
    return 'அனைத்துக் கோயில்கள் ($count)';
  }

  @override
  String songCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count பாடல்கள்',
      one: '1 பாடல்',
    );
    return '$_temp0';
  }

  @override
  String get newCategory => 'புதிய வகை';

  @override
  String get noCustomCategoriesHint =>
      'பாடல்களை உங்கள் விருப்பப்படி தொகுக்க ஒரு வகையை உருவாக்குங்கள்; எடுத்துக்காட்டாக, இந்த மாதம் கற்க வேண்டிய பாடல்கள்.';

  @override
  String searchResultCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count முடிவுகள்',
      one: '1 முடிவு',
    );
    return '$_temp0';
  }

  @override
  String get todaysPrayer => 'இன்றைய வேண்டுதல்';

  @override
  String get prayer => 'வேண்டுதல்';

  @override
  String get prayers => 'வேண்டுதல்கள்';

  @override
  String get allPrayers => 'எல்லா வேண்டுதல்களும்';

  @override
  String get prayersCardBody =>
      'பாடல்களில் உள்ள வேண்டுதல்கள், எந்நாளும் படிக்கலாம்';

  @override
  String prayerSongNumber(int number) {
    return 'பாடல் $number';
  }

  @override
  String get prayerLearn => 'இந்த அடிகளைக் கற்க';

  @override
  String get prayersLoadFailed => 'வேண்டுதல்களைத் திறக்க முடியவில்லை.';

  @override
  String get play => 'விளையாடு';

  @override
  String get playQuickRound => 'சிறு விளையாட்டு';

  @override
  String get playQuickRoundBody =>
      'உங்களுக்குத் தெரிந்த பாடல்களிலிருந்து 10 கேள்விகள்';

  @override
  String get playNextLine => 'அடுத்த வரி எது?';

  @override
  String get playOrderLines => 'வரிகளை வரிசைப்படி தொடுங்கள்';

  @override
  String get playMissingWord => 'விடுபட்ட சொல் எது?';

  @override
  String get playMeaning => 'இதன் பொருள் என்ன?';

  @override
  String get playCheck => 'சரிபார்';

  @override
  String get playNext => 'தொடர்க';

  @override
  String get playBlank => 'விடுபட்ட இடம்';

  @override
  String get playCorrect => 'சரி';

  @override
  String get playWrong => 'இது இல்லை';

  @override
  String playResult(int right, int total) {
    return '$total இல் $right';
  }

  @override
  String get playAllRight => 'அனைத்தும் சரி.';

  @override
  String get playMissed => 'இவற்றை மீண்டும் பாருங்கள்';

  @override
  String get playAgain => 'மீண்டும் விளையாடு';

  @override
  String get playThisSong => 'இந்தப் பாடலில் விளையாடு';

  @override
  String get playDone => 'முடிந்தது';

  @override
  String get playNoQuestions => 'கேள்விகளை உருவாக்க முடியவில்லை.';

  @override
  String get learnPractise => 'பயிற்சி செய்';

  @override
  String get learnRead => 'படிக்க';

  @override
  String get share => 'பகிர்';

  @override
  String get sharePrayer => 'வேண்டுதலைப் பகிர்';

  @override
  String get learnPractiseNow => 'இப்போதே பயிற்சி செய்';

  @override
  String get learnAddForLater => 'பிறகு பயில, சேர்';

  @override
  String get learnPractiseMore => 'மேலும் பயிற்சி';

  @override
  String get learnReviewDone => 'இன்றைய மீள்பார்வை முடிந்தது';

  @override
  String get learnPractiseNewVerses => 'புதிய அடிகளைப் பயில்';

  @override
  String get learnPractiseVerses => 'அடி அடியாக';

  @override
  String get learnPractiseWhole => 'மனப்பாடமாகச் சொல்';

  @override
  String get learnPractiseWholeHint => 'தேர்ந்த எல்லா அடிகளையும் பயின்ற பிறகு';

  @override
  String get learnRoundDone => 'ஒரு சுற்று முடிந்தது';

  @override
  String learnRoundSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count அடிகள்',
      one: '1 அடி',
    );
    return '$_temp0 பயிற்சி செய்தீர்கள்';
  }

  @override
  String learnToGoOver(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count அடிகளை மீண்டும் பார்க்கலாம்',
      one: '1 அடியை மீண்டும் பார்க்கலாம்',
    );
    return '$_temp0';
  }

  @override
  String get learnRecitedClean => 'தடுமாறாமல் சொன்னீர்கள்';

  @override
  String get learnOnceMore => 'இன்னொரு முறை';

  @override
  String learnMissedOnes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'தவறிய $count அடிகள்',
      one: 'தவறிய அடி',
    );
    return '$_temp0';
  }

  @override
  String learnDueTomorrow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count அடிகள் நாளை மீள்பார்வைக்கு வரும்',
      one: '1 அடி நாளை மீள்பார்வைக்கு வரும்',
    );
    return '$_temp0';
  }

  @override
  String get learnDailyNew => 'அன்றாட மீள்பார்வையில் புதிய அடிகள்';

  @override
  String get learnDailyNewOffBody =>
      'நிறுத்தினால், பயிற்சியில் நீங்களே புதிய அடிகளைத் தொடங்கலாம்.';

  @override
  String get learnNewWaitBacklog =>
      '20-க்கு மேற்பட்ட அடிகள் நிலுவையில் உள்ளதால், புதிய அடிகள் காத்திருக்கின்றன.';

  @override
  String get learnNewWaitHard =>
      'கடினமான அடி மனதில் நிற்கும் வரை புதிய அடிகள் காத்திருக்கும். எந்தப் பாடலையும் பயிற்சி செய்யலாம்.';

  @override
  String get learnPathHere => 'இங்கே இருக்கிறீர்கள்';

  @override
  String get learnStepHints => 'துணையுடன்';

  @override
  String get learnStepRecall => 'நினைவிலிருந்து';

  @override
  String get learnPathContinue => 'பாதையைத் தொடருங்கள்';

  @override
  String get listen => 'கேட்க';

  @override
  String get listenNote =>
      'நீங்கள் பின்தொடர, கணினிக் குரல் சொற்களை மெதுவாக வாசிக்கும்; சந்தத்தில் பாடாது. ஒரு வரியைக் கேட்க அதைத் தட்டவும்.';

  @override
  String get listenVoiceFemale => 'பெண் குரல்';

  @override
  String get listenVoiceMale => 'ஆண் குரல்';

  @override
  String get listenPace => 'வாசிப்பு வேகம்';

  @override
  String get listenPaceFast => 'வேகமாக';

  @override
  String get listenPaceSteady => 'சீராக';

  @override
  String get listenPaceSlow => 'மெதுவாக';

  @override
  String get listenPreviousLine => 'முந்தைய வரி';

  @override
  String get listenNextLine => 'அடுத்த வரி';

  @override
  String get listenFailed => 'குரலை இயக்க முடியவில்லை. மீண்டும் முயலவும்.';

  @override
  String get creditIndicTtsTitle =>
      'சென்னை ஐஐடி (IIT Madras), IndicTTS திட்டம்';

  @override
  String get creditIndicTts =>
      '‘கேட்க’ வசதிக்கு அடிப்படையான தமிழ்க் குரல் பதிவுகள்';

  @override
  String get creditKuyilTitle => 'ழகரம் லேப்ஸ் (Zhagaram Labs)';

  @override
  String get creditKuyil =>
      '‘கேட்க’ வசதியின் குயில் குரல் (CC BY 4.0); மெதுவாக வாசிக்க இங்கே மாற்றப்பட்டது. ஒலியாக்கி: PiVo, Empero AI';
}
