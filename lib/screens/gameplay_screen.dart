import 'package:auricapri_games_common/auricapri_games_common.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:game_bottle_flip/config/level_params.dart';
import 'package:game_bottle_flip/core/game_rules.dart';
import 'package:game_bottle_flip/core/game_state.dart';
import 'package:game_bottle_flip/core/level_generator.dart';
import 'package:game_bottle_flip/ds/app_colors.dart';
import 'package:game_bottle_flip/screens/game_over_screen.dart';
import 'package:game_bottle_flip/widgets/bottle_view.dart';
import 'package:game_bottle_flip/widgets/gradient_background.dart';
import 'package:game_bottle_flip/widgets/power_meter.dart';
import 'package:game_bottle_flip/widgets/score_card.dart';
import 'package:game_bottle_flip/widgets/table_view.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _kBestScoreKey = 'bottle_flip.best_score';

/// Frame-driven gameplay screen.
///
/// Uses a [Ticker] (no `setState` for game logic) to drive a
/// [ValueNotifier]<[BottleState]>. Each tick the rules engine produces
/// a new immutable state; the view rebuilds via [ValueListenableBuilder].
class GameplayScreen extends StatefulWidget {
  const GameplayScreen({super.key});

  @override
  State<GameplayScreen> createState() => _GameplayScreenState();
}

class _GameplayScreenState extends State<GameplayScreen>
    with SingleTickerProviderStateMixin {
  static const _rules = BottleRules();
  static const _generator = BottleGenerator();

  late final Ticker _ticker;
  late final ValueNotifier<BottleState> _state;
  late final ValueNotifier<bool> _hint;
  Duration _lastTick = Duration.zero;
  bool _routedGameOver = false;

  @override
  void initState() {
    super.initState();
    final initial = _generator.generate(BottleParams.fromPhase(0));
    _state = ValueNotifier<BottleState>(initial);
    _hint = ValueNotifier<bool>(true);
    _ticker = createTicker(_onTick)..start();
  }

  void _onTick(Duration elapsed) {
    final dt = (elapsed - _lastTick).inMicroseconds / 1e6;
    _lastTick = elapsed;
    if (dt <= 0) return;
    final next = _rules.applyMove(_state.value, BottleTick(dt.clamp(0, 0.05)));
    _state.value = next;
    if (next.isOver && !_routedGameOver) {
      _routedGameOver = true;
      _persistBest(next.score);
      // Defer to end of frame.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute<void>(
            builder: (_) => GameOverScreen(score: next.score),
          ),
        );
      });
    }
  }

  Future<void> _persistBest(int score) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final current = prefs.getInt(_kBestScoreKey) ?? 0;
      if (score > current) {
        await prefs.setInt(_kBestScoreKey, score);
      }
    } on Object {
      // Best-effort persistence: missing plugin is non-fatal.
    }
  }

  void _onTap() {
    _hint.value = false;
    _state.value = _rules.applyMove(_state.value, const BottleTap());
  }

  @override
  void dispose() {
    _ticker.dispose();
    _state.dispose();
    _hint.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _onTap,
        child: GradientBackground(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: ValueListenableBuilder<BottleState>(
            valueListenable: _state,
            builder: (ctx, s, _) {
              return LayoutBuilder(
                builder: (ctx, constraints) {
                  final stageHeight =
                      (constraints.maxHeight - 230).clamp(220.0, 520.0);
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _Hud(state: s),
                      const SizedBox(height: 12),
                      Expanded(
                        child: Center(
                          child: SizedBox(
                            width: constraints.maxWidth,
                            height: stageHeight,
                            child: Stack(
                              alignment: Alignment.bottomCenter,
                              children: [
                                Positioned(
                                  bottom: 0,
                                  child: TableView(
                                    width:
                                        constraints.maxWidth.clamp(220.0, 320.0),
                                  ),
                                ),
                                BottleView(
                                  state: s,
                                  areaSize: Size(
                                    constraints.maxWidth,
                                    stageHeight,
                                  ),
                                ),
                                ValueListenableBuilder<bool>(
                                  valueListenable: _hint,
                                  builder: (_, show, __) => AnimatedOpacity(
                                    opacity: show ? 1 : 0,
                                    duration:
                                        const Duration(milliseconds: 220),
                                    child: const _Hint(),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      _MeterRow(state: s),
                      const SizedBox(height: 8),
                    ],
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}

class _Hud extends StatelessWidget {
  const _Hud({required this.state});

  final BottleState state;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        ScoreCard(
          label: 'SCORE',
          value: state.score.toString().padLeft(3, '0'),
          icon: Icons.bolt_outlined,
        ),
        const Spacer(),
        ScoreCard(
          label: 'PHASE',
          value: state.phase.toString(),
          icon: Icons.layers_outlined,
        ),
        const SizedBox(width: 8),
        const AdaptiveBackButton(),
      ],
    );
  }
}

class _Hint extends StatelessWidget {
  const _Hint();

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: Padding(
        padding: const EdgeInsets.only(top: 12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.background.withOpacity(0.78),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.primary, width: 1.4),
          ),
          child: const Text(
            'TAP WHEN BAR HITS THE GREEN BAND',
            style: TextStyle(
              color: AppColors.text,
              fontWeight: FontWeight.w700,
              fontSize: 11,
              letterSpacing: 1.6,
            ),
          ),
        ),
      ),
    );
  }
}

class _MeterRow extends StatelessWidget {
  const _MeterRow({required this.state});

  final BottleState state;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Text(
                'POWER',
                style: TextStyle(
                  color: AppColors.secondary,
                  fontSize: 11,
                  letterSpacing: 2.4,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              Text(
                '${(state.targetHalfWidth * 200).toStringAsFixed(1)}%',
                style: const TextStyle(
                  color: AppColors.secondary,
                  fontSize: 11,
                  letterSpacing: 1.8,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          PowerMeter(
            position: state.meterPosition,
            targetCenter: state.targetCenter,
            targetHalfWidth: state.targetHalfWidth,
          ),
        ],
      ),
    );
  }
}
