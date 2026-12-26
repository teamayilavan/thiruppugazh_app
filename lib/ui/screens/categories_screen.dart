import 'package:flutter/material.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/adaptive_layout.dart';
import 'package:provider/provider.dart';
import '../../data/models/category_model.dart';
import '../../data/repositories/song_repository.dart';
import 'song_list_screen.dart';
import '../widgets/card_group.dart';
import '../widgets/error_display_widget.dart';
import '../widgets/mascot_face.dart';
import '../widgets/raised_tile.dart';
import '../../l10n/app_localizations.dart';
import '../../constants/app_constants.dart';
import '../../utils/app_logger.dart';
import '../../utils/category_name.dart';
import '../../theme/app_theme.dart';

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // The Consumer rebuilds this whenever the repository notifies, giving the
    // FutureBuilder a new future so the list reloads.
    return Consumer<SongRepository>(
      builder: (context, repository, child) {
        return FutureBuilder<List<Category>>(
          future: repository.getAllCategories(),
          builder: (context, snapshot) {
            Widget body;
            var showNewButton = false;
            // Only the first load shows a spinner: a reload keeps the list on
            // screen until the new one arrives, so the page does not flash.
            if (snapshot.connectionState == ConnectionState.waiting &&
                !snapshot.hasData) {
              body = const Center(child: CircularProgressIndicator());
            } else if (snapshot.hasError) {
              body = ErrorDisplayWidget(
                errorMessage: l10n.failedToLoadCategories,
                onRetry: null,
              );
            } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
              body = Center(child: Text(l10n.noCategoriesFound));
            } else {
              final categories = snapshot.data!;
              // Favorites (id 1) is always there; the rest are the user's own.
              final favorites = categories.where((c) => c.id == 1).toList();
              final custom = categories.where((c) => c.id != 1).toList();
              // With no categories of their own, the empty message carries
              // the create button instead.
              showNewButton = custom.isNotEmpty;
              body = Scrollbar(
                child: ListView(
                  // Room at the bottom for the New category button.
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                  children: [
                    if (favorites.isNotEmpty)
                      for (final c in favorites) _buildCategoryTile(context, c),
                    SectionLabel(l10n.customCategories),
                    if (custom.isEmpty)
                      const _NoCategoriesYet()
                    else
                      CardGroup(
                        children: [
                          for (final c in custom)
                            _buildCategoryTile(context, c),
                        ],
                      ),
                  ],
                ),
              );
            }

            return Scaffold(
              appBar: AppBar(title: Text(l10n.categories)),
              body: ContentWidth(child: body),
              floatingActionButton: showNewButton
                  ? IntrinsicWidth(
                      child: RaisedAction(
                        key: const ValueKey('new_category'),
                        label: l10n.newCategory,
                        icon: Icons.add,
                        raised: true,
                        onTap: () => _showCreateCategoryDialog(context),
                      ),
                    )
                  : null,
            );
          },
        );
      },
    );
  }

  /// Favorites on a raised card of its own; the others are rows of one card.
  Widget _buildCategoryTile(BuildContext context, Category category) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final ext = theme.extension<AppColorExtension>()!;
    final isFavorites = category.id == 1;
    void open() => Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => SongListScreen(category: category),
      ),
    );
    final padding = EdgeInsets.fromLTRB(12, 8, isFavorites ? 12 : 0, 8);
    final row = Row(
      children: [
        IconBadge(isFavorites ? Icons.favorite : Icons.folder_open_outlined),
        const SizedBox(width: 16),
        Expanded(
          child: Text(
            isFavorites ? l10n.favorites : category.name,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(width: 8),
        // Read out as "3 songs", in the hint below.
        ExcludeSemantics(
          child: Text(
            category.songCount.toString(),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: ext.textMuted,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        if (isFavorites)
          Padding(
            padding: const EdgeInsets.only(left: 4),
            child: Icon(Icons.chevron_right, color: ext.textMuted),
          )
        else ...[
          const SizedBox(width: 4),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert),
            onSelected: (value) {
              if (value == 'rename') {
                _showRenameCategoryDialog(context, category);
              } else if (value == 'delete') {
                _showDeleteConfirmationDialog(context, category);
              }
            },
            itemBuilder: (BuildContext context) => [
              PopupMenuItem(
                value: 'rename',
                child: Row(
                  children: [
                    Icon(
                      Icons.edit,
                      size: 20,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(width: 8),
                    Text(l10n.rename),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: [
                    const Icon(
                      Icons.delete,
                      size: 20,
                      color: AppColors.destructive,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      l10n.delete,
                      style: const TextStyle(color: AppColors.destructive),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ],
    );
    return Semantics(
      button: true,
      hint: l10n.songCount(category.songCount),
      child: isFavorites
          ? RaisedTile(raised: true, padding: padding, onTap: open, child: row)
          : InkWell(
              onTap: open,
              child: Padding(padding: padding, child: row),
            ),
    );
  }

  static void _showCreateCategoryDialog(BuildContext context) {
    final TextEditingController controller = TextEditingController();
    final formKey = GlobalKey<FormState>();
    final l10n = AppLocalizations.of(context)!;

    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        bool isCreating = false;
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Text(l10n.createNewCategory),
              content: Form(
                key: formKey,
                child: TextFormField(
                  controller: controller,
                  autofocus: true,
                  decoration: InputDecoration(
                    labelText: l10n.categoryName,
                    errorMaxLines: 2,
                    border: const OutlineInputBorder(),
                  ),
                  validator: (value) {
                    // Validation
                    if (value == null || value.trim().isEmpty) {
                      return l10n.pleaseEnterCategoryName;
                    }

                    final trimmed = value.trim();

                    // Minimum length: 2 characters
                    if (trimmed.length < AppConstants.categoryMinNameLength) {
                      return l10n.categoryMinLength;
                    }

                    // Maximum length: 50 characters
                    if (trimmed.length > AppConstants.categoryMaxNameLength) {
                      return l10n.categoryMaxLength;
                    }

                    // Needs at least one letter or digit (any script, so
                    // Tamil names are fine).
                    if (!hasValidCategoryNameChars(trimmed)) {
                      return l10n.enterValidCategoryName;
                    }

                    return null;
                  },
                ),
              ),
              actions: [
                TextButton(
                  onPressed: isCreating
                      ? null
                      : () => Navigator.of(dialogContext).pop(),
                  child: Text(l10n.cancel),
                ),
                FilledButton(
                  onPressed: isCreating
                      ? null
                      : () async {
                          if (formKey.currentState!.validate()) {
                            final repo = Provider.of<SongRepository>(
                              context,
                              listen: false,
                            );
                            final categoryName = controller.text.trim();

                            setState(() {
                              isCreating = true;
                            });

                            // Check for duplicate category names
                            try {
                              final categories = await repo.getAllCategories();
                              final isDuplicate = categories.any(
                                (cat) =>
                                    cat.name.toLowerCase() ==
                                    categoryName.toLowerCase(),
                              );

                              if (isDuplicate) {
                                setState(() {
                                  isCreating = false;
                                });
                                if (dialogContext.mounted) {
                                  ScaffoldMessenger.of(
                                    dialogContext,
                                  ).showSnackBar(
                                    SnackBar(
                                      content: Text(l10n.categoryExists),
                                    ),
                                  );
                                }
                                return;
                              }

                              await repo.createCategory(categoryName);

                              // Pop the dialog
                              if (dialogContext.mounted) {
                                Navigator.of(dialogContext).pop();
                              }
                            } catch (e, st) {
                              AppLogger.error(
                                'Creating category failed',
                                error: e,
                                stackTrace: st,
                              );
                              setState(() {
                                isCreating = false;
                              });
                              if (dialogContext.mounted) {
                                ScaffoldMessenger.of(
                                  dialogContext,
                                ).showSnackBar(
                                  SnackBar(
                                    content: Text(l10n.errorCreatingCategory),
                                  ),
                                );
                              }
                            }
                          }
                        },
                  child: isCreating
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(l10n.create),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showRenameCategoryDialog(BuildContext context, Category category) {
    final TextEditingController controller = TextEditingController(
      text: category.name,
    );
    final formKey = GlobalKey<FormState>();
    final l10n = AppLocalizations.of(context)!;

    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        bool isSaving = false;
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Text(l10n.renameCategory),
              content: Form(
                key: formKey,
                child: TextFormField(
                  controller: controller,
                  autofocus: true,
                  decoration: InputDecoration(
                    labelText: l10n.categoryName,
                    errorMaxLines: 2,
                    border: const OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return l10n.pleaseEnterCategoryName;
                    }
                    final trimmed = value.trim();
                    if (trimmed.length < AppConstants.categoryMinNameLength) {
                      return l10n.categoryMinLength;
                    }
                    if (trimmed.length > AppConstants.categoryMaxNameLength) {
                      return l10n.categoryMaxLength;
                    }
                    if (!hasValidCategoryNameChars(trimmed)) {
                      return l10n.enterValidCategoryName;
                    }
                    return null;
                  },
                ),
              ),
              actions: [
                TextButton(
                  onPressed: isSaving
                      ? null
                      : () => Navigator.of(dialogContext).pop(),
                  child: Text(l10n.cancel),
                ),
                FilledButton(
                  onPressed: isSaving
                      ? null
                      : () async {
                          if (formKey.currentState!.validate()) {
                            final repo = Provider.of<SongRepository>(
                              context,
                              listen: false,
                            );
                            final newName = controller.text.trim();

                            if (newName == category.name) {
                              Navigator.of(dialogContext).pop();
                              return;
                            }

                            setState(() {
                              isSaving = true;
                            });

                            try {
                              // Check for duplicates
                              final categories = await repo.getAllCategories();
                              final isDuplicate = categories.any(
                                (cat) =>
                                    cat.id != category.id &&
                                    cat.name.toLowerCase() ==
                                        newName.toLowerCase(),
                              );

                              if (isDuplicate) {
                                setState(() {
                                  isSaving = false;
                                });
                                if (dialogContext.mounted) {
                                  ScaffoldMessenger.of(
                                    dialogContext,
                                  ).showSnackBar(
                                    SnackBar(
                                      content: Text(l10n.categoryExists),
                                    ),
                                  );
                                }
                                return;
                              }

                              await repo.updateCategory(category.id!, newName);

                              if (dialogContext.mounted) {
                                Navigator.of(dialogContext).pop();
                              }
                            } catch (e, st) {
                              AppLogger.error(
                                'Renaming category failed',
                                error: e,
                                stackTrace: st,
                              );
                              setState(() {
                                isSaving = false;
                              });
                              if (dialogContext.mounted) {
                                ScaffoldMessenger.of(
                                  dialogContext,
                                ).showSnackBar(
                                  SnackBar(
                                    content: Text(l10n.errorUpdatingCategory),
                                  ),
                                );
                              }
                            }
                          }
                        },
                  child: isSaving
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(l10n.save),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _showDeleteConfirmationDialog(
    BuildContext context,
    Category category,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final repo = Provider.of<SongRepository>(context, listen: false);
    final confirmed = await showConfirmDialog(
      context,
      title: l10n.deleteCategoryTitle,
      message: l10n.deleteCategoryConfirmation(category.name),
      confirmLabel: l10n.delete,
      destructive: true,
    );
    if (confirmed) await repo.deleteCategory(category.id!);
  }
}

/// Shown under "Your categories" before the user has made one: what a
/// category is for, and a button to create the first.
class _NoCategoriesYet extends StatelessWidget {
  const _NoCategoriesYet();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final ext = theme.extension<AppColorExtension>()!;
    return CardGroup(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
          child: Column(
            children: [
              MascotFace(
                Mascot.reading,
                height: 170,
                fallback: Icon(
                  Icons.create_new_folder_outlined,
                  size: 40,
                  color: theme.colorScheme.primary,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                l10n.noCustomCategories,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                l10n.noCustomCategoriesHint,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: ext.textMuted,
                ),
              ),
              const SizedBox(height: 16),
              RaisedAction(
                label: l10n.createCategory,
                icon: Icons.add,
                onTap: () =>
                    CategoriesScreen._showCreateCategoryDialog(context),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
