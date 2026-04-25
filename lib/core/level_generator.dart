import 'package:auricapri_engine/auricapri_engine.dart';
import 'package:game_bottle_flip/config/level_params.dart';
import 'package:game_bottle_flip/core/game_state.dart';

/// Builds the starting [BottleState] for a given [BottleParams].
///
/// Solvability is trivial here: every state is solvable by construction
/// because the player decides when to tap, and the target band is always
/// non-empty (`targetHalfWidth >= 0.045`).
class BottleGenerator extends LevelGenerator<BottleParams, BottleState> {
  const BottleGenerator();

  @override
  BottleState generate(BottleParams params) {
    return BottleState(
      phase: 1,
      score: 0,
      movesUsed: 0,
      isOver: false,
      isWon: false,
      meterPosition: 0,
      meterDirection: 1,
      meterSpeed: params.meterSpeed,
      targetCenter: 0.5,
      targetHalfWidth: params.targetHalfWidth,
      flipPhase: FlipPhase.idle,
      flipProgress: 0,
      lastFlipSuccess: false,
      lastFlipDelta: 0,
      flipDurationMs: params.flipDurationMs,
      bestScore: 0,
    );
  }

  @override
  bool validateSolvable(BottleState state) =>
      state.targetHalfWidth > 0 && state.meterSpeed > 0;
}
