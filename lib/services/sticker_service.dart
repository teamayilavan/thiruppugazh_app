import 'package:flutter/services.dart';

import '../utils/app_logger.dart';

enum StickerAddResult { added, cancelled, noWhatsApp, failed }

/// Talks to the Android side that hands the sticker pack to WhatsApp.
class StickerService {
  static const _channel = MethodChannel('org.ayilavan.thiruppugazh/stickers');

  /// Whether every installed WhatsApp already has the pack.
  Future<bool> isAdded() async {
    try {
      return await _channel.invokeMethod<bool>('isAdded') ?? false;
    } catch (e, s) {
      AppLogger.error(
        'Checking the sticker pack failed',
        error: e,
        stackTrace: s,
      );
      return false;
    }
  }

  Future<StickerAddResult> addPack() async {
    try {
      final result = await _channel.invokeMethod<String>('addPack');
      return StickerAddResult.values.asNameMap()[result] ??
          StickerAddResult.failed;
    } catch (e, s) {
      AppLogger.error(
        'Adding the sticker pack failed',
        error: e,
        stackTrace: s,
      );
      return StickerAddResult.failed;
    }
  }
}
