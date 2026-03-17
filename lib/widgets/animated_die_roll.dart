import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Wraps any die display widget and applies a shake + bounce animation
/// whenever [rollCounter] changes.
///
/// Animation phases:
/// 1. Shake (0–40%): oscillating rotation ±12°
/// 2. Scale bounce (40–80%): scale 1.0 → 1.15 → 1.0
/// 3. Settle (80–100%): ease out to rest
class AnimatedDieRoll extends StatefulWidget {
  const AnimatedDieRoll({
    super.key,
    required this.child,
    required this.rollCounter,
  });

  final Widget child;
  final int rollCounter;

  @override
  State<AnimatedDieRoll> createState() => _AnimatedDieRollState();
}

class _AnimatedDieRollState extends State<AnimatedDieRoll>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _rotation;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 450),
      vsync: this,
    );

    // Shake phase: 0.0–0.5 of animation, oscillate rotation
    _rotation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.5, curve: Curves.easeOut),
      ),
    );

    // Scale bounce: 0.2–1.0 of animation
    _scale = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 1.0, end: 1.15)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 30,
      ),
      TweenSequenceItem(
        tween: Tween(begin: 1.15, end: 1.0)
            .chain(CurveTween(curve: Curves.elasticOut)),
        weight: 70,
      ),
    ]).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.2, 1.0),
      ),
    );
    // Animate immediately if this widget is created after a roll has happened
    // (e.g., widget tree changed from 1 die to 2 dice on advantage switch).
    if (widget.rollCounter > 0) {
      _controller.forward(from: 0);
    }
  }

  @override
  void didUpdateWidget(AnimatedDieRoll oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.rollCounter != oldWidget.rollCounter && widget.rollCounter > 0) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) {
        // Oscillate rotation: sin(t * 4π) gives 2 full oscillations during shake phase
        final rotationAngle =
            math.sin(_rotation.value * 4 * math.pi) * 0.2; // ±~12°
        final scale = _scale.value;

        return Transform.scale(
          scale: scale,
          child: Transform.rotate(
            angle: rotationAngle,
            child: child,
          ),
        );
      },
    );
  }
}
