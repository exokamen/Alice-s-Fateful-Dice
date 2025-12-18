import 'package:flutter_test/flutter_test.dart';
import 'package:gabys_wonderful_app/state/dagger_state.dart';

void main() {
  group('DaggerheartGameState', () {
    late DaggerheartGameState state;
    setUp(() => state = DaggerheartGameState());

    test('rollD12HopeFear normal updates state', () {
      state.rollD12HopeFear(null);
      expect(state.currentD12HopeRoll, inInclusiveRange(1, 12));
      expect(state.currentD12FearRoll, inInclusiveRange(1, 12));
      expect(state.d12rollsHopeFear.first.rollD6, equals(0));
    });

    test('advantage adds positive D6', () {
      state.rollD12HopeFear(true);
      expect(state.d12rollsHopeFear.first.rollD6, inInclusiveRange(1, 6));
    });

    test('disadvantage adds negative D6', () {
      state.rollD12HopeFear(false);
      expect(state.d12rollsHopeFear.first.rollD6, inInclusiveRange(-6, -1));
    });

    test('notifies listeners', () {
      var notified = false;
      state.addListener(() => notified = true);
      state.rollD12HopeFear(null);
      expect(notified, isTrue);
    });
  });
}
