import 'package:auricapri_games_common/auricapri_games_common.dart';
import 'package:flutter/material.dart';
import 'package:game_bottle_flip/ds/app_colors.dart';
import 'package:game_bottle_flip/screens/legal_screen.dart';
import 'package:game_bottle_flip/widgets/gradient_background.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _kSoundKey = 'bottle_flip.sound_on';
const _kHapticKey = 'bottle_flip.haptic_on';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _sound = true;
  bool _haptic = true;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (!mounted) return;
      setState(() {
        _sound = prefs.getBool(_kSoundKey) ?? true;
        _haptic = prefs.getBool(_kHapticKey) ?? true;
        _loaded = true;
      });
    } on Object {
      if (!mounted) return;
      setState(() => _loaded = true);
    }
  }

  Future<void> _set(String key, bool value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(key, value);
    } on Object {
      // Best-effort persistence.
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.background,
        leading: const AdaptiveBackButton(),
        title: const Text(
          'AJUSTES',
          style: TextStyle(
            color: AppColors.primary,
            fontWeight: FontWeight.w900,
            letterSpacing: 3,
            fontSize: 18,
          ),
        ),
      ),
      body: GradientBackground(
        child: ListView(
          children: [
            if (_loaded) ...[
              SettingsToggle(
                label: 'Som',
                value: _sound,
                onChanged: (v) {
                  setState(() => _sound = v);
                  _set(_kSoundKey, v);
                },
              ),
              SettingsToggle(
                label: 'Vibracao',
                value: _haptic,
                onChanged: (v) {
                  setState(() => _haptic = v);
                  _set(_kHapticKey, v);
                },
              ),
            ],
            const SizedBox(height: 12),
            const LocalStorageNotice(),
            LegalLink(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => const LegalScreenWrapper(),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
