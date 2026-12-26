import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thiruppugazh/providers/lyrics_font_size_provider.dart';
import 'package:thiruppugazh/theme/app_theme.dart';
import 'package:thiruppugazh/ui/widgets/song_sections.dart';

double _size(WidgetTester tester, String text) {
  final finder = find.widgetWithText(SelectableText, text);
  return tester.widget<SelectableText>(finder).style!.fontSize!;
}

Future<void> _pump(WidgetTester tester, double size) async {
  SharedPreferences.setMockInitialValues({'lyrics_font_size': size});
  final provider = LyricsFontSizeProvider();
  await tester.pumpAndSettle();
  await tester.pumpWidget(
    ChangeNotifierProvider.value(
      value: provider,
      child: MaterialApp(
        theme: lightTheme,
        home: const Scaffold(
          body: SongMeaningsCard(
            title: 'Meaning',
            words: ['word one'],
            meanings: ['the meaning of word one'],
          ),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('the meanings and their words follow the lyrics size', (
    tester,
  ) async {
    await _pump(tester, 26);
    expect(_size(tester, 'the meaning of word one'), 26);
    expect(_size(tester, 'word one'), 26);
  });

  testWidgets('a smaller lyrics size makes the meanings smaller', (
    tester,
  ) async {
    await _pump(tester, 14);
    expect(_size(tester, 'the meaning of word one'), 14);
    expect(_size(tester, 'word one'), 14);
  });

  testWidgets('without the provider it uses the default size', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: lightTheme,
        home: const Scaffold(
          body: SongMeaningsCard(
            title: 'Meaning',
            words: ['w'],
            meanings: ['m'],
          ),
        ),
      ),
    );
    expect(_size(tester, 'm'), LyricsFontSizeProvider.defaultFontSize);
  });
}
