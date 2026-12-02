import 'package:flutter/material.dart';
import '../widgets/adaptive_layout.dart';
import 'package:provider/provider.dart';
import '../widgets/card_group.dart';
import '../widgets/empty_hint.dart';
import '../widgets/library_filter.dart';
import '../../data/repositories/song_repository.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/app_theme.dart';
import '../widgets/link_actions.dart';
import '../widgets/pill_toggle.dart';

class HighlightsNotesScreen extends StatefulWidget {
  const HighlightsNotesScreen({super.key});

  @override
  State<HighlightsNotesScreen> createState() => _HighlightsNotesScreenState();
}

/// Highlights, Notes and Links, switched with the v2 pill switch (the
/// selected one is clearly raised). Swiping between them still works.
class _HighlightsNotesScreenState extends State<HighlightsNotesScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 3, vsync: this);
    _tabs.addListener(_onTabChanged);
  }

  void _onTabChanged() {
    // Follow a swipe as soon as it settles on a new page.
    if (!_tabs.indexIsChanging && mounted) setState(() {});
  }

  @override
  void dispose() {
    _tabs.removeListener(_onTabChanged);
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.myLibrary),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(64),
          child: ContentWidth(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: PillToggle<int>(
                expand: true,
                weighted: true,
                options: [
                  PillOption(0, l10n.highlights),
                  PillOption(1, l10n.notes),
                  PillOption(2, l10n.links),
                ],
                selected: _tabs.index,
                onChanged: (i) => setState(() => _tabs.animateTo(i)),
              ),
            ),
          ),
        ),
      ),
      body: ContentWidth(
        child: TabBarView(
          controller: _tabs,
          children: const [HighlightsList(), NotesList(), LinksList()],
        ),
      ),
    );
  }
}

/// A Library list: the rows in one card, scrolling under the filter box.
Widget _libraryCardList({
  required int itemCount,
  required NullableIndexedWidgetBuilder itemBuilder,
}) {
  return CustomScrollView(
    slivers: [
      SliverCardList(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        itemCount: itemCount,
        itemBuilder: itemBuilder,
      ),
    ],
  );
}

/// The song title of a Library row.
Widget _rowTitle(String text) =>
    Text(text, style: const TextStyle(fontWeight: FontWeight.w600));

/// The muted second line of a Library row.
Widget _rowSubtitle(BuildContext context, String text, {bool muted = true}) {
  final theme = Theme.of(context);
  return Padding(
    padding: const EdgeInsets.only(top: 4.0),
    child: Text(
      text,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: theme.textTheme.bodyMedium?.copyWith(
        color: muted
            ? theme.extension<AppColorExtension>()!.textMuted
            : theme.colorScheme.onSurface,
      ),
    ),
  );
}

class HighlightsList extends StatefulWidget {
  const HighlightsList({super.key});

  @override
  State<HighlightsList> createState() => _HighlightsListState();
}

class _HighlightsListState extends State<HighlightsList> {
  late Future<List<Map<String, dynamic>>> _future;
  String _filter = '';

  late final SongRepository _repo;

  @override
  void initState() {
    super.initState();
    _repo = Provider.of<SongRepository>(context, listen: false);
    // Reload when anything changes (notes added elsewhere, a restore).
    _repo.addListener(_refresh);
    _load();
  }

  @override
  void dispose() {
    _repo.removeListener(_refresh);
    super.dispose();
  }

  void _load() {
    _future = Provider.of<SongRepository>(
      context,
      listen: false,
    ).getHighlightsWithSongs();
  }

  void _refresh() {
    if (!mounted) return;
    setState(_load);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text(l10n.anErrorOccurred));
        }
        final allRows = snapshot.data ?? [];
        final rows = filterLibraryRows(allRows, _filter, [
          'song_title',
          'text_content',
        ]);
        if (allRows.isEmpty) {
          return EmptyHint(
            icon: Icons.highlight,
            title: l10n.noHighlightsFound,
            hint: l10n.highlightsHint,
          );
        }

        // Group rows by song_id
        final Map<int, List<Map<String, dynamic>>> grouped = {};
        for (final row in rows) {
          final songId = row['song_id'] as int;
          grouped.putIfAbsent(songId, () => []).add(row);
        }
        final songIds = grouped.keys.toList();

        final list = _libraryCardList(
          itemCount: songIds.length,
          itemBuilder: (context, index) {
            final songId = songIds[index];
            final songRows = grouped[songId]!;
            final songTitle = songRows.first['song_title'] as String;
            final count = songRows.length;

            return ListTile(
              shape: cardRowShape(index, songIds.length),
              tileColor: paneSelectionColor(context, songId),
              title: _rowTitle(songTitle),
              subtitle: _rowSubtitle(
                context,
                '$count ${count == 1 ? l10n.highlight : l10n.highlights}',
              ),
              onTap: () async {
                final repo = Provider.of<SongRepository>(
                  context,
                  listen: false,
                );
                final song = await repo.getSongById(songId);
                if (song != null && context.mounted) {
                  openSong(context, song);
                }
              },
              trailing: const Icon(Icons.chevron_right),
            );
          },
        );
        return libraryListFrame(
          l10n: l10n,
          total: allRows.length,
          nothingMatches: rows.isEmpty,
          onFilter: (value) => setState(() => _filter = value),
          list: list,
        );
      },
    );
  }
}

class NotesList extends StatefulWidget {
  const NotesList({super.key});

  @override
  State<NotesList> createState() => _NotesListState();
}

class _NotesListState extends State<NotesList> {
  late Future<List<Map<String, dynamic>>> _future;
  String _filter = '';

  late final SongRepository _repo;

  @override
  void initState() {
    super.initState();
    _repo = Provider.of<SongRepository>(context, listen: false);
    // Reload when anything changes (notes added elsewhere, a restore).
    _repo.addListener(_refresh);
    _load();
  }

  @override
  void dispose() {
    _repo.removeListener(_refresh);
    super.dispose();
  }

  void _load() {
    _future = Provider.of<SongRepository>(
      context,
      listen: false,
    ).getNotesWithSongs();
  }

  void _refresh() {
    if (!mounted) return;
    setState(_load);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text(l10n.anErrorOccurred));
        }
        final allRows = snapshot.data ?? [];
        final rows = filterLibraryRows(allRows, _filter, [
          'song_title',
          'content',
        ]);
        if (allRows.isEmpty) {
          return EmptyHint(
            icon: Icons.note,
            title: l10n.noNotesFound,
            hint: l10n.notesHint,
          );
        }

        final list = _libraryCardList(
          itemCount: rows.length,
          itemBuilder: (context, index) {
            final row = rows[index];
            final songId = row['song_id'] as int;
            final songTitle = row['song_title'] as String;
            final content = row['content'] as String;

            return ListTile(
              shape: cardRowShape(index, rows.length),
              tileColor: paneSelectionColor(context, songId),
              title: _rowTitle(songTitle),
              subtitle: _rowSubtitle(context, content, muted: false),
              onTap: () async {
                final repo = Provider.of<SongRepository>(
                  context,
                  listen: false,
                );
                final song = await repo.getSongById(songId);
                if (song != null && context.mounted) {
                  openSong(context, song);
                }
              },
              trailing: IconButton(
                tooltip: l10n.deleteNote,
                icon: const Icon(Icons.delete_outline),
                onPressed: () async {
                  final confirm = await showDialog<bool>(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: Text(l10n.deleteNote),
                      content: Text(l10n.deleteNoteConfirmation),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.of(context).pop(false),
                          child: Text(l10n.cancel),
                        ),
                        TextButton(
                          onPressed: () => Navigator.of(context).pop(true),
                          child: Text(
                            l10n.delete,
                            style: const TextStyle(
                              color: AppColors.destructive,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                  if (confirm == true && context.mounted) {
                    final repo = Provider.of<SongRepository>(
                      context,
                      listen: false,
                    );
                    await repo.deleteNote(songId);
                    _refresh();
                  }
                },
              ),
            );
          },
        );
        return libraryListFrame(
          l10n: l10n,
          total: allRows.length,
          nothingMatches: rows.isEmpty,
          onFilter: (value) => setState(() => _filter = value),
          list: list,
        );
      },
    );
  }
}

class LinksList extends StatefulWidget {
  const LinksList({super.key});

  @override
  State<LinksList> createState() => _LinksListState();
}

class _LinksListState extends State<LinksList> {
  late Future<List<Map<String, dynamic>>> _future;
  String _filter = '';

  late final SongRepository _repo;

  @override
  void initState() {
    super.initState();
    _repo = Provider.of<SongRepository>(context, listen: false);
    // Reload when anything changes (notes added elsewhere, a restore).
    _repo.addListener(_refresh);
    _load();
  }

  @override
  void dispose() {
    _repo.removeListener(_refresh);
    super.dispose();
  }

  void _load() {
    _future = Provider.of<SongRepository>(
      context,
      listen: false,
    ).getLinksWithSongs();
  }

  void _refresh() {
    if (!mounted) return;
    setState(_load);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text(l10n.anErrorOccurred));
        }
        final allRows = snapshot.data ?? [];
        final rows = filterLibraryRows(allRows, _filter, [
          'song_title',
          'url',
          'title',
        ]);
        if (allRows.isEmpty) {
          return EmptyHint(
            icon: Icons.link,
            title: l10n.noLinksFound,
            hint: l10n.linksHint,
          );
        }

        final list = _libraryCardList(
          itemCount: rows.length,
          itemBuilder: (context, index) {
            final row = rows[index];
            final songId = row['song_id'] as int;
            final songTitle = row['song_title'] as String;
            final url = row['url'] as String;
            final label = (row['title'] as String?)?.trim();
            final shown = (label != null && label.isNotEmpty)
                ? label
                : (Uri.tryParse(url)?.host.isNotEmpty ?? false)
                ? Uri.parse(url).host
                : url;

            return ListTile(
              shape: cardRowShape(index, rows.length),
              tileColor: paneSelectionColor(context, songId),
              title: _rowTitle(songTitle),
              subtitle: _rowSubtitle(context, shown),
              onTap: () async {
                final repo = Provider.of<SongRepository>(
                  context,
                  listen: false,
                );
                final song = await repo.getSongById(songId);
                if (song != null && context.mounted) {
                  openSong(context, song);
                }
              },
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: l10n.links,
                    icon: const Icon(Icons.open_in_new),
                    onPressed: () => openSavedLink(context, url),
                  ),
                  IconButton(
                    tooltip: l10n.deleteLink,
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () async {
                      if (!await confirmDeleteLink(context)) return;
                      if (!context.mounted) return;
                      await Provider.of<SongRepository>(
                        context,
                        listen: false,
                      ).deleteLink(row['id'] as int);
                      _refresh();
                    },
                  ),
                ],
              ),
            );
          },
        );
        return libraryListFrame(
          l10n: l10n,
          total: allRows.length,
          nothingMatches: rows.isEmpty,
          onFilter: (value) => setState(() => _filter = value),
          list: list,
        );
      },
    );
  }
}
