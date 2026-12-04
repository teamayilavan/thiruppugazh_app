import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thiruppugazh/ui/widgets/card_group.dart';

void main() {
  group('cardRowShape', () {
    BorderRadius? radiusOf(int index, int count) =>
        (cardRowShape(index, count) as RoundedRectangleBorder?)?.borderRadius
            as BorderRadius?;

    test('rounds the top of the first row and the bottom of the last', () {
      expect(radiusOf(0, 3)!.topLeft, const Radius.circular(16));
      expect(radiusOf(0, 3)!.bottomLeft, Radius.zero);
      expect(radiusOf(2, 3)!.bottomRight, const Radius.circular(16));
      expect(radiusOf(2, 3)!.topRight, Radius.zero);
    });

    test('leaves middle rows square', () {
      expect(cardRowShape(1, 3), isNull);
    });

    test('rounds a single row on both ends', () {
      final r = radiusOf(0, 1)!;
      expect(r.topLeft, const Radius.circular(16));
      expect(r.bottomLeft, const Radius.circular(16));
    });
  });
}
