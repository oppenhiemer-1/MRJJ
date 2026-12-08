import 'package:material_ui/material_ui.dart';

import '../core/theme/brand_tokens.dart';

/// Inner dot colour by store size (plan 4.3): large yellow, medium orange, small white.
Color sizeColor(String? sizeCode) => switch (sizeCode) {
      'large' => BrandTokens.yellow,
      'medium' => BrandTokens.orange,
      _ => BrandTokens.white,
    };

/// Store pin (plan 4.3 / Figma map pins 28×36): ink teardrop with 2px white stroke, size-coloured
/// dot, orange ring for benchmark stores.
class StorePin extends StatelessWidget {
  const StorePin({super.key, required this.sizeCode, this.benchmark = false, this.selected = false});

  static const Size size = Size(28, 36);

  final String? sizeCode;
  final bool benchmark;
  final bool selected;

  @override
  Widget build(BuildContext context) => CustomPaint(
        size: size,
        painter: _PinPainter(sizeColor(sizeCode), benchmark, selected),
      );
}

class _PinPainter extends CustomPainter {
  _PinPainter(this.dot, this.benchmark, this.selected);

  final Color dot;
  final bool benchmark;
  final bool selected;

  @override
  void paint(Canvas canvas, Size s) {
    final w = s.width;
    final r = w / 2 - 2;
    final c = Offset(w / 2, r + 2);
    final body = Path()
      ..addArc(Rect.fromCircle(center: c, radius: r), 2.5, 4.42)
      ..lineTo(w / 2, s.height - 1)
      ..close();
    if (benchmark) {
      canvas.drawCircle(c, r + 1.5, Paint()..color = BrandTokens.orange..style = PaintingStyle.stroke..strokeWidth = 3);
    }
    canvas.drawPath(body, Paint()..color = selected ? BrandTokens.yellow : BrandTokens.ink);
    canvas.drawPath(body, Paint()..color = BrandTokens.white..style = PaintingStyle.stroke..strokeWidth = 2);
    canvas.drawCircle(c, r * 0.45, Paint()..color = selected ? BrandTokens.ink : dot);
  }

  @override
  bool shouldRepaint(_PinPainter o) => o.dot != dot || o.benchmark != benchmark || o.selected != selected;
}

/// Server-side cluster bubble.
class ClusterBubble extends StatelessWidget {
  const ClusterBubble({super.key, required this.count, required this.label});

  final int count;
  final String label;

  static double sizeFor(int count) => count < 10 ? 34 : count < 100 ? 40 : count < 1000 ? 48 : 56;

  @override
  Widget build(BuildContext context) {
    final d = sizeFor(count);
    return Container(
      width: d,
      height: d,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: BrandTokens.ink,
        shape: BoxShape.circle,
        border: Border.all(color: BrandTokens.yellow, width: 2),
      ),
      child: Text(label, style: BrandText.microStrong(BrandTokens.yellow)),
    );
  }
}

/// Live rep marker (Figma 44×44): ink disc with a 3px ring and a navigation arrow — white, or
/// yellow when selected — plus a status dot at the top-right (green live, red signal lost, mute off shift).
class RepMarker extends StatelessWidget {
  const RepMarker({super.key, this.lost = false, this.selected = false, this.offShift = false});

  static const double size = 44;

  final bool lost;
  final bool selected;
  final bool offShift;

  @override
  Widget build(BuildContext context) {
    final ring = selected ? BrandTokens.yellow : BrandTokens.white;
    final dot = lost ? BrandTokens.danger : (offShift ? BrandTokens.mute : BrandTokens.success);
    return SizedBox.square(
      dimension: size,
      child: Stack(children: [
        Center(
          child: Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(shape: BoxShape.circle, color: BrandTokens.inkDeep, border: Border.all(color: ring, width: 3)),
            child: Icon(Icons.navigation, size: 20, color: ring),
          ),
        ),
        Positioned(
          top: 2,
          right: 3,
          child: Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(shape: BoxShape.circle, color: dot, border: Border.all(color: BrandTokens.ink, width: 2)),
          ),
        ),
      ]),
    );
  }
}

/// Numbered visit stop on a track (Figma 25×25, yellow).
class VisitStop extends StatelessWidget {
  const VisitStop({super.key, required this.number});

  final int number;

  @override
  Widget build(BuildContext context) => Container(
        width: 25,
        height: 25,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: BrandTokens.yellow, shape: BoxShape.circle, border: Border.all(color: BrandTokens.ink, width: 2)),
        child: Text('$number', style: BrandText.microStrong(BrandTokens.ink)),
      );
}
