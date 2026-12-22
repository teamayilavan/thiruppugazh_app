import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thiruppugazh/providers/mascot_provider.dart';
import 'package:thiruppugazh/ui/widgets/empty_hint.dart';
import 'package:thiruppugazh/ui/widgets/mascot_face.dart';

Future<MascotProvider> _provider({required bool on}) async {
  SharedPreferences.setMockInitialValues({'show_mascot': on});
  final p = MascotProvider();
  await p.ready;
  return p;
}

Widget _host(MascotProvider? provider, Widget child) {
  final app = MaterialApp(home: Scaffold(body: child));
  if (provider == null) return app;
  return ChangeNotifierProvider.value(value: provider, child: app);
}

void main() {
  const marker = Icon(Icons.favorite_border, key: Key('fallback'));

  testWidgets('shows the picture when the peacock is on', (tester) async {
    final p = await _provider(on: true);
    await tester.pumpWidget(
      _host(p, const MascotFace(Mascot.calm, fallback: marker)),
    );
    expect(find.byType(Image), findsOneWidget);
    expect(find.byKey(const Key('fallback')), findsNothing);
  });

  testWidgets('shows the fallback when he is hidden', (tester) async {
    final p = await _provider(on: false);
    await tester.pumpWidget(
      _host(p, const MascotFace(Mascot.calm, fallback: marker)),
    );
    expect(find.byType(Image), findsNothing);
    expect(find.byKey(const Key('fallback')), findsOneWidget);
  });

  testWidgets('hides at once when the switch is turned off', (tester) async {
    final p = await _provider(on: true);
    await tester.pumpWidget(
      _host(p, const MascotFace(Mascot.starry, fallback: marker)),
    );
    expect(find.byType(Image), findsOneWidget);
    await p.setEnabled(false);
    await tester.pump();
    expect(find.byType(Image), findsNothing);
    expect(find.byKey(const Key('fallback')), findsOneWidget);
  });

  testWidgets('without a provider it shows the fallback, not an error', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(null, const MascotFace(Mascot.calm, fallback: marker)),
    );
    expect(find.byKey(const Key('fallback')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('is hidden from screen readers', (tester) async {
    final p = await _provider(on: true);
    await tester.pumpWidget(_host(p, const MascotFace(Mascot.starry)));
    expect(
      find.descendant(
        of: find.byType(MascotFace),
        matching: find.byType(ExcludeSemantics),
      ),
      findsWidgets,
    );
  });

  testWidgets('every face has a bundled picture', (tester) async {
    final p = await _provider(on: true);
    for (final face in Mascot.values) {
      await tester.pumpWidget(_host(p, MascotFace(face, fallback: marker)));
      await tester.pump();
      // The picture loads from the bundle; the fallback would show if not.
      expect(find.byKey(const Key('fallback')), findsNothing, reason: '$face');
    }
  });

  testWidgets('EmptyHint swaps the icon for the peacock, and back', (
    tester,
  ) async {
    final p = await _provider(on: true);
    await tester.pumpWidget(
      _host(
        p,
        const EmptyHint(
          icon: Icons.border_color_outlined,
          title: 'No highlights yet.',
          hint: 'Mark lines.',
          mascot: Mascot.calm,
        ),
      ),
    );
    expect(find.byType(Image), findsOneWidget);
    expect(find.byIcon(Icons.border_color_outlined), findsNothing);
    expect(find.text('No highlights yet.'), findsOneWidget);

    await p.setEnabled(false);
    await tester.pump();
    expect(find.byType(Image), findsNothing);
    expect(find.byIcon(Icons.border_color_outlined), findsOneWidget);
    expect(find.text('No highlights yet.'), findsOneWidget);
  });

  testWidgets('EmptyHint without a mascot keeps its icon', (tester) async {
    final p = await _provider(on: true);
    await tester.pumpWidget(
      _host(
        p,
        const EmptyHint(icon: Icons.notes, title: 'None', hint: 'Add one.'),
      ),
    );
    expect(find.byType(Image), findsNothing);
    expect(find.byIcon(Icons.notes), findsOneWidget);
  });
}
