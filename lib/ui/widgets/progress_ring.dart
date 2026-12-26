import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';

/// No movement when the phone asks for reduced motion.
Duration motionOf(BuildContext context, int milliseconds) =>
    MediaQuery.disableAnimationsOf(context)
    ? Duration.zero
    : Duration(milliseconds: milliseconds);

/// A ring filled to [value] (0 to 1) around [child]. Decorative: the words
/// beside it must say the same.
class ProgressRing extends StatelessWidget {
  const ProgressRing({
    super.key,
    required this.value,
    required this.size,
    required this.stroke,
    this.child,
  });

  final double value;
  final double size;
  final double stroke;
  final Widget? child;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox.square(
      dimension: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: value),
              duration: motionOf(context, 800),
              curve: Curves.easeOutCubic,
              builder: (context, value, _) => CircularProgressIndicator(
                value: value,
                strokeWidth: stroke,
                strokeAlign: BorderSide.strokeAlignInside,
                strokeCap: value == 0 ? StrokeCap.butt : StrokeCap.round,
              ),
            ),
          ),
          ?child,
        ],
      ),
    ),
  );
}

/// The thick bar at the top of a quiz or a practice session. The count
/// beside it says the same in words, so screen readers skip it.
class ThickProgressBar extends StatelessWidget {
  const ThickProgressBar({super.key, required this.value});

  final double value;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: TweenAnimationBuilder<double>(
      tween: Tween(end: value),
      duration: motionOf(context, 350),
      curve: Curves.easeOut,
      builder: (context, value, _) => LinearProgressIndicator(
        value: value,
        minHeight: 14,
        borderRadius: BorderRadius.circular(7),
      ),
    ),
  );
}

/// A flat, outlined box for the text a page is about. Not a button.
class TextPanel extends StatelessWidget {
  const TextPanel({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final ext = Theme.of(context).extension<AppColorExtension>()!;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: ext.container,
        border: Border.all(color: ext.line!, width: 1.5),
        borderRadius: BorderRadius.circular(16),
      ),
      child: child,
    );
  }
}
