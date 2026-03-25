import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

enum CritType { success, failure }

/// Wraps a child widget and applies a celebratory or scary shake animation
/// with haptic feedback when [critType] changes to a non-null value.
///
/// - [critType]: set to CritType.success for nat 20 / crit success,
///   CritType.failure for nat 1 / crit failure, null for normal rolls.
/// - [rollCounter]: used to detect when a new roll occurs.
class CritShake extends StatefulWidget {
  const CritShake({
    super.key,
    required this.child,
    required this.critType,
    required this.rollCounter,
  });

  final Widget child;
  final CritType? critType;
  final int rollCounter;

  @override
  State<CritShake> createState() => _CritShakeState();
}

class _CritShakeState extends State<CritShake>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  CritType? _activeCritType;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
  }

  @override
  void didUpdateWidget(CritShake oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.rollCounter != oldWidget.rollCounter &&
        widget.critType != null) {
      _activeCritType = widget.critType;
      _triggerEffect();
    }
  }

  void _triggerEffect() {
    // Haptic feedback
    if (_activeCritType == CritType.success) {
      HapticFeedback.heavyImpact();
    } else {
      HapticFeedback.vibrate();
    }

    _controller.forward(from: 0);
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
        if (!_controller.isAnimating) return child!;

        final t = _controller.value;
        final isSuccess = _activeCritType == CritType.success;

        if (isSuccess) {
          // Celebratory: rapid horizontal shake decaying over time
          final decay = 1.0 - t;
          final offset = math.sin(t * 8 * math.pi) * 8.0 * decay;
          final scale = 1.0 + 0.05 * math.sin(t * 4 * math.pi) * decay;
          return Transform.translate(
            offset: Offset(offset, 0),
            child: Transform.scale(
              scale: scale,
              child: child,
            ),
          );
        } else {
          // Scary: slow ominous tremor
          final decay = 1.0 - t;
          final offsetX = math.sin(t * 12 * math.pi) * 4.0 * decay;
          final offsetY = math.cos(t * 10 * math.pi) * 2.0 * decay;
          return Transform.translate(
            offset: Offset(offsetX, offsetY),
            child: child,
          );
        }
      },
    );
  }
}
