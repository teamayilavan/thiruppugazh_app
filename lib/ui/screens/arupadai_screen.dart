import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../constants/arupadai.dart';
import '../../data/database/database_helper.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/lyrics_language_provider.dart';
import '../../providers/practice_provider.dart';
import '../../theme/app_theme.dart';
import 'temple_songs_screen.dart';

/// One icon per abode -- purely decorative. Icons are the "iconography"
/// half of the collection screen's differentiation rule: with
/// `dynamic_color` active, six hardcoded hues would clash against
/// whatever palette Material You derives from the user's wallpaper, so
/// the six panels are told apart by icon + label + a small ordinal glyph
/// (typography), never by color. Order matches [Arupadai.abodes].
const List<IconData> _abodeIcons = [
  Icons.landscape_outlined, // Thiruparankundram -- hillside shrine
  Icons.waves_outlined, // Thiruchendur -- seashore temple
  Icons.terrain_outlined, // Palani -- hill temple
  Icons.temple_hindu_outlined, // Swamimalai -- hill of the divine teacher
  Icons.forest_outlined, // Thiruthani -- hill temple
  Icons.park_outlined, // Pazhamudircholai -- forest grove
];

/// Traditional-order ordinal glyphs (Tamil numerals), one per abode. This
/// is the "typography" half of the differentiation rule above -- a small
/// distinct glyph per panel, independent of color.
const List<String> _abodeOrdinals = ['௧', '௨', '௩', '௪', '௫', '௬'];

/// Collection screen for the six Arupadai Veedu abodes (T2.4): one panel
/// per abode with a determinate progress ring showing completed songs out
/// of [ArupadaiAbode.songCount]. Tapping a panel opens [TempleSongsScreen]
/// for that abode. Reached from the Library tab -- see
/// `highlights_notes_screen.dart` -- this is never a bottom-navigation
/// tab of its own.
class ArupadaiScreen extends StatefulWidget {
  const ArupadaiScreen({super.key, this.loadProgress});

  /// Injected only by tests (to count and control loads without a real
  /// database); production leaves this null and uses
  /// `DatabaseHelper.getArupadaiProgress()`.
  final Future<Map<String, int>> Function()? loadProgress;

  @override
  State<ArupadaiScreen> createState() => _ArupadaiScreenState();
}

class _ArupadaiScreenState extends State<ArupadaiScreen> {
  late Future<Map<String, int>> _progressFuture;

  /// The [PracticeProvider.completedCount] the current [_progressFuture]
  /// was loaded for; null before the first load.
  int? _loadedForCompletedCount;

  /// This route stays mounted underneath the abode's song list and the
  /// song itself, so a devotee who taps a panel, finishes a song, and
  /// comes back returns to this same State -- a one-shot `initState` load
  /// would show a stale ring. Depends on [PracticeProvider] and reloads
  /// whenever its completed-song count actually changes, ignoring the
  /// provider's other notifications.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final completedCount = Provider.of<PracticeProvider>(
      context,
    ).completedCount;
    if (completedCount == _loadedForCompletedCount) return;
    _loadedForCompletedCount = completedCount;
    _progressFuture = _loadProgress();
  }

  Future<Map<String, int>> _loadProgress() {
    final injected = widget.loadProgress;
    if (injected != null) return injected();
    return DatabaseHelper().getArupadaiProgress();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.arupadaiVeedu)),
      body: FutureBuilder<Map<String, int>>(
        future: _progressFuture,
        builder: (context, snapshot) {
          // Spinner only for the very first load: a reload keeps the previous
          // rings (FutureBuilder retains the data) until the fresh counts land,
          // so the grid never flashes.
          if (snapshot.connectionState == ConnectionState.waiting &&
              !snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Text('${l10n.anErrorOccurred}: ${snapshot.error}'),
            );
          }
          return ArupadaiPanelGrid(progress: snapshot.data ?? const {});
        },
      ),
    );
  }
}

/// The six-panel grid, factored out of [ArupadaiScreen] so it can be
/// rendered directly in widget tests with an injected progress map,
/// without needing a real database.
class ArupadaiPanelGrid extends StatelessWidget {
  const ArupadaiPanelGrid({super.key, required this.progress});

  /// Completed-song counts keyed by [ArupadaiAbode.tamilName], as returned
  /// by `DatabaseHelper.getArupadaiProgress()`. Missing keys are treated
  /// as 0 completed.
  final Map<String, int> progress;

  @override
  Widget build(BuildContext context) {
    final lyricsLang = Provider.of<LyricsLanguageProvider>(
      context,
    ).lyricsLanguage;

    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        childAspectRatio: 0.85,
      ),
      itemCount: Arupadai.abodes.length,
      itemBuilder: (context, index) {
        final abode = Arupadai.abodes[index];
        final completed = progress[abode.tamilName] ?? 0;
        final displayName = lyricsLang == LyricsLanguage.english
            ? abode.romanizedName
            : abode.tamilName;
        return _ArupadaiPanel(
          abode: abode,
          icon: _abodeIcons[index],
          ordinal: _abodeOrdinals[index],
          displayName: displayName,
          completed: completed,
        );
      },
    );
  }
}

class _ArupadaiPanel extends StatelessWidget {
  const _ArupadaiPanel({
    required this.abode,
    required this.icon,
    required this.ordinal,
    required this.displayName,
    required this.completed,
  });

  final ArupadaiAbode abode;
  final IconData icon;
  final String ordinal;
  final String displayName;
  final int completed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;
    final colors = Theme.of(context).extension<AppColorExtension>();
    final visited = completed > 0;
    final isComplete = completed >= abode.songCount && abode.songCount > 0;
    final progressValue = abode.songCount == 0
        ? 0.0
        : (completed / abode.songCount).clamp(0.0, 1.0);

    final cardColor = colors?.card ?? colorScheme.surfaceContainerHighest;
    final highColor = colors?.textHigh ?? colorScheme.onSurface;
    final mutedColor = colors?.textMuted ?? colorScheme.onSurfaceVariant;

    return Semantics(
      button: true,
      label:
          '$displayName, ${l10n.arupadaiSongsProgress(completed, abode.songCount)}',
      child: Card(
        margin: EdgeInsets.zero,
        color: cardColor.withValues(alpha: visited ? 1.0 : 0.55),
        elevation: visited ? 2 : 0,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => TempleSongsScreen(
                  templeName: abode.tamilName,
                  templeDisplayName: displayName,
                ),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Align(
                  alignment: Alignment.topLeft,
                  child: Text(
                    ordinal,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: mutedColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Expanded(
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        width: 56,
                        height: 56,
                        child: CircularProgressIndicator(
                          value: progressValue,
                          strokeWidth: 4,
                          backgroundColor: mutedColor.withValues(alpha: 0.25),
                          valueColor: AlwaysStoppedAnimation<Color>(
                            isComplete ? colorScheme.primary : highColor,
                          ),
                        ),
                      ),
                      Icon(icon, size: 24, color: highColor),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  displayName,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: highColor,
                    fontWeight: isComplete ? FontWeight.bold : FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$completed / ${abode.songCount}',
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: mutedColor),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
