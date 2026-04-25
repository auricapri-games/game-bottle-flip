import 'package:auricapri_games_common/auricapri_games_common.dart';
import 'package:flutter/material.dart';
import 'package:game_bottle_flip/config/level_params.dart';
import 'package:game_bottle_flip/ds/app_colors.dart';
import 'package:game_bottle_flip/screens/gameplay_screen.dart';
import 'package:game_bottle_flip/widgets/gradient_background.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _kBestScoreKey = 'bottle_flip.best_score';

/// Endless mode means there is no "select a level" — the screen just
/// previews the difficulty curve and lets the player jump back in.
class LevelSelectScreen extends StatefulWidget {
  const LevelSelectScreen({super.key});

  @override
  State<LevelSelectScreen> createState() => _LevelSelectScreenState();
}

class _LevelSelectScreenState extends State<LevelSelectScreen> {
  int _best = 0;

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((p) {
      if (!mounted) return;
      setState(() => _best = p.getInt(_kBestScoreKey) ?? 0);
    }).catchError((_) {
      // SharedPreferences plugin missing: keep best at 0.
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.background,
        leading: const AdaptiveBackButton(),
        title: const Text(
          'FASES',
          style: TextStyle(
            color: AppColors.primary,
            fontWeight: FontWeight.w900,
            letterSpacing: 3,
            fontSize: 18,
          ),
        ),
      ),
      body: GradientBackground(
        child: Column(
          children: [
            const SizedBox(height: 8),
            Text(
              'MELHOR FASE: ${1 + (_best ~/ 3)}',
              style: const TextStyle(
                color: AppColors.text,
                fontSize: 12,
                letterSpacing: 2.2,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.all(8),
                gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  childAspectRatio: 1.0,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                ),
                itemCount: 18,
                itemBuilder: (ctx, idx) {
                  final phase = idx + 1;
                  final params = BottleParams.fromPhase(phase - 1);
                  final unlocked = phase <= 1 + (_best ~/ 3);
                  return _PhaseCard(
                    phase: phase,
                    targetWidth: params.targetHalfWidth,
                    unlocked: unlocked,
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
              child: PrimaryButton(
                label: 'JOGAR',
                icon: Icons.play_arrow,
                onPressed: () => Navigator.pushReplacement(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => const GameplayScreen(),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PhaseCard extends StatelessWidget {
  const _PhaseCard({
    required this.phase,
    required this.targetWidth,
    required this.unlocked,
  });

  final int phase;
  final double targetWidth;
  final bool unlocked;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.background.withOpacity(0.6),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: unlocked ? AppColors.primary : AppColors.accent,
          width: 1.4,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            unlocked ? Icons.flag_outlined : Icons.lock_outline,
            color: unlocked ? AppColors.primary : AppColors.secondary,
            size: 22,
          ),
          const SizedBox(height: 6),
          Text(
            phase.toString().padLeft(2, '0'),
            style: TextStyle(
              color: unlocked ? AppColors.text : AppColors.secondary,
              fontSize: 22,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            '${(targetWidth * 200).toStringAsFixed(1)}%',
            style: TextStyle(
              color: unlocked ? AppColors.text : AppColors.secondary,
              fontSize: 9,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}
