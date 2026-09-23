import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/database/database_helper.dart';
import '../../providers/lyrics_language_provider.dart';
import '../../providers/practice_settings_provider.dart';
import '../../theme/app_theme.dart';
import 'temple_songs_screen.dart';
import '../../l10n/app_localizations.dart';

class TemplesScreen extends StatefulWidget {
  const TemplesScreen({super.key});

  @override
  State<TemplesScreen> createState() => _TemplesScreenState();
}

class _TemplesScreenState extends State<TemplesScreen> {
  late Future<
    ({List<Map<String, dynamic>> temples, Map<String, int> completedByTemple})
  >
  _templesFuture;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _refreshTemples();
  }

  void _refreshTemples() {
    setState(() {
      _templesFuture = _loadTemples();
    });
  }

  // Batched: one getAllTemples() + one getCompletedCountByTemple() call for
  // the whole screen, not one progress query per row (standing rule for
  // this task).
  Future<
    ({List<Map<String, dynamic>> temples, Map<String, int> completedByTemple})
  >
  _loadTemples() async {
    final db = DatabaseHelper();
    final results = await Future.wait([
      db.getAllTemples(),
      db.getCompletedCountByTemple(),
    ]);
    return (
      temples: results[0] as List<Map<String, dynamic>>,
      completedByTemple: results[1] as Map<String, int>,
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final progressEnabled = Provider.of<PracticeSettingsProvider>(
      context,
    ).enabled;

    return Scaffold(
      appBar: AppBar(title: Text(AppLocalizations.of(context)!.temples)),
      body:
          FutureBuilder<
            ({
              List<Map<String, dynamic>> temples,
              Map<String, int> completedByTemple,
            })
          >(
            future: _templesFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              if (snapshot.hasError) {
                return Center(
                  child: Text(
                    '${AppLocalizations.of(context)!.anErrorOccurred}: ${snapshot.error}',
                  ),
                );
              }

              final temples = snapshot.data?.temples ?? [];
              final completedByTemple =
                  snapshot.data?.completedByTemple ?? const {};

              if (temples.isEmpty) {
                return Center(
                  child: Text(AppLocalizations.of(context)!.noTemplesFound),
                );
              }

              return TemplesListView(
                temples: temples,
                completedByTemple: completedByTemple,
                progressEnabled: progressEnabled,
                scrollController: _scrollController,
              );
            },
          ),
    );
  }
}

/// The temple list, factored out of [TemplesScreen] so it can be rendered
/// directly in widget tests with injected temple rows and a progress map,
/// without needing a real database -- same reasoning as
/// `ArupadaiPanelGrid` in `arupadai_screen.dart` (Task 4).
class TemplesListView extends StatelessWidget {
  const TemplesListView({
    super.key,
    required this.temples,
    required this.completedByTemple,
    required this.progressEnabled,
    required this.scrollController,
  });

  /// Rows from `DatabaseHelper.getAllTemples()`: each has `name` (Tamil,
  /// also the join key into [completedByTemple]), optional `english_name`,
  /// and `song_count` (the temple's total song count).
  final List<Map<String, dynamic>> temples;

  /// Completed-song counts keyed by `songs.place` (Tamil temple name), as
  /// returned by `DatabaseHelper.getCompletedCountByTemple()`. Missing keys
  /// are treated as 0 completed. Fetched once for the whole list.
  final Map<String, int> completedByTemple;

  /// Master opt-out (standing rule 7, [PracticeSettingsProvider.enabled]).
  /// When false, rows fall back to the original plain-count display with
  /// no progress subtitle or bar.
  final bool progressEnabled;

  final ScrollController scrollController;

  @override
  Widget build(BuildContext context) {
    final lyricsLang = Provider.of<LyricsLanguageProvider>(
      context,
    ).lyricsLanguage;

    return Scrollbar(
      controller: scrollController,
      thumbVisibility: true,
      interactive: true,
      thickness: 10.0,
      radius: const Radius.circular(10.0),
      child: ListView.separated(
        controller: scrollController,
        itemCount: temples.length,
        separatorBuilder: (context, index) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          final temple = temples[index];
          final name = temple['name'] as String;
          final englishName = temple['english_name'] as String?;
          final total = temple['song_count'] as int;
          final completed = completedByTemple[name] ?? 0;

          final displayName =
              (lyricsLang == LyricsLanguage.english && englishName != null)
              ? englishName
              : name;

          return _TempleTile(
            ordinal: index + 1,
            displayName: displayName,
            templeName: name,
            total: total,
            completed: completed,
            progressEnabled: progressEnabled,
          );
        },
      ),
    );
  }
}

class _TempleTile extends StatelessWidget {
  const _TempleTile({
    required this.ordinal,
    required this.displayName,
    required this.templeName,
    required this.total,
    required this.completed,
    required this.progressEnabled,
  });

  final int ordinal;
  final String displayName;
  final String templeName;
  final int total;
  final int completed;
  final bool progressEnabled;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;
    final colors = Theme.of(context).extension<AppColorExtension>();
    final highColor = colors?.textHigh ?? colorScheme.onSurface;
    final mutedColor = colors?.textMuted ?? colorScheme.onSurfaceVariant;
    final isComplete = total > 0 && completed >= total;
    final progressValue = total == 0
        ? 0.0
        : (completed / total).clamp(0.0, 1.0);

    return ListTile(
      leading: Text('$ordinal', style: Theme.of(context).textTheme.bodyMedium),
      title: Text(displayName),
      trailing: progressEnabled
          ? null
          : Text('$total', style: Theme.of(context).textTheme.bodyMedium),
      subtitle: progressEnabled
          ? Semantics(
              label: l10n.arupadaiSongsProgress(completed, total),
              child: Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '$completed / $total',
                      style: Theme.of(
                        context,
                      ).textTheme.bodySmall?.copyWith(color: mutedColor),
                    ),
                    const SizedBox(height: 4),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: progressValue,
                        minHeight: 4,
                        backgroundColor: mutedColor.withValues(alpha: 0.25),
                        valueColor: AlwaysStoppedAnimation<Color>(
                          isComplete ? colorScheme.primary : highColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
          : null,
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => TempleSongsScreen(
              templeName: templeName,
              templeDisplayName: displayName,
            ),
          ),
        );
      },
    );
  }
}
