import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:alices_fateful_dice/services/audio_service.dart';
import 'package:alices_fateful_dice/widgets/ui_elements.dart';
import 'package:alices_fateful_dice/state/dagger_state.dart';

/// Container for roll buttons with responsive layout.
/// Shows buttons in a row on wide screens, column on narrow screens.
class DisplayRollButtons extends StatelessWidget {
  const DisplayRollButtons({
    super.key,
    required this.appState,
    required this.icon,
  });

  final DaggerheartGameState appState;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 600;

        if (wide) {
          return Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Expanded(
                child: ElevatedButtonActionRoll(appState: appState, icon: icon),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButtonAdvantageRoll(appState: appState),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButtonDisadvRoll(appState: appState),
              ),
            ],
          );
        } else {
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ElevatedButtonActionRoll(appState: appState, icon: icon),
              const SizedBox(height: 12),
              ElevatedButtonAdvantageRoll(appState: appState),
              const SizedBox(height: 12),
              ElevatedButtonDisadvRoll(appState: appState),
            ],
          );
        }
      },
    );
  }
}

/// Button for rolling with disadvantage (subtracts D6 from result).
class ElevatedButtonDisadvRoll extends StatelessWidget {
  const ElevatedButtonDisadvRoll({super.key, required this.appState});

  final DaggerheartGameState appState;

  @override
  Widget build(BuildContext context) {
    return GameButton(
      onPressed: () {
        context.read<AudioService>().onDiceRoll();
        var advantage = false;
        appState.rollD12HopeFear(advantage);
      },
      icon: const Icon(Icons.arrow_downward),
      label: 'Disadvantage',
    );
  }
}

/// Button for rolling with advantage (adds D6 to result).
class ElevatedButtonAdvantageRoll extends StatelessWidget {
  const ElevatedButtonAdvantageRoll({super.key, required this.appState});

  final DaggerheartGameState appState;

  @override
  Widget build(BuildContext context) {
    return GameButton(
      onPressed: () {
        context.read<AudioService>().onDiceRoll();
        var advantage = true;
        appState.rollD12HopeFear(advantage);
      },
      icon: const Icon(Icons.arrow_upward),
      label: 'Advantage',
    );
  }
}

/// Button for normal action roll (Hope + Fear, no D6 modifier).
class ElevatedButtonActionRoll extends StatelessWidget {
  const ElevatedButtonActionRoll({
    super.key,
    required this.appState,
    required this.icon,
  });

  final DaggerheartGameState appState;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return GameButton(
      onPressed: () {
        context.read<AudioService>().onDiceRoll();
        bool? advantage; // normal roll
        appState.rollD12HopeFear(advantage);
      },
      icon: Icon(icon),
      label: 'Action Roll',
    );
  }
}
