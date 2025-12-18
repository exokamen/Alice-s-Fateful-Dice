import 'package:flutter_test/flutter_test.dart';
import 'package:gabys_wonderful_app/state/dnd_state.dart';
import 'package:gabys_wonderful_app/widgets/dice.dart';

void main() {
  group('DnDGameState', () {
    late DnDGameState state;
    setUp(() => state = DnDGameState());

    test('rollD20Normal updates state', () {
      state.rollD20Normal();
      expect(state.currentD20roll, inInclusiveRange(1, 20));
      expect(state.showAdvantage, isNull);
      expect(state.d20rolls.length, equals(1));
    });

    test('rollD20WithAdvantage selects max', () {
      state.rollD20WithAdvantage();
      expect(state.showAdvantage, isTrue);
      expect(state.currentD20roll, equals(
        state.advRoll1! > state.advRoll2! ? state.advRoll1 : state.advRoll2
      ));
    });

    test('rollD20WithDisadvantage selects min', () {
      state.rollD20WithDisadvantage();
      expect(state.showAdvantage, isFalse);
      expect(state.currentD20roll, equals(
        state.advRoll1! < state.advRoll2! ? state.advRoll1 : state.advRoll2
      ));
    });

    test('dice pool has 8 dice', () {
      expect(state.dicePool.length, equals(8));
    });

    test('jailDie adds to jail', () {
      final die = D20Die();
      state.jailDie(die);
      expect(state.diceJail, contains(die));
    });

    test('addDamageRoll caps at 11', () {
      for (var i = 0; i < 15; i++) {
        state.addDamageRoll(RollDnDDamage(i, i, 0, 0, 6, 1, [i]));
      }
      expect(state.last10DamageRolls.length, equals(11));
    });

    test('notifies listeners', () {
      var notified = false;
      state.addListener(() => notified = true);
      state.rollD20Normal();
      expect(notified, isTrue);
    });
  });
}
