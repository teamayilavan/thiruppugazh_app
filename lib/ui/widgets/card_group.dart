import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';

/// The v2 "Calm" list container: a card with a soft outline holding rows,
/// separated by soft lines. For short lists (settings, categories); long
/// lists use [SliverCardList].
class CardGroup extends StatelessWidget {
  const CardGroup({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final ext = Theme.of(context).extension<AppColorExtension>()!;
    return Material(
      color: ext.card,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: ext.line!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) Divider(height: 1, thickness: 1, color: ext.line),
            children[i],
          ],
        ],
      ),
    );
  }
}

/// A long list in one card, built lazily: the sliver form of [CardGroup],
/// as Home's "All songs" list. Rows are separated by soft, inset lines.
class SliverCardList extends StatelessWidget {
  const SliverCardList({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    this.padding = const EdgeInsets.fromLTRB(16, 0, 16, 24),
  });

  final int itemCount;
  final NullableIndexedWidgetBuilder itemBuilder;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final ext = Theme.of(context).extension<AppColorExtension>()!;
    return SliverPadding(
      padding: padding,
      sliver: DecoratedSliver(
        decoration: BoxDecoration(
          color: ext.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: ext.line!),
        ),
        sliver: SliverList.separated(
          itemCount: itemCount,
          itemBuilder: itemBuilder,
          separatorBuilder: (context, index) => Divider(
            height: 1,
            thickness: 1,
            indent: 16,
            endIndent: 16,
            color: ext.line,
          ),
        ),
      ),
    );
  }
}

/// A small heading above a [CardGroup] or [SliverCardList].
class SectionLabel extends StatelessWidget {
  const SectionLabel(
    this.text, {
    super.key,
    this.padding = const EdgeInsets.fromLTRB(4, 20, 4, 8),
  });

  final String text;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ext = theme.extension<AppColorExtension>()!;
    return Padding(
      padding: padding,
      child: Semantics(
        header: true,
        child: Text(
          text,
          style: theme.textTheme.titleSmall?.copyWith(
            color: ext.textMuted,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

/// Rounds a row's ink to the card's corners when it is the first or last
/// row of a [SliverCardList] (the sliver card does not clip its rows).
ShapeBorder? cardRowShape(int index, int count) {
  const r = Radius.circular(16);
  final first = index == 0;
  final last = index == count - 1;
  if (!first && !last) return null;
  return RoundedRectangleBorder(
    borderRadius: BorderRadius.vertical(
      top: first ? r : Radius.zero,
      bottom: last ? r : Radius.zero,
    ),
  );
}
