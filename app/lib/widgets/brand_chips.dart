import 'package:material_ui/material_ui.dart';

import '../core/theme/brand_tokens.dart';
import 'brand_icon.dart';

/// Figma "Chip / Filter": ink-3, 36 high, radius 12, label + chevron. Opens a menu of options.
class FilterDropdownChip<T> extends StatelessWidget {
  const FilterDropdownChip({
    super.key,
    required this.label,
    required this.value,
    required this.options,
    required this.onSelected,
    required this.allLabel,
    this.minWidth = 112,
  });

  /// Text shown when nothing is selected.
  final String label;
  final T? value;
  final List<(T, String)> options;
  final ValueChanged<T?> onSelected;
  final String allLabel;
  final double minWidth;

  @override
  Widget build(BuildContext context) {
    String text = label;
    for (final o in options) {
      if (o.$1 == value) text = o.$2;
    }
    final active = value != null;
    return PopupMenuButton<Object>(
      tooltip: '',
      position: PopupMenuPosition.under,
      constraints: const BoxConstraints(minWidth: 180, maxHeight: 420),
      onSelected: (v) => onSelected(v == _all ? null : v as T),
      itemBuilder: (_) => [
        PopupMenuItem<Object>(value: _all, child: Text(allLabel, style: BrandText.body(BrandTokens.mute))),
        for (final o in options)
          PopupMenuItem<Object>(
            value: o.$1 as Object,
            child: Text(o.$2, style: BrandText.body(o.$1 == value ? BrandTokens.yellow : BrandTokens.white)),
          ),
      ],
      child: Container(
        height: BrandTokens.chipHeight,
        constraints: BoxConstraints(minWidth: minWidth),
        padding: const EdgeInsets.symmetric(horizontal: BrandTokens.s16),
        decoration: BoxDecoration(
          color: BrandTokens.ink3,
          borderRadius: BorderRadius.circular(BrandTokens.radiusControl),
          border: active ? Border.all(color: BrandTokens.yellow, width: 1) : null,
        ),
        child: Row(mainAxisSize: MainAxisSize.min, mainAxisAlignment: MainAxisAlignment.center, children: [
          Flexible(child: Text(text, overflow: TextOverflow.ellipsis, style: BrandText.cellStrong(active ? BrandTokens.yellow : BrandTokens.mute))),
          const SizedBox(width: BrandTokens.s8),
          BrandIcon('chevron', size: 14, color: active ? BrandTokens.yellow : null),
        ]),
      ),
    );
  }

  static const Object _all = Object();
}

/// Classification chip (plan 4.3): outlined when off, yellow fill + ink text when on.
class BrandChip extends StatelessWidget {
  const BrandChip({super.key, required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(BrandTokens.radiusControl),
        child: AnimatedContainer(
          duration: BrandTokens.motion,
          height: BrandTokens.chipHeight,
          padding: const EdgeInsets.symmetric(horizontal: BrandTokens.s16),
          decoration: BoxDecoration(
            color: selected ? BrandTokens.yellow : Colors.transparent,
            borderRadius: BorderRadius.circular(BrandTokens.radiusControl),
            border: Border.all(color: selected ? BrandTokens.yellow : BrandTokens.ink3, width: 1.5),
          ),
          // widthFactor 1: hug the label instead of filling the parent's width.
          child: Center(widthFactor: 1, child: Text(label, style: BrandText.cellStrong(selected ? BrandTokens.ink : BrandTokens.white))),
        ),
      );
}

/// Segmented toggle built from BrandChips (e.g. table / board view, period selectors).
class ChipToggle<T> extends StatelessWidget {
  const ChipToggle({super.key, required this.value, required this.options, required this.onChanged});

  final T value;
  final List<(T, String)> options;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) => Wrap(spacing: BrandTokens.s8, children: [
        for (final o in options) BrandChip(label: o.$2, selected: o.$1 == value, onTap: () => onChanged(o.$1)),
      ]);
}
