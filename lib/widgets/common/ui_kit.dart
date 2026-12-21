import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../game_engine/services/puzzle_image_loader.dart';
import '../../models/category_model.dart';
import '../buttons/button_3d.dart';

/// Big title with a coloured fill, dark outline and drop depth.
class OutlinedTitle extends StatelessWidget {
  const OutlinedTitle(
    this.text, {
    super.key,
    this.size = 34,
    this.color = AppColors.yellow,
    this.align = TextAlign.center,
  });

  final String text;
  final double size;
  final Color color;
  final TextAlign align;

  @override
  Widget build(BuildContext context) {
    final base = AppText.display(size, color: color);
    return Stack(
      children: [
        Text(
          text,
          textAlign: align,
          style: base.copyWith(
            foreground: Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = size * 0.16
              ..strokeJoin = StrokeJoin.round
              ..color = const Color(0xFF1A1145),
            shadows: [Shadow(color: Colors.black.withValues(alpha: 0.5), offset: Offset(0, size * 0.1))],
          ),
        ),
        Text(
          text,
          textAlign: align,
          style: base.copyWith(shadows: const []),
        ),
      ],
    );
  }
}

/// Glass-like rounded panel with a cyan rim and soft shadow.
class Panel3D extends StatelessWidget {
  const Panel3D({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.color,
    this.radius = 24,
    this.glow,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? color;
  final double radius;
  final Color? glow;

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppColors.panel;
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.lighten(c, 0.07), c, AppColors.darken(c, 0.04)],
        ),
        border: Border.all(color: (glow ?? AppColors.cyan).withValues(alpha: 0.45), width: 1.6),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.4), blurRadius: 16, offset: const Offset(0, 8)),
          if (glow != null) BoxShadow(color: glow!.withValues(alpha: 0.35), blurRadius: 22),
        ],
      ),
      child: child,
    );
  }
}

/// Header row used by menu screens: back button, title, optional action.
class ScreenHeader extends StatelessWidget {
  const ScreenHeader({super.key, required this.title, this.onBack, this.action, this.subtitle});

  final String title;
  final VoidCallback? onBack;
  final Widget? action;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 6),
      child: Row(
        children: [
          RoundButton3D(
            icon: Icons.arrow_back_rounded,
            onTap: onBack ?? () => Navigator.of(context).maybePop(),
            color: AppColors.indigoLight,
            tooltip: 'Back',
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              children: [
                FittedBox(fit: BoxFit.scaleDown, child: OutlinedTitle(title.toUpperCase(), size: 30)),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    style: AppText.body(13, weight: FontWeight.w700, color: Colors.white).copyWith(
                      shadows: [
                        Shadow(color: Colors.black.withValues(alpha: 0.45), blurRadius: 4, offset: const Offset(0, 1)),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          SizedBox(width: 48, height: 48, child: action),
        ],
      ),
    );
  }
}

/// Lazily rendered picture thumbnail (plan: "load thumbnails lazily").
class PictureThumb extends StatelessWidget {
  const PictureThumb({super.key, required this.picture, this.full = false, this.fit = BoxFit.cover});

  final PictureInfo picture;
  final bool full;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<ui.Image>(
      future: full ? PuzzleImageLoader.full(picture) : PuzzleImageLoader.thumb(picture),
      builder: (context, snap) {
        if (snap.hasData) {
          return RawImage(image: snap.data, fit: fit, filterQuality: FilterQuality.medium);
        }
        if (snap.hasError) {
          return Container(
            color: AppColors.indigo,
            child: const Icon(Icons.broken_image_rounded, color: AppColors.textFaint),
          );
        }
        return Container(
          decoration: const BoxDecoration(gradient: LinearGradient(colors: [AppColors.indigo, AppColors.indigoLight])),
        );
      },
    );
  }
}

/// Rounded picture frame with a glowing rim (like the reference cards).
class PictureFrame extends StatelessWidget {
  const PictureFrame({super.key, required this.child, this.radius = 18, this.rim = AppColors.cyan, this.rimWidth = 3});

  final Widget child;
  final double radius;
  final Color rim;
  final double rimWidth;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.lighten(rim, 0.15), rim, AppColors.darken(rim, 0.15)],
        ),
        boxShadow: [
          BoxShadow(color: rim.withValues(alpha: 0.35), blurRadius: 14),
          BoxShadow(color: Colors.black.withValues(alpha: 0.45), blurRadius: 10, offset: const Offset(0, 6)),
        ],
      ),
      padding: EdgeInsets.all(rimWidth),
      child: ClipRRect(borderRadius: BorderRadius.circular(radius - rimWidth), child: child),
    );
  }
}

class StarRow extends StatelessWidget {
  const StarRow({super.key, required this.stars, this.size = 18, this.max = 3});

  final int stars;
  final double size;
  final int max;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < max; i++)
          Icon(
            Icons.star_rounded,
            size: size,
            color: i < stars ? AppColors.yellow : Colors.white.withValues(alpha: 0.18),
            shadows: i < stars
                ? [Shadow(color: Colors.black.withValues(alpha: 0.4), offset: const Offset(0, 1.5))]
                : null,
          ),
      ],
    );
  }
}

/// Small pill label (e.g. "12 pieces", "LOCKED").
class Pill extends StatelessWidget {
  const Pill({
    super.key,
    required this.text,
    this.color = AppColors.navy,
    this.icon,
    this.textColor = Colors.white,
    this.fontSize = 12,
  });

  final String text;
  final Color color;
  final IconData? icon;
  final Color textColor;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[Icon(icon, size: fontSize + 2, color: textColor), const SizedBox(width: 4)],
          Text(
            text,
            style: AppText.body(fontSize, weight: FontWeight.w700, color: textColor),
          ),
        ],
      ),
    );
  }
}

/// 3D toggle switch for settings.
class Toggle3D extends StatelessWidget {
  const Toggle3D({super.key, required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      toggled: value,
      child: GestureDetector(
        onTap: () => onChanged(!value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: 62,
          height: 34,
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            color: value ? AppColors.green : const Color(0xFF3A3170),
            border: Border.all(color: Colors.white.withValues(alpha: 0.25), width: 1.5),
            boxShadow: [
              BoxShadow(color: Colors.black.withValues(alpha: 0.4), offset: const Offset(0, 3), blurRadius: 4),
            ],
          ),
          child: AnimatedAlign(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOutBack,
            alignment: value ? Alignment.centerRight : Alignment.centerLeft,
            child: Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.white, Color(0xFFD8D4F0)],
                ),
                boxShadow: [
                  BoxShadow(color: Colors.black.withValues(alpha: 0.35), blurRadius: 3, offset: const Offset(0, 2)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Fade + slight scale page route used throughout the app.
class GameRoute<T> extends PageRouteBuilder<T> {
  GameRoute(Widget page)
    : super(
        transitionDuration: const Duration(milliseconds: 320),
        reverseTransitionDuration: const Duration(milliseconds: 240),
        pageBuilder: (_, _, _) => page,
        transitionsBuilder: (_, anim, _, child) {
          final a = CurvedAnimation(parent: anim, curve: Curves.easeOutCubic);
          return FadeTransition(
            opacity: a,
            child: ScaleTransition(scale: Tween(begin: 0.96, end: 1.0).animate(a), child: child),
          );
        },
      );
}

/// Pops in children with a small bounce, staggered by [index].
class PopIn extends StatelessWidget {
  const PopIn({super.key, required this.child, this.index = 0});

  final Widget child;
  final int index;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 380 + index * 60),
      curve: Curves.easeOutBack,
      builder: (context, t, child) => Opacity(
        opacity: t.clamp(0.0, 1.0),
        child: Transform.scale(scale: 0.85 + 0.15 * t, child: child),
      ),
      child: child,
    );
  }
}
