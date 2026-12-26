import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';

/// The bar at the foot of the song page and the prayer feed: a few
/// [BarButton]s of equal width.
class BottomActionBar extends StatelessWidget {
  const BottomActionBar({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final ext = Theme.of(context).extension<AppColorExtension>()!;
    return Container(
      decoration: BoxDecoration(
        color: ext.card,
        border: Border(top: BorderSide(color: ext.line!)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 6, 8, 6),
          child: Row(
            children: [for (final child in children) Expanded(child: child)],
          ),
        ),
      ),
    );
  }
}

/// One button of a [BottomActionBar]: an icon above a short label.
/// Selected (a favorite, a saved note) shows a soft green pill behind the
/// icon, like the selected tab in the navigation bar.
class BarButton extends StatelessWidget {
  const BarButton({
    super.key,
    required this.icon,
    required this.label,
    required this.semanticsLabel,
    required this.onPressed,
    this.semanticsHint,
    this.selected = false,
  });

  final Widget icon;
  final String label;
  final String semanticsLabel;
  final String? semanticsHint;
  final VoidCallback? onPressed;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ext = theme.extension<AppColorExtension>()!;
    return Semantics(
      button: true,
      toggled: selected,
      label: semanticsLabel,
      hint: semanticsHint,
      excludeSemantics: true,
      child: Tooltip(
        message: semanticsLabel,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onPressed,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    width: 56,
                    height: 30,
                    decoration: BoxDecoration(
                      color: selected ? ext.primarySoft : Colors.transparent,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    alignment: Alignment.center,
                    child: IconTheme.merge(
                      data: IconThemeData(
                        size: 24,
                        color: selected
                            ? theme.colorScheme.primary
                            : theme.colorScheme.onSurface,
                      ),
                      child: icon,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
