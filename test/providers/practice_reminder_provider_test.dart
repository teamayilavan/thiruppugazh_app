import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thiruppugazh/constants/app_constants.dart';
import 'package:thiruppugazh/data/models/learning_models.dart';
import 'package:thiruppugazh/data/models/song_model.dart';
import 'package:thiruppugazh/providers/learning_provider.dart';
import 'package:thiruppugazh/providers/practice_reminder_provider.dart';
import 'package:thiruppugazh/services/learning_scheduler.dart';
import 'package:thiruppugazh/services/reminder_notification_service.dart';

import '../support/fake_learning_store.dart';
import '../support/fake_song_repo.dart';
import '../support/learning_fixtures.dart';

class _FakeService extends ReminderNotificationService {
  _FakeService({this.granted = true});

  final bool granted;
  final List<String> calls = [];
  bool fail = false;
  bool Function(DateTime)? lastHasPractice;
  TimeOfDay? lastTime;
  String? lastBody;

  @override
  Future<bool> requestPermission() async => granted;

  @override
  Future<bool> schedulePractice(
    TimeOfDay time, {
    required bool Function(DateTime at) hasPractice,
    required String title,
    required String body,
  }) async {
    calls.add('schedule');
    lastHasPractice = hasPractice;
    lastTime = time;
    lastBody = body;
    return !fail;
  }

  @override
  Future<void> cancelPractice() async => calls.add('cancel');
}

class _Repo extends FakeSongRepo {
  @override
  Future<List<Song>> getSongsByIds(List<int> ids) async => [
    for (final id in ids)
      learningSong(
        id: id,
        lyrics: [for (var i = 0; i < 16; i++) 'வரி ${'க' * (i + 1)}'],
      ),
  ];
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _FakeService service;
  late LearningProvider learning;
  var now = DateTime(2027, 1, 10, 9);

  Future<PracticeReminderProvider> make({bool granted = true}) async {
    service = _FakeService(granted: granted);
    learning = LearningProvider(
      store: FakeLearningStore(),
      songs: _Repo(),
      clock: () => now,
    );
    await learning.ready;
    final p = PracticeReminderProvider(
      notificationService: service,
      clock: () => now,
    );
    await p.ready;
    p.learning = learning;
    await p.synced;
    return p;
  }

  Future<void> learningChanged(PracticeReminderProvider p) async {
    p.learning = learning;
    await p.synced;
  }

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    now = DateTime(2027, 1, 10, 9);
  });

  test('off by default, at 7 in the evening, and sends nothing', () async {
    final p = await make();
    expect(p.enabled, isFalse);
    expect(p.time, const TimeOfDay(hour: 19, minute: 0));
    expect(service.calls, isEmpty);
  });

  test('on, with nothing being learned, sends nothing', () async {
    final p = await make();
    expect(await p.enable(), isTrue);
    expect(service.calls, isEmpty);
  });

  test('on, with verses to practise, reminds from today', () async {
    final p = await make();
    await p.enable();
    await learning.setRange(1, 0, null);
    await learningChanged(p);
    expect(service.calls, ['schedule']);
    expect(service.lastHasPractice!(DateTime(2027, 1, 10, 19)), isTrue);
    expect(service.lastBody, isNotEmpty);
  });

  test("once today's practice is done, today is skipped", () async {
    final p = await make();
    await p.enable();
    await learning.setRange(1, 0, null);
    await learningChanged(p);
    await learning.saveNewVerse(1, 0);
    await learning.saveNewVerse(1, 1);
    await learningChanged(p);
    expect(service.calls, ['schedule', 'schedule']);
    expect(service.lastHasPractice!(DateTime(2027, 1, 10, 19)), isFalse);
    expect(service.lastHasPractice!(DateTime(2027, 1, 11, 19)), isTrue);
  });

  test('days before the next verse comes due are not reminded', () async {
    final p = await make();
    await p.enable();
    await learning.setRange(1, 0, 0);
    await learning.saveNewVerse(1, 0);
    now = DateTime(2027, 1, 11, 9);
    await learning.saveRating(1, 0, Rating.good);
    await learningChanged(p);
    // Box 2: due on the 14th.
    expect(service.lastHasPractice!(DateTime(2027, 1, 13, 19)), isFalse);
    expect(service.lastHasPractice!(DateTime(2027, 1, 14, 19)), isTrue);
  });

  test('the same state does not schedule again', () async {
    final p = await make();
    await p.enable();
    await learning.setRange(1, 0, null);
    await learningChanged(p);
    await learningChanged(p);
    expect(service.calls, ['schedule']);
  });

  test('a failed scheduling is tried again', () async {
    final p = await make();
    await p.enable();
    service.fail = true;
    await learning.setRange(1, 0, null);
    await learningChanged(p);
    service.fail = false;
    await learningChanged(p);
    await learningChanged(p);
    expect(service.calls, ['schedule', 'schedule']);
  });

  testWidgets('plans when the app opens, with no page reading it', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      AppConstants.practiceReminderEnabledPrefsKey: true,
    });
    final store = FakeLearningStore();
    store.learning[1] = LearningSong(songId: 1, addedAt: now);
    final opened = _FakeService();
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(
            create: (_) => LearningProvider(store: store, songs: _Repo()),
          ),
          practiceReminderProvider(notificationService: opened),
        ],
        child: const SizedBox(),
      ),
    );
    for (var i = 0; i < 5; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump(const Duration(milliseconds: 20));
    }
    expect(opened.calls, ['schedule']);
  });

  test('pausing every song cancels; turning off cancels', () async {
    final p = await make();
    await p.enable();
    await learning.setRange(1, 0, null);
    await learningChanged(p);
    await learning.setPaused(1, true);
    await learningChanged(p);
    expect(service.calls.last, 'cancel');
    await learning.setPaused(1, false);
    await learningChanged(p);
    expect(service.calls.last, 'schedule');
    await p.disable();
    expect(service.calls.last, 'cancel');
    expect(p.enabled, isFalse);
  });

  test('a new time is saved and used', () async {
    final p = await make();
    await p.enable();
    await learning.setRange(1, 0, null);
    await learningChanged(p);
    await p.setTime(const TimeOfDay(hour: 6, minute: 30));
    expect(service.lastTime, const TimeOfDay(hour: 6, minute: 30));
    final again = PracticeReminderProvider(notificationService: _FakeService());
    await again.ready;
    expect(again.enabled, isTrue);
    expect(again.time, const TimeOfDay(hour: 6, minute: 30));
  });

  test('permission refused leaves it off', () async {
    final p = await make(granted: false);
    expect(await p.enable(), isFalse);
    expect(p.enabled, isFalse);
  });
}
