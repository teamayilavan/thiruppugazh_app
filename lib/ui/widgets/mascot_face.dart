import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/mascot_provider.dart';

/// The peacock's faces. Each is a picture in `assets/mascot/`.
enum Mascot {
  calm('calm'),
  starry('starry'),
  worried('worried'),
  wink('wink'),
  singing('singing'),
  sparkle('sparkle'),

  // These hold or show something near the bottom edge, so it is not faded.
  searching('searching', fadesOut: false),
  reading('reading', fadesOut: false),
  waiting('waiting', fadesOut: false),
  writing('writing', fadesOut: false),
  listening('listening', fadesOut: false),
  winning('winning', fadesOut: false),

  // Whole-body pictures; they need more height for the face to read.
  arogara('arogara', fadesOut: false),
  meditating('om-saravanabava', fadesOut: false),
  vanakkam('vanakkam', fadesOut: false),
  dontWorry('dont-worry', fadesOut: false),
  wellDone('well-done', fadesOut: false),
  sorry('sorry', fadesOut: false),

  /// The open tail: his signature, used rarely and shown in full.
  fan('fan', fadesOut: false);

  const Mascot(this.file, {this.fadesOut = true});
  final String file;

  /// Whether the picture is cut off at the chest, so its bottom should fade.
  final bool fadesOut;

  String get asset => 'assets/mascot/$file.webp';
}

/// The peacock, or [fallback] when the user has hidden him.
///
/// Decorative: the screen's own words carry the meaning, so screen readers
/// skip him. A picture cut off at the chest has its bottom edge faded out.
class MascotFace extends StatelessWidget {
  const MascotFace(
    this.face, {
    super.key,
    this.height = 120,
    this.fallback,
    this.padding,
  });

  final Mascot face;
  final double height;

  /// Shown instead when he is hidden (or his picture cannot load).
  final Widget? fallback;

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
      child: face.fadesOut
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
