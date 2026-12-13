import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/models/prayer_model.dart';
import '../../l10n/app_localizations.dart';
import '../../services/prayer_service.dart';
import '../../utils/app_logger.dart';
import '../widgets/adaptive_layout.dart';
import '../widgets/card_group.dart';
import '../widgets/error_display_widget.dart';
import '../widgets/pill_toggle.dart';
import '../widgets/prayer_card.dart';
import 'prayer_screen.dart';

enum _View { all, feed }

/// Every prayer: as a list in song order, or as a feed of whole prayers in a
/// new order on each visit.
class PrayersScreen extends StatefulWidget {
  const PrayersScreen({super.key});

  @override
  State<PrayersScreen> createState() => _PrayersScreenState();
}

class _PrayersScreenState extends State<PrayersScreen> {
  List<Prayer>? _prayers;
  List<Prayer> _shuffled = const [];
  bool _failed = false;
  _View _view = _View.all;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final prayers = await context.read<PrayerService>().prayers();
      if (!mounted) return;
      setState(() {
        _prayers = prayers;
        _shuffled = List.of(prayers)..shuffle();
        _failed = false;
      });
    } catch (e, st) {
      AppLogger.error('Loading the prayers failed', error: e, stackTrace: st);
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final prayers = _prayers;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.prayers)),
      body: _failed
          ? ErrorDisplayWidget(
              errorMessage: l10n.prayersLoadFailed,
              onRetry: _load,
            )
          : prayers == null
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              top: false,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                    child: ContentWidth(
                      child: PillToggle<_View>(
                        expand: true,
                        options: [
                          PillOption(_View.all, l10n.prayersAll),
                          PillOption(_View.feed, l10n.prayersFeed),
                        ],
                        selected: _view,
                        onChanged: (view) => setState(() => _view = view),
                      ),
                    ),
                  ),
                  Expanded(
                    child: _view == _View.all ? _list(l10n, prayers) : _feed(),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _list(AppLocalizations l10n, List<Prayer> prayers) {
    return LayoutBuilder(
      key: const PageStorageKey('prayer_list'),
      builder: (context, constraints) {
        final gutter = gutterFor(constraints.maxWidth);
        return CustomScrollView(
          slivers: [
            SliverCardList(
              padding: EdgeInsets.fromLTRB(16 + gutter, 0, 16 + gutter, 24),
              itemCount: prayers.length,
              itemBuilder: (context, index) {
                final prayer = prayers[index];
                return ListTile(
                  key: ValueKey('prayer_row_${prayer.key}'),
                  shape: cardRowShape(index, prayers.length),
                  title: Text(
                    prayer.lines.first,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(prayerSource(l10n, prayer)),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => PrayerScreen(prayer: prayer),
                    ),
                  ),
                );
              },
            ),
          ],
        );
      },
    );
  }

  Widget _feed() {
    return ListView.separated(
      key: const PageStorageKey('prayer_feed'),
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      itemCount: _shuffled.length,
      separatorBuilder: (context, index) => const SizedBox(height: 16),
      itemBuilder: (context, index) =>
          ContentWidth(child: PrayerCard(prayer: _shuffled[index])),
    );
  }
}
