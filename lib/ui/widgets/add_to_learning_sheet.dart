import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/models/song_model.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/learning_provider.dart';
import '../../providers/lyrics_language_provider.dart';
import '../../utils/app_logger.dart';
import '../../utils/learning_verses.dart';

/// Which verses of [song] to learn: the whole song, a half, or a range. Adds
/// the song to the learning list, or changes its verses if already there.
/// True if the learner saved a choice.
Future<bool> showLearningSheet(BuildContext context, Song song) async {
  if (!isLearnable(song)) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context)!.learnNotReady)),
    );
    return false;
  }
  final saved = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _LearningSheet(song: song),
  );
  return saved ?? false;
}

enum _Choice { whole, firstHalf, secondHalf, custom }

class _LearningSheet extends StatefulWidget {
  const _LearningSheet({required this.song});

  final Song song;

  @override
  State<_LearningSheet> createState() => _LearningSheetState();
}

class _LearningSheetState extends State<_LearningSheet> {
  late final int _count = learningVerses(widget.song).length;
  late final bool _halves = _count >= 4 && _count.isEven;
  bool _editing = false;
  _Choice _choice = _Choice.whole;
  int _from = 0;
  late int _to = _count - 1;
  bool _saving = false;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    final current = context
        .read<LearningProvider>()
        .entryFor(widget.song.id)
        ?.learning;
    if (current == null) return;
    _editing = true;
    _from = current.firstVerse.clamp(0, _count - 1);
    _to = (current.lastVerse ?? _count - 1).clamp(_from, _count - 1);
    if (_from == 0 && current.lastVerse == null) return;
    final half = _count ~/ 2;
    _choice = _halves && _from == 0 && _to == half - 1
        ? _Choice.firstHalf
        : _halves && _from == half && _to == _count - 1
        ? _Choice.secondHalf
        : _Choice.custom;
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() => _saving = true);
    final half = _count ~/ 2;
    final (first, last) = switch (_choice) {
      _Choice.whole => (0, null),
      _Choice.firstHalf => (0, half - 1),
      _Choice.secondHalf => (half, null),
      _Choice.custom => (_from, _to),
    };
    final navigator = Navigator.of(context);
    final route = ModalRoute.of(context);
    try {
      await context.read<LearningProvider>().setRange(
        widget.song.id,
        first,
        last,
      );
    } catch (e, st) {
      AppLogger.error('Saving the verses failed', error: e, stackTrace: st);
      if (mounted) {
        setState(() {
          _saving = false;
          _failed = true;
        });
      }
      return;
    }
    // The sheet may have been closed meanwhile; popping then would close
    // the page under it.
    if (route?.isCurrent ?? false) navigator.pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final english =
        context.watch<LyricsLanguageProvider>().lyricsLanguage ==
            LyricsLanguage.english &&
        widget.song.hasEnglishContent;
    final title = english
        ? (widget.song.englishTitle ?? widget.song.title)
        : widget.song.title;
    final half = _count ~/ 2;

    Widget option(_Choice choice, String label) => ListTile(
      key: ValueKey('learn_range_${choice.name}'),
      selected: _choice == choice,
      leading: Icon(
        _choice == choice
            ? Icons.radio_button_checked
            : Icons.radio_button_unchecked,
      ),
      title: Text(label),
      onTap: () => setState(() => _choice = choice),
    );

    Widget verse(
      String label,
      int value,
      int min,
      ValueChanged<int> onChanged,
    ) => Expanded(
      child: DropdownButtonFormField<int>(
        // Rebuilt when the choices or the value change.
        key: ValueKey('$label:$min:$value'),
        initialValue: value,
        decoration: InputDecoration(labelText: label),
        items: [
          for (var i = min; i < _count; i++)
            DropdownMenuItem(value: i, child: Text('${i + 1}')),
        ],
        onChanged: (v) {
          if (v != null) setState(() => onChanged(v));
        },
      ),
    );

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.learnByHeart, style: theme.textTheme.titleLarge),
            Text(title, style: theme.textTheme.bodyLarge),
            const SizedBox(height: 8),
            option(_Choice.whole, l10n.learnWholeSong(_count)),
            if (_halves) ...[
              option(_Choice.firstHalf, l10n.learnFirstHalf(1, half)),
              option(
                _Choice.secondHalf,
                l10n.learnSecondHalf(half + 1, _count),
              ),
            ],
            if (_count > 1) option(_Choice.custom, l10n.learnChosenVerses),
            if (_choice == _Choice.custom)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    verse(l10n.learnFrom, _from, 0, (v) {
                      _from = v;
                      if (_to < v) _to = v;
                    }),
                    const SizedBox(width: 12),
                    verse(l10n.learnTo, _to, _from, (v) => _to = v),
                  ],
                ),
              ),
            const SizedBox(height: 16),
            if (_failed)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  l10n.learnSaveFailed,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: theme.colorScheme.error),
                ),
              ),
            FilledButton(
              key: const ValueKey('learn_save'),
              onPressed: _saving ? null : _save,
              child: Text(_editing ? l10n.save : l10n.learnStartLearning),
            ),
          ],
        ),
      ),
    );
  }
}
