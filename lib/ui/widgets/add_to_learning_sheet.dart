import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/models/song_model.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/learning_provider.dart';
import '../../providers/lyrics_language_provider.dart';
import '../../utils/app_logger.dart';
import '../../utils/learning_verses.dart';
import '../../services/learning_planner.dart';
import '../screens/learning_session_screen.dart';
import 'practice_sheet.dart';
import 'raised_tile.dart';

/// Which verses of [song] to learn: the whole song, a half, or a range. Adds
/// the song to the learning list, or changes its verses if already there.
/// A new song can be practised straight away. True if the learner saved a
/// choice and stayed.
Future<bool> showLearningSheet(BuildContext context, Song song) async {
  if (!isLearnable(song)) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context)!.learnNotReady)),
    );
    return false;
  }
  final navigator = Navigator.of(context, rootNavigator: true);
  // True for a plain save, or what to practise now.
  final result = await showModalBottomSheet<Object>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _LearningSheet(song: song),
  );
  if (result is PracticeRequest) {
    await openPractice(navigator, result);
    return false;
  }
  return result == true;
}

/// "From verse" and "To verse", kept in order.
class VerseRangeRow extends StatelessWidget {
  const VerseRangeRow({
    super.key,
    required this.count,
    required this.from,
    required this.to,
    required this.onChanged,
  });

  final int count;
  final int from;
  final int to;
  final void Function(int from, int to) onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    Widget verse(
      String label,
      int value,
      int min,
      ValueChanged<int> onPicked,
    ) => Expanded(
      child: DropdownButtonFormField<int>(
        // Rebuilt when the choices or the value change.
        key: ValueKey('$label:$min:$value'),
        initialValue: value,
        decoration: InputDecoration(labelText: label),
        items: [
          for (var i = min; i < count; i++)
            DropdownMenuItem(value: i, child: Text('${i + 1}')),
        ],
        onChanged: (v) {
          if (v != null) onPicked(v);
        },
      ),
    );

    return Row(
      children: [
        verse(l10n.learnFrom, from, 0, (v) => onChanged(v, to < v ? v : to)),
        const SizedBox(width: 12),
        verse(l10n.learnTo, to, from, (v) => onChanged(from, v)),
      ],
    );
  }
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

  Future<void> _save({bool practise = false}) async {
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
    if (!(route?.isCurrent ?? false)) return;
    navigator.pop(
      practise
          ? PracticeRequest(
              songId: widget.song.id,
              first: first,
              last: last ?? _count - 1,
              mode: PracticeMode.verses,
            )
          : true,
    );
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

    Widget option(_Choice choice, String label) => Padding(
      padding: const EdgeInsets.only(top: 10),
      child: RaisedRow(
        key: ValueKey('learn_range_${choice.name}'),
        leading: Icon(
          _choice == choice
              ? Icons.radio_button_checked
              : Icons.radio_button_unchecked,
        ),
        title: label,
        selected: _choice == choice,
        onTap: () => setState(() => _choice = choice),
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
                padding: const EdgeInsets.only(top: 16),
                child: VerseRangeRow(
                  count: _count,
                  from: _from,
                  to: _to,
                  onChanged: (from, to) => setState(() {
                    _from = from;
                    _to = to;
                  }),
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
            if (_editing)
              RaisedAction(
                key: const ValueKey('learn_save'),
                label: l10n.save,
                onTap: _saving ? null : _save,
              )
            else ...[
              RaisedAction(
                key: const ValueKey('learn_practise_now'),
                label: l10n.learnPractiseNow,
                onTap: _saving ? null : () => _save(practise: true),
              ),
              const SizedBox(height: 12),
              RaisedAction(
                key: const ValueKey('learn_save'),
                label: l10n.learnAddForLater,
                primary: false,
                onTap: _saving ? null : _save,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
