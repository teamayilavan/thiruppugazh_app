import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';

/// A card or button to press. Flat unless [raised]: then it stands up from the
/// page on a thicker lower edge, and goes down when pressed. Few things are
/// raised, so that they stand out (`docs/color-guide.md`). A null [onTap]
/// keeps its look but takes no taps.
class RaisedTile extends StatefulWidget {
  const RaisedTile({
    super.key,
    required this.child,
    required this.onTap,
    this.raised = false,
    this.color,
    this.borderColor,
    this.edgeColor,
    this.padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
  });

  /// How far it stands up.
  static const double depth = 4;

  final Widget child;
  final VoidCallback? onTap;
  final bool raised;

  /// Defaults to the card colour, its line and, when [raised], its edge.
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
    final face = Material(
      color: widget.color ?? ext.card,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(
          color: widget.borderColor ?? (widget.raised ? ext.edge! : ext.line!),
          width: widget.raised || widget.borderColor != null ? 1.5 : 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: widget.onTap,
        onHighlightChanged: !widget.raised
            ? null
            : (value) {
                if (mounted) setState(() => _down = value);
              },
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(padding: widget.padding, child: widget.child),
        ),
      ),
    );
    if (!widget.raised) return face;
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
      child: face,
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
    this.raised = false,
    this.compact = false,
    this.icon,
    this.trailingIcon,
    this.color,
    this.onColor,
  });

  final String label;
  final VoidCallback? onTap;
  final bool primary;

  /// See [RaisedTile.raised].
  final bool raised;

  /// Smaller, for several in a [RaisedActionRow].
  final bool compact;

  /// Beside the label, before and after it.
  final IconData? icon;
  final IconData? trailingIcon;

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
        raised: raised,
        color: fill,
        borderColor: enabled && primary ? fill : edge,
        edgeColor: edge,
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 6 : 16,
          vertical: 12,
        ),
        child: Center(
          heightFactor: 1,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, color: text, size: 24),
                SizedBox(width: compact ? 4 : 8),
              ],
              Flexible(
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
              if (trailingIcon != null) ...[
                SizedBox(width: compact ? 4 : 8),
                Icon(trailingIcon, color: text, size: 24),
              ],
            ],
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

/// A row on a card of its own that opens something: [leading], a title and what it is.
/// Greyed out, with no arrow, while [onTap] is null.
class RaisedRow extends StatelessWidget {
  const RaisedRow({
    super.key,
    required this.leading,
    required this.title,
    this.subtitle,
    this.highlighted = false,
    this.selected,
    required this.onTap,
  });

  final Widget leading;
  final String title;
  final String? subtitle;

  /// Stands out from the rows around it.
  final bool highlighted;

  /// Set for one of several choices, instead of a row that opens something:
  /// the chosen one stands out, and there is no arrow.
  final bool? selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ext = theme.extension<AppColorExtension>()!;
    final enabled = onTap != null;
    final color = enabled ? theme.colorScheme.onSurface : ext.textMuted;
    final highlighted = selected ?? this.highlighted;
    final line = !enabled
        ? ext.line
        : highlighted
        ? theme.colorScheme.primary
        : null;
    return MergeSemantics(
      child: Semantics(
        button: true,
        enabled: enabled,
        selected: selected,
        inMutuallyExclusiveGroup: selected == null ? null : true,
        child: RaisedTile(
          onTap: onTap,
          color: !enabled
              ? ext.container
              : highlighted
              ? ext.primarySoft
              : null,
          borderColor: line,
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
              if (enabled && selected == null)
                Icon(Icons.chevron_right, color: color),
            ],
          ),
        ),
      ),
    );
  }
}

/// A button with only an icon; [tooltip] names it.
class RaisedIconAction extends StatelessWidget {
  const RaisedIconAction({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.primary = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onTap;

  /// Larger, and in the accent.
  final bool primary;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final ext = Theme.of(context).extension<AppColorExtension>()!;
    final enabled = onTap != null;
    return Tooltip(
      message: tooltip,
      excludeFromSemantics: true,
      child: Semantics(
        button: true,
        enabled: enabled,
        label: tooltip,
        child: SizedBox(
          width: primary ? 88 : 64,
          child: RaisedTile(
            onTap: onTap,
            color: !enabled
                ? ext.container
                : primary
                ? scheme.primary
                : null,
            borderColor: !enabled
                ? ext.line
                : primary
                ? scheme.primary
                : ext.edge,
            padding: EdgeInsets.symmetric(vertical: primary ? 14 : 10),
            child: Icon(
              icon,
              size: primary ? 36 : 32,
              color: !enabled
                  ? ext.textMuted
                  : primary
                  ? scheme.onPrimary
                  : scheme.onSurface,
            ),
          ),
        ),
      ),
    );
  }
}

/// A row's icon in a circle.
class IconBadge extends StatelessWidget {
  const IconBadge(this.icon, {super.key, this.radius = 22});

  final IconData icon;
  final double radius;

  @override
  Widget build(BuildContext context) => CircleAvatar(
    radius: radius,
    backgroundColor: Theme.of(
      context,
    ).extension<AppColorExtension>()!.container,
    child: Icon(
      icon,
      size: radius < 22 ? 20 : 24,
      color: Theme.of(context).colorScheme.primary,
    ),
  );
}
