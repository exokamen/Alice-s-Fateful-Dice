import 'package:flutter_test/flutter_test.dart';
import 'package:alices_fateful_dice/state/coc_state.dart';

void main() {
  group('CoCGameState', () {
    late CoCGameState state;
    setUp(() => state = CoCGameState());

    test('rollD100Normal updates state', () {
      state.rollD100Normal();
      expect(state.currentD100roll, inInclusiveRange(1, 100));
      expect(state.showAdvantageD100, isNull);
    });

    test('rollD100WithAdvantage selects min (lower is better)', () {
      state.rollD100WithAdvantage();
      expect(state.showAdvantageD100, isTrue);
      expect(state.currentD100roll, equals(
        state.advRoll1D100! < state.advRoll2D100! ? state.advRoll1D100 : state.advRoll2D100
      ));
    });

    test('rollD100WithDisadvantage selects max', () {
      state.rollD100WithDisadvantage();
      expect(state.showAdvantageD100, isFalse);
      expect(state.currentD100roll, equals(
        state.advRoll1D100! > state.advRoll2D100! ? state.advRoll1D100 : state.advRoll2D100
      ));
    });

    test('dice pool has 8 dice', () {
      expect(state.dicePoolD100.length, equals(8));
    });

    test('notifies listeners', () {
      var notified = false;
      state.addListener(() => notified = true);
      state.rollD100Normal();
      expect(notified, isTrue);
    });
  });
}
