import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../l10n/app_localizations.dart';
import '../../utils/link_utils.dart';
import 'confirm_dialog.dart';

/// Asks the user to confirm leaving the app for [url], naming the site it
/// goes to -- the same prompt the app shows before any other external link.
Future<bool> confirmOpenLink(BuildContext context, String url) async {
  final host = Uri.tryParse(url)?.host ?? url;
  return confirmOpenSite(context, host);
}

/// Asks the user to confirm leaving the app for the site named [siteName]
/// (a host such as youtube.com, or a site's own name).
Future<bool> confirmOpenSite(BuildContext context, String siteName) {
  final l10n = AppLocalizations.of(context)!;
  return showConfirmDialog(
    context,
    title: l10n.openExternalLink,
    message: l10n.openExternalLinkConfirmation(siteName),
    confirmLabel: l10n.open,
  );
}

/// Opens a user-saved link in the browser or the app that handles it, after
/// the user confirms. The URL is re-validated here as well, so even a row
/// that reached the database some other way can never launch a non-http(s)
/// scheme.
Future<void> openSavedLink(BuildContext context, String url) async {
  final messenger = ScaffoldMessenger.of(context);
  final failure = AppLocalizations.of(context)!.linkCouldNotOpen;

  if (!LinkUtils.isValidUrl(url)) {
    messenger.showSnackBar(SnackBar(content: Text(failure)));
    return;
  }
  if (!await confirmOpenLink(context, url)) return;

  var opened = false;
  try {
    opened = await launchUrl(
      Uri.parse(url),
      mode: LaunchMode.externalApplication,
    );
  } catch (_) {
    opened = false;
  }
  if (!opened) {
    messenger.showSnackBar(SnackBar(content: Text(failure)));
  }
}

/// Asks the user to confirm removing a link. Resolves to true if confirmed.
Future<bool> confirmDeleteLink(BuildContext context) async {
  final l10n = AppLocalizations.of(context)!;
  return showConfirmDialog(
    context,
    title: l10n.deleteLink,
    message: l10n.deleteLinkConfirmation,
    confirmLabel: l10n.delete,
    destructive: true,
  );
}
