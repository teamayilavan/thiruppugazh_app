import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/repositories/song_repository.dart';
import '../../data/models/category_model.dart';
import '../../data/models/song_model.dart';
import '../../constants/app_constants.dart';
import '../../theme/app_theme.dart';
import '../../utils/app_logger.dart';
import '../../utils/category_name.dart';
import '../../l10n/app_localizations.dart';
import 'card_group.dart';

/// The "Add to categories" sheet on a song page (v2 "Calm").
///
/// The user's own categories are listed in one card with a box on the
/// right; a "New category" row at the end turns into a name field in
/// place, and a name added there joins the list already ticked. Nothing
/// is stored until Save; swiping the sheet away or Back cancels.
/// Favorites is left out: the heart on the song page handles it.
class AddToCategoryDialog extends StatefulWidget {
  final Song song;

  /// The song as the page shows it ("title · temple"), under the heading.
  final String? songLabel;
  final List<int> currentCategoryIds;
  final ValueChanged<List<int>> onCategoryIdsChanged;

  const AddToCategoryDialog({
    super.key,
    required this.song,
    this.songLabel,
    required this.currentCategoryIds,
    required this.onCategoryIdsChanged,
  });

  @override
  State<AddToCategoryDialog> createState() => _AddToCategoryDialogState();
}

class _AddToCategoryDialogState extends State<AddToCategoryDialog> {
  final TextEditingController _newCategoryController = TextEditingController();
  late final Future<List<Category>> _categories;
  late final Set<int> _selectedIds = widget.currentCategoryIds.toSet();
  final List<String> _pendingNames = [];
  bool _adding = false;
  bool _isSaving = false;
  String? _newCategoryError;

  @override
  void initState() {
    super.initState();
    // Loaded once: the sheet rebuilds on every keyboard frame.
    _categories = Provider.of<SongRepository>(
      context,
      listen: false,
    ).getAllCategories();
  }

  @override
  void dispose() {
    _newCategoryController.dispose();
    super.dispose();
  }

  String? _validateCategoryName(
    String name,
    List<String> existingNames,
    AppLocalizations l10n,
  ) {
    if (name.isEmpty) {
      return l10n.pleaseEnterCategoryName;
    }
    if (name.length < AppConstants.categoryMinNameLength) {
      return l10n.categoryMinLength;
    }
    if (name.length > AppConstants.categoryMaxNameLength) {
      return l10n.categoryMaxLength;
    }
    if (!hasValidCategoryNameChars(name)) {
      return l10n.enterValidCategoryName;
    }
    final isDuplicate = existingNames.any(
      (existing) => existing.toLowerCase() == name.toLowerCase(),
    );
    if (isDuplicate) {
      return l10n.categoryExists;
    }
    return null;
  }

  void _addPending(List<Category> own, AppLocalizations l10n) {
    final name = _newCategoryController.text.trim();
    final existingNames = [...own.map((c) => c.name), ..._pendingNames];
    final error = _validateCategoryName(name, existingNames, l10n);
    setState(() {
      if (error != null) {
        _newCategoryError = error;
      } else {
        _pendingNames.add(name);
        _newCategoryController.clear();
        _newCategoryError = null;
        _adding = false;
      }
    });
  }

  Future<void> _save(List<Category> own, AppLocalizations l10n) async {
    final repo = Provider.of<SongRepository>(context, listen: false);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    setState(() => _isSaving = true);

    try {
      for (final cat in own) {
        if (_selectedIds.contains(cat.id)) {
          await repo.addSongToCategory(widget.song.id, cat.id!);
        } else {
          await repo.removeSongFromCategory(widget.song.id, cat.id!);
        }
      }

      final newlyCreatedIds = <int>[];
      for (final name in _pendingNames) {
        final newId = await repo.createCategory(name);
        await repo.addSongToCategory(widget.song.id, newId);
        newlyCreatedIds.add(newId);
      }

      if (!mounted) return;
      widget.onCategoryIdsChanged([..._selectedIds, ...newlyCreatedIds]);
      navigator.pop();
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.categoriesUpdated(widget.song.title))),
      );
    } catch (e, st) {
      AppLogger.error('Updating categories failed', error: e, stackTrace: st);
      if (!mounted) return;
      setState(() => _isSaving = false);
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.errorUpdatingCategories)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final ext = theme.extension<AppColorExtension>()!;

    return FutureBuilder<List<Category>>(
      future: _categories,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const SizedBox(
            height: 160,
            child: Center(child: CircularProgressIndicator()),
          );
        }
        // Favorites (id 1) is the heart's job, not this sheet's.
        final own = snapshot.data!.where((c) => c.id != 1).toList();

        final rows = <Widget>[
          if (own.isEmpty && _pendingNames.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
              child: Text(
                l10n.noCustomCategories,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: ext.textMuted,
                ),
              ),
            ),
          for (final category in own)
            CheckboxListTile(
              controlAffinity: ListTileControlAffinity.trailing,
              title: Text(category.name),
              value: _selectedIds.contains(category.id),
              onChanged: (selected) => setState(() {
                if (selected == true) {
                  _selectedIds.add(category.id!);
                } else {
                  _selectedIds.remove(category.id!);
                }
              }),
            ),
          // A name added here is ticked by definition; unticking drops it.
          for (final name in _pendingNames)
            CheckboxListTile(
              controlAffinity: ListTileControlAffinity.trailing,
              title: Text(name),
              value: true,
              onChanged: (checked) {
                if (checked != true) {
                  setState(() => _pendingNames.remove(name));
                }
              },
            ),
          if (_adding)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
              child: TextField(
                controller: _newCategoryController,
                autofocus: true,
                textInputAction: TextInputAction.done,
                decoration: InputDecoration(
                  labelText: l10n.categoryName,
                  errorText: _newCategoryError,
                  errorMaxLines: 2,
                  isDense: true,
                  border: const OutlineInputBorder(),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.add),
                    tooltip: l10n.create,
                    onPressed: () => _addPending(own, l10n),
                  ),
                ),
                onChanged: (_) {
                  if (_newCategoryError != null) {
                    setState(() => _newCategoryError = null);
                  }
                },
                onSubmitted: (_) => _addPending(own, l10n),
              ),
            )
          else
            ListTile(
              key: const ValueKey('add_category_new'),
              leading: Icon(Icons.add, color: theme.colorScheme.primary),
              title: Text(
                l10n.newCategory,
                style: TextStyle(color: theme.colorScheme.primary),
              ),
              onTap: () => setState(() => _adding = true),
            ),
        ];

        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: SafeArea(
            top: false,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(context).height * 0.85,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 0, 24, 0),
                    child: Semantics(
                      header: true,
                      child: Text(
                        l10n.addToCategories,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  if (widget.songLabel != null)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 4, 24, 0),
                      child: Text(
                        widget.songLabel!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: ext.textMuted,
                        ),
                      ),
                    ),
                  Flexible(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                      child: CardGroup(children: rows),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                      ),
                      onPressed: _isSaving ? null : () => _save(own, l10n),
                      child: _isSaving
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(l10n.save),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
