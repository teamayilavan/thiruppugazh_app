import 'package:flutter/material.dart';
import 'dart:io';

import 'categories_screen.dart';
import 'home_screen.dart';
import 'onboarding_screen.dart';
import 'temples_screen.dart';
import 'settings_screen.dart';
import 'highlights_notes_screen.dart';
import 'package:app_links/app_links.dart';
import 'package:provider/provider.dart';
import '../../data/repositories/song_repository.dart';
import 'song_detail_screen.dart';
import '../../constants/app_constants.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/practice_provider.dart';
import '../../providers/practice_settings_provider.dart';
import '../../services/milestone_service.dart';
import '../../services/notification_service.dart';
import '../widgets/notification_intro_sheet.dart';
import '../widgets/milestone_sheet.dart';
import 'mandalam_complete_screen.dart';

/// Applies the devotee's answer to the day-3 notification sheet (T2.2):
/// records that the ask happened (either way -- it is never shown twice)
/// and the answer itself, then schedules only on "Turn on". "Not now" (or
/// a dismiss) also cancels this feature's notifications as a safeguard,
/// so nothing scheduled before the answer can outlive a "no". Factored out
/// of `_MainWrapperState` so the consent handling can be tested with a
/// spy [NotificationService] instead of a real platform.
@visibleForTesting
Future<void> applyNotificationIntroAnswer({
  required bool wantsNotifications,
  required PracticeSettingsProvider settings,
  required NotificationService service,
}) async {
  await settings.setNotifyAsked(true);
  await settings.setNotifyOptedIn(wantsNotifications);
  if (wantsNotifications) {
    await service.requestPermission();
    await service.scheduleDaily(settings.reminderTime);
  } else {
    await service.cancelAll();
  }
}

class MainWrapper extends StatefulWidget {
  const MainWrapper({super.key});

  @override
  State<MainWrapper> createState() => _MainWrapperState();
}

class _MainWrapperState extends State<MainWrapper> {
  int _selectedIndex = 0;
  bool _notificationLifecycleRequested = false;
  bool _milestoneSheetShowing = false;

  static const List<Widget> _widgetOptions = <Widget>[
    HomeScreen(),
    TemplesScreen(),
    CategoriesScreen(),
    HighlightsNotesScreen(),
    SettingsScreen(),
  ];

  // ... (omitted AppLinks code) ...

  late AppLinks _appLinks;

  @override
  void initState() {
    super.initState();
    _initDeepLinks();
  }

  Future<void> _initDeepLinks() async {
    _appLinks = AppLinks();

    // Check initial link if app was launched via deep link
    final initialLink = await _appLinks.getInitialLink();
    if (initialLink != null) {
      _handleDeepLink(initialLink);
    }

    // Listen for deep links while app is running
    _appLinks.uriLinkStream.listen((uri) {
      _handleDeepLink(uri);
    });
  }

  Future<void> _handleDeepLink(Uri uri) async {
    // Expected formats:
    // 1. Custom Scheme: thiruppugazh://song/{id} (Legacy/Internal)
    // 2. App Link: https://thiruppugazh.ayilavan.org/song/{id}

    bool isSongLink = false;
    String? songIdString;

    if (uri.scheme == 'thiruppugazh' && uri.host == 'song') {
      // Legacy format
      if (uri.pathSegments.isNotEmpty) songIdString = uri.pathSegments.first;
      isSongLink = true;
    } else if ((uri.scheme == 'https' || uri.scheme == 'http') &&
        uri.host == AppConstants.deepLinkDomain &&
        uri.pathSegments.isNotEmpty &&
        uri.pathSegments[0] == 'song') {
      // HTTPS format: /song/{id}
      if (uri.pathSegments.length > 1) songIdString = uri.pathSegments[1];
      isSongLink = true;
    }

    if (isSongLink && songIdString != null) {
      final songId = int.tryParse(songIdString);

      if (songId != null) {
        final repo = Provider.of<SongRepository>(context, listen: false);
        final song = await repo.getSongById(songId);

        if (song != null && mounted) {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => SongDetailScreen(song: song),
            ),
          );
        }
      }
    }
  }

  /// The day-3 notification ask (T2.2), or a schedule top-up once already
  /// asked. Reads/writes [PracticeSettingsProvider] directly (no watch --
  /// this runs once per session, not on every rebuild) and never touches
  /// any other feature: declining here changes nothing else about how the
  /// app behaves.
  Future<void> _handleNotificationLifecycle() async {
    if (!mounted) return;
    final settings = Provider.of<PracticeSettingsProvider>(
      context,
      listen: false,
    );
    final service = NotificationService();

    if (shouldOfferNotificationIntro(
      practiceEnabled: settings.enabled,
      notifyAsked: settings.notifyAsked,
      daysSinceFirstRun: settings.daysSinceFirstRun,
    )) {
      if (!mounted) return;
      final wantsNotifications = await showNotificationIntroSheet(context);
      // Recorded regardless of the answer -- the day-3 sheet is never
      // shown a second time. The *answer* itself is a separate, persisted
      // flag (notifyOptedIn) -- true only for "Turn on", false for
      // "not now" or a dismiss -- because that answer, not ambient OS
      // permission state, is what later app-opens must gate scheduling
      // on. (Pre-Android-13 devices report notifications as OS-enabled by
      // default even when this app never asked and the devotee said no,
      // so OS state alone is not a valid stand-in for consent.)
      await applyNotificationIntroAnswer(
        wantsNotifications: wantsNotifications,
        settings: settings,
        service: service,
      );
      return;
    }

    final osAllows = await service.notificationsEnabled();
    if (shouldTopUpNotificationSchedule(
      practiceEnabled: settings.enabled,
      notifyOptedIn: settings.notifyOptedIn,
      osAllowsNotifications: osAllows,
    )) {
      await service.scheduleDaily(settings.reminderTime);
    }
  }

  /// Shows the oldest queued milestone acknowledgment (T6/T7), one at a
  /// time. [PracticeProvider] stays alive (and provided) for the whole app
  /// session regardless of which route is on top, so watching it here --
  /// the same host that already handles the one-time notification-intro
  /// sheet -- surfaces a milestone reached from any screen, not just the
  /// one that happened to be visible when the completion was recorded.
  /// `_milestoneSheetShowing` guards against a rebuild re-triggering this
  /// while a sheet/screen is already open; `consumePendingMilestone` after
  /// it closes both marks this one handled and (via its own
  /// `notifyListeners`) triggers the next rebuild if another is queued.
  ///
  /// A mandalam milestone (T7) is "the key retention checkpoint" per the
  /// plan, so it gets a genuine full-screen moment -- pushed via
  /// `Navigator`, not the modal `showMilestoneSheet` every other milestone
  /// type uses.
  Future<void> _maybeShowPendingMilestone(PracticeProvider practice) async {
    if (_milestoneSheetShowing || practice.pendingMilestones.isEmpty) return;
    _milestoneSheetShowing = true;
    if (mounted) {
      final milestone = practice.pendingMilestones.first;
      if (milestone.type == MilestoneType.mandalam) {
        await Navigator.of(context).push(
          MaterialPageRoute<void>(
            fullscreenDialog: true,
            builder: (context) => MandalamCompleteScreen(milestone: milestone),
          ),
        );
      } else {
        await showMilestoneSheet(context, milestone);
      }
      practice.consumePendingMilestone();
    }
    _milestoneSheetShowing = false;
  }

  void _onDestinationSelected(int index) {
    if (_selectedIndex != index) {
      FocusManager.instance.primaryFocus?.unfocus();
    }
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;

    // Shown once, before any of the app's normal navigation -- swaps
    // away on its own once PracticeSettingsProvider.onboardingComplete
    // flips true (T1.9), no explicit navigation call needed.
    final onboardingComplete = context
        .watch<PracticeSettingsProvider>()
        .onboardingComplete;
    if (!onboardingComplete) {
      return const OnboardingScreen();
    }

    // Fires at most once per MainWrapper lifetime (per app session): either
    // the day-3 notification ask (T2.2), or -- once already asked -- a
    // cheap top-up of the rolling notification schedule so it doesn't run
    // dry between app opens. Deferred to a post-frame callback since it
    // may open a bottom sheet, which can't happen mid-build.
    if (!_notificationLifecycleRequested) {
      _notificationLifecycleRequested = true;
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _handleNotificationLifecycle(),
      );
    }

    // Re-evaluated on every rebuild this provider notifies (not one-shot
    // like the notification lifecycle above): a milestone can be reached
    // at any point during the app session, arbitrarily many times.
    final practiceProvider = context.watch<PracticeProvider>();
    if (practiceProvider.pendingMilestones.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _maybeShowPendingMilestone(practiceProvider),
      );
    }

    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: PopScope(
              canPop: false,
              onPopInvokedWithResult: (bool didPop, dynamic result) {
                if (didPop) return;
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: Text(l10n.exitAppTitle),
                    content: Text(l10n.exitAppMessage),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: Text(l10n.no),
                      ),
                      TextButton(
                        onPressed: () => exit(0),
                        child: Text(
                          l10n.yes,
                          style: TextStyle(
                            color: colorScheme.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
              child: IndexedStack(
                index: _selectedIndex,
                children: _widgetOptions,
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        onDestinationSelected: _onDestinationSelected,
        selectedIndex: _selectedIndex,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        destinations: <Widget>[
          NavigationDestination(
            icon: const Icon(Icons.music_note_outlined),
            selectedIcon: const Icon(Icons.music_note),
            label: l10n.songs,
          ),
          NavigationDestination(
            icon: const Icon(Icons.temple_hindu_outlined),
            selectedIcon: const Icon(Icons.temple_hindu),
            label: l10n.temples,
          ),
          NavigationDestination(
            icon: const Icon(Icons.category_outlined),
            selectedIcon: const Icon(Icons.category),
            label: l10n.categories,
          ),
          NavigationDestination(
            icon: const Icon(Icons.library_books_outlined),
            selectedIcon: const Icon(Icons.library_books),
            label: l10n.myLibrary,
          ),
          NavigationDestination(
            icon: const Icon(Icons.more_horiz_outlined),
            selectedIcon: const Icon(Icons.more_horiz),
            label: l10n.more,
          ),
        ],
      ),
    );
  }
}
