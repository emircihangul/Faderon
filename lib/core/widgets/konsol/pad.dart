// Pad — beat makinesi pad'i (sık kullanılan besinler).
//
//   Pad(
//     label: 'Mercimek çorbası',
//     detail: '1 KEPÇE · 90 KCAL',
//     color: k.nutrition,
//     onPressed: () => addFood(...),
//   )
//
// - Basınca iner (KonsolKey ile aynı), dokununca 420 ms kanal renginde parlar
//   ve köşedeki LED yanıp söner.

import 'package:flutter/material.dart';

import '../../../app/konsol_tokens.dart';
import 'konsol_pressable.dart';

class Pad extends StatefulWidget {
  const Pad({
    super.key,
    required this.label,
    this.detail,
    this.color,
    this.onPressed,
    this.onLongPress,
    this.height = 72,
  });

  final String label;

  /// Alt satır (porsiyon · kcal). Mono, olduğu gibi yazılır.
  final String? detail;
  final Color? color;
  final VoidCallback? onPressed;
  final VoidCallback? onLongPress;

  /// Yüz yüksekliği (derinlik hariç).
  final double height;

  @override
  State<Pad> createState() => _PadState();
}

class _PadState extends State<Pad> with SingleTickerProviderStateMixin {
  late final AnimationController _flash = AnimationController(
    vsync: this,
    duration: KonsolMotion.flashDuration,
  )..addListener(() => setState(() {}));

  @override
  void dispose() {
    _flash.dispose();
    super.dispose();
  }

  void _tap() {
    _flash.forward(from: 0);
    widget.onPressed?.call();
  }

  @override
  Widget build(BuildContext context) {
    final k = context.konsol;
    final color = widget.color ?? k.accent;
    // 0 → 1 → 0 parlaklık; hızlı yükselir, yavaş söner.
    final t = _flash.value;
    final glow = !_flash.isAnimating
        ? 0.0
        : (t < 0.2 ? t / 0.2 : 1 - Curves.easeOut.transform((t - 0.2) / 0.8));

    return Semantics(
      button: true,
      label: [widget.label, widget.detail].whereType<String>().join(', '),
      excludeSemantics: true,
      child: KonsolPressable(
        onPressed: widget.onPressed == null ? null : _tap,
        onLongPress: widget.onLongPress,
        borderRadius: KonsolRadii.padBr,
        color: Color.lerp(k.keySurface, color, glow * 0.35)!,
        borderColor: Color.lerp(k.line, color, glow)!,
        shadowColor: k.keyShadow,
        builder: (context, pressed) => SizedBox(
          height: widget.height,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        widget.label,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: KonsolFonts.sans,
                          fontSize: 13,
                          height: 16 / 13,
                          fontWeight: FontWeight.w500,
                          color: k.ink,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      width: 6,
                      height: 6,
                      margin: const EdgeInsets.only(top: 4),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Color.lerp(k.ledOff, color, glow),
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                if (widget.detail != null)
                  Text(
                    widget.detail!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: KonsolText.label.copyWith(
                      color: k.inkMuted,
                      fontSize: 10,
                      letterSpacing: 0.5,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
