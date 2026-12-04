import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/repositories/song_repository.dart';
import '../../utils/app_logger.dart';

/// Gives [builder] the ids of the favorite songs, kept current: it reloads
/// whenever the repository changes (a heart tapped on a song page, an
/// import), so a list's small hearts match without reloading the list.
class FavoriteIds extends StatefulWidget {
  const FavoriteIds({super.key, required this.builder});

  final Widget Function(BuildContext context, Set<int> ids) builder;

  @override
  State<FavoriteIds> createState() => _FavoriteIdsState();
}

class _FavoriteIdsState extends State<FavoriteIds> {
  SongRepository? _repo;
  Set<int> _ids = const {};

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final repo = Provider.of<SongRepository>(context, listen: false);
    if (!identical(repo, _repo)) {
      _repo?.removeListener(_load);
      _repo = repo..addListener(_load);
      _load();
    }
  }

  @override
  void dispose() {
    _repo?.removeListener(_load);
    super.dispose();
  }

  Future<void> _load() async {
    final repo = _repo;
    if (repo == null) return;
    try {
      final songs = await repo.getFavoriteSongs();
      if (!mounted) return;
      final ids = {for (final s in songs) s.id};
      if (ids.length != _ids.length || !ids.containsAll(_ids)) {
        setState(() => _ids = ids);
      }
    } catch (e, st) {
      // The heart is a convenience; the list works without it.
      AppLogger.error('Loading favorites failed', error: e, stackTrace: st);
    }
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _ids);
}
