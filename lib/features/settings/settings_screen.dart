import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../data/app_state.dart';
import '../../widgets/buttons/button_3d.dart';
import '../../widgets/ads/banner_ad_slot.dart';
import '../../widgets/common/game_background.dart';
import '../../widgets/common/ui_kit.dart';
import 'privacy_screen.dart';

/// Screen 17: music, sound, vibration, privacy policy.
/// Every change is saved immediately.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = app.settings;
    return Scaffold(
      body: GameBackground(
        child: SafeArea(
          child: Column(
            children: [
              const ScreenHeader(title: 'Settings'),
              Expanded(
                child: ListenableBuilder(
                  listenable: s,
                  builder: (context, _) => SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(22, 10, 22, 22),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 460),
                        child: Column(
                          children: [
                            Panel3D(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                              child: Column(
                                children: [
                                  _Row(
                                    icon: Icons.music_note_rounded,
                                    color: AppColors.pink,
                                    title: 'Music',
                                    value: s.music,
                                    onChanged: (v) => s.update((x) => x.music = v),
                                  ),
                                  _Row(
                                    icon: Icons.volume_up_rounded,
                                    color: AppColors.blue,
                                    title: 'Sound',
                                    value: s.sound,
                                    onChanged: (v) => s.update((x) => x.sound = v),
                                  ),
                                  _Row(
                                    icon: Icons.vibration_rounded,
                                    color: AppColors.orange,
                                    title: 'Vibration',
                                    value: s.vibration,
                                    onChanged: (v) => s.update((x) => x.vibration = v),
                                    last: true,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 22),
                            Button3D(
                              label: 'PRIVACY POLICY',
                              icon: Icons.privacy_tip_rounded,
                              color: AppColors.purple,
                              width: double.infinity,
                              onTap: () => Navigator.of(context).push(GameRoute(const PrivacyScreen())),
                            ),
                            // Ad consent can be changed here where the law requires it (EEA/UK).
                            FutureBuilder<bool>(
                              future: app.ads.privacyOptionsRequired(),
                              builder: (context, snap) => snap.data != true
                                  ? const SizedBox.shrink()
                                  : Padding(
                                      padding: const EdgeInsets.only(top: 12),
                                      child: Button3D(
                                        label: 'AD PRIVACY CHOICES',
                                        icon: Icons.manage_accounts_rounded,
                                        color: AppColors.purple,
                                        width: double.infinity,
                                        onTap: () => app.ads.showPrivacyOptions(),
                                      ),
                                    ),
                            ),
                            const SizedBox(height: 12),
                            Button3D(
                              label: 'BACK',
                              icon: Icons.arrow_back_rounded,
                              color: AppColors.blue,
                              width: double.infinity,
                              onTap: () => Navigator.of(context).pop(),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const BannerAdSlot(),
            ],
          ),
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.icon,
    required this.color,
    required this.title,
    required this.value,
    required this.onChanged,
    this.last = false,
  });

  final IconData icon;
  final Color color;
  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;
  final bool last;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        border: last ? null : Border(bottom: BorderSide(color: Colors.white.withValues(alpha: 0.08))),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: Colors.white, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [Text(title, style: AppText.display(18))],
            ),
          ),
          Toggle3D(
            value: value,
            onChanged: (v) {
              app.audio.tap();
              onChanged(v);
            },
          ),
        ],
      ),
    );
  }
}
