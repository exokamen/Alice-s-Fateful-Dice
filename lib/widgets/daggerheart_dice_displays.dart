import 'package:flutter/material.dart';
import 'package:alices_fateful_dice/widgets/dice.dart' as dice;
import 'package:alices_fateful_dice/state/dagger_state.dart';
import 'package:alices_fateful_dice/widgets/animated_die_roll.dart';

/// Displays the Hope D12 die with the current roll value overlaid.
class DisplayHopeD12 extends StatelessWidget {
  const DisplayHopeD12({
    super.key,
    required this.d12Hope,
    required this.appState,
    this.size = 150,
    this.rollCounter = 0,
  });

  final dice.D12Die d12Hope;
  final DaggerheartGameState appState;
  final double size;
  final int rollCounter;

  @override
  Widget build(BuildContext context) {
    final fontSize = size * 0.32;
    return AnimatedDieRoll(
      rollCounter: rollCounter,
      child: SizedBox(
        width: size,
        height: size,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Image.asset(d12Hope.pngAsset, fit: BoxFit.contain, semanticLabel: 'Hope D12 die'),
            Text(
              appState.currentD12HopeRoll == 0
                  ? ''
                  : '${appState.currentD12HopeRoll}  ',
              semanticsLabel: appState.currentD12HopeRoll == 0 ? 'No roll yet' : 'Hope roll: ${appState.currentD12HopeRoll}',
              style: TextStyle(
                fontSize: fontSize,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                shadows: const [
                  Shadow(
                    offset: Offset(0, 0),
                    blurRadius: 8,
                    color: Colors.black,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Displays the Fear D12 die with the current roll value overlaid.
class DisplayFearD12 extends StatelessWidget {
  const DisplayFearD12({
    super.key,
    required this.d12Fear,
    required this.appState,
    this.size = 125,
    this.rollCounter = 0,
  });

  final dice.D12Die d12Fear;
  final DaggerheartGameState appState;
  final double size;
  final int rollCounter;

  @override
  Widget build(BuildContext context) {
    final fontSize = size * 0.32;
    return AnimatedDieRoll(
      rollCounter: rollCounter,
      child: SizedBox(
        width: size,
        height: size,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Image.asset(d12Fear.pngAsset, fit: BoxFit.contain, semanticLabel: 'Fear D12 die'),
            Text(
              appState.currentD12FearRoll == 0
                  ? ''
                  : '${appState.currentD12FearRoll}  ',
              semanticsLabel: appState.currentD12FearRoll == 0 ? 'No roll yet' : 'Fear roll: ${appState.currentD12FearRoll}',
              style: TextStyle(
                fontSize: fontSize,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                shadows: const [
                  Shadow(
                    offset: Offset(0, 0),
                    blurRadius: 8,
                    color: Colors.black,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Displays the D6 die for advantage/disadvantage rolls.
/// Shows + for advantage, - for disadvantage.
class DisplayAdvDisD6 extends StatelessWidget {
  const DisplayAdvDisD6({
    super.key,
    required this.advantage,
    required this.appState,
    this.size = 100,
    this.rollCounter = 0,
  });

  final bool? advantage;
  final DaggerheartGameState appState;
  final double size;
  final int rollCounter;

  @override
  Widget build(BuildContext context) {
    final fontSize = size * 0.32;
    return AnimatedDieRoll(
      rollCounter: rollCounter,
      child: SizedBox(
        width: size,
        height: size,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Image.asset('assets/d6.png', fit: BoxFit.contain, semanticLabel: 'D6 modifier die'),
            if (appState.d12rollsHopeFear.isNotEmpty)
              Text(
                advantage == true
                    ? '+${appState.d12rollsHopeFear.last.rollD6 ?? 0}  '
                    : '${appState.d12rollsHopeFear.last.rollD6 != null
                          ? appState.d12rollsHopeFear.last.rollD6! < 0
                                ? appState.d12rollsHopeFear.last.rollD6
                                : '+${appState.d12rollsHopeFear.last.rollD6}'
                          : ''}  ',
                style: TextStyle(
                  fontSize: fontSize,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  shadows: const [
                    Shadow(
                      offset: Offset(0, 0),
                      blurRadius: 8,
                      color: Colors.black,
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
