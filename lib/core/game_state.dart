import 'package:auricapri_engine/auricapri_engine.dart';
import 'package:meta/meta.dart';

/// Lifecycle of the bottle during a single attempt.
enum FlipPhase { idle, flipping, settling }

/// Immutable snapshot of a Bottle Flip session.
///
/// Held by [ValueNotifier] in the gameplay screen. Every transition is
/// produced by [BottleRules.applyMove] — never mutated in place.
@immutable
class BottleState extends GameState {
  const BottleState({
    required super.phase,
    required super.score,
    required super.movesUsed,
    required super.isOver,
    required super.isWon,
    required this.meterPosition,
    required this.meterDirection,
    required this.meterSpeed,
    required this.targetCenter,
    required this.targetHalfWidth,
    required this.flipPhase,
    required this.flipProgress,
    required this.lastFlipSuccess,
    required this.lastFlipDelta,
    required this.flipDurationMs,
    required this.bestScore,
  });

  final double meterPosition;
  final int meterDirection;
  final double meterSpeed;
  final double targetCenter;
  final double targetHalfWidth;
  final FlipPhase flipPhase;
  final double flipProgress;
  final bool lastFlipSuccess;
  final double lastFlipDelta;
  final int flipDurationMs;
  final int bestScore;

  bool get canTap => flipPhase == FlipPhase.idle && !isOver;

  BottleState copyWith({
    int? phase,
    int? score,
    int? movesUsed,
    bool? isOver,
    bool? isWon,
    double? meterPosition,
    int? meterDirection,
    double? meterSpeed,
    double? targetCenter,
    double? targetHalfWidth,
    FlipPhase? flipPhase,
    double? flipProgress,
    bool? lastFlipSuccess,
    double? lastFlipDelta,
    int? flipDurationMs,
    int? bestScore,
  }) {
    return BottleState(
      phase: phase ?? this.phase,
      score: score ?? this.score,
      movesUsed: movesUsed ?? this.movesUsed,
      isOver: isOver ?? this.isOver,
      isWon: isWon ?? this.isWon,
      meterPosition: meterPosition ?? this.meterPosition,
      meterDirection: meterDirection ?? this.meterDirection,
      meterSpeed: meterSpeed ?? this.meterSpeed,
      targetCenter: targetCenter ?? this.targetCenter,
      targetHalfWidth: targetHalfWidth ?? this.targetHalfWidth,
      flipPhase: flipPhase ?? this.flipPhase,
      flipProgress: flipProgress ?? this.flipProgress,
      lastFlipSuccess: lastFlipSuccess ?? this.lastFlipSuccess,
      lastFlipDelta: lastFlipDelta ?? this.lastFlipDelta,
      flipDurationMs: flipDurationMs ?? this.flipDurationMs,
      bestScore: bestScore ?? this.bestScore,
    );
  }
}
