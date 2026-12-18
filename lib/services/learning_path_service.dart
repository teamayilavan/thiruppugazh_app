import 'dart:convert';

import 'package:flutter/services.dart';

import '../constants/app_constants.dart';

/// What a level of the Learning path holds; the screens name it.
enum PathGroup { vinayagar, fourLines, arupadai, panchaBootha, sthalam, pothu }

/// One level: its group, which [part] of that group it is (from 1, of [parts])
/// and its song ids.
class PathLevel {
  const PathLevel({
    required this.group,
    required this.part,
    required this.parts,
    required this.songs,
  });

  final PathGroup group;
  final int part;
  final int parts;
  final List<int> songs;
}

/// Just the song ids of each level, as the progress rules take them.
List<List<int>> levelSongs(List<PathLevel> levels) => [
  for (final level in levels) level.songs,
];

/// The Learning path: its levels in order, read from
/// the app's assets on first use (`assets/learning_path.json`, built by
/// `scripts/build_learning_path.py`).
class LearningPathService {
  LearningPathService({Future<String> Function()? load})
    : _load =
          load ?? (() => rootBundle.loadString(AppConstants.learningPathAsset));

  final Future<String> Function() _load;
  Future<List<PathLevel>>? _levels;

  Future<List<PathLevel>> levels() => _levels ??= _read();

  Future<List<PathLevel>> _read() async {
    try {
      final map = jsonDecode(await _load()) as Map<String, dynamic>;
      final entries = (map['levels'] as List).cast<Map<String, dynamic>>();
      final parts = <String, int>{};
      for (final e in entries) {
        parts.update(e['group'] as String, (n) => n + 1, ifAbsent: () => 1);
      }
      return [
        for (final e in entries)
          PathLevel(
            group: PathGroup.values.byName(e['group'] as String),
            part: e['part'] as int,
            parts: parts[e['group']]!,
            songs: (e['songs'] as List).cast<int>().toList(),
          ),
      ];
    } catch (_) {
      // Let the next call try again.
      _levels = null;
      rethrow;
    }
  }
}
