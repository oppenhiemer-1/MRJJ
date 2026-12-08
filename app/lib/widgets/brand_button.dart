import 'package:material_ui/material_ui.dart';

import '../core/theme/brand_tokens.dart';

enum BrandButtonKind { primary, secondary, danger, outline }

/// Figma "Button / Primary" (yellow, hard 3/3 shadow) and "Button / Secondary" (ink-3 fill).
/// `outline` is the plan's secondary style (2px yellow border) used on the login screen.
class BrandButton extends StatefulWidget {
  const BrandButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.kind = BrandButtonKind.primary,
    this.icon,
    this.width,
    this.height = BrandTokens.controlHeight,
    this.busy = false,
  });

  const BrandButton.secondary({super.key, required this.label, required this.onPressed, this.icon, this.width, this.height = BrandTokens.controlHeight, this.busy = false})
      : kind = BrandButtonKind.secondary;

  final String label;
  final VoidCallback? onPressed;
  final BrandButtonKind kind;
  final IconData? icon;
  final double? width;
  final double height;
  final bool busy;

  @override
  State<BrandButton> createState() => _BrandButtonState();
}

class _BrandButtonState extends State<BrandButton> {
  bool _hover = false;
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null && !widget.busy;
    final (Color bg, Color fg, BorderSide border) = switch (widget.kind) {
      BrandButtonKind.primary => (BrandTokens.yellow, BrandTokens.ink, BorderSide.none),
      BrandButtonKind.secondary => (BrandTokens.ink3, BrandTokens.white, BorderSide.none),
      BrandButtonKind.danger => (BrandTokens.ink3, BrandTokens.danger, BorderSide.none),
      BrandButtonKind.outline => (Colors.transparent, BrandTokens.yellow, const BorderSide(color: BrandTokens.yellow, width: 2)),
    };
    final primary = widget.kind == BrandButtonKind.primary;
    final shadow = primary && enabled && !_down
        ? const [BoxShadow(color: Colors.black, offset: Offset(BrandTokens.hardShadowOffset, BrandTokens.hardShadowOffset))]
        : const <BoxShadow>[];
    final hoverBg = _hover && enabled ? Color.lerp(bg, BrandTokens.white, primary ? 0.12 : 0.06)! : bg;

    return MouseRegion(
      cursor: enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        onTapDown: enabled ? (_) => setState(() => _down = true) : null,
        onTapCancel: () => setState(() => _down = false),
        onTapUp: enabled ? (_) => setState(() => _down = false) : null,
        onTap: enabled ? widget.onPressed : null,
        child: AnimatedContainer(
          duration: BrandTokens.motion,
          width: widget.width,
          height: widget.height,
          transform: Matrix4.translationValues(0, _down && primary ? BrandTokens.hardShadowOffset / 2 : 0, 0),
          padding: const EdgeInsets.symmetric(horizontal: BrandTokens.s16),
          decoration: BoxDecoration(
            color: enabled ? hoverBg : bg.withValues(alpha: 0.45),
            borderRadius: BorderRadius.circular(BrandTokens.radiusControl),
            border: Border.fromBorderSide(border),
            boxShadow: shadow,
          ),
          child: Row(
            mainAxisSize: widget.width == null ? MainAxisSize.min : MainAxisSize.max,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (widget.busy)
                SizedBox.square(dimension: 16, child: CircularProgressIndicator(strokeWidth: 2, color: fg))
              else if (widget.icon != null)
                Icon(widget.icon, size: 18, color: enabled ? fg : fg.withValues(alpha: 0.6)),
              if (widget.busy || widget.icon != null) const SizedBox(width: BrandTokens.s8),
              Flexible(
                child: Text(widget.label,
                    maxLines: 1, overflow: TextOverflow.ellipsis, style: BrandText.button(enabled ? fg : fg.withValues(alpha: 0.6))),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Small square icon button used in panels and table rows.
class BrandIconButton extends StatelessWidget {
  const BrandIconButton({super.key, required this.icon, required this.onPressed, required this.tooltip, this.color = BrandTokens.mute, this.size = 36});

  final IconData icon;
  final VoidCallback? onPressed;
  final String tooltip;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => Tooltip(
        message: tooltip,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(BrandTokens.radiusField),
          child: SizedBox.square(dimension: size, child: Icon(icon, size: 20, color: onPressed == null ? color.withValues(alpha: 0.4) : color)),
        ),
      );
}
