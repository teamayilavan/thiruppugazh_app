import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../constants/app_constants.dart';
import '../../data/models/prayer_model.dart';
import '../../data/repositories/song_repository.dart';
import '../../l10n/app_localizations.dart';
import '../../utils/app_logger.dart';
import 'adaptive_layout.dart';
import 'bottom_action_bar.dart';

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

/// A prayer as plain text to send: its lines and meaning, where it comes
/// from, and where to find the song and the app.
String prayerShareText(AppLocalizations l10n, Prayer prayer) => [
  prayer.lines.join('\n'),
  if (prayer.meaning.trim().isNotEmpty) prayer.meaning.trim(),
  prayerSource(l10n, prayer),
  '${l10n.tapToOpenInApp}\n'
      'https://${AppConstants.deepLinkDomain}/song/${prayer.songId}',
  '${l10n.getTheAppHere}\n${AppConstants.playStoreUrl}',
].join('\n\n');

/// What can be done with the prayer on screen: open its song, keep it as a
/// favorite, or share it.
class PrayerActionBar extends StatelessWidget {
  const PrayerActionBar({
    super.key,
    required this.prayer,
    required this.isFavorite,
    required this.onFavorite,
  });

  final Prayer prayer;
  final bool isFavorite;
  final VoidCallback onFavorite;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BottomActionBar(
      children: [
        BarButton(
          key: const ValueKey('prayer_open_song'),
          icon: const Icon(Icons.music_note_outlined),
          label: l10n.learnOpenSong,
          semanticsLabel: l10n.learnOpenSong,
          onPressed: () => _openSong(context),
        ),
        BarButton(
          key: const ValueKey('prayer_favorite'),
          icon: Icon(isFavorite ? Icons.favorite : Icons.favorite_border),
          label: l10n.favorites,
          selected: isFavorite,
          semanticsLabel: isFavorite
              ? l10n.removeFromFavorites
              : l10n.addToFavorites,
          semanticsHint: l10n.tapToToggleFavorite,
          onPressed: onFavorite,
        ),
        BarButton(
          key: const ValueKey('prayer_share'),
          icon: const Icon(Icons.share_outlined),
          label: l10n.share,
          semanticsLabel: l10n.sharePrayer,
          onPressed: () => SharePlus.instance.share(
            ShareParams(
              title: prayerSource(l10n, prayer),
              text: prayerShareText(l10n, prayer),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _openSong(BuildContext context) async {
    try {
      final song = await context.read<SongRepository>().getSongById(
        prayer.songId,
      );
      if (song != null && context.mounted) openSong(context, song);
    } catch (e, st) {
      AppLogger.error(
        "Loading a prayer's song failed",
        error: e,
        stackTrace: st,
      );
    }
  }
}
