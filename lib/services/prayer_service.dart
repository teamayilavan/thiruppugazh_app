import 'dart:convert';

import 'package:flutter/services.dart';

import '../constants/app_constants.dart';
import '../data/models/prayer_model.dart';

/// The bundled prayers, read from the app's assets on first use.
class PrayerService {
  PrayerService({Future<String> Function()? load})
    : _load = load ?? (() => rootBundle.loadString(AppConstants.prayersAsset));

  final Future<String> Function() _load;
  Future<List<Prayer>>? _prayers;

  Future<List<Prayer>> prayers() => _prayers ??= _read();

  Future<List<Prayer>> _read() async {
    try {
      final list = jsonDecode(await _load()) as List;
      return [for (final p in list) Prayer.fromJson(p as Map<String, dynamic>)];
    } catch (_) {
      // Let the next call try again.
      _prayers = null;
      rethrow;
    }
  }
}
