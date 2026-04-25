import 'package:auricapri_engine/auricapri_engine.dart';
import 'package:game_bottle_flip/config/level_params.dart';
import 'package:game_bottle_flip/core/game_state.dart';

/// A move the player or runtime can apply to [BottleState].
///
/// [BottleTap] is the player's input — produced when the gameplay screen
/// is tapped. [BottleTick] is a frame from the [Ticker] driving the
/// continuous power meter and the in-flight bottle animation.
sealed class BottleMove {
  const BottleMove();
}

class BottleTap extends BottleMove {
  const BottleTap();
}

class BottleTick extends BottleMove {
  const BottleTick(this.dt);
  final double dt;
}

/// Pure rules engine. No IO, no mutation, no random for fairness:
/// the next-target picker is derived from the player's last meter
/// snapshot so identical gameplay yields identical levels.
class BottleRules extends GameRules<BottleParams, BottleState, BottleMove> {
  const BottleRules();

  @override
  BottleState applyMove(BottleState state, BottleMove move) {
    return switch (move) {
      BottleTap() => _onTap(state),
      BottleTick(:final dt) => _onTick(state, dt),
    };
  }

  @override
  bool isLegal(BottleState state, BottleMove move) {
    if (move is BottleTick) return true;
    return state.canTap;
  }

  BottleState _onTap(BottleState state) {
    if (!state.canTap) return state;
    final delta = state.meterPosition - state.targetCenter;
    final success = delta.abs() <= state.targetHalfWidth;
    return state.copyWith(
      flipPhase: FlipPhase.flipping,
      flipProgress: 0,
      lastFlipSuccess: success,
      lastFlipDelta: delta,
      movesUsed: state.movesUsed + 1,
    );
  }

  BottleState _onTick(BottleState state, double dt) {
    if (state.isOver) return state;
    if (state.flipPhase == FlipPhase.flipping) {
      return _advanceFlip(state, dt);
    }
    return _advanceMeter(state, dt);
  }

  BottleState _advanceFlip(BottleState s, double dt) {
    final newProgress = s.flipProgress + dt * 1000.0 / s.flipDurationMs;
    if (newProgress < 1.0) {
      return s.copyWith(flipProgress: newProgress);
    }
    if (!s.lastFlipSuccess) {
      return s.copyWith(
        flipPhase: FlipPhase.settling,
        flipProgress: 1,
        isOver: true,
        isWon: false,
      );
    }
    final newScore = s.score + 1;
    final params = BottleParams.fromPhase(newScore);
    return s.copyWith(
      score: newScore,
      phase: 1 + (newScore ~/ 3),
      flipPhase: FlipPhase.idle,
      flipProgress: 0,
      meterSpeed: params.meterSpeed,
      meterPosition: 0,
      meterDirection: 1,
      targetCenter: _nextTargetCenter(s, newScore),
      targetHalfWidth: params.targetHalfWidth,
      flipDurationMs: params.flipDurationMs,
      bestScore: newScore > s.bestScore ? newScore : s.bestScore,
      lastFlipSuccess: true,
    );
  }

  BottleState _advanceMeter(BottleState s, double dt) {
    var pos = s.meterPosition + s.meterDirection * s.meterSpeed * dt;
    var dir = s.meterDirection;
    if (pos >= 1.0) {
      pos = 1.0;
      dir = -1;
    } else if (pos <= 0.0) {
      pos = 0.0;
      dir = 1;
    }
    return s.copyWith(meterPosition: pos, meterDirection: dir);
  }

  double _nextTargetCenter(BottleState s, int score) {
    // Deterministic-but-varied: derive from score and the player's last
    // landing offset so identical gameplay yields identical layouts.
    final seedish = (score * 9277 + (s.lastFlipDelta.abs() * 10000).round())
        .abs();
    final r = (seedish % 1000) / 1000.0;
    return 0.18 + r * 0.64;
  }
}
