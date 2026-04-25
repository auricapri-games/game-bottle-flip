import 'package:auricapri_games_common/auricapri_games_common.dart';
import 'package:flutter/material.dart';
import 'package:game_bottle_flip/ds/app_colors.dart';
import 'package:game_bottle_flip/widgets/gradient_background.dart';

class RemoveAdsScreen extends StatelessWidget {
  const RemoveAdsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.background,
        leading: const AdaptiveBackButton(),
        title: const Text(
          'SEM ANUNCIOS',
          style: TextStyle(
            color: AppColors.primary,
            fontWeight: FontWeight.w900,
            letterSpacing: 3,
            fontSize: 16,
          ),
        ),
      ),
      body: GradientBackground(
        child: LayoutBuilder(
          builder: (ctx, c) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: c.maxHeight),
              child: IntrinsicHeight(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Image.asset(
                      'assets/sprites/mascot.png',
                      width: 160,
                      filterQuality: FilterQuality.medium,
                    ),
                    const _Pitch(),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: PrimaryButton(
                        label: 'COMPRAR R\$ 9,90/MES',
                        icon: Icons.shopping_bag_outlined,
                        onPressed: () => _stub(context),
                      ),
                    ),
                    TextButton(
                      onPressed: () => _stub(context),
                      child: const Text(
                        'COMPRAR ANUAL R\$ 59,90',
                        style: TextStyle(
                          color: AppColors.text,
                          letterSpacing: 2,
                          fontSize: 12,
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

  void _stub(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        backgroundColor: AppColors.backgroundAlt,
        content: Text(
          'Compra estara disponivel na proxima atualizacao.',
          style: TextStyle(color: AppColors.text),
        ),
      ),
    );
  }
}

class _Pitch extends StatelessWidget {
  const _Pitch();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.background.withOpacity(0.7),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.secondary, width: 1.4),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'O QUE VOCE GANHA',
            style: TextStyle(
              color: AppColors.primary,
              fontSize: 12,
              letterSpacing: 2.6,
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: 10),
          _Bullet('Sem anuncios entre as fases'),
          _Bullet('Sem banner na home'),
          _Bullet('Recompensas dobradas em flips perfeitos'),
          _Bullet('Suporte direto pelo email'),
        ],
      ),
    );
  }
}

class _Bullet extends StatelessWidget {
  const _Bullet(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.check_circle_outline,
            color: AppColors.primary,
            size: 16,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: AppColors.text,
                fontSize: 12,
                fontWeight: FontWeight.w600,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
