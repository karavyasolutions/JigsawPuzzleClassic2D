import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../data/app_state.dart';

/// Chunky, glossy 3D game button: a coloured face sitting on a darker base
/// that it presses down into, with a shine on the top half.
class Button3D extends StatefulWidget {
  const Button3D({
    super.key,
    required this.label,
    required this.color,
    this.onTap,
    this.icon,
    this.trailing,
    this.height = 56,
    this.width,
    this.fontSize,
    this.radius,
    this.selected = false,
    this.sound = true,
    this.alignLeft = false,
  });

  final String label;
  final Color color;
  final VoidCallback? onTap;
  final IconData? icon;
  final Widget? trailing;
  final double height;
  final double? width;
  final double? fontSize;
  final double? radius;
  final bool selected;
  final bool sound;
  final bool alignLeft;

  @override
  State<Button3D> createState() => _Button3DState();
}

class _Button3DState extends State<Button3D> {
  bool _down = false;

  bool get _enabled => widget.onTap != null;

  void _set(bool v) {
    if (_down != v) setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    final depth = widget.height * 0.11;
    final pressed = _down ? depth * 0.75 : 0.0;
    final base = _enabled ? widget.color : const Color(0xFF5A5480);
    final r = widget.radius ?? widget.height / 2;
    final fs = widget.fontSize ?? widget.height * 0.36;
    final face = AnimatedContainer(
      duration: const Duration(milliseconds: 70),
      margin: EdgeInsets.only(top: pressed, bottom: depth - pressed),
      height: widget.height - depth,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(r),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.lighten(base, 0.12), base, AppColors.darken(base, 0.06)],
          stops: const [0, 0.55, 1],
        ),
        border: Border.all(
          color: widget.selected ? Colors.white : AppColors.lighten(base, 0.22),
          width: widget.selected ? 3 : 1.5,
        ),
      ),
      child: Stack(
        children: [
          // Gloss.
          Positioned(
            left: r * 0.35,
            right: r * 0.35,
            top: 3,
            height: (widget.height - depth) * 0.38,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(r),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.white.withValues(alpha: 0.42), Colors.white.withValues(alpha: 0.04)],
                ),
              ),
            ),
          ),
          // Non-positioned so the button can size itself to its label when
          // it sits in an unbounded row (e.g. a horizontal scroll view).
          LayoutBuilder(
            builder: (context, box) {
              final bounded = box.hasBoundedWidth;
              final label = Text(widget.label, style: AppText.display(fs), maxLines: 1);
              return Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: widget.label.isEmpty && widget.trailing == null ? 0 : widget.height * 0.32,
                ),
                child: SizedBox(
                  height: widget.height - depth,
                  child: Row(
                    mainAxisSize: bounded ? MainAxisSize.max : MainAxisSize.min,
                    mainAxisAlignment: widget.alignLeft ? MainAxisAlignment.start : MainAxisAlignment.center,
                    children: [
                      if (widget.icon != null) ...[
                        Icon(
                          widget.icon,
                          color: Colors.white,
                          size: fs * 1.15,
                          shadows: [Shadow(color: Colors.black.withValues(alpha: 0.35), offset: const Offset(0, 2))],
                        ),
                        if (widget.label.isNotEmpty) SizedBox(width: fs * 0.45),
                      ],
                      if (widget.label.isNotEmpty)
                        bounded
                            ? Flexible(
                                child: FittedBox(fit: BoxFit.scaleDown, child: label),
                              )
                            : label,
                      if (widget.trailing != null) ...[
                        bounded ? const Spacer() : SizedBox(width: fs * 0.6),
                        widget.trailing!,
                      ],
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );

    return Semantics(
      button: true,
      enabled: _enabled,
      label: widget.label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: _enabled ? (_) => _set(true) : null,
        onTapCancel: () => _set(false),
        onTapUp: _enabled ? (_) => _set(false) : null,
        onTap: _enabled
            ? () {
                if (widget.sound && app.ready) app.audio.tap();
                widget.onTap!();
              }
            : null,
        child: SizedBox(
          width: widget.width,
          height: widget.height,
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(r),
              color: AppColors.darken(base, 0.2),
              boxShadow: [
                BoxShadow(color: Colors.black.withValues(alpha: 0.4), blurRadius: 10, offset: const Offset(0, 6)),
                if (widget.selected) BoxShadow(color: base.withValues(alpha: 0.7), blurRadius: 18),
              ],
            ),
            child: face,
          ),
        ),
      ),
    );
  }
}

/// Round 3D icon button (back, pause, settings...).
class RoundButton3D extends StatelessWidget {
  const RoundButton3D({
    super.key,
    required this.icon,
    required this.onTap,
    this.color = AppColors.purple,
    this.size = 48,
    this.tooltip,
    this.badge,
  });

  final IconData icon;
  final VoidCallback? onTap;
  final Color color;
  final double size;
  final String? tooltip;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    Widget b = Button3D(
      label: '',
      icon: icon,
      color: color,
      onTap: onTap,
      height: size,
      width: size,
      fontSize: size * 0.42,
    );
    if (badge != null) {
      b = Stack(
        clipBehavior: Clip.none,
        children: [
          b,
          Positioned(
            right: -4,
            top: -6,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
              decoration: BoxDecoration(
                color: AppColors.yellow,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.navy, width: 2),
              ),
              child: Text(
                badge!,
                style: AppText.body(12, weight: FontWeight.w700, color: AppColors.navy),
              ),
            ),
          ),
        ],
      );
    }
    return tooltip == null ? b : Tooltip(message: tooltip!, child: b);
  }
}
