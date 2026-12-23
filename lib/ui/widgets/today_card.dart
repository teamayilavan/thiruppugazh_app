import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/models/prayer_model.dart';
import '../../data/models/song_model.dart';
import '../../data/repositories/song_repository.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/lyrics_language_provider.dart';
import '../../services/daily_song_service.dart';
import '../../services/prayer_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/app_logger.dart';
import '../screens/prayer_list_screen.dart';
import '../screens/prayers_screen.dart';
import 'adaptive_layout.dart';

/// Today's prayer (இன்றைய வேண்டுதல்) and today's song (இன்றைய பாடல்), as two
/// cards, both picked from today's date, so every installation shows the same
/// ones on the same day. Either card shows without the other if it cannot be
/// read.
class TodayCard extends StatefulWidget {
  const TodayCard({super.key});

  @override
  State<TodayCard> createState() => _TodayCardState();
}

class _TodayCardState extends State<TodayCard> {
  Song? _song;
  Prayer? _prayer;
  bool _loading = true;
  bool _requestedLoad = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_requestedLoad) return;
    _requestedLoad = true;
    _load();
  }

  Future<void> _load() async {
    final repo = Provider.of<SongRepository>(context, listen: false);
    final prayerService = context.read<PrayerService>();
    final now = DateTime.now();

    Future<Song?> song() async {
      final count = await repo.getSongsCount();
      if (count <= 0) return null;
      return repo.getSongByIndex(dailySongIndexForDate(now, count));
    }

    Future<Prayer?> prayer() async {
      final all = await prayerService.prayers();
      if (all.isEmpty) return null;
      return all[dailyPrayerIndexForDate(now, all.length)];
    }

    // A missed pick leaves its row out rather than breaking Home.
    Future<T?> orNothing<T>(Future<T?> pick) =>
        pick.catchError((Object e, StackTrace st) {
          AppLogger.error("A pick for today failed", error: e, stackTrace: st);
          return null;
        });

    final (pickedSong, pickedPrayer) = await (
      orNothing(song()),
      orNothing(prayer()),
    ).wait;
    if (!mounted) return;
    setState(() {
      _song = pickedSong;
      _prayer = pickedPrayer;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Padding(
        padding: EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    final song = _song;
    final prayer = _prayer;
    if (song == null && prayer == null) return const SizedBox.shrink();

    final colors = Theme.of(context).extension<AppColorExtension>()!;

    // Two cards, the prayer above the song, so each reads as its own thing.
    Widget card(Widget row) => Card(
      color: colors.card,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: row,
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (prayer != null) card(_prayerRow(prayer)),
          if (prayer != null && song != null) const SizedBox(height: 12),
          if (song != null) card(_songRow(song)),
        ],
      ),
    );
  }

  Widget _prayerRow(Prayer prayer) {
    final l10n = AppLocalizations.of(context)!;
    // Its first two words, as the prayer list names it: a hint, not the prayer.
    final teaser = '${prayerOpening(prayer)}\u2026';
    return _row(
      key: const ValueKey('home_todays_prayer'),
      // The Prayers card on the Learn tab has the same icon.
      leading: Icon(
        Icons.self_improvement,
        color: Theme.of(context).colorScheme.onSurface,
        size: 26,
      ),
      label: l10n.todaysPrayer,
      semantics: '${l10n.todaysPrayer}. $teaser',
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => PrayersScreen(startAt: prayer.key),
        ),
      ),
      content: [
        Text(
          teaser,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
      ],
    );
  }

  Widget _songRow(Song song) {
    final l10n = AppLocalizations.of(context)!;
    final lyricsLanguage = context
        .watch<LyricsLanguageProvider>()
        .lyricsLanguage;
    final useEnglish =
        lyricsLanguage == LyricsLanguage.english && song.hasEnglishContent;
    final title = useEnglish ? (song.englishTitle ?? song.title) : song.title;
    final place = useEnglish ? (song.englishVenue ?? song.place) : song.place;
    final onCard = Theme.of(context).colorScheme.onSurface;

    return _row(
      key: const ValueKey('home_todays_song'),
      leading: Icon(
        Icons.calendar_today_outlined,
        color: Theme.of(context).colorScheme.onSurface,
        size: 26,
      ),
      label: l10n.todaysSong,
      semantics: '${l10n.todaysSong}. $title. $place',
      hint: l10n.tapToViewTodaysSong,
      onTap: () => openSong(context, song),
      content: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: onCard,
            fontWeight: FontWeight.bold,
          ),
        ),
        if (place.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(
            place,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: onCard),
          ),
        ],
      ],
    );
  }

  /// One tappable row of the card: icon, small label, then [content].
  Widget _row({
    Key? key,
    required Widget leading,
    required String label,
    required String semantics,
    String? hint,
    required VoidCallback onTap,
    required List<Widget> content,
  }) {
    // The card's fill is a mid-tone green in both themes, where only the
    // high-contrast onSurface reads well.
    final onCard = Theme.of(context).colorScheme.onSurface;
    return Semantics(
      button: true,
      label: semantics,
      hint: hint,
      child: InkWell(
        key: key,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              SizedBox(width: 26, child: Center(child: leading)),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: onCard,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    ...content,
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(Icons.chevron_right, color: onCard),
            ],
          ),
        ),
      ),
    );
  }
}
