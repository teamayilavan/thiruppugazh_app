import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:thiruppugazh/l10n/app_localizations.dart';
import 'package:thiruppugazh/services/backup_service.dart';

void main() {
  for (final language in const ['en', 'ta']) {
    test('the learning line comes before the question, $language', () {
      final l10n = lookupAppLocalizations(Locale(language));
      final detail = l10n.importConfirmationDetailedMessage(3, 3, 2, 3, 2, 'd');
      final learning = l10n.importConfirmationLearning(2);
      final text = importConfirmationText(detail, learning);
      final question = detail.split('\n\n').last;
      expect(text, endsWith('$learning\n\n$question'));
      expect(importConfirmationText(detail, null), detail);
    });
  }
}
