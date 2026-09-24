import 'package:flutter_test/flutter_test.dart';
import 'package:thiruppugazh/constants/arupadai.dart';
import 'package:thiruppugazh/services/milestone_service.dart';

void main() {
  group('detectCorpusMilestones', () {
    test('crosses exactly one threshold', () {
      final events = detectCorpusMilestones(
        previousCompletedCount: 5,
        newCompletedCount: 6,
      );
      expect(events, hasLength(1));
      expect(events.single.key, 'songs_6');
      expect(events.single.type, MilestoneType.corpusCount);
      expect(events.single.count, 6);
    });

    test('crosses none when staying below the next threshold', () {
      final events = detectCorpusMilestones(
        previousCompletedCount: 6,
        newCompletedCount: 7,
      );
      expect(events, isEmpty);
    });

    test('crosses none when the count does not change', () {
      final events = detectCorpusMilestones(
        previousCompletedCount: 108,
        newCompletedCount: 108,
      );
      expect(events, isEmpty);
    });

    test('crosses several thresholds at once on a large jump', () {
      final events = detectCorpusMilestones(
        previousCompletedCount: 20,
        newCompletedCount: 108,
      );
      expect(
        events.map((e) => e.key),
        ['songs_21', 'songs_48', 'songs_108'],
        reason: 'ascending order, one event per crossed threshold',
      );
    });

    test('reaching the final corpus threshold fires songs_1334', () {
      final events = detectCorpusMilestones(
        previousCompletedCount: 1333,
        newCompletedCount: 1334,
      );
      expect(events.single.key, 'songs_1334');
    });

    test(
      'idempotent: re-checking with the same before/after count never re-fires',
      () {
        final first = detectCorpusMilestones(
          previousCompletedCount: 107,
          newCompletedCount: 108,
        );
        expect(first, hasLength(1));

        // The count that was "new" a moment ago is now "previous" -- this
        // is exactly what a second recordCompletion call (or an app
        // restart) sees.
        final second = detectCorpusMilestones(
          previousCompletedCount: 108,
          newCompletedCount: 108,
        );
        expect(second, isEmpty);
      },
    );
  });

  group('detectArupadaiMilestones', () {
    test('fires when an abode\'s completed count reaches its songCount', () {
      final pazhani = Arupadai.abodes.firstWhere(
        (a) => a.romanizedName == 'pazhani',
      );
      final events = detectArupadaiMilestones(
        previousProgress: {pazhani.tamilName: pazhani.songCount - 1},
        newProgress: {pazhani.tamilName: pazhani.songCount},
      );
      expect(events, hasLength(1));
      expect(events.single.key, 'arupadai_pazhani');
      expect(events.single.type, MilestoneType.arupadaiAbode);
      expect(events.single.abode, pazhani);
    });

    test('does not fire for an abode still short of its songCount', () {
      final pazhani = Arupadai.abodes.firstWhere(
        (a) => a.romanizedName == 'pazhani',
      );
      final events = detectArupadaiMilestones(
        previousProgress: {pazhani.tamilName: pazhani.songCount - 2},
        newProgress: {pazhani.tamilName: pazhani.songCount - 1},
      );
      expect(events, isEmpty);
    });

    test('missing keys are treated as zero completed', () {
      final events = detectArupadaiMilestones(
        previousProgress: const {},
        newProgress: const {},
      );
      expect(events, isEmpty);
    });

    test('fires independently for each abode that completes', () {
      final progress = {
        for (final abode in Arupadai.abodes) abode.tamilName: abode.songCount,
      };
      final events = detectArupadaiMilestones(
        previousProgress: const {},
        newProgress: progress,
      );
      expect(events, hasLength(Arupadai.abodes.length));
      expect(
        events.map((e) => e.key).toSet(),
        Arupadai.abodes.map((a) => 'arupadai_${a.romanizedName}').toSet(),
      );
    });

    test(
      'idempotent: re-checking with the same before/after progress never re-fires',
      () {
        final pazhani = Arupadai.abodes.firstWhere(
          (a) => a.romanizedName == 'pazhani',
        );
        final first = detectArupadaiMilestones(
          previousProgress: {pazhani.tamilName: pazhani.songCount - 1},
          newProgress: {pazhani.tamilName: pazhani.songCount},
        );
        expect(first, hasLength(1));

        final second = detectArupadaiMilestones(
          previousProgress: {pazhani.tamilName: pazhani.songCount},
          newProgress: {pazhani.tamilName: pazhani.songCount},
        );
        expect(second, isEmpty);
      },
    );
  });

  group('corpus and abode milestones fire independently', () {
    test('a completion that is both a corpus threshold and an abode completion '
        'reports both events', () {
      final pazhani = Arupadai.abodes.firstWhere(
        (a) => a.romanizedName == 'pazhani',
      );
      final corpusEvents = detectCorpusMilestones(
        previousCompletedCount: 5,
        newCompletedCount: 6,
      );
      final abodeEvents = detectArupadaiMilestones(
        previousProgress: {pazhani.tamilName: pazhani.songCount - 1},
        newProgress: {pazhani.tamilName: pazhani.songCount},
      );
      expect(corpusEvents.single.key, 'songs_6');
      expect(abodeEvents.single.key, 'arupadai_pazhani');
    });

    test('a corpus-only completion reports no abode events', () {
      final abodeEvents = detectArupadaiMilestones(
        previousProgress: const {'unrelated place': 3},
        newProgress: const {'unrelated place': 4},
      );
      expect(abodeEvents, isEmpty);
    });
  });

  group('milestone key helpers', () {
    test('milestoneKeyForCount matches MilestoneEvent.corpusCount', () {
      expect(milestoneKeyForCount(108), 'songs_108');
      expect(MilestoneEvent.corpusCount(108).key, milestoneKeyForCount(108));
    });

    test('milestoneKeyForAbode matches MilestoneEvent.arupadaiAbode', () {
      final abode = Arupadai.abodes.first;
      expect(milestoneKeyForAbode(abode), 'arupadai_${abode.romanizedName}');
      expect(
        MilestoneEvent.arupadaiAbode(abode).key,
        milestoneKeyForAbode(abode),
      );
    });

    test('milestoneKeyForMandalam matches MilestoneEvent.mandalam', () {
      expect(milestoneKeyForMandalam(1), 'mandalam_1');
      expect(MilestoneEvent.mandalam(1).key, milestoneKeyForMandalam(1));
    });
  });

  group('detectMandalamMilestones', () {
    test('crosses mandalam_1 at exactly 48 total practice days', () {
      final events = detectMandalamMilestones(
        previousTotalDays: 47,
        newTotalDays: 48,
      );
      expect(events, hasLength(1));
      expect(events.single.key, 'mandalam_1');
      expect(events.single.type, MilestoneType.mandalam);
      expect(events.single.count, 1);
    });

    test('crosses none while still below 48 total practice days', () {
      final events = detectMandalamMilestones(
        previousTotalDays: 46,
        newTotalDays: 47,
      );
      expect(events, isEmpty);
    });

    test('crosses none when the total does not change', () {
      final events = detectMandalamMilestones(
        previousTotalDays: 48,
        newTotalDays: 48,
      );
      expect(events, isEmpty);
    });

    test('crosses mandalam_2 at 96 total practice days without re-firing '
        'mandalam_1', () {
      final events = detectMandalamMilestones(
        previousTotalDays: 95,
        newTotalDays: 96,
      );
      expect(events, hasLength(1));
      expect(events.single.key, 'mandalam_2');
    });

    test('a large jump (e.g. a restored backup) crosses several mandalams '
        'at once, in ascending order', () {
      final events = detectMandalamMilestones(
        previousTotalDays: 10,
        newTotalDays: 100,
      );
      expect(events.map((e) => e.key), ['mandalam_1', 'mandalam_2']);
    });

    test(
      'idempotent: re-checking with the same before/after total never re-fires',
      () {
        final first = detectMandalamMilestones(
          previousTotalDays: 47,
          newTotalDays: 48,
        );
        expect(first, hasLength(1));

        final second = detectMandalamMilestones(
          previousTotalDays: 48,
          newTotalDays: 48,
        );
        expect(second, isEmpty);
      },
    );

    test('is a day count, independent of the songs_48 corpus-count key', () {
      final mandalamEvents = detectMandalamMilestones(
        previousTotalDays: 47,
        newTotalDays: 48,
      );
      final corpusEvents = detectCorpusMilestones(
        previousCompletedCount: 47,
        newCompletedCount: 48,
      );
      expect(mandalamEvents.single.key, 'mandalam_1');
      expect(corpusEvents.single.key, 'songs_48');
      expect(mandalamEvents.single.key, isNot(corpusEvents.single.key));
    });
  });
}
