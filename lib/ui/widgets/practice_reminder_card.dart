import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../providers/practice_reminder_provider.dart';
import '../../theme/app_theme.dart';
import 'card_group.dart';

/// The practice reminder's switch and, when on, its time. Shown in Settings
/// under the daily reminder and in the Learn settings sheet.
class PracticeReminderCard extends StatelessWidget {
  const PracticeReminderCard({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final ext = theme.extension<AppColorExtension>()!;
    final reminder = context.watch<PracticeReminderProvider>();
    return CardGroup(
      children: [
        SwitchListTile(
          key: const ValueKey('practice_reminder_switch'),
          secondary: const Icon(Icons.school_outlined),
          title: Text(l10n.practiceReminder),
          subtitle: Text(l10n.practiceReminderHint),
          value: reminder.enabled,
          onChanged: (on) => _toggle(context, reminder, on),
        ),
        if (reminder.enabled)
          ListTile(
            key: const ValueKey('practice_reminder_time'),
            // The size of the icon above, so the titles line up.
            leading: const Opacity(
              opacity: 0,
              child: Icon(Icons.school_outlined),
            ),
            title: Text(l10n.reminderTimeLabel),
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: ext.primarySoft,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                reminder.time.format(context),
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            onTap: () => _pickTime(context, reminder),
          ),
      ],
    );
  }

  /// Turning it on asks for the notification permission; if refused, it
  /// stays off and says why.
  Future<void> _toggle(
    BuildContext context,
    PracticeReminderProvider reminder,
    bool on,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    if (!on) return reminder.disable();
    if (!await reminder.enable()) {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.reminderPermissionDenied)),
      );
    }
  }

  Future<void> _pickTime(
    BuildContext context,
    PracticeReminderProvider reminder,
  ) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: reminder.time,
    );
    if (picked != null) await reminder.setTime(picked);
  }
}
