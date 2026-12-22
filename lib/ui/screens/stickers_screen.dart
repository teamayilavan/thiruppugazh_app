import 'dart:convert';

import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../services/sticker_service.dart';
import '../../theme/app_theme.dart';
import '../widgets/adaptive_layout.dart';

/// The peacock's WhatsApp stickers, and the button that adds them.
class StickersScreen extends StatefulWidget {
  const StickersScreen({super.key});

  @override
  State<StickersScreen> createState() => _StickersScreenState();
}

class _StickersScreenState extends State<StickersScreen> {
  static const _dir = 'assets/stickers';

  final _service = StickerService();
  List<({String asset, String label})>? _stickers;
  bool _added = false;
  bool _adding = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final json =
        jsonDecode(
              await DefaultAssetBundle.of(
                context,
              ).loadString('$_dir/contents.json', cache: false),
            )
            as Map<String, dynamic>;
    final pack = (json['sticker_packs'] as List).first as Map<String, dynamic>;
    final stickers = [
      for (final s in (pack['stickers'] as List).cast<Map<String, dynamic>>())
        (
          asset: '$_dir/${s['image_file']}',
          label: s['accessibility_text'] as String,
        ),
    ];
    if (mounted) setState(() => _stickers = stickers);
    final added = await _service.isAdded();
    if (mounted && added) setState(() => _added = true);
  }

  Future<void> _add() async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _adding = true);
    final result = await _service.addPack();
    if (!mounted) return;
    setState(() {
      _adding = false;
      _added = result == StickerAddResult.added;
    });
    final message = switch (result) {
      StickerAddResult.noWhatsApp => l10n.stickersNoWhatsApp,
      StickerAddResult.failed => l10n.stickersFailed,
      StickerAddResult.added || StickerAddResult.cancelled => null,
    };
    if (message != null) {
      messenger.showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final ext = Theme.of(context).extension<AppColorExtension>()!;
    final stickers = _stickers;
    final dpr = MediaQuery.devicePixelRatioOf(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.stickers)),
      body: stickers == null
          ? const Center(child: CircularProgressIndicator())
          : ContentWidth(
              child: GridView.builder(
                padding: const EdgeInsets.all(16),
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 130,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                ),
                itemCount: stickers.length,
                // A tinted tile, so the white outline shows in light mode.
                itemBuilder: (context, i) => DecoratedBox(
                  decoration: BoxDecoration(
                    color: ext.container,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(6),
                    child: Image.asset(
                      stickers[i].asset,
                      cacheWidth: (130 * dpr).round(),
                      semanticLabel: stickers[i].label,
                    ),
                  ),
                ),
              ),
            ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: FilledButton(
            key: const ValueKey('stickers_add'),
            onPressed: _added || _adding || stickers == null ? null : _add,
            child: Text(
              _added ? l10n.stickersAdded : l10n.addToWhatsApp,
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }
}
