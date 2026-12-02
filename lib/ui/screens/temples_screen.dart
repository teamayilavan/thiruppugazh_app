import 'package:flutter/material.dart';
import '../widgets/adaptive_layout.dart';
import 'package:provider/provider.dart';
import '../../data/repositories/song_repository.dart';
import '../../providers/lyrics_language_provider.dart';
import '../../theme/app_theme.dart';
import '../widgets/arupadai_grid.dart';
import '../widgets/card_group.dart';
import '../widgets/error_display_widget.dart';
import 'temple_songs_screen.dart';
import '../../l10n/app_localizations.dart';

class TemplesScreen extends StatefulWidget {
  const TemplesScreen({super.key});

  @override
  State<TemplesScreen> createState() => _TemplesScreenState();
}

class _TemplesScreenState extends State<TemplesScreen> {
  late Future<List<Map<String, dynamic>>> _templesFuture;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _refreshTemples();
  }

  void _refreshTemples() {
    setState(() {
      _templesFuture = Provider.of<SongRepository>(
        context,
        listen: false,
      ).getAllTemples();
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lyricsLang = Provider.of<LyricsLanguageProvider>(
      context,
    ).lyricsLanguage;
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final ext = theme.extension<AppColorExtension>()!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.temples)),
      body: ContentWidth(
        child: FutureBuilder<List<Map<String, dynamic>>>(
          future: _templesFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              return ErrorDisplayWidget(
                errorMessage: AppLocalizations.of(context)!.failedToLoadTemples,
                onRetry: _refreshTemples,
              );
            }

            final temples = snapshot.data ?? [];

            if (temples.isEmpty) {
              return Center(
                child: Text(AppLocalizations.of(context)!.noTemplesFound),
              );
            }

            return Scrollbar(
              controller: _scrollController,
              thumbVisibility: true,
              interactive: true,
              thickness: 10.0,
              radius: const Radius.circular(10.0),
              child: CustomScrollView(
                controller: _scrollController,
                slivers: [
                  SliverToBoxAdapter(child: ArupadaiGrid(temples: temples)),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: SectionLabel(l10n.allTemplesCount(temples.length)),
                    ),
                  ),
                  SliverCardList(
                    itemCount: temples.length,
                    itemBuilder: (context, index) {
                      final temple = temples[index];
                      final name = temple['name'] as String;
                      final englishName = temple['english_name'] as String?;
                      final count = temple['song_count'] as int;

                      final displayName =
                          (lyricsLang == LyricsLanguage.english &&
                              englishName != null)
                          ? englishName
                          : name;

                      return ListTile(
                        shape: cardRowShape(index, temples.length),
                        title: Text(
                          displayName,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: Text(
                          l10n.songCount(count),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: ext.textMuted,
                          ),
                        ),
                        trailing: Icon(
                          Icons.chevron_right,
                          color: ext.textMuted,
                        ),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => TempleSongsScreen(
                                templeName: name,
                                templeDisplayName: displayName,
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
