import 'package:auricapri_games_common/auricapri_games_common.dart';
import 'package:flutter/material.dart';
import 'package:game_bottle_flip/ds/app_colors.dart';
import 'package:game_bottle_flip/screens/gameplay_screen.dart';
import 'package:game_bottle_flip/screens/legal_screen.dart';
import 'package:game_bottle_flip/screens/level_select_screen.dart';
import 'package:game_bottle_flip/screens/remove_ads_screen.dart';
import 'package:game_bottle_flip/screens/settings_screen.dart';
import 'package:game_bottle_flip/widgets/gradient_background.dart';
import 'package:game_bottle_flip/widgets/score_card.dart';
import 'package:game_bottle_flip/widgets/secondary_button.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _kBestScoreKey = 'bottle_flip.best_score';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  int _best = 0;
  late final AnimationController _bob;

  @override
  void initState() {
    super.initState();
    _bob = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat(reverse: true);
    _loadBest();
  }

  Future<void> _loadBest() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (!mounted) return;
      setState(() => _best = prefs.getInt(_kBestScoreKey) ?? 0);
    } on Object {
      // SharedPreferences plugin missing (tests/web sandbox): keep zero.
    }
  }

  @override
  void dispose() {
    _bob.dispose();
    super.dispose();
  }

  void _play() {
    Navigator.push<void>(
      context,
      MaterialPageRoute<void>(builder: (_) => const GameplayScreen()),
    ).then((_) => _loadBest());
  }

  void _push(Widget Function() page) {
    Navigator.push<void>(
      context,
      MaterialPageRoute<void>(builder: (_) => page()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GradientBackground(
        child: LayoutBuilder(
          builder: (ctx, constraints) {
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const SizedBox(height: 6),
                      const _Title(),
                      _Hero(controller: _bob),
                      _BestScore(best: _best),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: PrimaryButton(
                          label: 'JOGAR',
                          icon: Icons.play_arrow,
                          onPressed: _play,
                        ),
                      ),
                      _SecondaryRow(
                        onSettings: () => _push(() => const SettingsScreen()),
                        onRemoveAds: () => _push(() => const RemoveAdsScreen()),
                        onLevels: () => _push(() => const LevelSelectScreen()),
                        onLegal: () => _push(() => const LegalScreenWrapper()),
                      ),
                      const SizedBox(height: 4),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _Title extends StatelessWidget {
  const _Title();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: const [
        Text(
          'BOTTLE FLIP',
          style: TextStyle(
            color: AppColors.primary,
            fontSize: 30,
            fontWeight: FontWeight.w900,
            letterSpacing: 4.5,
          ),
        ),
        SizedBox(height: 4),
        Text(
          'TAP. FLIP. STAND.',
          style: TextStyle(
            color: AppColors.text,
            fontSize: 11,
            letterSpacing: 3.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.controller});

  final AnimationController controller;

  @override
  Widget build(BuildContext context) {
    final h = MediaQuery.of(context).size.height;
    final width = (h * 0.22).clamp(140.0, 220.0);
    return AnimatedBuilder(
      animation: controller,
      builder: (_, __) {
        final t = Curves.easeInOut.transform(controller.value);
        return Transform.translate(
          offset: Offset(0, -8 + 16 * t),
          child: Image.asset(
            'assets/sprites/mascot.png',
            width: width,
            filterQuality: FilterQuality.medium,
          ),
        );
      },
    );
  }
}

class _BestScore extends StatelessWidget {
  const _BestScore({required this.best});

  final int best;

  @override
  Widget build(BuildContext context) {
    return ScoreCard(
      label: 'BEST',
      value: best.toString().padLeft(3, '0'),
      icon: Icons.emoji_events_outlined,
    );
  }
}

class _SecondaryRow extends StatelessWidget {
  const _SecondaryRow({
    required this.onSettings,
    required this.onRemoveAds,
    required this.onLevels,
    required this.onLegal,
  });

  final VoidCallback onSettings;
  final VoidCallback onRemoveAds;
  final VoidCallback onLevels;
  final VoidCallback onLegal;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: 8,
        runSpacing: 8,
        children: [
          SecondaryButton(
            label: 'FASES',
            icon: Icons.grid_view_rounded,
            onPressed: onLevels,
          ),
          SecondaryButton(
            label: 'AJUSTES',
            icon: Icons.tune,
            onPressed: onSettings,
          ),
          SecondaryButton(
            label: 'SEM ADS',
            icon: Icons.block_outlined,
            onPressed: onRemoveAds,
          ),
          SecondaryButton(
            label: 'LEGAL',
            icon: Icons.gavel_outlined,
            onPressed: onLegal,
          ),
        ],
      ),
    );
  }
}
