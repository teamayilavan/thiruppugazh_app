import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../theme/app_theme.dart';

/// Shows the day-3 explanatory sheet (T2.2) and returns the devotee's
/// choice: `true` for "turn on", `false` for "not now" (including a
/// dismiss by tapping outside or the back gesture, treated the same as
/// "not now" -- silence is not consent, but it is also not a second ask).
///
/// This sheet only explains and asks; it never calls the OS permission API
/// itself. The caller is responsible for requesting the OS permission (and
/// only on `true`) and for recording that the ask happened (on either
/// answer) via `PracticeSettingsProvider.setNotifyAsked`.
Future<bool> showNotificationIntroSheet(BuildContext context) async {
  final result = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    builder: (context) => const NotificationIntroSheet(),
  );
  return result ?? false;
}

/// Content of the day-3 notification ask. Plain, one-time, no guilt --
/// states in plain language that the verse is generated on-device and
/// that nothing is sent or received. See the forbidden-copy list in the
/// task brief; nothing here references streaks, waiting, or "you haven't".
class NotificationIntroSheet extends StatelessWidget {
  const NotificationIntroSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = Theme.of(context).extension<AppColorExtension>()!;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.notifications_active_outlined,
              size: 32,
              color: colors.textHigh,
            ),
            const SizedBox(height: 16),
            Text(
              l10n.notificationIntroTitle,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: colors.textHigh,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              l10n.notificationIntroBody,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: colors.textMuted,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(false),
                    child: Text(l10n.notificationIntroNotNow),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: () => Navigator.of(context).pop(true),
                    child: Text(l10n.notificationIntroTurnOn),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
