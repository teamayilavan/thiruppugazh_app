import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/models/song_model.dart';
import '../../data/repositories/song_repository.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/lyrics_language_provider.dart';
import '../../providers/practice_provider.dart';
import '../../providers/practice_settings_provider.dart';
import '../../services/festival_service.dart';
import '../../theme/app_theme.dart';
import '../screens/song_detail_screen.dart';

/// Today's hymn (இன்றைய பாடல்), pinned for the whole calendar day via
/// [PracticeProvider.resolveTodaysHymnId] -- finishing it does not advance
/// the pick to a new song; only the next local date does. Shown as a
/// clean, tappable row with a quiet completed-today state. Deliberately
/// minimal -- no permanent date line, no daily verse -- see
/// [PracticeStatsSection] for the days-practiced/songs-read numbers, now a
/// separate block below it. The one exception (T8) is a small festival/
/// Tuesday line, but only on the days [FestivalService.festivalFor] says
/// one applies -- see [DailyPracticeCardBody].
///
/// Returns [SizedBox.shrink] whenever the practice layer is off --
/// standing rule 7, checked on every build so toggling Settings takes
/// effect immediately.
class DailyPracticeCard extends StatefulWidget {
  const DailyPracticeCard({super.key});

  @override
  State<DailyPracticeCard> createState() => _DailyPracticeCardState();
}

class _DailyPracticeCardState extends State<DailyPracticeCard> {
  Song? _hymn;
  bool _loading = true;
  bool _requestedLoad = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_requestedLoad) return;
    _requestedLoad = true;
    if (context.read<PracticeSettingsProvider>().enabled) {
      _loadTodaysHymn();
    } else {
      _loading = false;
    }
  }

  Future<void> _loadTodaysHymn() async {
    final repo = Provider.of<SongRepository>(context, listen: false);
    final practice = Provider.of<PracticeProvider>(context, listen: false);

    try {
      final hymnId = await practice.resolveTodaysHymnId();
      if (hymnId == null) {
        if (mounted) setState(() => _loading = false);
        return;
      }
      final hymn = await repo.getSongById(hymnId);

      if (!mounted) return;
      setState(() {
        _hymn = hymn;
        _loading = false;
      });
    } catch (_) {
      // Non-fatal: the card just stays empty for this visit rather than
      // crashing the home screen over a missed daily pick.
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final enabled = context.watch<PracticeSettingsProvider>().enabled;
    if (!enabled) return const SizedBox.shrink();

    if (_loading) {
      return const Padding(
        padding: EdgeInsets.fromLTRB(16, 16, 16, 0),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    final hymn = _hymn;
    if (hymn == null) return const SizedBox.shrink();

    final practice = context.watch<PracticeProvider>();
    final festival = FestivalService.festivalFor(DateTime.now());

    return DailyPracticeCardBody(
      hymn: hymn,
      festival: festival,
      todayComplete: practice.todayComplete,
    );
  }
}

/// The loaded content of [DailyPracticeCard]: today's hymn row plus an
/// optional quiet festival/Tuesday line (T8). Factored out (mirroring
/// `ArupadaiPanelGrid`'s split from `ArupadaiScreen`) purely so widget
/// tests can render it directly with an injected [hymn]/[festival]/
/// [todayComplete] instead of needing the real on-device database that
/// [DailyPracticeCard]'s async load depends on.
class DailyPracticeCardBody extends StatelessWidget {
  const DailyPracticeCardBody({
    super.key,
    required this.hymn,
    required this.festival,
    required this.todayComplete,
  });

  final Song hymn;

  /// The festival/day name to show a quiet line for, or `null` to show
  /// nothing extra -- see [FestivalService.festivalFor]. Never shown as a
  /// permanent date line: on an ordinary day this stays `null` and no
  /// extra widget is added to the tree at all.
  final Festival? festival;

  final bool todayComplete;

  /// Maps a resolved [Festival] to its localized display label. No
  /// per-festival color or icon -- standing rule 9 -- and no fallback
  /// case: every [Festival] value must have a label, so a new enum value
  /// added later without one is a compile error here, not a silent gap.
  static String _festivalLabel(Festival festival, AppLocalizations l10n) {
    switch (festival) {
      case Festival.skandaSashti:
        return l10n.festivalSkandaSashti;
      case Festival.thaiPoosam:
        return l10n.festivalThaiPoosam;
      case Festival.vaikasiVisakam:
        return l10n.festivalVaikasiVisakam;
      case Festival.karthigaiDeepam:
        return l10n.festivalKarthigaiDeepam;
      case Festival.karthigaiNakshatram:
        return l10n.festivalKarthigaiNakshatram;
      case Festival.tuesday:
        return l10n.festivalTuesday;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = Theme.of(context).extension<AppColorExtension>()!;
    final lyricsLanguage = context
        .watch<LyricsLanguageProvider>()
        .lyricsLanguage;

    final useEnglish =
        lyricsLanguage == LyricsLanguage.english && hymn.hasEnglishContent;
    final title = useEnglish ? (hymn.englishTitle ?? hymn.title) : hymn.title;
    final place = useEnglish ? (hymn.englishVenue ?? hymn.place) : hymn.place;
    final currentFestival = festival;

    return Column(
      children: [
        const Divider(height: 1),
        InkWell(
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => SongDetailScreen(song: hymn)),
            );
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16.0,
              vertical: 16.0,
            ),
            child: Row(
              children: [
                Icon(
                  Icons.auto_stories_outlined,
                  color: colors.textHigh,
                  size: 28,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.todaysHymn,
                        style: Theme.of(context).textTheme.labelMedium
                            ?.copyWith(
                              color: colors.textMuted,
                              letterSpacing: 0.5,
                            ),
                      ),
                      if (currentFestival != null)
                        Text(
                          _festivalLabel(currentFestival, l10n),
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: colors.textMuted),
                        ),
                      const SizedBox(height: 4),
                      Text(
                        title,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(
                              color: colors.textHigh,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      if (place.isNotEmpty)
                        Text(
                          place,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: colors.textMuted),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  todayComplete
                      ? Icons.check_circle_outline
                      : Icons.chevron_right,
                  color: todayComplete
                      ? Theme.of(context).colorScheme.primary
                      : colors.textMuted,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
