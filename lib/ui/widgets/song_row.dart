import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/models/song_model.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/lyrics_language_provider.dart';
import '../../theme/app_theme.dart';
import 'adaptive_layout.dart';
import 'card_group.dart';

/// One numbered song in a [SliverCardList], as on Home: a muted number,
/// the title, and the temple (or [subtitle]) below. Titles and temples
/// follow the lyrics language when the song has English text.
class SongRow extends StatelessWidget {
  const SongRow({
    super.key,
    required this.song,
    required this.index,
    required this.count,
    required this.onTap,
    this.subtitle,
    this.isFavorite = false,
  });

  final Song song;

  /// Position in the list (0-based); shown as `index + 1`.
  final int index;

  /// Length of the list, to round the first and last rows.
  final int count;
  final VoidCallback onTap;

  /// Replaces the plain temple line (Search adds the matching lyric line).
  final Widget? subtitle;

  /// Shows the small heart, as on Home (not used in the Favorites list,
  /// where every song is one).
  final bool isFavorite;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ext = theme.extension<AppColorExtension>()!;
    final l10n = AppLocalizations.of(context)!;
    final lyricsLang = context.watch<LyricsLanguageProvider>().lyricsLanguage;
    final useEnglish =
        lyricsLang == LyricsLanguage.english && song.hasEnglishContent;
    final title = useEnglish ? (song.englishTitle ?? song.title) : song.title;
    final place = useEnglish ? (song.englishVenue ?? song.place) : song.place;

    return ListTile(
      shape: cardRowShape(index, count),
      leading: SizedBox(
        width: 36,
        child: Text(
          '${index + 1}',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(color: ext.textMuted),
        ),
      ),
      title: Text(title),
      subtitle:
          subtitle ??
          Text(
            place.isNotEmpty ? place : l10n.tuneNotAvailable,
            style: theme.textTheme.bodySmall?.copyWith(color: ext.textMuted),
          ),
      trailing: isFavorite
          ? Icon(
              Icons.favorite,
              size: 18,
              color: theme.colorScheme.primary,
              semanticLabel: l10n.favorites,
            )
          : null,
      tileColor: paneSelectionColor(context, song.id),
      onTap: onTap,
    );
  }
}
