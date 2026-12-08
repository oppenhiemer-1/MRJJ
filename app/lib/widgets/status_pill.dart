import 'package:material_ui/material_ui.dart';

import '../core/theme/brand_tokens.dart';

/// Figma "Pill": ink background, radius 8, 30 high, coloured label.
/// Plan colours: draft mute, pending orange-family (Figma: yellow), approved success, rejected danger.
class StatusPill extends StatelessWidget {
  const StatusPill({super.key, required this.label, required this.color, this.width = 104});

  final String label;
  final Color color;
  final double? width;

  static Color colorFor(String status) => switch (status) {
        'approved' || 'done' => BrandTokens.success,
        'rejected' || 'cancelled' => BrandTokens.danger,
        'pending' || 'open' => BrandTokens.yellow,
        _ => BrandTokens.mute,
      };

  @override
  Widget build(BuildContext context) => Container(
        width: width,
        height: BrandTokens.pillHeight,
        padding: const EdgeInsets.symmetric(horizontal: BrandTokens.s12),
        alignment: Alignment.center,
        decoration: BoxDecoration(color: BrandTokens.ink, borderRadius: BorderRadius.circular(BrandTokens.radiusPill)),
        child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: BrandText.cellStrong(color)),
      );
}

/// Benchmark badge (plan 4.3): small orange badge with a star and the lookup label.
class BenchmarkBadge extends StatelessWidget {
  const BenchmarkBadge({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => Container(
        height: 22,
        padding: const EdgeInsets.symmetric(horizontal: BrandTokens.s8),
        decoration: BoxDecoration(color: BrandTokens.orange, borderRadius: BorderRadius.circular(BrandTokens.radiusPill)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.star_rounded, size: 14, color: BrandTokens.ink),
          const SizedBox(width: BrandTokens.s4),
          Text(label, style: BrandText.microStrong(BrandTokens.ink)),
        ]),
      );
}

/// Coloured dot + text, used for legends and inline status (Figma "● …" texts).
class DotLabel extends StatelessWidget {
  const DotLabel({super.key, required this.label, required this.color, this.style});

  final String label;
  final Color color;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
        Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: BrandTokens.s6),
        Flexible(child: Text(label, overflow: TextOverflow.ellipsis, style: style ?? BrandText.caption(color))),
      ]);
}
