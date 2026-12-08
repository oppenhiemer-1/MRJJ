import 'package:material_ui/material_ui.dart';

import '../core/theme/brand_tokens.dart';

/// Logo "liquid fill" progress (plan 4.1, Figma "Liquid progress"): yellow track, orange fill
/// with a wavy leading edge. Fills from the end side, as drawn in the RTL Figma frames.
class LiquidProgress extends StatelessWidget {
  const LiquidProgress({super.key, required this.value, this.height = 10});

  /// 0..1 (values above 1 are clamped).
  final double value;
  final double height;

  @override
  Widget build(BuildContext context) => SizedBox(
        height: height,
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: value.clamp(0, 1)),
          duration: BrandTokens.motion,
          builder: (_, v, _) => CustomPaint(
            painter: _LiquidPainter(v, Directionality.of(context) == TextDirection.rtl),
            size: Size.infinite,
          ),
        ),
      );
}

class _LiquidPainter extends CustomPainter {
  _LiquidPainter(this.value, this.rtl);

  final double value;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    final h = size.height;
    final r = RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(h / 2));
    canvas.save();
    canvas.clipRRect(r);
    canvas.drawRect(Offset.zero & size, Paint()..color = BrandTokens.yellow);
    if (value > 0) {
      // Figma path: fill to x, then a cubic wave of ~0.53h amplitude down the edge.
      final x = size.width * value;
      final a = h * 0.533;
      final p = Path()
        ..moveTo(0, 0)
        ..lineTo(x, 0)
        ..cubicTo(x - a, h * 0.133, x - a, h * 0.3, x, h * 0.5)
        ..cubicTo(x + a, h * 0.7, x + a, h * 0.867, x, h)
        ..lineTo(0, h)
        ..close();
      if (!rtl) {
        canvas.translate(size.width, 0);
        canvas.scale(-1, 1);
      }
      canvas.drawPath(p, Paint()..color = BrandTokens.orange);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_LiquidPainter old) => old.value != value || old.rtl != rtl;
}
