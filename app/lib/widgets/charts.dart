import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../core/theme/brand_tokens.dart';

/// Donut from the Figma "stores by size" card: thick ring, segments in plan colours, value centred.
class DonutChart extends StatelessWidget {
  const DonutChart({super.key, required this.segments, required this.center, required this.caption, this.size = 128});

  final List<(double, Color)> segments;
  final String center;
  final String caption;
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox.square(
        dimension: size,
        child: CustomPaint(
          painter: _DonutPainter(segments),
          child: Center(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text(center, style: BrandText.bigNumber()),
              Text(caption, style: BrandText.micro()),
            ]),
          ),
        ),
      );
}

class _DonutPainter extends CustomPainter {
  _DonutPainter(this.segments);
  final List<(double, Color)> segments;

  @override
  void paint(Canvas canvas, Size s) {
    final total = segments.fold<double>(0, (a, e) => a + e.$1);
    const stroke = 22.0;
    final rect = Rect.fromCircle(center: s.center(Offset.zero), radius: s.width / 2 - stroke / 2);
    final base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    if (total <= 0) {
      canvas.drawArc(rect, 0, math.pi * 2, false, base..color = BrandTokens.ink3);
      return;
    }
    var start = -math.pi / 2;
    const gap = 0.03;
    for (final (v, c) in segments) {
      if (v <= 0) continue;
      final sweep = v / total * math.pi * 2;
      canvas.drawArc(rect, start + gap / 2, math.max(0, sweep - gap), false, base..color = c);
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(_DonutPainter o) => o.segments != segments;
}

/// A series for [LineChart].
class LineSeries {
  const LineSeries(this.values, this.color, {this.dashed = false, this.dots = true});
  final List<double> values;
  final Color color;
  final bool dashed;
  final bool dots;
}

/// Figma "daily visits" line chart: dashed ink-3 grid, 3px yellow line, hollow dots, x labels.
/// In RTL the first value sits on the right, as in the frames.
class LineChart extends StatelessWidget {
  const LineChart({super.key, required this.series, required this.labels, this.yLabel});

  final List<LineSeries> series;
  final List<String> labels;
  final String Function(double)? yLabel;

  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final n = labels.length;
    // Show at most ~8 labels so they never collide.
    final step = n <= 8 ? 1 : (n / 8).ceil();
    return Column(children: [
      Expanded(child: CustomPaint(painter: _LinePainter(series, rtl), size: Size.infinite)),
      const SizedBox(height: BrandTokens.s8),
      SizedBox(
        height: 16,
        child: LayoutBuilder(builder: (context, c) {
          final w = c.maxWidth;
          return Stack(clipBehavior: Clip.none, children: [
            for (var i = 0; i < n; i += step)
              Positioned(
                left: _x(i, n, w, rtl) - 30,
                width: 60,
                child: Text(labels[i], textAlign: TextAlign.center, style: BrandText.micro(), maxLines: 1),
              ),
          ]);
        }),
      ),
    ]);
  }
}

double _x(int i, int n, double w, bool rtl) {
  const pad = 12.0;
  final t = n <= 1 ? 0.5 : i / (n - 1);
  final x = pad + t * (w - pad * 2);
  return rtl ? w - x : x;
}

class _LinePainter extends CustomPainter {
  _LinePainter(this.series, this.rtl);
  final List<LineSeries> series;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size s) {
    final grid = Paint()
      ..color = BrandTokens.ink3
      ..strokeWidth = 1;
    for (var g = 0; g <= 3; g++) {
      final y = 8 + (s.height - 16) * g / 3;
      for (double x = 0; x < s.width; x += 8) {
        canvas.drawLine(Offset(x, y), Offset(math.min(x + 4, s.width), y), grid);
      }
    }
    final maxV = series.expand((e) => e.values).fold<double>(0, math.max);
    if (maxV <= 0) return;
    for (final sr in series) {
      final n = sr.values.length;
      if (n == 0) continue;
      final pts = [
        for (var i = 0; i < n; i++) Offset(_x(i, n, s.width, rtl), 8 + (s.height - 16) * (1 - sr.values[i] / (maxV * 1.1))),
      ];
      final line = Paint()
        ..color = sr.color
        ..strokeWidth = sr.dashed ? 2 : 3
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round;
      if (sr.dashed) {
        for (var i = 0; i < pts.length - 1; i++) {
          final a = pts[i], b = pts[i + 1];
          final len = (b - a).distance;
          for (double d = 0; d < len; d += 10) {
            canvas.drawLine(Offset.lerp(a, b, d / len)!, Offset.lerp(a, b, math.min(d + 5, len) / len)!, line);
          }
        }
      } else {
        canvas.drawPath(Path()..addPolygon(pts, false), line);
      }
      if (sr.dots && n <= 31) {
        for (final p in pts) {
          canvas.drawCircle(p, 5, Paint()..color = BrandTokens.ink2);
          canvas.drawCircle(p, 5, Paint()..color = sr.color..style = PaintingStyle.stroke..strokeWidth = 2.5);
        }
      }
    }
  }

  @override
  bool shouldRepaint(_LinePainter o) => o.series != series || o.rtl != rtl;
}

/// Horizontal bar list row (reports): label, bar, value.
class BarRow extends StatelessWidget {
  const BarRow({super.key, required this.label, required this.value, required this.max, required this.valueText, this.color = BrandTokens.yellow, this.labelWidth = 140});

  final String label;
  final double value;
  final double max;
  final String valueText;
  final Color color;
  final double labelWidth;

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 28,
        child: Row(children: [
          SizedBox(width: labelWidth, child: Text(label, style: BrandText.cell(), maxLines: 1, overflow: TextOverflow.ellipsis)),
          Expanded(
            child: LayoutBuilder(
              builder: (_, c) => Align(
                alignment: AlignmentDirectional.centerStart,
                child: AnimatedContainer(
                  duration: BrandTokens.motion,
                  height: 10,
                  width: max <= 0 ? 0 : c.maxWidth * (value / max).clamp(0, 1),
                  decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(5)),
                ),
              ),
            ),
          ),
          SizedBox(width: 64, child: Text(valueText, textAlign: TextAlign.end, style: BrandText.cellStrong(color))),
        ]),
      );
}

/// Vertical bar chart (daily bars in the Reports frame): yellow bars, optional target ticks.
class BarChart extends StatelessWidget {
  const BarChart({super.key, required this.values, required this.labels, this.targets});

  final List<double> values;
  final List<double>? targets;
  final List<String> labels;

  @override
  Widget build(BuildContext context) {
    final n = values.length;
    final step = n <= 10 ? 1 : (n / 10).ceil();
    return Column(children: [
      Expanded(child: CustomPaint(painter: _BarPainter(values, targets, Directionality.of(context) == TextDirection.rtl), size: Size.infinite)),
      const SizedBox(height: BrandTokens.s8),
      SizedBox(
        height: 16,
        child: Row(children: [
          for (var i = 0; i < n; i++)
            Expanded(child: i % step == 0 ? Text(labels[i], textAlign: TextAlign.center, maxLines: 1, style: BrandText.micro()) : const SizedBox()),
        ]),
      ),
    ]);
  }
}

class _BarPainter extends CustomPainter {
  _BarPainter(this.values, this.targets, this.rtl);
  final bool rtl;
  final List<double> values;
  final List<double>? targets;

  @override
  void paint(Canvas canvas, Size s) {
    final n = values.length;
    if (n == 0) return;
    final maxV = [...values, ...?targets].fold<double>(0, math.max);
    final grid = Paint()..color = BrandTokens.ink3;
    for (var g = 0; g <= 3; g++) {
      final y = s.height * g / 3;
      canvas.drawLine(Offset(0, y), Offset(s.width, y), grid);
    }
    if (maxV <= 0) return;
    // Figma Reports chart: target bar outlined (1.5 dim), actual bar yellow offset by 11px.
    final slot = s.width / n;
    final bw = math.min(40.0, slot * 0.45);
    final off = math.min(11.0, bw * 0.28);
    const r = Radius.circular(4);
    for (var i = 0; i < n; i++) {
      final cx = rtl ? s.width - (slot * i + slot / 2) : slot * i + slot / 2;
      final t = targets?[i];
      if (t != null && t > 0) {
        final th = s.height * t / (maxV * 1.1);
        canvas.drawRRect(
          RRect.fromRectAndRadius(Rect.fromLTWH(cx - bw / 2 - off / 2, s.height - th, bw, th), r),
          Paint()
            ..color = BrandTokens.dim
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5,
        );
      }
      final h = s.height * values[i] / (maxV * 1.1);
      final dx = t != null && t > 0 ? off / 2 : 0;
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(cx - bw / 2 + dx, s.height - h, bw, h), r), Paint()..color = BrandTokens.yellow);
    }
  }

  @override
  bool shouldRepaint(_BarPainter o) => o.values != values || o.targets != targets;
}
