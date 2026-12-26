import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../l10n/app_localizations.dart';
import '../../theme/app_theme.dart';
import '../widgets/adaptive_layout.dart';
import '../widgets/card_group.dart';
import '../widgets/link_actions.dart';
import '../widgets/mascot_face.dart';

/// One of Team Ayilavan's pages: a fixed https address, the name the
/// "Open link?" dialog shows, and the handle shown on the row.
class ContactLink {
  const ContactLink(this.name, this.handle, this.url, this.icon);

  final String name;
  final String handle;
  final Uri url;
  final IconData icon;
}

/// Contact (More → About): the email, the website and Team Ayilavan's
/// social pages. Every web page opens only after "Open link?" names the
/// site; the email opens the mail app (the owner's exception to the
/// https-only rule) and can be copied.
class ContactScreen extends StatelessWidget {
  const ContactScreen({super.key});

  static const String email = 'teamayilavan@gmail.com';

  static final ContactLink website = ContactLink(
    'ayilavan.org',
    'ayilavan.org',
    Uri.parse('https://ayilavan.org'),
    Icons.language,
  );

  /// Checked on 2 December 2026 against the links on ayilavan.org.
  static final List<ContactLink> social = [
    ContactLink(
      'Threads',
      '@teamayilavan',
      Uri.parse('https://www.threads.com/@teamayilavan'),
      Icons.alternate_email,
    ),
    ContactLink(
      'Instagram',
      '@teamayilavan',
      Uri.parse('https://www.instagram.com/teamayilavan'),
      Icons.photo_camera_outlined,
    ),
    ContactLink(
      'Facebook',
      'அயிலவன்',
      Uri.parse('https://www.facebook.com/profile.php?id=61576495169699'),
      Icons.facebook,
    ),
    ContactLink(
      'YouTube',
      '@teamayilavan',
      Uri.parse('https://www.youtube.com/@teamayilavan'),
      Icons.smart_display_outlined,
    ),
    ContactLink(
      'X',
      '@teamayilavan',
      Uri.parse('https://x.com/teamayilavan'),
      Icons.tag,
    ),
  ];

  Future<void> _open(BuildContext context, ContactLink link) async {
    final messenger = ScaffoldMessenger.of(context);
    final failure = AppLocalizations.of(context)!.linkCouldNotOpen;
    if (!await confirmOpenSite(context, link.name)) return;
    var opened = false;
    try {
      opened = await launchUrl(link.url, mode: LaunchMode.externalApplication);
    } catch (_) {
      opened = false;
    }
    if (!opened) messenger.showSnackBar(SnackBar(content: Text(failure)));
  }

  Future<void> _writeEmail(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final failure = AppLocalizations.of(context)!.couldNotOpenEmail;
    var opened = false;
    try {
      opened = await launchUrl(
        Uri(scheme: 'mailto', path: email),
        mode: LaunchMode.externalApplication,
      );
    } catch (_) {
      opened = false;
    }
    if (!opened) messenger.showSnackBar(SnackBar(content: Text(failure)));
  }

  Future<void> _copyEmail(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final copied = AppLocalizations.of(context)!.emailCopied;
    await Clipboard.setData(const ClipboardData(text: email));
    messenger.showSnackBar(SnackBar(content: Text(copied)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final ext = theme.extension<AppColorExtension>()!;
    final primary = theme.colorScheme.primary;
    final muted = theme.textTheme.bodyMedium?.copyWith(color: ext.textMuted);

    Widget linkRow(ContactLink link, {String? title}) => ListTile(
      key: ValueKey('contact_${link.name}'),
      leading: Icon(link.icon, color: primary),
      title: Text(title ?? link.name),
      subtitle: Text(link.handle, style: muted),
      trailing: const Icon(Icons.open_in_new),
      onTap: () => _open(context, link),
    );

    return Scaffold(
      appBar: AppBar(title: Text(l10n.contact)),
      body: ContentWidth(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            // A friendly wink to start with.
            const Center(
              child: MascotFace(
                Mascot.wink,
                height: 170,
                padding: EdgeInsets.only(bottom: 16),
              ),
            ),
            CardGroup(
              children: [
                ListTile(
                  key: const ValueKey('contact_email'),
                  leading: Icon(Icons.mail_outline, color: primary),
                  title: Text(l10n.emailLabel),
                  subtitle: Text(email, style: muted),
                  trailing: IconButton(
                    tooltip: l10n.copyEmail,
                    icon: const Icon(Icons.copy),
                    onPressed: () => _copyEmail(context),
                  ),
                  onTap: () => _writeEmail(context),
                ),
                linkRow(website, title: l10n.websiteLabel),
              ],
            ),
            SectionLabel(l10n.followUs),
            CardGroup(children: [for (final link in social) linkRow(link)]),

          ],
        ),
      ),
    );
  }
}
