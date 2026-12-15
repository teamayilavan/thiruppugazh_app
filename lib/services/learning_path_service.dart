import 'dart:convert';

import 'package:flutter/services.dart';

import '../constants/app_constants.dart';

/// The Learning path: the song ids of each level, easiest first, read from
/// the app's assets on first use (`assets/learning_path.json`, built by
/// `scripts/build_learning_path.py`).
class LearningPathService {
  LearningPathService({Future<String> Function()? load})
    : _load =
          load ?? (() => rootBundle.loadString(AppConstants.learningPathAsset));

  final Future<String> Function() _load;
  Future<List<List<int>>>? _levels;

  Future<List<List<int>>> levels() => _levels ??= _read();

  Future<List<List<int>>> _read() async {
    try {
      final map = jsonDecode(await _load()) as Map<String, dynamic>;
      return [
        for (final level in map['levels'] as List)
          [for (final id in level as List) id as int],
      ];
    } catch (_) {
      // Let the next call try again.
      _levels = null;
      rethrow;
    }
  }
}
