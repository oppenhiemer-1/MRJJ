import 'package:material_ui/material_ui.dart';

import '../core/l10n/l10n_ext.dart';
import '../core/theme/brand_tokens.dart';
import 'brand_button.dart';

class LoadingView extends StatelessWidget {
  const LoadingView({super.key});

  @override
  Widget build(BuildContext context) =>
      const Center(child: SizedBox.square(dimension: 28, child: CircularProgressIndicator(strokeWidth: 2.5, color: BrandTokens.yellow)));
}

class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.error, this.onRetry});

  final Object error;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.error_outline, color: BrandTokens.danger, size: 32),
          const SizedBox(height: BrandTokens.s10),
          Text(context.errorText(error), style: BrandText.body(BrandTokens.mute), textAlign: TextAlign.center),
          if (onRetry != null) ...[
            const SizedBox(height: BrandTokens.s16),
            BrandButton.secondary(label: context.l.retry, onPressed: onRetry),
          ],
        ]),
      );
}

class EmptyView extends StatelessWidget {
  const EmptyView({super.key, required this.text, this.icon = Icons.inbox_outlined});

  final String text;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, color: BrandTokens.ink3, size: 36),
          const SizedBox(height: BrandTokens.s8),
          Text(text, style: BrandText.body(BrandTokens.mute)),
        ]),
      );
}

/// Sync indicator drop (plan 4.3): yellow = pending, green = synced, red = error.
/// Used by the iPhone app bar; shown in the component gallery.
enum SyncState { pending, synced, error }

class SyncDrop extends StatelessWidget {
  const SyncDrop({super.key, required this.state, this.onTap, this.size = 22});

  final SyncState state;
  final VoidCallback? onTap;
  final double size;

  @override
  Widget build(BuildContext context) {
    final color = switch (state) {
      SyncState.pending => BrandTokens.yellow,
      SyncState.synced => BrandTokens.success,
      SyncState.error => BrandTokens.danger,
    };
    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: Padding(
        padding: const EdgeInsets.all(BrandTokens.s6),
        child: CustomPaint(size: Size(size * 0.75, size), painter: _DropPainter(color)),
      ),
    );
  }
}

class _DropPainter extends CustomPainter {
  _DropPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size s) {
    final w = s.width;
    final h = s.height;
    final p = Path()
      ..moveTo(w / 2, 0)
      ..cubicTo(w * 0.15, h * 0.35, 0, h * 0.55, 0, h * 0.68)
      ..arcToPoint(Offset(w, h * 0.68), radius: Radius.circular(w / 2), clockwise: false)
      ..cubicTo(w, h * 0.55, w * 0.85, h * 0.35, w / 2, 0)
      ..close();
    canvas.drawPath(p, Paint()..color = color);
    canvas.drawPath(p, Paint()..color = BrandTokens.ink..style = PaintingStyle.stroke..strokeWidth = 1.5);
  }

  @override
  bool shouldRepaint(_DropPainter o) => o.color != color;
}
