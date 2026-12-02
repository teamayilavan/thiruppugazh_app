import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../theme/app_theme.dart';

/// The one confirmation dialog of the v2 "Calm" design: a title, a
/// message, Cancel on the left and the action on the right as a filled
/// button named for what it does ("Delete", "Open", "Import", "Exit").
/// [destructive] fills the action red. Resolves to true only when the
/// action is pressed; Cancel, Back or a tap outside give false.
Future<bool> showConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  bool destructive = false,
}) async {
  final l10n = AppLocalizations.of(context)!;
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      final theme = Theme.of(dialogContext);
      return AlertDialog(
        title: Text(title),
        content: Text(message, style: theme.textTheme.bodyLarge),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            key: const ValueKey('confirm_dialog_action'),
            style: destructive
                ? FilledButton.styleFrom(
                    backgroundColor: AppColors.destructiveFill,
                    foregroundColor: Colors.white,
                  )
                : null,
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(confirmLabel),
          ),
        ],
      );
    },
  );
  return confirmed == true;
}
