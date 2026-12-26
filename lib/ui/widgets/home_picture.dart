import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../constants/app_constants.dart';

/// The picture of Murugan at the top of Home. There are six, shown in turn:
/// the next one each time the app is started, never while it is open.
class HomePicture extends StatelessWidget {
  const HomePicture({super.key, required this.height});

  final double height;

  static const List<String> pictures = [
    'assets/images/home/watercolour.webp',
    'assets/images/home/blessing.webp',
    'assets/images/home/lotus_blue.webp',
    'assets/images/home/child.webp',
    'assets/images/home/peacock.webp',
    'assets/images/home/lotus_green.webp',
  ];

  /// The pictures are square and the space is wider, so the top and bottom
  /// are cut. These keep the crown on a phone and the face on a tablet; the
  /// face sits lower in some of them.
  static const Set<String> _lowerFace = {
    'assets/images/home/watercolour.webp',
    'assets/images/home/child.webp',
  };

  /// The pictures light enough for dark clock and battery icons.
  static const Set<String> _light = _lowerFace;

  /// This run's picture, null until it is chosen: once, so it stays the same
  /// until the app is closed and opened again.
  static final ValueNotifier<String?> current = ValueNotifier(null);
  static bool _choosing = false;

  @visibleForTesting
  static void restartForTesting() {
    _choosing = false;
    current.value = null;
  }

  /// Status bar icons that can be read over [picture], in either theme.
  static SystemUiOverlayStyle? statusBarOver(String? picture) {
    if (picture == null) return null;
    final light = _light.contains(picture);
    return SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: light ? Brightness.dark : Brightness.light,
      statusBarBrightness: light ? Brightness.light : Brightness.dark,
    );
  }

  static Future<String> _choose() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final last = prefs.getInt(AppConstants.homePicturePrefsKey) ?? -1;
      final index = (last + 1) % pictures.length;
      await prefs.setInt(AppConstants.homePicturePrefsKey, index);
      return pictures[index];
    } catch (_) {
      return pictures.first;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_choosing) {
      _choosing = true;
      _choose().then((picture) => current.value = picture);
    }
    return ValueListenableBuilder<String?>(
      valueListenable: current,
      builder: (context, picture, _) {
        if (picture == null) return SizedBox(height: height);
        return Image.asset(
          picture,
          width: double.infinity,
          height: height,
          fit: BoxFit.cover,
          alignment: Alignment(0, _lowerFace.contains(picture) ? -0.3 : -0.6),
          // Decode no more than the screen can show.
          cacheWidth:
              (MediaQuery.sizeOf(context).width *
                      MediaQuery.devicePixelRatioOf(context))
                  .round(),
        );
      },
    );
  }
}
