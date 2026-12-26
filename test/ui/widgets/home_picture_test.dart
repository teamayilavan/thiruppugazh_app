import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thiruppugazh/constants/app_constants.dart';
import 'package:thiruppugazh/ui/widgets/home_picture.dart';

void main() {
  setUp(HomePicture.restartForTesting);
  tearDown(HomePicture.restartForTesting);

  Future<String> shown(WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: HomePicture(height: 350)));
    await tester.pumpAndSettle();
    final image = tester.widget<Image>(find.byType(Image)).image;
    return ((image as ResizeImage).imageProvider as AssetImage).assetName;
  }

  testWidgets('each start shows the next picture, and all come round', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final seen = <String>[];
    for (var i = 0; i < HomePicture.pictures.length + 1; i++) {
      HomePicture.restartForTesting();
      seen.add(await shown(tester));
      await tester.pumpWidget(const SizedBox());
    }
    expect(seen, [...HomePicture.pictures, HomePicture.pictures.first]);
  });

  testWidgets('it stays the same while the app is open', (tester) async {
    SharedPreferences.setMockInitialValues({
      AppConstants.homePicturePrefsKey: 2,
    });
    final first = await shown(tester);
    await tester.pumpWidget(const SizedBox());
    expect(await shown(tester), first);
    expect(first, HomePicture.pictures[3]);
  });

  testWidgets('a saved number out of range still shows a picture', (
    tester,
  ) async {
    for (final bad in [-50, 999]) {
      SharedPreferences.setMockInitialValues({
        AppConstants.homePicturePrefsKey: bad,
      });
      HomePicture.restartForTesting();
      expect(HomePicture.pictures, contains(await shown(tester)));
      await tester.pumpWidget(const SizedBox());
    }
  });

  test('the clock is white on the dark pictures, dark on the light ones', () {
    Brightness? icons(String name) => HomePicture.statusBarOver(
      'assets/images/home/$name.webp',
    )!.statusBarIconBrightness;
    for (final dark in ['blessing', 'peacock', 'lotus_blue', 'lotus_green']) {
      expect(icons(dark), Brightness.light, reason: dark);
    }
    expect(icons('watercolour'), Brightness.dark);
    expect(icons('child'), Brightness.dark);
  });

  test('every picture is in the app', () {
    for (final p in HomePicture.pictures) {
      expect(File(p).existsSync(), isTrue, reason: p);
    }
  });
}
