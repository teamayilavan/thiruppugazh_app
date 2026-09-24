import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../providers/theme_provider.dart';
import '../../providers/language_provider.dart';
import '../../providers/lyrics_language_provider.dart';
import '../../providers/practice_provider.dart';
import '../../providers/practice_settings_provider.dart';
import '../../l10n/app_localizations.dart';
import '../../services/backup_service.dart';
import '../../services/notification_service.dart';
import 'privacy_policy_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, this.notificationService});

  /// Injected only by tests (to observe scheduling without a real
  /// platform); production leaves this null and gets a fresh
  /// [NotificationService] per call, as before.
  final NotificationService? notificationService;

  NotificationService get _notifications =>
      notificationService ?? NotificationService();

  static final Uri _githubRepoUrl = Uri.parse(
    'https://github.com/teamayilavan/thiruppugazh_app',
  );
  static final Uri _mayuragiriUrl = Uri.parse('https://mayuragiri.com');

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final languageProvider = Provider.of<LanguageProvider>(context);
    final lyricsLanguageProvider = Provider.of<LyricsLanguageProvider>(context);
    final practiceSettingsProvider = Provider.of<PracticeSettingsProvider>(
      context,
    );
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settings)),
      body: ListView(
        children: [
          SwitchListTile(
            secondary: const Icon(Icons.self_improvement_outlined),
            title: Text(l10n.dailyPractice),
            subtitle: Text(l10n.dailyPracticeSubtitle),
            value: practiceSettingsProvider.enabled,
            onChanged: (value) =>
                _setPracticeEnabled(practiceSettingsProvider, value),
          ),
          if (practiceSettingsProvider.enabled)
            ListTile(
              leading: const Icon(Icons.notifications_outlined),
              title: Text(l10n.reminderTimeLabel),
              subtitle: Text(
                practiceSettingsProvider.reminderTime.format(context),
              ),
              onTap: () => _pickReminderTime(context, practiceSettingsProvider),
            ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.translate_outlined),
            title: Text(l10n.appLanguage),
            subtitle: Text(
              _getLanguageDisplayName(
                context,
                languageProvider.currentLanguage,
              ),
            ),
            onTap: () => _showLanguageDialog(context, languageProvider),
          ),
          ListTile(
            leading: const Icon(Icons.menu_book_outlined),
            title: Text(l10n.lyricsLanguage),
            subtitle: Text(
              _getLyricsLanguageDisplayName(
                lyricsLanguageProvider.lyricsLanguage,
              ),
            ),
            onTap: () =>
                _showLyricsLanguageDialog(context, lyricsLanguageProvider),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.brightness_6_outlined),
            title: Text(l10n.theme),
            subtitle: Text(
              '${l10n.current}: ${_getThemeDisplayName(context, themeProvider.themeMode)}',
            ),
            onTap: () {
              _showThemeDialog(context, themeProvider);
            },
          ),
          const Divider(),
          _buildDataManagementSection(context, l10n),
          const Divider(),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.creditsTitle,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 24.0),
                Text(
                  l10n.sriGopalaSundaram,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12.0),
                Text(
                  l10n.thiruppugazhExplanatoryText,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 24.0),
                Text(
                  l10n.thiruSendhan,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12.0),
                Text(
                  l10n.kaumaramFounder,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 24.0),
                Text(
                  l10n.kaumaramTeam,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12.0),
                Text(
                  l10n.kaumaramCoFounders,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),

                const SizedBox(height: 24.0),
                Text(
                  l10n.mayuragiriTeam,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12.0),
                Text(
                  l10n.mayuragiriCredit,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),

                const SizedBox(height: 24.0),
                Text(
                  l10n.appDevelopment,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12.0),
                Text(
                  l10n.ayilavanAni,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 24.0),
                Text(
                  l10n.contact,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12.0),
                Text(
                  l10n.contactEmail,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ],
            ),
          ),
          const Divider(),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16.0,
              vertical: 16.0,
            ),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const PrivacyPolicyScreen(),
                    ),
                  );
                },
                child: Text(l10n.privacyPolicy),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16.0,
              vertical: 0.0,
            ),
            child: SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => _launchGitHubRepo(context),
                icon: const Icon(Icons.code),
                label: Text(l10n.viewSourceCode),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16.0,
              vertical: 8.0,
            ),
            child: SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => _launchMayuragiriWebsite(context),
                icon: const Icon(Icons.language),
                label: Text(l10n.visitMayuragiriWebsite),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Turning the whole practice layer off should also quiet the daily
  /// verse notification -- there is nothing left to remind about, and
  /// leaving it scheduled would be surprising after an explicit opt-out.
  Future<void> _setPracticeEnabled(
    PracticeSettingsProvider provider,
    bool value,
  ) async {
    await provider.setEnabled(value);
    if (!value) {
      await _notifications.cancelAll();
    }
  }

  /// Lets the devotee change the daily verse notification's fire time.
  /// The chosen time is always saved -- a devotee may set it ahead of ever
  /// opting in -- but notifications are only (re)scheduled when they
  /// actually said "Turn on" in the day-3 sheet
  /// ([PracticeSettingsProvider.notifyOptedIn]). This tile is visible
  /// whenever the practice layer is on, including before the ask and
  /// after "Not now", so touching the picker must never stand in for
  /// consent. Once opted in, scheduling is harmless even when the OS
  /// permission was later denied (standing rule: the app works identically
  /// with or without notification permission).
  Future<void> _pickReminderTime(
    BuildContext context,
    PracticeSettingsProvider provider,
  ) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: provider.reminderTime,
    );
    if (picked == null) return;
    await provider.setReminderTime(picked);
    if (provider.notifyOptedIn) {
      await _notifications.scheduleDaily(picked);
    }
  }

  Future<void> _launchGitHubRepo(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    if (!await launchUrl(
      _githubRepoUrl,
      mode: LaunchMode.externalApplication,
    )) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Could not open GitHub repository')),
      );
    }
  }

  Future<void> _launchMayuragiriWebsite(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    if (!await launchUrl(
      _mayuragiriUrl,
      mode: LaunchMode.externalApplication,
    )) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Could not open Mayuragiri.com')),
      );
    }
  }

  void _showLanguageDialog(BuildContext context, LanguageProvider provider) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        final l10n = AppLocalizations.of(context)!;
        return AlertDialog(
          title: Text(l10n.language),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              RadioListTile<AppLanguage>(
                title: Text(l10n.tamil),
                value: AppLanguage.tamil,
                groupValue: provider.currentLanguage,
                onChanged: (AppLanguage? value) {
                  provider.setLanguage(value!);
                  Navigator.of(context).pop();
                },
              ),
              RadioListTile<AppLanguage>(
                title: Text(l10n.english),
                value: AppLanguage.english,
                groupValue: provider.currentLanguage,
                onChanged: (AppLanguage? value) {
                  provider.setLanguage(value!);
                  Navigator.of(context).pop();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showLyricsLanguageDialog(
    BuildContext context,
    LyricsLanguageProvider provider,
  ) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        final l10n = AppLocalizations.of(context)!;
        return AlertDialog(
          title: Text(l10n.lyricsLanguage),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              RadioListTile<LyricsLanguage>(
                title: const Text('தமிழ்'),
                value: LyricsLanguage.tamil,
                groupValue: provider.lyricsLanguage,
                onChanged: (LyricsLanguage? value) {
                  provider.setLyricsLanguage(value!);
                  Navigator.of(context).pop();
                },
              ),
              RadioListTile<LyricsLanguage>(
                title: const Text('English'),
                value: LyricsLanguage.english,
                groupValue: provider.lyricsLanguage,
                onChanged: (LyricsLanguage? value) {
                  provider.setLyricsLanguage(value!);
                  Navigator.of(context).pop();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showThemeDialog(BuildContext context, ThemeProvider provider) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        final l10n = AppLocalizations.of(context)!;
        return AlertDialog(
          title: Text(l10n.chooseTheme),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              RadioListTile<ThemeMode>(
                title: Text(l10n.light),
                value: ThemeMode.light,
                groupValue: provider.themeMode,
                onChanged: (ThemeMode? value) {
                  provider.setThemeMode(value!);
                  Navigator.of(context).pop();
                },
              ),
              RadioListTile<ThemeMode>(
                title: Text(l10n.dark),
                value: ThemeMode.dark,
                groupValue: provider.themeMode,
                onChanged: (ThemeMode? value) {
                  provider.setThemeMode(value!);
                  Navigator.of(context).pop();
                },
              ),
              RadioListTile<ThemeMode>(
                title: Text(l10n.systemDefault),
                value: ThemeMode.system,
                groupValue: provider.themeMode,
                onChanged: (ThemeMode? value) {
                  provider.setThemeMode(value!);
                  Navigator.of(context).pop();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDataManagementSection(
    BuildContext context,
    AppLocalizations l10n,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ListTile(
          leading: const Icon(Icons.storage_outlined),
          title: Text(l10n.dataManagement),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => BackupService().exportData(context),
                  icon: const Icon(Icons.upload),
                  label: Text(l10n.exportData),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: FilledButton.icon(
                  onPressed: () => _confirmAndImport(context, l10n),
                  icon: const Icon(Icons.download),
                  label: Text(l10n.importData),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _confirmAndImport(BuildContext context, AppLocalizations l10n) {
    // Read up front, from this screen's own context: the import runs after
    // the confirmation dialog (whose context is gone by then) and a file
    // picker, and the provider's cached progress must be refreshed once the
    // restored practice history lands.
    final practiceProvider = Provider.of<PracticeProvider>(
      context,
      listen: false,
    );
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.importConfirmationTitle),
        content: Text(l10n.importConfirmationMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(context); // Close dialog
              BackupService().importData(
                context,
                practiceProvider: practiceProvider,
              );
            },
            child: Text(l10n.yes),
          ),
        ],
      ),
    );
  }

  String _getLanguageDisplayName(BuildContext context, AppLanguage language) {
    final l10n = AppLocalizations.of(context)!;
    switch (language) {
      case AppLanguage.tamil:
        return l10n.tamil;
      case AppLanguage.english:
        return l10n.english;
    }
  }

  String _getLyricsLanguageDisplayName(LyricsLanguage language) {
    switch (language) {
      case LyricsLanguage.tamil:
        return 'தமிழ்';
      case LyricsLanguage.english:
        return 'English';
    }
  }

  String _getThemeDisplayName(BuildContext context, ThemeMode mode) {
    final l10n = AppLocalizations.of(context)!;
    switch (mode) {
      case ThemeMode.light:
        return l10n.light;
      case ThemeMode.dark:
        return l10n.dark;
      case ThemeMode.system:
        return l10n.systemDefault;
    }
  }
}
