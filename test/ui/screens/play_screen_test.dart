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

/// The mark on one choice card.
Finder _mark(String choice, IconData icon) => find.descendant(
  of: find.byKey(ValueKey('play_choice_$choice')),
  matching: find.byIcon(icon),
);

void main() {
  testWidgets('a right answer is marked and Next appears', (tester) async {
    await _pump(tester, [_next]);
    expect(find.text(_l10n.playNextLine), findsOneWidget);
    expect(find.text(_l10n.playNext), findsNothing);

    await tester.tap(find.text('இரண்டாம் வரி'));
    await tester.pump();

    expect(_mark('இரண்டாம் வரி', Icons.check_circle), findsOneWidget);
    expect(find.byIcon(Icons.cancel), findsNothing);
    expect(find.text(_l10n.playNext), findsOneWidget);
    // The full text: the prompt and its next line together.
    expect(find.text('முதல் வரி\nஇரண்டாம் வரி'), findsOneWidget);
  });

  testWidgets('a wrong answer shows the cross on it and the right one', (
    tester,
  ) async {
    await _pump(tester, [_next]);
    await tester.tap(find.text('நான்காம் வரி'));
    await tester.pump();

    expect(_mark('நான்காம் வரி', Icons.cancel), findsOneWidget);
    expect(_mark('இரண்டாம் வரி', Icons.check_circle), findsOneWidget);
    expect(find.text('முதல் வரி\nஇரண்டாம் வரி'), findsOneWidget);
    // Answered: further taps change nothing.
    await tester.tap(find.text('மூன்றாம் வரி'));
    await tester.pump();
    expect(_mark('மூன்றாம் வரி', Icons.cancel), findsNothing);
    expect(_mark('நான்காம் வரி', Icons.cancel), findsOneWidget);
  });

  testWidgets('order: taps number the lines, a second tap undoes', (
    tester,
  ) async {
    await _pump(tester, [_order]);
    expect(find.text(_l10n.playCheck), findsNothing);

    for (final line in ['வரி அ', 'வரி ஆ', 'வரி இ']) {
      await tester.tap(find.text(line));
      await tester.pump();
    }
    expect(find.text('3'), findsOneWidget);

    // Undo from the second: it and the third are cleared.
    await tester.tap(find.text('வரி ஆ'));
    await tester.pump();
    expect(find.text('1'), findsOneWidget);
    expect(find.text('2'), findsNothing);
    expect(find.text('3'), findsNothing);
    expect(find.text(_l10n.playCheck), findsNothing);

    for (final line in ['வரி ஆ', 'வரி இ', 'வரி ஈ']) {
      await tester.tap(find.text(line));
      await tester.pump();
    }
    expect(find.text(_l10n.playCheck), findsOneWidget);
    await tester.tap(find.text(_l10n.playCheck));
    await tester.pump();
    expect(find.text(_l10n.playCorrect), findsOneWidget);
    expect(find.text(_l10n.playNext), findsOneWidget);
  });

  testWidgets('the end shows the score, the missed lines and Play again', (
    tester,
  ) async {
    final rounds = await _pump(tester, [_next, _order]);
    expect(rounds, 0);
    expect(find.text(_l10n.learnCardOf(1, 2)), findsOneWidget);

    await tester.tap(find.text('மூன்றாம் வரி')); // wrong
    await tester.pump();
    await tester.tap(find.text(_l10n.playNext));
    await tester.pump();
    expect(find.text(_l10n.learnCardOf(2, 2)), findsOneWidget);

    for (final line in _order.answer) {
      await tester.tap(find.text(line));
      await tester.pump();
    }
    await tester.tap(find.text(_l10n.playCheck));
    await tester.pump();
    await tester.tap(find.text(_l10n.playNext));
    await tester.pump();

    expect(find.text(_l10n.playResult(1, 2)), findsOneWidget);
    expect(find.text(_l10n.playMissed), findsOneWidget);
    expect(find.text('முதல் வரி\nஇரண்டாம் வரி'), findsOneWidget);

    await tester.tap(find.text(_l10n.playAgain));
    await tester.pump();
    expect(find.text(_l10n.learnCardOf(1, 2)), findsOneWidget);
  });

  testWidgets('all right: he celebrates', (tester) async {
    await _pump(tester, [_next]);
    await tester.tap(find.text('இரண்டாம் வரி'));
    await tester.pump();
    await tester.tap(find.text(_l10n.playNext));
    await tester.pump();
    expect(
      tester.widget<MascotFace>(find.byType(MascotFace)).face,
      Mascot.winning,
    );
  });

  testWidgets('half right: well done; mostly missed: do not worry', (
    tester,
  ) async {
    Mascot face() =>
        tester.widget<MascotFace>(find.byType(MascotFace)).face;
    for (final (answers, expected) in [
      (['இரண்டாம் வரி', 'மூன்றாம் வரி'], Mascot.wellDone),
      (['மூன்றாம் வரி', 'மூன்றாம் வரி'], Mascot.dontWorry),
    ]) {
      await _pump(tester, [_next, _next]);
      for (final answer in answers) {
        await tester.tap(find.text(answer));
        await tester.pump();
        await tester.tap(find.text(_l10n.playNext));
        await tester.pump();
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
    await tester.tap(find.text('மூன்றாம் வரி'));
    await tester.pump();
    await tester.tap(find.text(_l10n.playNext));
    await tester.pump();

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
    await tester.tap(find.textContaining('வனச மலர்நிகர்'));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  testWidgets('needs nothing from learning: no providers above it', (
    tester,
  ) async {
    // Pumped with no providers at all, so a round cannot read or change
    // learning progress; leaving half way simply pops.
    await _pump(tester, [_next, _order]);
    await tester.tap(find.text('இரண்டாம் வரி'));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
}
