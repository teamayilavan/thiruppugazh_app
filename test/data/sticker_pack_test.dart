import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';

const _dir = 'assets/stickers';

Future<(int, int)> _sizeOf(File file) async {
  final codec = await ui.instantiateImageCodec(file.readAsBytesSync());
  final image = (await codec.getNextFrame()).image;
  return (image.width, image.height);
}

void main() {
  test('sticker pack meets WhatsApp limits', () async {
    final json =
        jsonDecode(File('$_dir/contents.json').readAsStringSync())
            as Map<String, dynamic>;
    final packs = json['sticker_packs'] as List;
    expect(packs, hasLength(1));
    final pack = packs.single as Map<String, dynamic>;
    expect(pack['identifier'], 'ayilavan_peacock_daily');

    final stickers = (pack['stickers'] as List).cast<Map<String, dynamic>>();
    expect(stickers, hasLength(30));
    final names = [for (final s in stickers) s['image_file'] as String];
    expect(names.toSet(), hasLength(30));
    for (final sticker in stickers) {
      final file = File('$_dir/${sticker['image_file']}');
      expect(file.lengthSync(), lessThanOrEqualTo(100000), reason: file.path);
      expect(await _sizeOf(file), (512, 512), reason: file.path);
      expect((sticker['emojis'] as List).length, inInclusiveRange(1, 3));
      expect(
        (sticker['accessibility_text'] as String).length,
        lessThanOrEqualTo(125),
      );
    }
    final tray = File('$_dir/${pack['tray_image_file']}');
    expect(tray.lengthSync(), lessThanOrEqualTo(50000));
    expect(await _sizeOf(tray), (96, 96));
    expect(
      {for (final f in Directory(_dir).listSync()) f.uri.pathSegments.last},
      {...names, pack['tray_image_file'], 'contents.json'},
    );
  });
}
