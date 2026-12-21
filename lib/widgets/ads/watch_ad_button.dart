import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../data/repositories/coin_manager.dart';
import '../buttons/button_3d.dart';
import 'ad_dialogs.dart';
import 'ad_flows.dart';

/// "WATCH AD & EARN 10 COINS": video icon, label and a +10 coin badge.
/// Disabled while a video is loading or playing.
class WatchAdButton extends StatelessWidget {
  const WatchAdButton({super.key, this.height = 58, this.width = double.infinity, this.compact = false});

  final double height;
  final double? width;

  /// Short label ("WATCH AD") for tight spots.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: AdFlows.busy,
      builder: (context, busy, _) => Button3D(
        label: busy ? 'LOADING...' : (compact ? 'WATCH AD' : 'WATCH AD & EARN'),
        icon: Icons.ondemand_video_rounded,
        color: AppColors.red,
        height: height,
        width: width,
        fontSize: height * (compact ? 0.32 : 0.3),
        trailing: CoinBadge(text: '+${CoinManager.rewardedAdCoins}', size: height * 0.28),
        onTap: busy ? null : () => AdFlows.watchForCoins(context),
      ),
    );
  }
}
