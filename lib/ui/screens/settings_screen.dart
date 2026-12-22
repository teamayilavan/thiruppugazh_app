import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../widgets/export_sheet.dart';
import '../widgets/adaptive_layout.dart';
import 'package:intl/intl.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../constants/app_constants.dart';
import '../../providers/auto_backup_status_provider.dart';
import '../../providers/theme_provider.dart';
import '../../providers/keep_screen_on_provider.dart';
import '../../providers/mascot_provider.dart';
import '../../providers/language_provider.dart';
import '../../providers/lyrics_language_provider.dart';
import '../../providers/reminder_settings_provider.dart';
import '../../l10n/app_localizations.dart';
import '../../services/backup_service.dart';
import '../../providers/lyrics_font_size_provider.dart';
import '../../theme/app_theme.dart';
import '../widgets/card_group.dart';
import '../widgets/practice_reminder_card.dart';
import '../widgets/link_actions.dart';
import '../widgets/mascot_face.dart';
import '../widgets/pill_toggle.dart';
import 'contact_screen.dart';
import 'credits_screen.dart';
import 'discover_screen.dart';
import 'privacy_policy_screen.dart';
import 'stickers_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  static final Uri _githubRepoUrl = Uri.parse(
    'https://github.com/teamayilavan/thiruppugazh_app',
  );

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final languageProvider = Provider.of<LanguageProvider>(context);
    final lyricsLanguageProvider = Provider.of<LyricsLanguageProvider>(context);
    final reminderProvider = Provider.of<ReminderSettingsProvider>(context);
    final keepScreenOn = Provider.of<KeepScreenOnProvider>(context);
    final mascot = Provider.of<MascotProvider>(context);
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final ext = theme.extension<AppColorExtension>()!;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.more)),
      body: ContentWidth(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          children: [
            SectionLabel(l10n.language),
            CardGroup(
              children: [
                _LabelledSetting(
                  label: l10n.appLanguage,
                  child: PillToggle<AppLanguage>(
                    expand: true,
                    options: [
                      PillOption(AppLanguage.tamil, l10n.tamil),
                      PillOption(AppLanguage.english, l10n.english),
                    ],
                    selected: languageProvider.currentLanguage,
                    onChanged: languageProvider.setLanguage,
                  ),
                ),
                _LabelledSetting(
                  label: l10n.lyricsLanguage,
                  child: PillToggle<LyricsLanguage>(
                    expand: true,
                    // The lyrics' own script names, as before.
                    options: const [
                      PillOption(LyricsLanguage.tamil, 'தமிழ்'),
                      PillOption(LyricsLanguage.english, 'English'),
                    ],
                    selected: lyricsLanguageProvider.lyricsLanguage,
                    onChanged: lyricsLanguageProvider.setLyricsLanguage,
                  ),
                ),
              ],
            ),
            SectionLabel(l10n.sectionAppearance),
            CardGroup(
              children: [
                _LabelledSetting(
                  label: l10n.theme,
                  child: _ThemeChoice(
                    selected: themeProvider.themeMode,
                    onChanged: themeProvider.setThemeMode,
                  ),
                ),
                const _LyricSizeSetting(),
                // Icon, title and switch on one line; the hint below. Read out
                // together, as one switch.
                MergeSemantics(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SwitchListTile(
                        key: const ValueKey('show_mascot_switch'),
                        title: Text(l10n.showMascot),
                        value: mascot.enabled,
                        onChanged: mascot.setEnabled,
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                        child: Text(
                          l10n.showMascotHint,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: ext.textMuted,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SectionLabel(l10n.sectionReading),
            CardGroup(
              children: [
                // Icon, title and switch on one line; the hint below,
                // under the title, so the switch sits level with its
                // title. Read out together, as one switch.
                MergeSemantics(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SwitchListTile(
                        key: const ValueKey('keep_screen_on_switch'),
                        secondary: const Icon(
                          Icons.stay_current_portrait_outlined,
                        ),
                        title: Text(l10n.keepScreenOnReading),
                        value: keepScreenOn.enabled,
                        onChanged: keepScreenOn.setEnabled,
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(56, 0, 16, 14),
                        child: Text(
                          l10n.keepScreenOnReadingHint,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: ext.textMuted,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SectionLabel(l10n.sectionReminder),
            CardGroup(
              children: [
                SwitchListTile(
                  secondary: const Icon(Icons.notifications_outlined),
                  title: Text(l10n.dailyReminder),
                  value: reminderProvider.enabled,
                  onChanged: (value) =>
                      _handleReminderToggle(context, reminderProvider, value),
                ),
                if (reminderProvider.enabled)
                  ListTile(
                    // An invisible icon the size of the bell above, so this
                    // row's title lines up with the toggle's exactly.
                    leading: const Opacity(
                      opacity: 0,
                      child: Icon(Icons.notifications_outlined),
                    ),
                    title: Text(l10n.reminderTimeLabel),
                    trailing: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: ext.primarySoft,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        reminderProvider.reminderTime.format(context),
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    onTap: () => _pickReminderTime(context, reminderProvider),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            const PracticeReminderCard(),
            SectionLabel(l10n.sectionYourData),
            CardGroup(children: [_buildDataManagementSection(context, l10n)]),
            SectionLabel(l10n.sectionAbout),
            CardGroup(
              children: [
                ListTile(
                  leading: const Icon(Icons.explore_outlined),
                  title: Text(l10n.discoverTitle),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const DiscoverScreen()),
                  ),
                ),
                // Stickers are the peacock, so they go when he is hidden.
                if (!kIsWeb &&
                    defaultTargetPlatform == TargetPlatform.android &&
                    context.watch<MascotProvider>().enabled)
                  ListTile(
                    key: const ValueKey('stickers_tile'),
                    leading: const Icon(Icons.emoji_emotions_outlined),
                    title: Text(l10n.stickers),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const StickersScreen()),
                    ),
                  ),
                ListTile(
                  leading: const Icon(Icons.favorite_outline),
                  title: Text(l10n.creditsTitle),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const CreditsScreen()),
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.mail_outline),
                  title: Text(l10n.contact),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const ContactScreen()),
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.shield_outlined),
                  title: Text(l10n.privacyPolicy),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const PrivacyPolicyScreen(),
                    ),
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.system_update_outlined),
                  title: Text(l10n.checkForUpdates),
                  trailing: const Icon(Icons.open_in_new),
                  onTap: () => _checkForUpdates(context),
                ),
                ListTile(
                  leading: const Icon(Icons.code),
                  title: Text(l10n.viewSourceCode),
                  trailing: const Icon(Icons.open_in_new),
                  onTap: () => _launchGitHubRepo(context),
                ),
              ],
            ),
            const SizedBox(height: 24),
            // The open tail, rare on purpose: only here, above the privacy
            // line. Nothing (and no extra gap) when he is hidden.
            if (mascot.enabled) ...[
              const Center(child: MascotFace(Mascot.fan, height: 230)),
              const SizedBox(height: 20),
            ],
            // Centred, like the version line under it.
            Icon(Icons.lock_outline, size: 22, color: ext.textMuted),
            const SizedBox(height: 6),
            Text(
              l10n.dataStaysOnPhone,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(color: ext.textMuted),
            ),
            const _VersionLine(),
          ],
        ),
      ),
    );
  }

  /// Opens the app's Play Store page, after the usual confirmation naming the
  /// site. The Play app shows an Update button when a newer version exists;
  /// this app makes no network request of its own.
  Future<void> _checkForUpdates(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final failure = AppLocalizations.of(context)!.couldNotOpenPlayStore;
    final url = Uri.parse(AppConstants.playStoreUrl);
    if (!await confirmOpenLink(context, url.toString())) return;
    var opened = false;
    try {
      opened = await launchUrl(url, mode: LaunchMode.externalApplication);
    } catch (_) {
      opened = false;
    }
    if (!opened) {
      messenger.showSnackBar(SnackBar(content: Text(failure)));
    }
  }

  Future<void> _launchGitHubRepo(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final failure = AppLocalizations.of(context)!.couldNotOpenGithub;
    if (!await confirmOpenLink(context, _githubRepoUrl.toString())) return;
    if (!await launchUrl(
      _githubRepoUrl,
      mode: LaunchMode.externalApplication,
    )) {
      messenger.showSnackBar(SnackBar(content: Text(failure)));
    }
  }

  /// Handles the daily-reminder toggle. Turning it on requests the OS
  /// notification permission first; if denied, the toggle stays off and
  /// the devotee is told why, rather than silently claiming to be "on"
  /// when nothing will actually fire.
  Future<void> _handleReminderToggle(
    BuildContext context,
    ReminderSettingsProvider provider,
    bool value,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);

    if (value) {
      final granted = await provider.enable();
      if (!granted) {
        messenger.showSnackBar(
          SnackBar(content: Text(l10n.reminderPermissionDenied)),
        );
      }
    } else {
      await provider.disable();
    }
  }

  Future<void> _pickReminderTime(
    BuildContext context,
    ReminderSettingsProvider provider,
  ) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: provider.reminderTime,
    );
    if (picked != null) {
      await provider.setReminderTime(picked);
    }
  }

  Widget _buildDataManagementSection(
    BuildContext context,
    AppLocalizations l10n,
  ) {
    final autoBackupStatus = Provider.of<AutoBackupStatusProvider>(context);
    final lastBackupAt = autoBackupStatus.lastBackupAt;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => showExportSheet(context),
                  icon: const Icon(Icons.upload),
                  label: Text(l10n.exportData),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: FilledButton.icon(
                  onPressed: () => BackupService().importData(context),
                  icon: const Icon(Icons.download),
                  label: Text(l10n.importData),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
          child: Text(
            lastBackupAt == null
                ? l10n.lastAutoBackupNever
                : l10n.lastAutoBackupLabel(
                    DateFormat.yMMMd().add_jm().format(lastBackupAt),
                  ),
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
      ],
    );
  }
}

/// A quiet "Version 1.7.0 (9)" line at the bottom of the More page, read from the
/// installed app, so a user can tell support (or themselves, next to the
/// Check for updates button) which version they have. Shows nothing if the
/// version can't be read.
class _VersionLine extends StatefulWidget {
  const _VersionLine();

  @override
  State<_VersionLine> createState() => _VersionLineState();
}

class _VersionLineState extends State<_VersionLine> {
  PackageInfo? _info;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final info = await PackageInfo.fromPlatform();
      if (mounted) setState(() => _info = info);
    } catch (_) {
      // Leave the line out rather than show an error.
    }
  }

  @override
  Widget build(BuildContext context) {
    final info = _info;
    if (info == null) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      child: Center(
        child: Text(
          l10n.appVersion(info.version, info.buildNumber),
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ),
    );
  }
}

/// A label with its control underneath (the language and theme choices).
class _LabelledSetting extends StatelessWidget {
  const _LabelledSetting({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(label, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

/// Light / Dark / System as three cards, each with a small preview of the
/// theme's colours. The selected card has a green outline.
class _ThemeChoice extends StatelessWidget {
  const _ThemeChoice({required this.selected, required this.onChanged});

  final ThemeMode selected;
  final ValueChanged<ThemeMode> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Row(
      children: [
        for (final (mode, label) in [
          (ThemeMode.light, l10n.light),
          (ThemeMode.dark, l10n.dark),
          (ThemeMode.system, l10n.themeSystem),
        ]) ...[
          if (mode != ThemeMode.light) const SizedBox(width: 10),
          Expanded(
            child: _ThemeCard(
              mode: mode,
              label: label,
              isSelected: mode == selected,
              onTap: () => onChanged(mode),
            ),
          ),
        ],
      ],
    );
  }
}

class _ThemeCard extends StatelessWidget {
  const _ThemeCard({
    required this.mode,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final ThemeMode mode;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ext = theme.extension<AppColorExtension>()!;
    final scheme = theme.colorScheme;

    return Semantics(
      button: true,
      selected: isSelected,
      inMutuallyExclusiveGroup: true,
      label: label,
      excludeSemantics: true,
      child: Material(
        color: isSelected ? ext.primarySoft : ext.container,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: isSelected ? scheme.primary : Colors.transparent,
            width: 2,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: isSelected ? null : onTap,
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              children: [
                _ThemePreview(mode: mode),
                const SizedBox(height: 8),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: isSelected
                        ? scheme.onSurface
                        : scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A tiny drawing of a page in the theme: background with two text bars.
/// System shows light and dark side by side.
class _ThemePreview extends StatelessWidget {
  const _ThemePreview({required this.mode});

  final ThemeMode mode;

  @override
  Widget build(BuildContext context) {
    Widget bar(Color color, double widthFactor) => FractionallySizedBox(
      widthFactor: widthFactor,
      child: Container(
        height: 6,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(3),
        ),
      ),
    );

    Widget half(Color bg, Color bar1, Color bar2) => Expanded(
      child: Container(
        color: bg,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            bar(bar1, 0.6),
            const SizedBox(height: 6),
            bar(bar2, 0.85),
          ],
        ),
      ),
    );

    final light = half(
      AppColors.background,
      AppColors.accent,
      AppColors.accentSoft,
    );
    final dark = half(
      AppColors.dbackground,
      AppColors.daccent,
      AppColors.daccentSoft,
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: SizedBox(
        height: 44,
        child: Row(
          children: switch (mode) {
            ThemeMode.light => [light],
            ThemeMode.dark => [dark],
            ThemeMode.system => [light, dark],
          },
        ),
      ),
    );
  }
}

/// The lyric text size: a five-step slider and a real lyric line, shown in
/// the chosen lyrics language at the chosen size. The same setting as the
/// A- / A+ buttons on the song page.
class _LyricSizeSetting extends StatelessWidget {
  const _LyricSizeSetting();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final ext = theme.extension<AppColorExtension>()!;
    final sizeProvider = context.watch<LyricsFontSizeProvider>();
    final lyricsLanguage = context
        .watch<LyricsLanguageProvider>()
        .lyricsLanguage;
    const steps = LyricsFontSizeProvider.steps;
    final index = steps
        .indexOf(sizeProvider.fontSize)
        .clamp(0, steps.length - 1);
    final letterStyle = theme.textTheme.titleMedium?.copyWith(
      fontWeight: FontWeight.w700,
      color: theme.colorScheme.onSurfaceVariant,
    );

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.lyricTextSize, style: theme.textTheme.titleMedium),
          const SizedBox(height: 4),
          Row(
            children: [
              ExcludeSemantics(
                child: Text('A', style: letterStyle?.copyWith(fontSize: 15)),
              ),
              Expanded(
                child: Slider(
                  value: index.toDouble(),
                  min: 0,
                  max: (steps.length - 1).toDouble(),
                  divisions: steps.length - 1,
                  semanticFormatterCallback: (v) =>
                      '${l10n.lyricTextSize}: ${v.round() + 1} / ${steps.length}',
                  onChanged: (v) => sizeProvider.setFontSize(steps[v.round()]),
                ),
              ),
              ExcludeSemantics(
                child: Text('A', style: letterStyle?.copyWith(fontSize: 24)),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: ext.container,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              lyricsLanguage == LyricsLanguage.tamil
                  ? l10n.lyricSizePreviewTamil
                  : l10n.lyricSizePreviewEnglish,
              style: theme.textTheme.bodyLarge?.copyWith(
                fontSize: sizeProvider.fontSize,
                height: 1.5,
                color: theme.colorScheme.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
