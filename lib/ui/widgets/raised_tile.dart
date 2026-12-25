import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';

/// A button that stands up from the page on a thicker lower edge, and goes
/// down when pressed. A null [onTap] keeps its look but takes no taps.
class RaisedTile extends StatefulWidget {
  const RaisedTile({
    super.key,
    required this.child,
    required this.onTap,
    this.color,
    this.borderColor,
    this.edgeColor,
    this.padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
  });

  /// How far it stands up.
  static const double depth = 4;

  final Widget child;
  final VoidCallback? onTap;

  /// Defaults to the card colour, its line and its edge.
  final Color? color;
  final Color? borderColor;
  final Color? edgeColor;
  final EdgeInsetsGeometry padding;

  @override
  State<RaisedTile> createState() => _RaisedTileState();
}

class _RaisedTileState extends State<RaisedTile> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final ext = Theme.of(context).extension<AppColorExtension>()!;
    final radius = BorderRadius.circular(16);
    final down = _down && widget.onTap != null;
    // Margin and padding always add up to [depth], so nothing around moves.
    return AnimatedContainer(
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 70),
      margin: EdgeInsets.only(top: down ? RaisedTile.depth : 0),
      padding: EdgeInsets.only(bottom: down ? 0 : RaisedTile.depth),
      decoration: BoxDecoration(
        color: widget.edgeColor ?? ext.edge,
        borderRadius: radius,
      ),
      child: Material(
        color: widget.color ?? ext.card,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: widget.borderColor ?? ext.edge!, width: 1.5),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: widget.onTap,
          onHighlightChanged: (value) {
            if (mounted) setState(() => _down = value);
          },
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(padding: widget.padding, child: widget.child),
          ),
        ),
      ),
    );
  }
}

/// The page's main action (or, when not [primary], the lesser one beside
/// it), across the full width. Greyed out while [onTap] is null.
class RaisedAction extends StatelessWidget {
  const RaisedAction({
    super.key,
    required this.label,
    required this.onTap,
    this.primary = true,
    this.compact = false,
    this.color,
    this.onColor,
  });

  final String label;
  final VoidCallback? onTap;
  final bool primary;

  /// Smaller, for several in a [RaisedActionRow].
  final bool compact;

  /// Replace the accent, for the action on a coloured panel.
  final Color? color;
  final Color? onColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ext = theme.extension<AppColorExtension>()!;
    final enabled = onTap != null;
    final fill = !enabled
        ? ext.container
        : primary
        ? color ?? theme.colorScheme.primary
        : ext.card;
    final text = !enabled
        ? ext.textMuted
        : primary
        ? onColor ?? theme.colorScheme.onPrimary
        : ext.textHigh;
    final edge = !enabled
        ? ext.line
        : !primary
        ? ext.edge
        : color == null
        ? ext.primaryEdge
        : Color.lerp(color, Colors.black, 0.3);
    return Semantics(
      button: true,
      enabled: enabled,
      child: RaisedTile(
        onTap: onTap,
        color: fill,
        borderColor: enabled && primary ? fill : edge,
        edgeColor: edge,
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 6 : 16,
          vertical: 12,
        ),
        child: Center(
          heightFactor: 1,
          child: Text(
            label,
            textAlign: TextAlign.center,
            style:
                (compact
                        ? theme.textTheme.titleSmall
                        : theme.textTheme.titleMedium)
                    ?.copyWith(color: text, fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }
}

/// [RaisedAction]s side by side, all as wide and as tall as each other.
class RaisedActionRow extends StatelessWidget {
  const RaisedActionRow({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0) const SizedBox(width: 10),
          Expanded(child: children[i]),
        ],
      ],
    ),
  );
}

/// A raised row that opens something: [leading], a title and what it is.
/// Greyed out, with no arrow, while [onTap] is null.
class RaisedRow extends StatelessWidget {
  const RaisedRow({
    super.key,
    required this.leading,
    required this.title,
    this.subtitle,
    this.highlighted = false,
    required this.onTap,
  });

  final Widget leading;
  final String title;
  final String? subtitle;

  /// Stands out from the rows around it.
  final bool highlighted;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ext = theme.extension<AppColorExtension>()!;
    final enabled = onTap != null;
    final color = enabled ? theme.colorScheme.onSurface : ext.textMuted;
    final line = !enabled
        ? ext.line
        : highlighted
        ? theme.colorScheme.primary
        : null;
    return MergeSemantics(
      child: Semantics(
        button: true,
        enabled: enabled,
        child: RaisedTile(
          onTap: onTap,
          color: !enabled
              ? ext.container
              : highlighted
              ? ext.primarySoft
              : null,
          borderColor: line,
          edgeColor: line,
          child: Row(
            children: [
              IconTheme.merge(
                data: IconThemeData(color: color),
                child: leading,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: color,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (subtitle != null)
                      Text(
                        subtitle!,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: enabled && !highlighted
                              ? ext.textMuted
                              : color,
                        ),
                      ),
                  ],
                ),
              ),
              if (enabled) Icon(Icons.chevron_right, color: color),
            ],
          ),
        ),
      ),
    );
  }
}
