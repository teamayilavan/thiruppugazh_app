import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../constants/app_constants.dart';
import '../../data/models/link_model.dart';
import '../../data/repositories/song_repository.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/app_theme.dart';
import '../../utils/app_logger.dart';
import '../../utils/link_utils.dart';

/// Shows a bottom sheet to attach a web link to [songId]. Resolves to true
/// if a link was saved. [songLabel] ("title · temple") names the song under
/// the heading.
Future<bool> showAddLinkSheet(
  BuildContext context, {
  required int songId,
  String? songLabel,
}) async {
  final saved = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) => _AddLinkSheet(songId: songId, songLabel: songLabel),
  );
  return saved == true;
}

class _AddLinkSheet extends StatefulWidget {
  const _AddLinkSheet({required this.songId, this.songLabel});

  final int songId;
  final String? songLabel;

  @override
  State<_AddLinkSheet> createState() => _AddLinkSheetState();
}

class _AddLinkSheetState extends State<_AddLinkSheet> {
  final _urlController = TextEditingController();
  final _labelController = TextEditingController();
  String? _error;
  bool _saving = false;

  @override
  void dispose() {
    _urlController.dispose();
    _labelController.dispose();
    super.dispose();
  }

  Future<void> _paste() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text;
    if (text == null || text.trim().isEmpty || !mounted) return;
    final url = LinkUtils.parse(text);
    setState(() {
      _urlController.text = url ?? text.trim();
      _error = null;
      if (url != null && _labelController.text.isEmpty) {
        final suggested = LinkUtils.suggestTitle(text, url);
        if (suggested != null) _labelController.text = suggested;
      }
    });
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context)!;
    final url = LinkUtils.parse(_urlController.text);
    if (url == null) {
      setState(() => _error = l10n.linkInvalid);
      return;
    }

    setState(() => _saving = true);
    final repo = Provider.of<SongRepository>(context, listen: false);
    final label = _labelController.text.trim();
    final bool added;
    try {
      added = await repo.addLinkIfAbsent(
        SongLink(
          songId: widget.songId,
          url: url,
          title: label.isEmpty ? null : label,
          createdAt: DateTime.now(),
        ),
      );
    } catch (e, st) {
      AppLogger.error('Saving a link failed', error: e, stackTrace: st);
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = l10n.linkSaveFailed;
      });
      return;
    }
    if (!mounted) return;
    if (added) {
      Navigator.of(context).pop(true);
    } else {
      setState(() {
        _saving = false;
        _error = l10n.linkAlreadyAdded;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final muted = theme.extension<AppColorExtension>()!.textMuted;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        0,
        16,
        16 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Semantics(
              header: true,
              child: Text(
                l10n.addLink,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          if (widget.songLabel != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 4, 8, 0),
              child: Text(
                widget.songLabel!,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium?.copyWith(color: muted),
              ),
            ),
          const SizedBox(height: 16),
          TextField(
            controller: _urlController,
            inputFormatters: [
              LengthLimitingTextInputFormatter(LinkUtils.maxUrlLength),
            ],
            keyboardType: TextInputType.url,
            autofocus: true,
            onChanged: (_) {
              if (_error != null) setState(() => _error = null);
            },
            decoration: InputDecoration(
              labelText: l10n.linkUrl,
              errorText: _error,
              errorMaxLines: 2,
              border: const OutlineInputBorder(),
              suffixIcon: IconButton(
                tooltip: l10n.pasteLink,
                icon: const Icon(Icons.content_paste),
                onPressed: _paste,
              ),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _labelController,
            inputFormatters: [
              LengthLimitingTextInputFormatter(AppConstants.linkLabelMaxLength),
            ],
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: l10n.linkLabelOptional,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
            ),
            onPressed: _saving ? null : _save,
            child: Text(l10n.addLink),
          ),
        ],
      ),
    );
  }
}
