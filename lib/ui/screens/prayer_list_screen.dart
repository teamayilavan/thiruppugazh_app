import 'package:flutter/material.dart';

import '../../data/models/prayer_model.dart';
import '../../l10n/app_localizations.dart';
import '../widgets/adaptive_layout.dart';
import '../widgets/card_group.dart';
import '../widgets/prayer_actions.dart';

/// Every prayer in song order. Choosing one returns it to the feed.
class PrayerListScreen extends StatelessWidget {
  const PrayerListScreen({super.key, required this.prayers});

  final List<Prayer> prayers;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.allPrayers)),
      body: SafeArea(
        top: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final gutter = gutterFor(constraints.maxWidth);
            return CustomScrollView(
              slivers: [
                SliverCardList(
                  padding: EdgeInsets.fromLTRB(16 + gutter, 8, 16 + gutter, 24),
                  itemCount: prayers.length,
                  itemBuilder: (context, index) {
                    final prayer = prayers[index];
                    return ListTile(
                      key: ValueKey('prayer_row_${prayer.key}'),
                      shape: cardRowShape(index, prayers.length),
                      title: Text(
                        prayerOpening(prayer),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text(prayerSource(l10n, prayer)),
                      onTap: () => Navigator.of(context).pop(prayer),
                    );
                  },
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// A prayer's first two words, to name it in the list. Gap marks such as
/// "......" or "–" are not words.
String prayerOpening(Prayer prayer) {
  final first = prayer.lines.isEmpty ? '' : prayer.lines.first;
  final letter = RegExp(r'\p{L}', unicode: true);
  return first.split(RegExp(r'\s+')).where(letter.hasMatch).take(2).join(' ');
}
