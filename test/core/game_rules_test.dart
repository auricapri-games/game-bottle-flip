import 'package:flutter_test/flutter_test.dart';
import 'package:game_bottle_flip/config/level_params.dart';
import 'package:game_bottle_flip/core/game_rules.dart';
import 'package:game_bottle_flip/core/game_state.dart';
import 'package:game_bottle_flip/core/level_generator.dart';

const _rules = BottleRules();
const _gen = BottleGenerator();

BottleState _fresh() => _gen.generate(BottleParams.fromPhase(0));

void main() {
  group('BottleRules._onTick (meter)', () {
    test('meter advances right then bounces back', () {
      var s = _fresh();
      // Force a known speed for deterministic test.
      s = s.copyWith(meterSpeed: 1.0);
      final after = _rules.applyMove(s, const BottleTick(0.1));
      expect(after.meterPosition, closeTo(0.1, 1e-6));
      expect(after.meterDirection, 1);
    });

    test('meter clamps at 1.0 and reverses direction', () {
      var s = _fresh().copyWith(meterPosition: 0.95, meterSpeed: 1.0);
      final after = _rules.applyMove(s, const BottleTick(0.1));
      expect(after.meterPosition, 1.0);
      expect(after.meterDirection, -1);
    });

    test('meter clamps at 0.0 and reverses direction', () {
      var s = _fresh().copyWith(
        meterPosition: 0.05,
        meterDirection: -1,
        meterSpeed: 1.0,
      );
      final after = _rules.applyMove(s, const BottleTick(0.1));
      expect(after.meterPosition, 0.0);
      expect(after.meterDirection, 1);
    });
  });

  group('BottleRules._onTap (success/miss)', () {
    test('tap inside the target band starts a successful flip', () {
      final s = _fresh().copyWith(
        meterPosition: 0.5,
        targetCenter: 0.5,
        targetHalfWidth: 0.1,
      );
      final after = _rules.applyMove(s, const BottleTap());
      expect(after.flipPhase, FlipPhase.flipping);
      expect(after.lastFlipSuccess, isTrue);
      expect(after.movesUsed, 1);
    });

    test('tap outside the target band starts a failing flip', () {
      final s = _fresh().copyWith(
        meterPosition: 0.05,
        targetCenter: 0.5,
        targetHalfWidth: 0.1,
      );
      final after = _rules.applyMove(s, const BottleTap());
      expect(after.flipPhase, FlipPhase.flipping);
      expect(after.lastFlipSuccess, isFalse);
    });

    test('tap is ignored while a flip is already in progress', () {
      final s = _fresh().copyWith(flipPhase: FlipPhase.flipping);
      final after = _rules.applyMove(s, const BottleTap());
      expect(after.movesUsed, 0);
      expect(after, same(s));
    });

    test('isLegal: tap rejected when game is over', () {
      final s = _fresh().copyWith(isOver: true);
      expect(_rules.isLegal(s, const BottleTap()), isFalse);
      expect(_rules.isLegal(s, const BottleTick(0.016)), isTrue);
    });
  });

  group('BottleRules flip resolution', () {
    test('successful flip increments score and arms a new target', () {
      var s = _fresh().copyWith(
        meterPosition: 0.5,
        targetCenter: 0.5,
        targetHalfWidth: 0.1,
      );
      s = _rules.applyMove(s, const BottleTap());
      // Advance time past flipDurationMs.
      s = _rules.applyMove(s, const BottleTick(2.0));
      expect(s.score, 1);
      expect(s.flipPhase, FlipPhase.idle);
      expect(s.bestScore, 1);
      expect(s.targetHalfWidth, lessThanOrEqualTo(0.13));
      expect(s.isOver, isFalse);
    });

    test('failed flip ends the game', () {
      var s = _fresh().copyWith(
        meterPosition: 0.05,
        targetCenter: 0.5,
        targetHalfWidth: 0.1,
      );
      s = _rules.applyMove(s, const BottleTap());
      s = _rules.applyMove(s, const BottleTick(2.0));
      expect(s.isOver, isTrue);
      expect(s.isWon, isFalse);
      expect(s.score, 0);
    });

    test('multiple random taps cannot all succeed when meter is far off', () {
      // Property check for bug rule #1: random taps shouldnt always win.
      var s = _fresh().copyWith(
        meterPosition: 0.0,
        targetCenter: 0.6,
        targetHalfWidth: 0.04,
      );
      // Tap immediately at meterPosition 0.0; far from targetCenter 0.6.
      s = _rules.applyMove(s, const BottleTap());
      s = _rules.applyMove(s, const BottleTick(2.0));
      expect(s.isOver, isTrue);
    });
  });

  group('BottleParams curve', () {
    test('phase 0 = forgiving; phase 50 = punishing', () {
      final easy = BottleParams.fromPhase(0);
      final hard = BottleParams.fromPhase(50);
      expect(easy.targetHalfWidth, greaterThan(hard.targetHalfWidth));
      expect(easy.meterSpeed, lessThan(hard.meterSpeed));
    });

    test('half-width never collapses below floor', () {
      final extreme = BottleParams.fromPhase(999);
      expect(extreme.targetHalfWidth, greaterThanOrEqualTo(0.045));
      expect(extreme.meterSpeed, lessThanOrEqualTo(1.65));
    });

    test('equality and hashCode are stable on identical phases', () {
      final a = BottleParams.fromPhase(7);
      final b = BottleParams.fromPhase(7);
      expect(a, b);
      expect(a.hashCode, b.hashCode);
    });
  });

  group('BottleGenerator', () {
    test('generated state is solvable by construction', () {
      final s = _gen.generate(BottleParams.fromPhase(0));
      expect(_gen.validateSolvable(s), isTrue);
      expect(s.score, 0);
      expect(s.isOver, isFalse);
      expect(s.canTap, isTrue);
    });
  });
}
