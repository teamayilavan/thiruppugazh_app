import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/mascot_provider.dart';

/// The peacock's faces. Each is a picture in `assets/mascot/`.
enum Mascot {
  calm('calm'),
  starry('starry'),
  laugh('laugh'),
  worried('worried'),
  wink('wink'),
  singing('singing'),
  sparkle('sparkle'),

  /// Folded wings, a greeting or thanks. The sheet draws the wingtips as hands.
  namaskaram('namaskaram'),

  /// The open tail: his signature, used rarely and shown in full.
  fan('fan');

  const Mascot(this.file);
  final String file;

  String get asset => 'assets/mascot/$file.webp';
}

/// The peacock, or [fallback] when the user has hidden him.
///
/// Decorative: the screen's own words carry the meaning, so screen readers
/// skip him. The picture's bottom edge fades out, because the artwork is cut
/// off at the chest.
class MascotFace extends StatelessWidget {
  const MascotFace(
    this.face, {
    super.key,
    this.height = 120,
    this.fallback,
    this.fadeBottom = true,
    this.padding,
  });

  final Mascot face;
  final double height;

  /// Shown instead when he is hidden (or his picture cannot load).
  final Widget? fallback;

  /// Fade the bottom edge. Off for the full-body fan picture.
  final bool fadeBottom;

  /// Space around him, added only while he is shown (so a hidden peacock
  /// leaves no gap).
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    // Nullable so a screen built without the provider simply shows the fallback.
    final enabled = context.watch<MascotProvider?>()?.enabled ?? false;
    final other = fallback ?? const SizedBox.shrink();
    if (!enabled) return other;
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final picture = Image.asset(
      face.asset,
      height: height,
      cacheHeight: (height * dpr).round(),
      fit: BoxFit.contain,
      errorBuilder: (context, error, stack) => other,
    );
    final shown = ExcludeSemantics(
      child: fadeBottom
          ? ShaderMask(
              blendMode: BlendMode.dstIn,
              shaderCallback: (rect) => const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.black, Colors.black, Colors.transparent],
                stops: [0, 0.88, 1],
              ).createShader(rect),
              child: picture,
            )
          : picture,
    );
    return padding == null ? shown : Padding(padding: padding!, child: shown);
  }
}
