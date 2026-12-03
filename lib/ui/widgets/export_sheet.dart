import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../services/backup_service.dart';
import 'card_group.dart';

/// How to export, chosen when Export is tapped on More.
enum ExportChoice { saveToFile, sendWithApp }

/// Asks how to export: "Save to a file" (Android's "Save to" screen) or
/// "Send with another app" (the share sheet), then runs that export with
/// the page's [context], so its message shows on the page.
Future<void> showExportSheet(
  BuildContext context, {
  BackupService? service,
}) async {
  final choice = await showModalBottomSheet<ExportChoice>(
    context: context,
    showDragHandle: true,
    builder: (sheetContext) => const ExportChoiceSheet(),
  );
  if (choice == null || !context.mounted) return;
  final backup = service ?? BackupService();
  switch (choice) {
    case ExportChoice.saveToFile:
      await backup.exportToFile(context);
    case ExportChoice.sendWithApp:
      await backup.exportBySharing(context);
  }
}

/// The two export choices, in one card. Pops with the [ExportChoice].
class ExportChoiceSheet extends StatelessWidget {
  const ExportChoiceSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    Widget choice(ExportChoice value, IconData icon, String label) => ListTile(
      key: ValueKey('export_${value.name}'),
      leading: Icon(icon, color: theme.colorScheme.primary),
      title: Text(label),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => Navigator.of(context).pop(value),
    );

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 0, 8, 16),
              child: Semantics(
                header: true,
                child: Text(
                  l10n.exportData,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            CardGroup(
              children: [
                choice(
                  ExportChoice.saveToFile,
                  Icons.save_alt,
                  l10n.exportSaveToFile,
                ),
                choice(
                  ExportChoice.sendWithApp,
                  Icons.share_outlined,
                  l10n.exportSendCopy,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
