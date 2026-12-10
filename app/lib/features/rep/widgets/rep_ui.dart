import 'package:material_ui/material_ui.dart';

import '../../../core/theme/brand_tokens.dart';

/// Phone layout metrics and type scale from the Stitch design system
/// (stitch_mrj_iphone_app_design/mr_juice_mrj_design_system.md): 390 wide, 16 margins,
/// 2px black outlines, hard 3px shadows, 48px tap targets, Cairo only.
abstract final class RepTokens {
  static const double margin = 16;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double section = 20;
  static const double tap = 48;
  static const double border = 2;
  static const double shadow = 3;
  static const double radiusCard = 14;
  static const double radiusControl = 12;
  static const double bottomBar = 92;
  static const Duration motion = Duration(milliseconds: 100);
}

abstract final class RepText {
  static TextStyle _s(double size, double height, FontWeight w, Color c) => TextStyle(
        fontFamily: BrandText.family,
        fontSize: size,
        height: height / size,
        fontWeight: w,
        fontVariations: [FontVariation.weight(w.value.toDouble())],
        color: c,
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  static TextStyle display([Color c = BrandTokens.yellow]) => _s(32, 38, FontWeight.w800, c);
  static TextStyle headlineLg([Color c = BrandTokens.white]) => _s(22, 28, FontWeight.w800, c);
  static TextStyle headline([Color c = BrandTokens.white]) => _s(18, 24, FontWeight.w800, c);
  static TextStyle titleLg([Color c = BrandTokens.white]) => _s(17, 23, FontWeight.w700, c);
  static TextStyle title([Color c = BrandTokens.white]) => _s(15, 21, FontWeight.w700, c);
  static TextStyle bodyLg([Color c = BrandTokens.white]) => _s(15, 22, FontWeight.w500, c);
  static TextStyle body([Color c = BrandTokens.mute]) => _s(13, 19, FontWeight.w500, c);
  static TextStyle label([Color c = BrandTokens.white]) => _s(14, 18, FontWeight.w700, c);
  static TextStyle labelSm([Color c = BrandTokens.white]) => _s(12, 16, FontWeight.w700, c);
}

BoxDecoration repBox({Color color = BrandTokens.ink2, double radius = RepTokens.radiusCard, bool shadow = false}) => BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: BrandTokens.line, width: RepTokens.border),
      boxShadow: shadow ? const [BoxShadow(color: BrandTokens.line, offset: Offset(RepTokens.shadow, RepTokens.shadow))] : null,
    );

/// Card: ink-2 fill, 2px black outline, radius 14, 16 padding.
class RepCard extends StatelessWidget {
  const RepCard({super.key, required this.child, this.padding = const EdgeInsets.all(RepTokens.lg), this.onTap, this.color = BrandTokens.ink2});

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final box = Container(padding: padding, decoration: repBox(color: color), child: child);
    if (onTap == null) return box;
    return Material(
      color: Colors.transparent,
      child: InkWell(onTap: onTap, borderRadius: BorderRadius.circular(RepTokens.radiusCard), child: box),
    );
  }
}

enum RepButtonKind { primary, dark, danger, success }

/// Primary yellow button with a hard 3px black shadow that compresses 2px on press.
class RepButton extends StatefulWidget {
  const RepButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.kind = RepButtonKind.primary,
    this.expand = true,
    this.height = RepTokens.tap,
    this.busy = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final RepButtonKind kind;
  final bool expand;
  final double height;
  final bool busy;

  @override
  State<RepButton> createState() => _RepButtonState();
}

class _RepButtonState extends State<RepButton> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null && !widget.busy;
    final (Color bg, Color fg) = switch (widget.kind) {
      RepButtonKind.primary => (BrandTokens.yellow, BrandTokens.line),
      RepButtonKind.dark => (BrandTokens.ink2, BrandTokens.white),
      RepButtonKind.danger => (BrandTokens.danger, BrandTokens.line),
      RepButtonKind.success => (BrandTokens.success, BrandTokens.line),
    };
    final raised = widget.kind != RepButtonKind.dark && enabled;
    final pressed = _down && raised;
    return GestureDetector(
      onTapDown: enabled ? (_) => setState(() => _down = true) : null,
      onTapUp: enabled ? (_) => setState(() => _down = false) : null,
      onTapCancel: () => setState(() => _down = false),
      onTap: enabled ? widget.onPressed : null,
      child: AnimatedContainer(
        duration: RepTokens.motion,
        curve: Curves.easeOut,
        height: widget.height,
        width: widget.expand ? double.infinity : null,
        transform: Matrix4.translationValues(pressed ? 2 : 0, pressed ? 2 : 0, 0),
        padding: const EdgeInsets.symmetric(horizontal: RepTokens.xl),
        decoration: BoxDecoration(
          color: enabled ? bg : BrandTokens.ink3,
          borderRadius: BorderRadius.circular(RepTokens.radiusControl),
          border: Border.all(color: BrandTokens.line, width: RepTokens.border),
          boxShadow: raised && !pressed ? const [BoxShadow(color: BrandTokens.line, offset: Offset(RepTokens.shadow, RepTokens.shadow))] : null,
        ),
        child: Row(mainAxisSize: widget.expand ? MainAxisSize.max : MainAxisSize.min, mainAxisAlignment: MainAxisAlignment.center, children: [
          if (widget.busy)
            SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2, color: fg))
          else ...[
            Flexible(child: Text(widget.label, maxLines: 1, overflow: TextOverflow.ellipsis, style: RepText.label(enabled ? fg : BrandTokens.mute))),
            if (widget.icon != null) ...[
              const SizedBox(width: RepTokens.sm),
              Icon(widget.icon, size: 22, color: enabled ? fg : BrandTokens.mute),
            ],
          ],
        ]),
      ),
    );
  }
}

/// 44px square outlined icon button (back arrow, map toggle, "+").
class RepIconButton extends StatelessWidget {
  const RepIconButton({super.key, required this.icon, required this.onPressed, required this.tooltip, this.primary = false, this.iconColor});

  final IconData icon;
  final VoidCallback? onPressed;
  final String tooltip;
  final bool primary;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) => Tooltip(
        message: tooltip,
        child: GestureDetector(
          onTap: onPressed,
          child: Container(
            width: 44,
            height: 44,
            decoration: repBox(color: primary ? BrandTokens.yellow : BrandTokens.ink2, radius: RepTokens.radiusControl, shadow: primary),
            child: Icon(icon, size: 22, color: iconColor ?? (primary ? BrandTokens.line : BrandTokens.white)),
          ),
        ),
      );
}

/// Pill chip; [selected] fills it with [selectedColor] (yellow by default). An [icon] after the
/// label marks a chip that opens a picker (e.g. [Icons.keyboard_arrow_down]).
class RepChip extends StatelessWidget {
  const RepChip({
    super.key,
    required this.label,
    this.selected = false,
    this.onTap,
    this.selectedColor = BrandTokens.yellow,
    this.color = BrandTokens.ink3,
    this.expand = false,
    this.icon,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final Color selectedColor;
  final Color color;
  final bool expand;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final fg = selected ? BrandTokens.line : BrandTokens.white;
    final text = Text(label, textAlign: TextAlign.center, style: RepText.label(fg));
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: RepTokens.motion,
        constraints: const BoxConstraints(minHeight: 44),
        padding: EdgeInsetsDirectional.only(start: RepTokens.lg, end: icon == null ? RepTokens.lg : RepTokens.md, top: RepTokens.sm, bottom: RepTokens.sm),
        decoration: BoxDecoration(
          color: selected ? selectedColor : color,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: BrandTokens.line, width: RepTokens.border),
        ),
        child: Center(
          widthFactor: 1,
          child: icon == null
              ? text
              : Row(mainAxisSize: MainAxisSize.min, children: [text, const SizedBox(width: RepTokens.xs), Icon(icon, size: 20, color: fg)]),
        ),
      ),
    );
  }
}

/// Bottom sheet of chips for picking one value: [options] are (value, label) pairs, the selected
/// one filled. Returns the pick wrapped in a record (its value may be null, e.g. an "all" option),
/// or null when the sheet is closed without a pick.
Future<(T?,)?> showRepPicker<T>(BuildContext context, {required String title, required T? selected, required List<(T?, String)> options}) =>
    showModalBottomSheet<(T?,)>(
      context: context,
      useRootNavigator: true,
      useSafeArea: true,
      backgroundColor: BrandTokens.ink2,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(RepTokens.radiusCard)),
        side: BorderSide(color: BrandTokens.line, width: RepTokens.border),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.fromLTRB(RepTokens.margin, RepTokens.md, RepTokens.margin, RepTokens.xl),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Center(
            child: Container(width: 40, height: 4, decoration: BoxDecoration(color: BrandTokens.dim, borderRadius: BorderRadius.circular(999))),
          ),
          const SizedBox(height: RepTokens.lg),
          Text(title, style: RepText.headline()),
          const SizedBox(height: RepTokens.lg),
          Wrap(spacing: RepTokens.sm, runSpacing: RepTokens.sm, children: [
            for (final (value, label) in options)
              RepChip(label: label, selected: value == selected, onTap: () => Navigator.of(context).pop((value,))),
          ]),
        ]),
      ),
    );

/// Small status pill: coloured fill, black outline, black text.
class RepPill extends StatelessWidget {
  const RepPill({super.key, required this.label, required this.color, this.textColor = BrandTokens.line, this.thinBorder = false});

  final String label;
  final Color color;
  final Color textColor;
  final bool thinBorder;

  static Color forStatus(String status) => switch (status) {
        'approved' => BrandTokens.success,
        'rejected' => BrandTokens.danger,
        _ => BrandTokens.orange,
      };

  static Color forPriority(String p) => switch (p) { 'high' => BrandTokens.danger, 'normal' => BrandTokens.orange, _ => BrandTokens.ink3 };

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: RepTokens.md, vertical: 2),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: BrandTokens.line, width: thinBorder ? 1 : RepTokens.border),
        ),
        child: Text(label, maxLines: 1, style: RepText.labelSm(textColor)),
      );
}

/// Yes/no switch drawn like the design: yellow track when on, black knob.
class RepToggle extends StatelessWidget {
  const RepToggle({super.key, required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: () => onChanged(!value),
        child: AnimatedContainer(
          duration: RepTokens.motion,
          width: 56,
          height: 32,
          padding: const EdgeInsets.all(RepTokens.xs),
          alignment: value ? AlignmentDirectional.centerStart : AlignmentDirectional.centerEnd,
          decoration: BoxDecoration(
            color: value ? BrandTokens.yellow : BrandTokens.ink3,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: BrandTokens.line, width: RepTokens.border),
          ),
          child: Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(shape: BoxShape.circle, color: value ? BrandTokens.line : BrandTokens.mute),
          ),
        ),
      );
}

/// Labelled text input: ink-3 fill, 2px black outline turning yellow on focus.
class RepField extends StatelessWidget {
  const RepField({
    super.key,
    required this.label,
    required this.controller,
    this.hint,
    this.keyboardType,
    this.obscure = false,
    this.suffix,
    this.validator,
    this.maxLines = 1,
    this.textDirection,
    this.onSubmitted,
    this.autofocus = false,
  });

  final String label;
  final TextEditingController controller;
  final String? hint;
  final TextInputType? keyboardType;
  final bool obscure;
  final Widget? suffix;
  final FormFieldValidator<String>? validator;
  final int maxLines;
  final TextDirection? textDirection;
  final ValueChanged<String>? onSubmitted;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    OutlineInputBorder b(Color c) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(RepTokens.radiusControl),
          borderSide: BorderSide(color: c, width: RepTokens.border),
        );
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
      Text(label, style: RepText.label()),
      const SizedBox(height: RepTokens.xs),
      TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        obscureText: obscure,
        validator: validator,
        maxLines: maxLines,
        autofocus: autofocus,
        textDirection: textDirection,
        onFieldSubmitted: onSubmitted,
        style: RepText.bodyLg(),
        cursorColor: BrandTokens.yellow,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: RepText.bodyLg(BrandTokens.dim),
          filled: true,
          fillColor: BrandTokens.ink3,
          isDense: true,
          constraints: const BoxConstraints(minHeight: RepTokens.tap),
          contentPadding: const EdgeInsets.symmetric(horizontal: RepTokens.lg, vertical: 13),
          suffixIcon: suffix,
          errorStyle: RepText.labelSm(BrandTokens.danger),
          enabledBorder: b(BrandTokens.line),
          focusedBorder: b(BrandTokens.yellow),
          errorBorder: b(BrandTokens.danger),
          focusedErrorBorder: b(BrandTokens.danger),
        ),
      ),
    ]);
  }
}

/// Top bar of pushed screens: back button, centred title, optional trailing widget.
class RepTopBar extends StatelessWidget {
  const RepTopBar({super.key, required this.title, this.trailing, this.onBack, this.backTooltip});

  final String title;
  final Widget? trailing;
  final VoidCallback? onBack;
  final String? backTooltip;

  @override
  Widget build(BuildContext context) => Row(children: [
        RepIconButton(
          icon: Icons.arrow_back,
          tooltip: backTooltip ?? MaterialLocalizations.of(context).backButtonTooltip,
          onPressed: onBack ?? () => Navigator.of(context).maybePop(),
        ),
        const SizedBox(width: RepTokens.sm),
        Expanded(child: Text(title, textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis, style: RepText.headline())),
        const SizedBox(width: RepTokens.sm),
        SizedBox(width: 44, child: Center(child: trailing)),
      ]);
}

/// Section header with an optional action link ("عرض الكل").
class RepSectionHeader extends StatelessWidget {
  const RepSectionHeader({super.key, required this.title, this.action, this.onAction});

  final String title;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Row(children: [
        Expanded(child: Text(title, style: RepText.headline())),
        if (action != null) GestureDetector(onTap: onAction, child: Text(action!, style: RepText.label(BrandTokens.yellow))),
      ]);
}

/// Yellow track with an orange liquid fill and wavy edge (design "Monthly targets").
class RepLiquidBar extends StatelessWidget {
  const RepLiquidBar({super.key, required this.value});

  final double value;

  @override
  Widget build(BuildContext context) => Container(
        height: 24,
        clipBehavior: Clip.antiAlias,
        decoration: repBox(color: BrandTokens.yellow, radius: RepTokens.radiusControl),
        child: LayoutBuilder(builder: (context, c) {
          final w = c.maxWidth * value.clamp(0, 1);
          return Align(
            alignment: AlignmentDirectional.centerStart,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: w,
              child: CustomPaint(painter: _WavePainter(), child: const SizedBox.expand()),
            ),
          );
        }),
      );
}

class _WavePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = BrandTokens.orange;
    canvas.drawRect(Rect.fromLTWH(0, 3, size.width, size.height - 3), p);
    final wave = Path()..moveTo(0, 4);
    const seg = 15.0;
    for (var x = 0.0; x < size.width; x += seg * 2) {
      wave.quadraticBezierTo(x + seg / 2, -1, x + seg, 4);
      wave.quadraticBezierTo(x + seg * 1.5, 9, x + seg * 2, 4);
    }
    wave
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    canvas.drawPath(wave, p);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_WavePainter old) => false;
}

/// "1 / 4" progress segments of the add-store flow.
class RepStepper extends StatelessWidget {
  const RepStepper({super.key, required this.step, this.count = 4});

  final int step;
  final int count;

  @override
  Widget build(BuildContext context) => Row(children: [
        for (var i = 0; i < count; i++) ...[
          if (i > 0) const SizedBox(width: RepTokens.xs),
          Expanded(
            child: Container(
              height: 8,
              decoration: BoxDecoration(
                color: i <= step ? BrandTokens.yellow : BrandTokens.ink3,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: BrandTokens.line),
              ),
            ),
          ),
        ],
      ]);
}

/// Empty-state line used inside lists.
class RepEmpty extends StatelessWidget {
  const RepEmpty({super.key, required this.text, this.icon = Icons.inbox_outlined});

  final String text;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: RepTokens.xl * 2),
        child: Column(children: [
          Icon(icon, size: 40, color: BrandTokens.dim),
          const SizedBox(height: RepTokens.sm),
          Text(text, textAlign: TextAlign.center, style: RepText.body()),
        ]),
      );
}

void repSnack(BuildContext context, String text, {bool error = false}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      behavior: SnackBarBehavior.floating,
      backgroundColor: error ? BrandTokens.danger : BrandTokens.ink3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(RepTokens.radiusControl),
        side: const BorderSide(color: BrandTokens.line, width: RepTokens.border),
      ),
      content: Text(text, style: RepText.label(error ? BrandTokens.line : BrandTokens.white)),
    ));
}
