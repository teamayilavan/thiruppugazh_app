import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/models/prayer_model.dart';
import '../../data/models/song_model.dart';
import '../../data/repositories/song_repository.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/learning_provider.dart';
import '../../theme/app_theme.dart';
import '../../utils/app_logger.dart';
import '../../utils/learning_verses.dart';
import 'adaptive_layout.dart';
import 'card_group.dart';

/// Where a prayer comes from: song title, place and number.
String prayerSource(AppLocalizations l10n, Prayer prayer) => [
  prayer.title,
  if (prayer.place.isNotEmpty) prayer.place,
  l10n.prayerSongNumber(prayer.songId),
].join(' · ');

/// One whole prayer: its lines with the asking word marked, the meaning, and
/// ways to its song. Used on the prayer page and in the feed.
class PrayerCard extends StatelessWidget {
  const PrayerCard({super.key, required this.prayer});

  final Prayer prayer;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final ext = theme.extension<AppColorExtension>()!;
    final learning = context.select<LearningProvider, bool>(
      (p) => p.covers(prayer.songId, prayer.firstVerse, prayer.lastVerse),
    );

    return CardGroup(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                prayerSource(l10n, prayer),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: ext.textMuted,
                ),
              ),
              const SizedBox(height: 12),
              for (final line in prayer.lines) _line(theme, ext, line),
              if (prayer.meaning.isNotEmpty) ...[
                const SizedBox(height: 16),
                Text(
                  l10n.meaning,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: ext.textMuted,
                  ),
                ),
                const SizedBox(height: 4),
                Text(prayer.meaning, style: theme.textTheme.bodyMedium),
              ],
              const SizedBox(height: 16),
              Wrap(
                alignment: WrapAlignment.end,
                spacing: 8,
                runSpacing: 4,
                children: [
                  TextButton.icon(
                    onPressed: () => _openSong(context),
                    icon: const Icon(Icons.music_note_outlined),
                    label: Text(l10n.learnOpenSong),
                  ),
                  FilledButton(
                    onPressed: learning ? null : () => _learn(context),
                    child: Text(
                      learning ? l10n.prayerInLearning : l10n.prayerLearn,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// A line of the prayer, with the word that asks picked out.
  Widget _line(ThemeData theme, AppColorExtension ext, String line) {
    final style = theme.textTheme.bodyLarge?.copyWith(height: 1.6);
    final at = line.indexOf(prayer.word);
    if (at < 0 || prayer.word.isEmpty) return Text(line, style: style);
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: line.substring(0, at)),
          TextSpan(
            text: prayer.word,
            style: TextStyle(color: ext.textHigh, fontWeight: FontWeight.bold),
          ),
          TextSpan(text: line.substring(at + prayer.word.length)),
        ],
      ),
      style: style,
    );
  }

  Future<Song?> _song(BuildContext context) async {
    try {
      return await context.read<SongRepository>().getSongById(prayer.songId);
    } catch (e, st) {
      AppLogger.error(
        "Loading a prayer's song failed",
        error: e,
        stackTrace: st,
      );
      return null;
    }
  }

  Future<void> _openSong(BuildContext context) async {
    final song = await _song(context);
    if (song != null && context.mounted) openSong(context, song);
  }

  Future<void> _learn(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final learning = context.read<LearningProvider>();
    void say(String message) =>
        messenger.showSnackBar(SnackBar(content: Text(message)));

    final song = await _song(context);
    if (song == null || !isLearnable(song)) return say(l10n.learnNotReady);
    // Up to the last verse means "to the end", as the learning sheet stores it.
    final last = prayer.lastVerse >= learningVerses(song).length - 1
        ? null
        : prayer.lastVerse;
    try {
      await learning.addVerses(song.id, prayer.firstVerse, last);
    } catch (e, st) {
      AppLogger.error('Learning a prayer failed', error: e, stackTrace: st);
      return say(l10n.learnSaveFailed);
    }
    say(l10n.learnAdded);
  }
}
