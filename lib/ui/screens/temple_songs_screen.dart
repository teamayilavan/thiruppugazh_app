import 'package:flutter/material.dart';
import '../widgets/adaptive_layout.dart';
import 'package:provider/provider.dart';
import '../../data/repositories/song_repository.dart';
import '../../data/models/song_model.dart';
import '../../l10n/app_localizations.dart';
import '../widgets/card_group.dart';
import '../widgets/error_display_widget.dart';
import '../widgets/favorite_ids.dart';
import '../widgets/song_row.dart';

class TempleSongsScreen extends StatefulWidget {
  final String templeName; // Tamil name — used for DB query
  final String? templeDisplayName; // Display name (English or Tamil)

  const TempleSongsScreen({
    super.key,
    required this.templeName,
    this.templeDisplayName,
  });

  @override
  State<TempleSongsScreen> createState() => _TempleSongsScreenState();
}

class _TempleSongsScreenState extends State<TempleSongsScreen> {
  late Future<List<Song>> _songsFuture;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    _songsFuture = Provider.of<SongRepository>(
      context,
      listen: false,
    ).getSongsByTemple(widget.templeName);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.templeDisplayName ?? widget.templeName),
      ),
      body: ContentWidth(
        child: FutureBuilder<List<Song>>(
          future: _songsFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              return ErrorDisplayWidget(
                errorMessage: AppLocalizations.of(context)!.failedToLoadSongs,
                onRetry: () => setState(_load),
              );
            }

            final songs = snapshot.data ?? [];

            if (songs.isEmpty) {
              return Center(
                child: Text(
                  AppLocalizations.of(context)!.noSongsFoundForTemple,
                ),
              );
            }

            return FavoriteIds(
              builder: (context, favorites) => CustomScrollView(
                slivers: [
                  SliverCardList(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    itemCount: songs.length,
                    itemBuilder: (context, index) => SongRow(
                      song: songs[index],
                      index: index,
                      count: songs.length,
                      isFavorite: favorites.contains(songs[index].id),
                      onTap: () => openSong(context, songs[index]),
                    ),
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
