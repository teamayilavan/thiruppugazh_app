import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';

/// One choice in a [PillToggle].
class PillOption<T> {
  const PillOption(this.value, this.label);

  final T value;
  final String label;
}

/// The v2 "Calm" choice switch: a soft tonal track with the selected option
/// on a pill in the accent colour (deep green in light mode, light green in
/// dark mode), so the choice stands out at a glance. Each option is a 48 px tall tap target and
/// is announced as a selectable item in a group.
///
/// With [expand], the options share the full width equally (Settings);
/// otherwise each is as wide as its label (the song page).
class PillToggle<T> extends StatelessWidget {
  const PillToggle({
    super.key,
    required this.options,
    required this.selected,
    required this.onChanged,
    this.expand = false,
    this.weighted = false,
  });

  final List<PillOption<T>> options;
  final T selected;
  final ValueChanged<T> onChanged;
  final bool expand;

  /// With [expand], share the width in proportion to the labels' lengths
  /// instead of equally, so one long label (Tamil "Highlights") still fits.
  final bool weighted;

  static const double _trackPadding = 3;

  static const double _height = 48;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ext = theme.extension<AppColorExtension>()!;
    final scheme = theme.colorScheme;

    final labelStyle = theme.textTheme.labelLarge?.copyWith(
      fontSize: 15,
      fontWeight: FontWeight.w600,
    );

    // The label's measured width (plus padding), as a flex weight.
    int flexFor(PillOption<T> o) {
      final painter = TextPainter(
        text: TextSpan(text: o.label, style: labelStyle),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
        maxLines: 1,
      )..layout();
      final width = painter.width;
      painter.dispose();
      return (width + 2 * (6 + _trackPadding)).ceil();
    }

    Widget option(PillOption<T> o) {
      final isSelected = o.value == selected;
      final pill = Semantics(
        button: true,
        selected: isSelected,
        inMutuallyExclusiveGroup: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: isSelected ? null : () => onChanged(o.value),
          // The padding is part of the tap target, so each option is the
          // full 48 px tall.
          child: Padding(
            padding: const EdgeInsets.all(_trackPadding),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              constraints: const BoxConstraints(
                minHeight: _height - 2 * _trackPadding,
                minWidth: 64,
              ),
              // Full-width options share the space, so they keep less side
              // padding (three Tamil labels on a phone).
              padding: EdgeInsets.symmetric(horizontal: expand ? 6 : 16),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isSelected ? scheme.primary : Colors.transparent,
                borderRadius: BorderRadius.circular(999),
                boxShadow: isSelected
                    ? const [
                        BoxShadow(
                          color: Color(0x2E000000),
                          blurRadius: 2,
                          offset: Offset(0, 1),
                        ),
                      ]
                    : null,
              ),
              child: Text(
                o.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: labelStyle?.copyWith(
                  color: isSelected
                      ? scheme.onPrimary
                      : scheme.onSurfaceVariant,
                ),
              ),
            ),
          ),
        ),
      );
      if (!expand) return pill;
      return Expanded(flex: weighted ? flexFor(o) : 1, child: pill);
    }

    return Container(
      height: _height,
      decoration: BoxDecoration(
        color: ext.container,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
        children: [for (final o in options) option(o)],
      ),
    );
  }
}
