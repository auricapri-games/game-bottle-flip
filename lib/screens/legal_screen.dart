import 'package:auricapri_games_common/auricapri_games_common.dart';
import 'package:flutter/material.dart';

/// Wraps the shared legal/privacy screen with the game name. Required
/// for store submission (LGPD/GDPR/COPPA).
class LegalScreenWrapper extends StatelessWidget {
  const LegalScreenWrapper({super.key});

  @override
  Widget build(BuildContext context) =>
      const LegalScreen(gameName: 'Bottle Flip');
}
