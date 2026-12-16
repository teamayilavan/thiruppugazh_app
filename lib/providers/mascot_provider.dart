import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/app_constants.dart';
import '../utils/app_logger.dart';

/// The user's choice to see the peacock mascot. On unless they turn it off;
/// when off he is hidden on every screen.
class MascotProvider with ChangeNotifier {
  MascotProvider() {
    ready = _load();
  }

  bool _enabled = true;
  bool get enabled => _enabled;

  /// Completes when the saved choice has been read.
  late final Future<void> ready;

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getBool(AppConstants.showMascotPrefsKey) ?? true;
      if (saved != _enabled) {
        _enabled = saved;
        notifyListeners();
      }
    } catch (e, st) {
      AppLogger.error(
        'Reading mascot setting failed',
        error: e,
        stackTrace: st,
      );
    }
  }

  Future<void> setEnabled(bool value) async {
    if (value == _enabled) return;
    _enabled = value;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(AppConstants.showMascotPrefsKey, value);
    } catch (e, st) {
      AppLogger.error('Saving mascot setting failed', error: e, stackTrace: st);
    }
  }
}
