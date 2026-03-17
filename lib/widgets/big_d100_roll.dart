import 'package:flutter/material.dart';
import 'package:alices_fateful_dice/widgets/dice.dart' as dice;
import 'package:alices_fateful_dice/widgets/animated_die_roll.dart';
import 'dart:math' as math;


class BigD100Roll extends StatelessWidget {
  // A widget that displays a big d100 with the current roll in the center.
  // Uses the Rive package to display the d100 image.
  const BigD100Roll({
    super.key,
    this.maxSize = 175,
    required this.currentD100roll,
    required this.currentD100die,
    this.isChosen = false, // default to false
    this.glowColor,
    this.rollCounter = 0,
  });
  final double maxSize;
  final bool isChosen; // if this die was the chosen one in an advantage/disadvantage roll
  final Color? glowColor; // optional glow color
  final int currentD100roll;
  final dice.D100Die currentD100die;
  final int rollCounter;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);       

    Color shadowColor = Colors.black; // default shadow color
    // Compose the shadows list
    if (isChosen && glowColor != null) {
      //print('isChosen is true');
      shadowColor = glowColor!;
    } 
    final shadows = <Shadow>[
      Shadow(
        offset: Offset(0, 0),
        blurRadius: 4,
        color: shadowColor,
      ),
      Shadow(
        offset: Offset(1, 1),
        blurRadius: 2,
        color: shadowColor,
      ),
      Shadow(
        offset: Offset(-1, -1),
        blurRadius: 2,
        color: shadowColor,
      ),
      Shadow(
        offset: Offset(1, -1),
        blurRadius: 2,
        color: shadowColor,
      ),
      Shadow(
        offset: Offset(-1, 1),
        blurRadius: 2,
        color: shadowColor,
      ),
    ];
    if (isChosen && glowColor != null) {     // Add colored glow if needed
      shadows.add(
        Shadow(
          offset: Offset(0, 0),
          blurRadius: 60,
          color: glowColor!.withAlpha(100),
        ),
      );
      shadows.add(
        Shadow(
          offset: Offset(0, 0),
          blurRadius: 30,
          color: glowColor!.withAlpha(70),
        ),
      );
      }

    final style = theme.textTheme.displayMedium!.copyWith(
      color: Colors.white,
      shadows: shadows,
    );

    return LayoutBuilder(builder: (context, constraints) {
      // Choose the smaller dimension to fit both width and height.
      final maxAvailable = math.min(constraints.maxWidth, constraints.maxHeight);
      // Use most of the available space but cap to maxSize
      final size = math.min(maxAvailable * 0.9, maxSize);

      // Scale text size relative to die size
      final fontSize = size * 0.32;
      final scaledStyle = style.copyWith(fontSize: fontSize);

      return Center(
        child: AnimatedDieRoll(
          rollCounter: rollCounter,
          child: SizedBox(
            width: size,
            height: size,
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Background PNG image of the d100 constrained by box
                Positioned.fill(
                  child: Image.asset(
                    currentD100die.imageAsset,
                    fit: BoxFit.contain,
                    semanticLabel: 'D100 die',
                  ),
                ),
                // Overlay the roll number, centered and scaled
                Center(
                  child: Text(
                    currentD100roll == 0 ? '' : '$currentD100roll',
                    style: scaledStyle,
                    semanticsLabel: currentD100roll.toString(),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    });
  }
}