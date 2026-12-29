import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../widgets/ads/banner_ad_slot.dart';
import '../../widgets/common/game_background.dart';
import '../../widgets/common/ui_kit.dart';

/// Disclaimer & Privacy Policy (opened from Settings).
class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  static const intro = 'This application is designed strictly for entertainment purposes only.';

  static const sections = [
    (
      '1. User Responsibility',
      'You use this application entirely at your own risk. We are not responsible for any loss, damage or harm '
          'resulting from its use, to the extent permitted by applicable law.',
    ),
    (
      '2. Advertisements',
      'This application may display advertisements provided by third-party advertising partners. We are not '
          'responsible for third-party advertisements, products, services or external links.',
    ),
    (
      '3. Privacy',
      'We respect your privacy. The application or its third-party partners may collect certain information for '
          'advertising, analytics and app functionality, as described in the applicable privacy policy.',
    ),
    (
      '4. No Guarantee',
      'We do not guarantee uninterrupted, error-free operation or availability of the application. We are not '
          'liable for technical issues, device problems or data loss, to the extent permitted by law.',
    ),
    ('5. Acceptance', 'By using this application, you agree to this disclaimer and applicable terms.'),
  ];

  @override
  Widget build(BuildContext context) {
    final dim = Colors.white.withValues(alpha: 0.88);
    return Scaffold(
      body: GameBackground(
        child: SafeArea(
          child: Column(
            children: [
              const ScreenHeader(title: 'Privacy'),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(18, 6, 18, 24),
                  children: [
                    Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 560),
                        child: Panel3D(
                          padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Semantics(
                                header: true,
                                child: Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(7),
                                      decoration: BoxDecoration(
                                        color: AppColors.purple,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: const Icon(Icons.lock_rounded, color: Colors.white, size: 22),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(child: Text('Disclaimer & Privacy Policy', style: AppText.display(22))),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                intro,
                                style: AppText.body(15, weight: FontWeight.w600, color: dim),
                              ),
                              const SizedBox(height: 16),
                              for (final s in sections) ...[
                                Semantics(
                                  header: true,
                                  child: Text(s.$1, style: AppText.display(19, color: AppColors.yellow)),
                                ),
                                const SizedBox(height: 4),
                                Text(s.$2, style: AppText.body(15, color: dim).copyWith(height: 1.35)),
                                const SizedBox(height: 14),
                              ],
                              Text('Thank you for playing! Enjoy responsibly.', style: AppText.display(17)),
                              const SizedBox(height: 6),
                              Text(
                                '© All Rights Reserved',
                                style: AppText.body(13, weight: FontWeight.w700, color: dim),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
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
