import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/models/prayer_model.dart';
import '../../data/models/song_model.dart';
import '../../data/repositories/song_repository.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/learning_provider.dart';
import '../../utils/app_logger.dart';
import '../../utils/learning_verses.dart';
import 'adaptive_layout.dart';

/// Where a prayer comes from: song title, place and number.
String prayerSource(AppLocalizations l10n, Prayer prayer) => [
  prayer.title,
  if (prayer.place.isNotEmpty) prayer.place,
  l10n.prayerSongNumber(prayer.songId),
].join(' · ');

/// Where a prayer's song is: place and number, under its title.
String prayerPlace(AppLocalizations l10n, Prayer prayer) => [
  if (prayer.place.isNotEmpty) prayer.place,
  l10n.prayerSongNumber(prayer.songId),
].join(' · ');

/// The two things to do with a prayer: open its song, or learn its verses.
class PrayerActions extends StatelessWidget {
  const PrayerActions({super.key, required this.prayer});

  final Prayer prayer;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final learning = context.select<LearningProvider, bool>(
      (p) => p.covers(prayer.songId, prayer.firstVerse, prayer.lastVerse),
    );
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            key: const ValueKey('prayer_open_song'),
            onPressed: () => _openSong(context),
            icon: const Icon(Icons.music_note_outlined),
            label: Text(l10n.learnOpenSong, textAlign: TextAlign.center),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: FilledButton(
            key: const ValueKey('prayer_learn'),
            onPressed: learning ? null : () => _learn(context),
            child: Text(
              learning ? l10n.prayerInLearning : l10n.prayerLearn,
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ],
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
