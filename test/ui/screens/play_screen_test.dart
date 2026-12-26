import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thiruppugazh/l10n/app_localizations.dart';
import 'package:thiruppugazh/theme/app_theme.dart';
import 'package:thiruppugazh/ui/screens/play_screen.dart';
import 'package:thiruppugazh/ui/widgets/mascot_face.dart';
import 'package:thiruppugazh/utils/quiz_questions.dart';

const _next = NextLineQuestion(
  songId: 1,
  verseIndex: 0,
  prompt: 'முதல் வரி',
  choices: ['மூன்றாம் வரி', 'இரண்டாம் வரி', 'நான்காம் வரி'],
  answer: 'இரண்டாம் வரி',
);

const _order = OrderQuestion(
  songId: 2,
  verseIndex: 1,
  shuffled: ['வரி இ', 'வரி அ', 'வரி ஈ', 'வரி ஆ'],
  answer: ['வரி அ', 'வரி ஆ', 'வரி இ', 'வரி ஈ'],
);

const _word = MissingWordQuestion(
  songId: 1,
  verseIndex: 0,
  before: 'கப்பிய ',
  after: ' – அடி பேணிக்',
  choices: ['புதல்வனை', 'கரிமுகன்', 'அடியவர்'],
  answer: 'கரிமுகன்',
  fullLine: 'கப்பிய கரிமுகன் – அடி பேணிக்',
);

late AppLocalizations _l10n;

Future<int> _pump(
  WidgetTester tester,
  List<QuizQuestion> questions, {
  Locale locale = const Locale('en'),
  Map<int, String> songTitles = const {},
  void Function(int)? onPlaySong,
}) async {
  var rounds = 0;
  await tester.pumpWidget(
    MaterialApp(
      locale: locale,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      theme: lightTheme,
      home: Builder(
        builder: (context) {
          _l10n = AppLocalizations.of(context)!;
          return PlayScreen(
            title: 'பாடல்',
            questions: questions,
            newRound: () {
              rounds++;
              return questions;
            },
            songTitles: songTitles,
            onPlaySong: onPlaySong,
          );
        },
      ),
    ),
  );
  await tester.pump();
  return rounds;
}

/// An ordinary phone; nothing on it needs scrolling to answer.
void _phone(WidgetTester tester) {
  tester.view.physicalSize = const Size(360, 720);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

/// Picks a choice and checks it.
Future<void> _answer(WidgetTester tester, String choice) async {
  await tester.tap(find.byKey(ValueKey('play_choice_$choice')));
  await tester.pump();
  await _tapCheck(tester);
}

Future<void> _tapCheck(WidgetTester tester) async {
  await tester.tap(find.text(_l10n.playCheck));
  await tester.pumpAndSettle();
}

Future<void> _tapNext(WidgetTester tester) async {
  await tester.tap(find.text(_l10n.playNext));
  await tester.pumpAndSettle();
}

/// The number of the place a line stands in, or null in the list below.
int? _placeOf(WidgetTester tester, String line) {
  final row = find.ancestor(
    of: find.text(line),
    matching: find.byWidgetPredicate(
      (w) => w is Row && w.children.first is CircleAvatar,
    ),
  );
  if (row.evaluate().isEmpty) return null;
  final badge = find.descendant(of: row, matching: find.byType(CircleAvatar));
  final text = find.descendant(of: badge, matching: find.byType(Text));
  return int.parse(tester.widget<Text>(text).data!);
}

/// The mark on one choice card.
Finder _mark(String choice, IconData icon) => find.descendant(
  of: find.byKey(ValueKey('play_choice_$choice')),
  matching: find.byIcon(icon),
);

void main() {
  testWidgets('a pick can be changed until Check, then is marked', (
    tester,
  ) async {
    await _pump(tester, [_next]);
    expect(find.text(_l10n.playNextLine), findsOneWidget);
    // Check is there from the start, and does nothing without an answer.
    await _tapCheck(tester);
    expect(find.text(_l10n.playNext), findsNothing);

    await tester.tap(find.text('மூன்றாம் வரி'));
    await tester.pump();
    expect(find.byIcon(Icons.cancel), findsNothing);
    await _answer(tester, 'இரண்டாம் வரி');

    expect(_mark('இரண்டாம் வரி', Icons.check_circle), findsOneWidget);
    expect(find.byIcon(Icons.cancel), findsNothing);
    expect(find.text(_l10n.playCorrect), findsOneWidget);
    expect(find.text(_l10n.playNext), findsOneWidget);
    // The full text: the prompt and its next line together.
    expect(find.text('முதல் வரி\nஇரண்டாம் வரி'), findsOneWidget);
  });

  testWidgets('a wrong answer shows the cross on it and the right one', (
    tester,
  ) async {
    await _pump(tester, [_next]);
    await _answer(tester, 'நான்காம் வரி');

    expect(_mark('நான்காம் வரி', Icons.cancel), findsOneWidget);
    expect(_mark('இரண்டாம் வரி', Icons.check_circle), findsOneWidget);
    expect(find.text(_l10n.playWrong), findsOneWidget);
    expect(find.text('முதல் வரி\nஇரண்டாம் வரி'), findsOneWidget);
    // Checked: further taps change nothing.
    await tester.tap(find.text('மூன்றாம் வரி'), warnIfMissed: false);
    await tester.pump();
    expect(_mark('மூன்றாம் வரி', Icons.cancel), findsNothing);
    expect(_mark('நான்காம் வரி', Icons.cancel), findsOneWidget);
  });

  testWidgets('Continue stands where Check was, on a panel fitting its text', (
    tester,
  ) async {
    _phone(tester);
    await _pump(tester, [_next]);
    final check = tester.getRect(find.byKey(const ValueKey('play_check')));
    await _answer(tester, 'இரண்டாம் வரி');
    expect(tester.getRect(find.byKey(const ValueKey('play_next'))), check);
    expect(
      tester.getTopLeft(find.text(_l10n.playCorrect)).dy,
      greaterThan(500),
    );
  });

  testWidgets('missing word: the pick stands in the gap', (tester) async {
    await _pump(tester, [_word], locale: const Locale('ta'));
    Finder inGap(String word) => find.descendant(
      of: find.byKey(const ValueKey('play_gap')),
      matching: find.text(word),
    );
    expect(inGap('கரிமுகன்'), findsNothing);
    await tester.tap(find.byKey(const ValueKey('play_choice_புதல்வனை')));
    await tester.pumpAndSettle();
    expect(inGap('புதல்வனை'), findsOneWidget);
    await _answer(tester, 'கரிமுகன்');
    expect(inGap('கரிமுகன்'), findsOneWidget);
    expect(find.text(_l10n.playCorrect), findsOneWidget);
    expect(find.text(_word.fullLine), findsOneWidget);
  });

  testWidgets('order: lines fill the places; a second tap sends one back', (
    tester,
  ) async {
    _phone(tester);
    await _pump(tester, [_order]);
    expect(
      tester.getBottomLeft(find.byKey(const ValueKey('play_line_3'))).dy,
      lessThan(tester.getTopLeft(find.text(_l10n.playCheck)).dy),
    );
    for (final line in ['வரி அ', 'வரி ஆ', 'வரி இ']) {
      await tester.tap(find.text(line));
      await tester.pump();
    }
    expect(_placeOf(tester, 'வரி இ'), 3);
    expect(_placeOf(tester, 'வரி ஈ'), isNull);

    // Only the tapped line goes back; the one after it moves up.
    await tester.tap(find.text('வரி ஆ'));
    await tester.pump();
    expect(_placeOf(tester, 'வரி அ'), 1);
    expect(_placeOf(tester, 'வரி ஆ'), isNull);
    expect(_placeOf(tester, 'வரி இ'), 2);
    await _tapCheck(tester);
    expect(find.text(_l10n.playNext), findsNothing);

    for (final line in ['வரி இ', 'வரி ஆ', 'வரி இ', 'வரி ஈ']) {
      await tester.tap(find.text(line));
      await tester.pump();
    }
    await _tapCheck(tester);
    expect(find.text(_l10n.playCorrect), findsOneWidget);
    expect(find.text(_l10n.playNext), findsOneWidget);
  });

  testWidgets('order: each misplaced line is marked', (tester) async {
    _phone(tester);
    await _pump(tester, [_order]);
    for (final line in ['வரி அ', 'வரி இ', 'வரி ஆ', 'வரி ஈ']) {
      await tester.tap(find.text(line));
      await tester.pump();
    }
    await _tapCheck(tester);
    // Two on the lines, one in the panel.
    expect(find.byIcon(Icons.cancel), findsNWidgets(3));
    expect(find.byIcon(Icons.check_circle), findsNWidgets(2));
  });

  testWidgets('reduced motion: the result is there at once', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await _pump(tester, [_next]);
    await tester.tap(find.text('இரண்டாம் வரி'));
    await tester.pump();
    await tester.tap(find.text(_l10n.playCheck));
    await tester.pump();
    await tester.pump();
    final y = tester.getTopLeft(find.text(_l10n.playNext)).dy;
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.getTopLeft(find.text(_l10n.playNext)).dy, y);
  });

  testWidgets('the end shows the score, the missed lines and Play again', (
    tester,
  ) async {
    _phone(tester);
    final rounds = await _pump(tester, [_next, _order]);
    expect(rounds, 0);
    expect(find.text(_l10n.learnCardOf(1, 2)), findsOneWidget);

    await _answer(tester, 'மூன்றாம் வரி'); // wrong
    await _tapNext(tester);
    expect(find.text(_l10n.learnCardOf(2, 2)), findsOneWidget);

    for (final line in _order.answer) {
      await tester.tap(find.text(line));
      await tester.pump();
    }
    await _tapCheck(tester);
    await _tapNext(tester);

    expect(find.text(_l10n.playResult(1, 2)), findsOneWidget);
    expect(find.text(_l10n.playMissed), findsOneWidget);
    expect(find.text('முதல் வரி\nஇரண்டாம் வரி'), findsOneWidget);

    await tester.ensureVisible(find.text(_l10n.playAgain));
    await tester.tap(find.text(_l10n.playAgain));
    await tester.pump();
    expect(find.text(_l10n.learnCardOf(1, 2)), findsOneWidget);
  });

  testWidgets('all right: he celebrates', (tester) async {
    await _pump(tester, [_next]);
    await _answer(tester, 'இரண்டாம் வரி');
    await _tapNext(tester);
    expect(
      tester.widget<MascotFace>(find.byType(MascotFace)).face,
      Mascot.winning,
    );
  });

  testWidgets('half right: well done; mostly missed: do not worry', (
    tester,
  ) async {
    Mascot face() => tester.widget<MascotFace>(find.byType(MascotFace)).face;
    for (final (answers, expected) in [
      (['இரண்டாம் வரி', 'மூன்றாம் வரி'], Mascot.wellDone),
      (['மூன்றாம் வரி', 'மூன்றாம் வரி'], Mascot.dontWorry),
    ]) {
      await _pump(tester, [_next, _next]);
      for (final answer in answers) {
        await _answer(tester, answer);
        await _tapNext(tester);
      }
      expect(face(), expected);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('a quick round offers each missed song its own round', (
    tester,
  ) async {
    final played = <int>[];
    await _pump(
      tester,
      [_next],
      songTitles: {1: 'கைத்தல நிறைகனி'},
      onPlaySong: played.add,
    );
    await _answer(tester, 'மூன்றாம் வரி');
    await _tapNext(tester);

    expect(find.text('கைத்தல நிறைகனி'), findsOneWidget);
    await tester.tap(find.text(_l10n.playThisSong));
    await tester.pump();
    expect(played, [1]);
  });

  testWidgets('the longest lyric lines fit a small phone in Tamil', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    const long = NextLineQuestion(
      songId: 1,
      verseIndex: 0,
      prompt:
          'அருணை யிறையவர்பெ ரியகோபு ரத்தில் வடபா லமர்ந்த ...... அறுமுகப் பெருமாளே.',
      choices: [
        'பொருள தளவுமரு வுறுமாய வித்தை விலைமா தர்சிங்கி ...... விடஅருட் புரிவாயே',
        '... வனச மலர்நிகர், செம்பொற் சதங்கையடி யன்பர்க்கு வந்துதவு ...... பெருமாளே.',
        'அருணை யிறையவர்பெ ரியகோபு ரத்தில் வடபா லமர்ந்த ...... அறுமுகப் பெருமாளே',
      ],
      answer:
          '... வனச மலர்நிகர், செம்பொற் சதங்கையடி யன்பர்க்கு வந்துதவு ...... பெருமாளே.',
    );
    await _pump(tester, [long], locale: const Locale('ta'));
    for (final marker in ['பொருள தளவுமரு', 'வனச மலர்நிகர்']) {
      await tester.ensureVisible(find.textContaining(marker));
      await tester.tap(find.textContaining(marker));
      await tester.pump();
    }
    await _tapCheck(tester);
    expect(find.text(_l10n.playCorrect), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('needs nothing from learning: no providers above it', (
    tester,
  ) async {
    // Pumped with no providers at all, so a round cannot read or change
    // learning progress; leaving half way simply pops.
    await _pump(tester, [_next, _order]);
    await _answer(tester, 'இரண்டாம் வரி');
    expect(tester.takeException(), isNull);
  });
}
