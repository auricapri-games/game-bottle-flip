import 'package:auricapri_games_common/auricapri_games_common.dart';
import 'package:flutter/material.dart';
import 'package:game_bottle_flip/ds/app_colors.dart';
import 'package:game_bottle_flip/screens/gameplay_screen.dart';
import 'package:game_bottle_flip/widgets/gradient_background.dart';

/// Inter-phase celebration. Bottle Flip is endless, but milestones
/// (every 10 successful flips) route here for a moment of payoff.
class LevelCompleteScreen extends StatelessWidget {
  const LevelCompleteScreen({required this.score, super.key});

  final int score;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GradientBackground(
        child: LayoutBuilder(
          builder: (ctx, c) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: c.maxHeight),
              child: IntrinsicHeight(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    const Text(
                      'NICE FLIP!',
                      style: TextStyle(
                        color: AppColors.primary,
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 4,
                      ),
                    ),
                    Image.asset(
                      'assets/sprites/spark.png',
                      width: 100,
                      filterQuality: FilterQuality.medium,
                    ),
                    Text(
                      score.toString().padLeft(3, '0'),
                      style: const TextStyle(
                        color: AppColors.text,
                        fontSize: 56,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 4,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: PrimaryButton(
                        label: 'CONTINUAR',
                        icon: Icons.play_arrow,
                        onPressed: () {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute<void>(
                              builder: (_) => const GameplayScreen(),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
