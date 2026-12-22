import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../data/app_state.dart';
import '../../game_engine/services/audio_service.dart';
import '../buttons/button_3d.dart';
import '../common/ui_kit.dart';

const Color coinGold = Color(0xFFFFC107);

/// Blue to purple rounded popup with a round icon badge on top, used by
/// every ad / coin message so they all look the same.
class GamePopup extends StatelessWidget {
  const GamePopup({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.children,
    this.badge,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final List<Widget> children;

  /// Replaces the icon badge (e.g. an animated coin).
  final Widget? badge;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: PopIn(
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.topCenter,
            children: [
              Container(
                margin: const EdgeInsets.only(top: 44),
                padding: const EdgeInsets.fromLTRB(20, 58, 20, 20),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(28),
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF3D8BFF), Color(0xFF4D5BE6), Color(0xFF6A45D6)],
                  ),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.55), width: 2.5),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withValues(alpha: 0.45), blurRadius: 24, offset: const Offset(0, 12)),
                    BoxShadow(color: const Color(0xFF6A45D6).withValues(alpha: 0.5), blurRadius: 30),
                  ],
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      FittedBox(fit: BoxFit.scaleDown, child: OutlinedTitle(title, size: 30)),
                      const SizedBox(height: 10),
                      ...children,
                    ],
                  ),
                ),
              ),
              badge ?? _IconBadge(icon: icon, color: iconColor),
            ],
          ),
        ),
      ),
    );
  }
}

class _IconBadge extends StatelessWidget {
  const _IconBadge({required this.icon, required this.color});

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 92,
      height: 92,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [AppColors.lighten(color, 0.2), color, AppColors.darken(color, 0.15)],
          stops: const [0, 0.6, 1],
        ),
        border: Border.all(color: Colors.white, width: 4),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.4), blurRadius: 12, offset: const Offset(0, 6))],
      ),
      child: Icon(
        icon,
        size: 50,
        color: Colors.white,
        shadows: [Shadow(color: Colors.black.withValues(alpha: 0.35), offset: const Offset(0, 3))],
      ),
    );
  }
}

Text popupText(String text) => Text(
  text,
  textAlign: TextAlign.center,
  style: AppText.body(16, weight: FontWeight.w600, color: Colors.white),
);

/// Gold coin with a "+N" label, used on buttons.
class CoinBadge extends StatelessWidget {
  const CoinBadge({super.key, required this.text, this.size = 15});

  final String text;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(3, 2, size * 0.6, 2),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.28),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: coinGold.withValues(alpha: 0.9), width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          GoldCoin(size: size * 1.35),
          SizedBox(width: size * 0.3),
          Text(text, style: AppText.display(size, color: coinGold)),
        ],
      ),
    );
  }
}

/// The game's coin icon: a gold money bag ("potli") with a dollar sign.
class GoldCoin extends StatelessWidget {
  const GoldCoin({super.key, this.size = 24});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: MoneyBagPainter()),
    );
  }
}

/// Draws a tied gold money bag with a "$" on it, filling a square box.
class MoneyBagPainter extends CustomPainter {
  static const _dark = Color(0xFF9A5A00);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    Offset o(double x, double y) => Offset(x * w, y * h);
    final outline = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.05
      ..strokeJoin = StrokeJoin.round
      ..color = _dark;

    // Bag body.
    final body = Path()
      ..moveTo(o(0.37, 0.36).dx, o(0.37, 0.36).dy)
      ..cubicTo(0.08 * w, 0.50 * h, 0.02 * w, 0.82 * h, 0.22 * w, 0.94 * h)
      ..quadraticBezierTo(0.5 * w, 1.0 * h, 0.78 * w, 0.94 * h)
      ..cubicTo(0.98 * w, 0.82 * h, 0.92 * w, 0.50 * h, 0.63 * w, 0.36 * h)
      ..close();
    final fill = Paint()
      ..shader = const RadialGradient(
        center: Alignment(-0.35, -0.2),
        radius: 0.9,
        colors: [Color(0xFFFFF2A8), Color(0xFFFFC83A), Color(0xFFE08E00)],
        stops: [0, 0.5, 1],
      ).createShader(Offset.zero & size);
    canvas.drawPath(body, fill);
    canvas.drawPath(body, outline);

    // Gathered top above the tie.
    final top = Path()
      ..moveTo(0.40 * w, 0.33 * h)
      ..quadraticBezierTo(0.18 * w, 0.14 * h, 0.28 * w, 0.05 * h)
      ..quadraticBezierTo(0.40 * w, 0.13 * h, 0.50 * w, 0.04 * h)
      ..quadraticBezierTo(0.60 * w, 0.13 * h, 0.72 * w, 0.05 * h)
      ..quadraticBezierTo(0.82 * w, 0.14 * h, 0.60 * w, 0.33 * h)
      ..close();
    canvas.drawPath(top, fill);
    canvas.drawPath(top, outline);

    // Rope tie.
    final tie = RRect.fromRectAndRadius(
      Rect.fromLTRB(0.31 * w, 0.29 * h, 0.69 * w, 0.40 * h),
      Radius.circular(w * 0.05),
    );
    canvas.drawRRect(tie, Paint()..color = const Color(0xFFC0392B));
    canvas.drawRRect(tie, outline..strokeWidth = w * 0.035);

    // Dollar sign.
    final tp = TextPainter(
      text: TextSpan(
        text: r'$',
        style: TextStyle(color: _dark, fontSize: h * 0.44, fontWeight: FontWeight.w900, height: 1),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset((w - tp.width) / 2, 0.70 * h - tp.height / 2));
  }

  @override
  bool shouldRepaint(covariant MoneyBagPainter oldDelegate) => false;
}

/// Simple message popup with one OK button (and an optional second action).
Future<bool> showGameMessage(
  BuildContext context, {
  required String title,
  required String message,
  IconData icon = Icons.info_rounded,
  Color color = AppColors.orange,
  String okLabel = 'OK',
  String? actionLabel,
  IconData? actionIcon,
}) async {
  final r = await showDialog<bool>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.6),
    builder: (ctx) => GamePopup(
      icon: icon,
      iconColor: color,
      title: title,
      children: [
        popupText(message),
        const SizedBox(height: 20),
        if (actionLabel != null) ...[
          Button3D(
            label: actionLabel,
            icon: actionIcon,
            color: AppColors.green,
            height: 54,
            width: double.infinity,
            onTap: () => Navigator.of(ctx).pop(true),
          ),
          const SizedBox(height: 10),
        ],
        Button3D(
          label: okLabel,
          color: actionLabel != null ? const Color(0xFF7A72B8) : AppColors.green,
          height: actionLabel != null ? 46 : 54,
          width: double.infinity,
          onTap: () => Navigator.of(ctx).pop(false),
        ),
      ],
    ),
  );
  return r ?? false;
}

/// "Loading video..." popup shown while a rewarded ad loads. Pops with
/// `false` when the player taps Cancel.
Future<void> showAdLoading(BuildContext context) {
  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    barrierColor: Colors.black.withValues(alpha: 0.6),
    builder: (ctx) => PopScope(
      canPop: false,
      child: GamePopup(
        icon: Icons.ondemand_video_rounded,
        iconColor: AppColors.red,
        title: 'Loading ad...',
        children: [
          const SizedBox(height: 6),
          const SizedBox(width: 46, height: 46, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 5)),
          const SizedBox(height: 14),
          popupText('An advertisement will play next'),
          const SizedBox(height: 18),
          Button3D(
            label: 'CANCEL',
            color: const Color(0xFF7A72B8),
            height: 46,
            width: 200,
            onTap: () => Navigator.of(ctx).pop(),
          ),
        ],
      ),
    ),
  );
}

/// "Congratulations! You earned 10 Coins!" with a spinning coin burst.
Future<void> showCoinsEarned(BuildContext context, int coins) {
  if (app.ready) app.audio.play(Sfx.star);
  return showDialog<void>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.6),
    builder: (ctx) => GamePopup(
      icon: Icons.savings_rounded,
      iconColor: coinGold,
      title: 'Congratulations!',
      badge: const _CoinBurst(),
      children: [
        Text(
          'You earned $coins Coins!',
          textAlign: TextAlign.center,
          style: AppText.display(26, color: coinGold),
        ),
        const SizedBox(height: 8),
        ListenableBuilder(
          listenable: app.coins,
          builder: (context, _) => Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('Balance: ', style: AppText.body(16, weight: FontWeight.w700)),
              GoldCoin(size: 22),
              const SizedBox(width: 4),
              Text('${app.coins.balance}', style: AppText.display(20)),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Button3D(
          label: 'GREAT!',
          icon: Icons.thumb_up_rounded,
          color: AppColors.green,
          height: 56,
          width: double.infinity,
          onTap: () => Navigator.of(ctx).pop(),
        ),
      ],
    ),
  );
}

class _CoinBurst extends StatelessWidget {
  const _CoinBurst();

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 1400),
      builder: (context, t, _) {
        final pop = Curves.elasticOut.transform((t / 0.7).clamp(0.0, 1.0));
        return SizedBox(
          width: 130,
          height: 100,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              Transform.rotate(
                angle: t * math.pi / 3,
                child: CustomPaint(size: const Size(150, 150), painter: _RaysPainter(t)),
              ),
              Transform.scale(
                scale: 0.3 + pop * 0.7,
                child: Transform(
                  alignment: Alignment.center,
                  transform: Matrix4.identity()..rotateY((1 - t) * math.pi * 4),
                  child: const GoldCoin(size: 88),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _RaysPainter extends CustomPainter {
  _RaysPainter(this.t);
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2 * Curves.easeOut.transform(t.clamp(0.0, 1.0));
    final p = Paint()..color = const Color(0xFFFFF3B0).withValues(alpha: 0.55);
    for (var i = 0; i < 12; i++) {
      final a = i * math.pi / 6;
      final path = Path()
        ..moveTo(c.dx, c.dy)
        ..lineTo(c.dx + math.cos(a - 0.13) * r, c.dy + math.sin(a - 0.13) * r)
        ..lineTo(c.dx + math.cos(a + 0.13) * r, c.dy + math.sin(a + 0.13) * r)
        ..close();
      canvas.drawPath(path, p);
    }
  }

  @override
  bool shouldRepaint(_RaysPainter old) => old.t != t;
}

/// Neutral "Advertisement" notice shown for a moment before a full-screen ad,
/// so a child always knows the next screen is an ad and not the game
/// (Google Play Families: ads must be clearly different from app content).
/// Deliberately plain grey, unlike the colourful game popups.
Future<void> showAdBreakNotice(BuildContext context, {Duration duration = const Duration(milliseconds: 1600)}) {
  final nav = Navigator.of(context);
  var open = true;
  final shown = showDialog<void>(
    context: context,
    barrierDismissible: false,
    barrierColor: Colors.black.withValues(alpha: 0.75),
    builder: (ctx) => PopScope(canPop: false, child: const AdBreakNotice()),
  ).whenComplete(() => open = false);
  Future<void>.delayed(duration, () {
    if (open && nav.mounted) nav.pop();
  });
  return shown;
}

class AdBreakNotice extends StatelessWidget {
  const AdBreakNotice({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Semantics(
        label: 'Advertisement',
        child: Material(
          color: const Color(0xFFF2F2F5),
          borderRadius: BorderRadius.circular(14),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(28, 22, 28, 22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(color: const Color(0xFF5F5F6B), borderRadius: BorderRadius.circular(4)),
                  child: const Text(
                    'Ad',
                    style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'ADVERTISEMENT',
                  style: TextStyle(
                    color: Color(0xFF3C3C46),
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'An ad will play now.\nYour game continues after the ad.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Color(0xFF5F5F6B), fontSize: 15),
                ),
                const SizedBox(height: 14),
                const SizedBox(
                  width: 26,
                  height: 26,
                  child: CircularProgressIndicator(strokeWidth: 3, color: Color(0xFF8A8A96)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// What the player picked in the "Need a Hint?" / "See the Picture?" popup.
enum PaidHelpChoice { useCoins, watchAd, no }

/// Confirmation before a paid help (Preview or Hint): the price, the
/// current balance, then YES (pay coins) / WATCH AD INSTEAD (free) / NO.
/// Nothing is paid until the player taps YES.
Future<PaidHelpChoice> showPaidHelpDialog(
  BuildContext context, {
  required String title,
  required String question,
  required IconData icon,
  required Color color,
  required int cost,
}) async {
  final r = await showDialog<PaidHelpChoice>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.6),
    builder: (ctx) => GamePopup(
      icon: icon,
      iconColor: color,
      title: title,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (app.ready) ...[
              ListenableBuilder(
                listenable: app.coins,
                builder: (context, _) => CoinBadge(text: '${app.coins.balance}', size: 18),
              ),
              const SizedBox(width: 10),
            ],
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.pink,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.white, width: 2),
              ),
              child: Text('-$cost', style: AppText.display(18)),
            ),
          ],
        ),
        const SizedBox(height: 12),
        popupText(question),
        const SizedBox(height: 18),
        Button3D(
          label: 'YES, USE $cost',
          icon: Icons.check_rounded,
          color: AppColors.green,
          height: 58,
          width: double.infinity,
          onTap: () => Navigator.of(ctx).pop(PaidHelpChoice.useCoins),
        ),
        const SizedBox(height: 10),
        Button3D(
          label: 'WATCH AD INSTEAD',
          icon: Icons.ondemand_video_rounded,
          color: const Color(0xFFF2A81D),
          height: 54,
          width: double.infinity,
          trailing: const _FreeTag(),
          onTap: () => Navigator.of(ctx).pop(PaidHelpChoice.watchAd),
        ),
        const SizedBox(height: 6),
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(PaidHelpChoice.no),
          child: Text('NO', style: AppText.display(20, color: Colors.white.withValues(alpha: 0.9))),
        ),
      ],
    ),
  );
  return r ?? PaidHelpChoice.no;
}

class _FreeTag extends StatelessWidget {
  const _FreeTag();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)),
      child: Text('FREE', style: AppText.display(13, color: const Color(0xFFB36B00))),
    );
  }
}
