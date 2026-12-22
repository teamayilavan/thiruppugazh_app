// lib/ui/screens/song_list_screen.dart

import '../widgets/favorite_ids.dart';
import '../widgets/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/models/category_model.dart';
import '../../data/models/song_model.dart';
import '../../data/repositories/song_repository.dart';
import '../../l10n/app_localizations.dart';
import '../widgets/card_group.dart';
import '../widgets/error_display_widget.dart';
import '../widgets/mascot_face.dart';
import '../widgets/song_row.dart';

class SongListScreen extends StatefulWidget {
  final Category category;

  const SongListScreen({super.key, required this.category});

  @override
  State<SongListScreen> createState() => _SongListScreenState();
}

class _SongListScreenState extends State<SongListScreen> {
  late Future<List<Song>> _songsFuture;

  @override
  void initState() {
    super.initState();
    // Fetch songs for the specific category when the screen loads
    _songsFuture = Provider.of<SongRepository>(
      context,
      listen: false,
    ).getSongsByCategoryId(widget.category.id!);
  }

  @override
  Widget build(BuildContext context) {
    // Favorites (id 1) is stored as 'Favorites'; show it in the app's
    // language, as the Categories page does. Other names are the user's own.
    final title = widget.category.id == 1
        ? AppLocalizations.of(context)!.favorites
        : widget.category.name;
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: ContentWidth(
        child: RefreshIndicator(
          onRefresh: () async {
            setState(() {
              _songsFuture = Provider.of<SongRepository>(
                context,
                listen: false,
              ).getSongsByCategoryId(widget.category.id!);
            });
            await _songsFuture;
          },
          child: FutureBuilder<List<Song>>(
            future: _songsFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting &&
                  !snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              } else if (snapshot.hasError) {
                return ErrorDisplayWidget(
                  errorMessage: AppLocalizations.of(context)!.failedToLoadSongs,
                  onRetry: () {
                    setState(() {
                      _songsFuture = Provider.of<SongRepository>(
                        context,
                        listen: false,
                      ).getSongsByCategoryId(widget.category.id!);
                    });
                  },
                );
              } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return Stack(
                  children: [
                    ListView(), // Enable pull to refresh on empty
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            MascotFace(
                              widget.category.id == 1
                                  ? Mascot.waiting
                                  : Mascot.reading,
                              height: 190,
                              padding: const EdgeInsets.only(bottom: 12),
                            ),
                            Text(
                              AppLocalizations.of(
                                context,
                              )!.noSongsInCategory(title),
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.bodyLarge,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              }

              final songs = snapshot.data!;
              // Every song in Favorites is one, so no hearts there.
              final isFavoritesList = widget.category.id == 1;
              return Scrollbar(
                child: FavoriteIds(
                  builder: (context, favorites) => CustomScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    slivers: [
                      SliverCardList(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                        itemCount: songs.length,
                        itemBuilder: (context, index) => SongRow(
                          song: songs[index],
                          index: index,
                          count: songs.length,
                          isFavorite:
                              !isFavoritesList &&
                              favorites.contains(songs[index].id),
                          onTap: () => openSong(context, songs[index]),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
