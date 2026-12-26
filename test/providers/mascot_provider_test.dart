import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thiruppugazh/constants/app_constants.dart';
import 'package:thiruppugazh/providers/mascot_provider.dart';

void main() {
  test('is on until the user turns it off', () async {
    SharedPreferences.setMockInitialValues({});
    final provider = MascotProvider();
    await provider.ready;
    expect(provider.enabled, isTrue);
  });

  test('remembers the choice across launches', () async {
    SharedPreferences.setMockInitialValues({});
    final first = MascotProvider();
    await first.ready;
    await first.setEnabled(false);

    final second = MascotProvider();
    await second.ready;
    expect(second.enabled, isFalse);
  });

  test('reads a saved value', () async {
    SharedPreferences.setMockInitialValues({
      AppConstants.showMascotPrefsKey: false,
    });
    final provider = MascotProvider();
    await provider.ready;
    expect(provider.enabled, isFalse);
  });

  test('an unreadable saved value falls back to on', () async {
    SharedPreferences.setMockInitialValues({
      AppConstants.showMascotPrefsKey: 'not a bool',
    });
    final provider = MascotProvider();
    await provider.ready;
    expect(provider.enabled, isTrue);
  });

  test('tells listeners only when the value changes', () async {
    SharedPreferences.setMockInitialValues({});
    final provider = MascotProvider();
    await provider.ready;
    var calls = 0;
    provider.addListener(() => calls++);

    await provider.setEnabled(false);
    await provider.setEnabled(false);
    await provider.setEnabled(true);
    expect(calls, 2);
  });

  test('uses a new preference key, not an existing one', () {
    expect(AppConstants.showMascotPrefsKey, 'show_mascot');
  });
}
