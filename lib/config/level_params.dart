import 'package:auricapri_engine/auricapri_engine.dart';

/// Per-phase parameters for Bottle Flip.
///
/// Driving difficulty curve:
/// - meterSpeed grows from 0.65 (phase 1) to ~1.6 (~phase 25), capped.
/// - targetHalfWidth shrinks from 0.13 (phase 1) to 0.045 (~phase 18), capped.
/// - flipDurationMs is constant (the bottle takes ~900 ms to land).
class BottleParams extends LevelParams {
  const BottleParams({
    required super.phase,
    required super.seed,
    required this.meterSpeed,
    required this.targetHalfWidth,
    required this.flipDurationMs,
  });

  factory BottleParams.fromPhase(int phase) {
    final p = phase.clamp(0, 999);
    final speed = (0.65 + p * 0.045).clamp(0.65, 1.65);
    final half = (0.13 - p * 0.0055).clamp(0.045, 0.13);
    return BottleParams(
      phase: phase + 1,
      seed: phase,
      meterSpeed: speed,
      targetHalfWidth: half,
      flipDurationMs: 900,
    );
  }

  final double meterSpeed;
  final double targetHalfWidth;
  final int flipDurationMs;

  @override
  bool operator ==(Object other) =>
      other is BottleParams &&
      other.phase == phase &&
      other.seed == seed &&
      other.meterSpeed == meterSpeed &&
      other.targetHalfWidth == targetHalfWidth &&
      other.flipDurationMs == flipDurationMs;

  @override
  int get hashCode => Object.hash(
        phase,
        seed,
        meterSpeed,
        targetHalfWidth,
        flipDurationMs,
      );
}
