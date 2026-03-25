import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'package:rive/rive.dart';
import 'package:alices_fateful_dice/widgets/dice.dart' as dice;
import 'package:alices_fateful_dice/widgets/rive_simple_asset.dart';
import 'package:alices_fateful_dice/widgets/animated_die_roll.dart';


class BigD20Roll extends StatelessWidget {
  // A widget that displays a big d20 with the current roll in the center.
  // Uses the Rive package to display the d20 image.

  final double maxSize;

  const BigD20Roll({
    super.key,
    this.maxSize = 175,
    required this.currentD20roll,
    required this.currentD20die,
    this.isChosen = false, // default to false
    this.glowColor,
    this.rollCounter = 0,
  });
  final bool isChosen; // if this die was the chosen one in an advantage/disadvantage roll
  final Color? glowColor; // optional glow color
  final int currentD20roll;
  final dice.D20Die currentD20die;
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

    // Add colored glow if needed
    if (isChosen && glowColor != null) {
      shadows.add(
        Shadow(
          offset: Offset(0, 0),
          blurRadius: 60,
          color: glowColor!.withValues(alpha: 1.0),
        ),
      );
      shadows.add(
        Shadow(
          offset: Offset(0, 0),
          blurRadius: 30,
          color: glowColor!.withValues(alpha: 0.7),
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
            child: ClipRect(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // White glow behind black die for dark theme visibility
                  if (currentD20die.rivAsset.contains('black'))
                    Center(
                      child: Container(
                        width: size * 1.0,
                        height: size * 1.0,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              Colors.white.withValues(alpha: 0.8),
                              Colors.white.withValues(alpha: 0.3),
                              Colors.white.withValues(alpha: 0.0),
                            ],
                            stops: [0.0, 0.5, 1.0],
                          ),
                        ),
                      ),
                    ),
                  // Background Rive animation constrained by box
                  Positioned.fill(
                    child: SizedBox(
                      width: size,
                      height: size,
                      child: RiveSimpleAsset(
                        assetPath: currentD20die.rivAsset,
                        fit: Fit.contain,
                      ),
                    ),
                  ),
                  // Overlay the roll number, centered and scaled
                  Center(
                    child: Text(
                      currentD20roll == 0 ? '' : '$currentD20roll',
                      style: scaledStyle,
                      semanticsLabel: currentD20roll.toString(),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    });
  }
}



