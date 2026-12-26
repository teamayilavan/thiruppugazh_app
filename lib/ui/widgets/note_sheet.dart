import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../constants/app_constants.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/app_theme.dart';
import '../../utils/app_logger.dart';
import 'confirm_dialog.dart';

/// The song note editor (v2 "Calm"): a sheet naming the song, a field that
/// grows with the text, and one full-width Save. It closes only with the
/// close button or Back, never with a stray tap outside or a swipe, and asks
/// first when something was changed, so a note being written is not lost by
/// accident.
///
/// Save hands the trimmed text to [onSave] (empty means "delete the note").
/// If that throws, the sheet stays open with the text in it and says so.
Future<void> showNoteSheet(
  BuildContext context, {
  required String initialText,
  required Future<void> Function(String text) onSave,
  String? songLabel,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    isDismissible: false,
    enableDrag: false,
    builder: (context) => _NoteSheet(
      initialText: initialText,
      songLabel: songLabel,
      onSave: onSave,
    ),
  );
}

class _NoteSheet extends StatefulWidget {
  const _NoteSheet({
    required this.initialText,
    required this.onSave,
    this.songLabel,
  });

  final String initialText;
  final Future<void> Function(String text) onSave;
  final String? songLabel;

  @override
  State<_NoteSheet> createState() => _NoteSheetState();
}

class _NoteSheetState extends State<_NoteSheet> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initialText,
  );

  bool _changed = false;
  bool _saving = false;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onText);
  }

  void _onText() {
    final changed = _controller.text.trim() != widget.initialText.trim();
    if (changed == _changed && !_failed) return;
    setState(() {
      _changed = changed;
      _failed = false;
    });
  }

  Future<void> _save() async {
    setState(() {
      _saving = true;
      _failed = false;
    });
    try {
      await widget.onSave(_controller.text.trim());
      if (mounted) Navigator.of(context).pop();
    } catch (e, st) {
      AppLogger.error('Saving a note failed', error: e, stackTrace: st);
      if (!mounted) return;
      setState(() {
        _saving = false;
        _failed = true;
      });
    }
  }

  /// Back or the close button with unsaved changes: ask before losing them.
  Future<void> _confirmDiscard() async {
    if (_saving) return;
    final l10n = AppLocalizations.of(context)!;
    final discard = await showConfirmDialog(
      context,
      title: l10n.discardNoteTitle,
      message: l10n.discardNoteMessage,
      confirmLabel: l10n.discardNote,
      destructive: true,
    );
    if (discard && mounted) Navigator.of(context).pop();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final muted = theme.extension<AppColorExtension>()!.textMuted;

    final sheet = Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 8, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(8, 8, 0, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Semantics(
                            header: true,
                            child: Text(
                              l10n.songNote,
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          if (widget.songLabel != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Text(
                                widget.songLabel!,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: muted,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  IconButton(
                    key: const ValueKey('note_sheet_close'),
                    tooltip: l10n.cancel,
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(0, 16, 8, 16),
                child: TextField(
                  controller: _controller,
                  readOnly: _saving,
                  autofocus: widget.initialText.isEmpty,
                  inputFormatters: [
                    LengthLimitingTextInputFormatter(
                      AppConstants.noteMaxLength,
                    ),
                  ],
                  minLines: 6,
                  maxLines: 12,
                  keyboardType: TextInputType.multiline,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    hintText: l10n.enterThoughts,
                    errorText: _failed ? l10n.noteSaveFailed : null,
                    errorMaxLines: 3,
                    border: const OutlineInputBorder(),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                  ),
                  onPressed: _saving ? null : _save,
                  child: Text(l10n.save),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    return PopScope(
      canPop: !_changed && !_saving,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmDiscard();
      },
      child: sheet,
    );
  }
}
