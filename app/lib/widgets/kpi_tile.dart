import 'package:material_ui/material_ui.dart';

import '../core/theme/brand_tokens.dart';

/// Figma "KPI tile": 132 high, ink-2, radius 14, padding 16/12; label, big yellow value, coloured note.
class KpiTile extends StatelessWidget {
  const KpiTile({super.key, required this.label, required this.value, this.note, this.noteColor = BrandTokens.success, this.onTap});

  final String label;
  final String value;
  final String? note;
  final Color noteColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Material(
        color: BrandTokens.ink2,
        borderRadius: BorderRadius.circular(BrandTokens.radiusCard),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(BrandTokens.radiusCard),
          child: Container(
            height: BrandTokens.kpiHeight,
            padding: const EdgeInsets.symmetric(horizontal: BrandTokens.s16, vertical: BrandTokens.s12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(label, style: BrandText.label(), maxLines: 1, overflow: TextOverflow.ellipsis),
              FittedBox(fit: BoxFit.scaleDown, alignment: AlignmentDirectional.centerStart, child: Text(value, style: BrandText.kpiValue())),
              if (note != null) Text(note!, style: BrandText.caption(noteColor), maxLines: 1, overflow: TextOverflow.ellipsis),
            ]),
          ),
        ),
      );
}
