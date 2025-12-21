import 'package:flutter_test/flutter_test.dart';
import 'package:alices_fateful_dice/widgets/dice.dart';

void main() {
  group('Die class', () {
    test('Die.numeric creates correct number of faces', () {
      final d6 = Die<int>.numeric(6);
      expect(d6.sides, equals(6));
      expect(d6.faces, equals([1, 2, 3, 4, 5, 6]));
    });

    test('Die.numeric throws for invalid sides', () {
      expect(() => Die<int>.numeric(0), throwsArgumentError);
    });

    test('Die constructor throws for empty faces', () {
      expect(() => Die<int>([]), throwsArgumentError);
    });
  });

  group('D20Die', () {
    test('has 20 sides and rolls 1-20', () {
      final d20 = D20Die();
      expect(d20.sides, equals(20));
      for (var i = 0; i < 100; i++) {
        expect(d20.roll(), inInclusiveRange(1, 20));
      }
    });
  });

  group('D100Die', () {
    test('has 100 sides and rolls 1-100', () {
      final d100 = D100Die();
      expect(d100.sides, equals(100));
      for (var i = 0; i < 100; i++) {
        expect(d100.roll(), inInclusiveRange(1, 100));
      }
    });
  });

  group('D12Die', () {
    test('has 12 sides and rolls 1-12', () {
      final d12 = D12Die();
      expect(d12.sides, equals(12));
      for (var i = 0; i < 100; i++) {
        expect(d12.roll(), inInclusiveRange(1, 12));
      }
    });
  });

  group('D6Die', () {
    test('has 6 sides and rolls 1-6', () {
      final d6 = D6Die();
      expect(d6.sides, equals(6));
      for (var i = 0; i < 100; i++) {
        expect(d6.roll(), inInclusiveRange(1, 6));
      }
    });
  });
}
