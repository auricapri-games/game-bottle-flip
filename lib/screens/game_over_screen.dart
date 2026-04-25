import 'package:auricapri_games_common/auricapri_games_common.dart';
import 'package:flutter/material.dart';
import 'package:game_bottle_flip/ds/app_colors.dart';
import 'package:game_bottle_flip/screens/gameplay_screen.dart';
import 'package:game_bottle_flip/screens/home_screen.dart';
import 'package:game_bottle_flip/widgets/gradient_background.dart';

class GameOverScreen extends StatelessWidget {
  const GameOverScreen({required this.score, super.key});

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
                      'GAME OVER',
                      style: TextStyle(
                        color: AppColors.primary,
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 4,
                      ),
                    ),
                    Image.asset(
                      'assets/sprites/bottle.png',
                      width: 110,
                      filterQuality: FilterQuality.medium,
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 28, vertical: 18,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.background.withOpacity(0.7),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: AppColors.secondary,
                          width: 1.4,
                        ),
                      ),
                      child: Column(
                        children: [
                          const Text(
                            'YOUR SCORE',
                            style: TextStyle(
                              color: AppColors.secondary,
                              fontSize: 12,
                              letterSpacing: 3,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            score.toString().padLeft(3, '0'),
                            style: const TextStyle(
                              color: AppColors.text,
                              fontSize: 48,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 4,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: PrimaryButton(
                        label: 'TENTAR DE NOVO',
                        icon: Icons.refresh,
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
                    TextButton(
                      onPressed: () {
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute<void>(
                            builder: (_) => const HomeScreen(),
                          ),
                          (_) => false,
                        );
                      },
                      child: const Text(
                        'VOLTAR PRO INICIO',
                        style: TextStyle(
                          color: AppColors.text,
                          fontSize: 12,
                          letterSpacing: 2.4,
                          fontWeight: FontWeight.w700,
                        ),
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
