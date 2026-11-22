// Basılabilir yüzey — KonsolKey ve Pad'in ortak "basış" davranışı.
// Basınca 3 px aşağı iner, alttaki düz gölge kaybolur (80 ms easeOut),
// HapticFeedback.lightImpact() verir.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../app/konsol_tokens.dart';

/// Basılı olup olmadığına göre yüzeyi çizen builder.
typedef KonsolPressBuilder = Widget Function(BuildContext context, bool pressed);

class KonsolPressable extends StatefulWidget {
  const KonsolPressable({
    super.key,
    required this.builder,
    required this.borderRadius,
    required this.color,
    required this.borderColor,
    required this.shadowColor,
    this.onPressed,
    this.onLongPress,
    this.haptics = true,
  });

  final KonsolPressBuilder builder;
  final BorderRadius borderRadius;
  final Color color;
  final Color borderColor;

  /// Alttaki 3 px düz gölgenin rengi.
  final Color shadowColor;

  final VoidCallback? onPressed;
  final VoidCallback? onLongPress;
  final bool haptics;

  bool get enabled => onPressed != null || onLongPress != null;

  @override
  State<KonsolPressable> createState() => _KonsolPressableState();
}

class _KonsolPressableState extends State<KonsolPressable> {
  bool _pressed = false;

  void _setPressed(bool v) {
    if (_pressed == v) return;
    setState(() => _pressed = v);
  }

  @override
  void didUpdateWidget(KonsolPressable oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.enabled) _pressed = false;
  }

  @override
  Widget build(BuildContext context) {
    const depth = KonsolSizes.keyDepth;
    final duration =
        KonsolMotion.motionOr(context, KonsolMotion.pressDuration);

    final face = AnimatedContainer(
      duration: duration,
      curve: KonsolMotion.press,
      margin: EdgeInsets.only(
        top: _pressed ? depth : 0,
        bottom: _pressed ? 0 : depth,
      ),
      decoration: BoxDecoration(
        color: widget.color,
        borderRadius: widget.borderRadius,
        border: Border.all(color: widget.borderColor, width: KonsolSizes.line),
        boxShadow: _pressed
            ? const []
            : [
                BoxShadow(
                  color: widget.shadowColor,
                  offset: const Offset(0, depth),
                  blurRadius: 0,
                ),
              ],
      ),
      child: ClipRRect(
        borderRadius: widget.borderRadius,
        child: widget.builder(context, _pressed),
      ),
    );

    if (!widget.enabled) {
      return Opacity(opacity: 0.4, child: face);
    }

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) {
        _setPressed(true);
        if (widget.haptics) HapticFeedback.lightImpact();
      },
      onTapUp: (_) => _setPressed(false),
      onTapCancel: () => _setPressed(false),
      onTap: widget.onPressed,
      onLongPress: widget.onLongPress == null
          ? null
          : () {
              _setPressed(false);
              widget.onLongPress!();
            },
      child: face,
    );
  }
}
