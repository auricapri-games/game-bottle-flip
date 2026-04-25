import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:game_bottle_flip/core/game_state.dart';

/// Renders the bottle on/above the table, animating its parabolic flip.
///
/// During [FlipPhase.flipping]:
/// - vertical lift follows a sine arc (0 → peak → 0)
/// - horizontal travel is small (drift toward the target band)
/// - rotation = 360° * 1.5 turns (so a perfect tap lands upright)
/// On [FlipPhase.settling] (failed flip): the bottle tips over.
class BottleView extends StatelessWidget {
  const BottleView({
    required this.state,
    required this.areaSize,
    super.key,
  });

  final BottleState state;
  final Size areaSize;

  @override
  Widget build(BuildContext context) {
    final t = state.flipProgress.clamp(0.0, 1.0);
    final flipping = state.flipPhase == FlipPhase.flipping;
    final lift = flipping ? math.sin(t * math.pi) * areaSize.height * 0.45 : 0.0;
    final drift = flipping ? state.lastFlipDelta * areaSize.width * 0.25 : 0.0;
    final rotation = flipping ? t * math.pi * 3 : 0.0;
    final tipOver = state.isOver && !state.lastFlipSuccess
        ? math.pi / 2
        : 0.0;

    return SizedBox(
      width: areaSize.width,
      height: areaSize.height,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          Positioned(
            bottom: 6,
            child: Container(
              width: areaSize.width * 0.18,
              height: 8,
              decoration: BoxDecoration(
                color: const Color(0x66000000),
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
          Positioned(
            bottom: 14 + lift,
            left: areaSize.width / 2 - 30 + drift,
            child: Transform.rotate(
              angle: rotation + tipOver,
              child: Image.asset(
                'assets/sprites/bottle.png',
                width: 60,
                height: 168,
                filterQuality: FilterQuality.medium,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
