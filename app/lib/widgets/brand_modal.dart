import 'package:material_ui/material_ui.dart';

import '../core/theme/brand_tokens.dart';

/// Figma "Modal": 500 wide, ink-2, 1px ink-3 border, radius 14, padding 24/28, 16 gap,
/// title (Black 24) with × close, optional subtitle, body and action row.
class BrandModal extends StatelessWidget {
  const BrandModal({super.key, required this.title, this.subtitle, required this.body, required this.actions, this.width = 500});

  final String title;
  final String? subtitle;
  final Widget body;
  final List<Widget> actions;
  final double width;

  static Future<T?> show<T>(BuildContext context, Widget modal) => showGeneralDialog<T>(
        context: context,
        barrierDismissible: true,
        barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
        barrierColor: BrandTokens.scrim,
        transitionDuration: BrandTokens.motion,
        pageBuilder: (_, _, _) => modal,
        transitionBuilder: (_, a, _, child) => FadeTransition(opacity: a, child: child),
      );

  @override
  Widget build(BuildContext context) => Center(
        child: Material(
          color: Colors.transparent,
          child: Container(
            width: width,
            constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height - 48),
            padding: const EdgeInsets.symmetric(horizontal: BrandTokens.s28, vertical: BrandTokens.s24),
            decoration: BoxDecoration(
              color: BrandTokens.ink2,
              borderRadius: BorderRadius.circular(BrandTokens.radiusCard),
              border: Border.all(color: BrandTokens.ink3),
            ),
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              SizedBox(
                height: 38,
                child: Row(children: [
                  Expanded(child: Text(title, style: BrandText.modalTitle(), overflow: TextOverflow.ellipsis)),
                  InkWell(
                    onTap: () => Navigator.of(context).maybePop(),
                    borderRadius: BorderRadius.circular(BrandTokens.radiusField),
                    child: Padding(
                      padding: const EdgeInsets.all(BrandTokens.s4),
                      child: Text('×', style: BrandText.modalTitle(BrandTokens.mute).copyWith(fontWeight: FontWeight.w400)),
                    ),
                  ),
                ]),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: BrandTokens.s16),
                Text(subtitle!, style: BrandText.cell(BrandTokens.mute)),
              ],
              const SizedBox(height: BrandTokens.s16),
              Flexible(child: SingleChildScrollView(child: body)),
              const SizedBox(height: BrandTokens.s16),
              SizedBox(
                height: BrandTokens.controlHeight,
                // Callers pass [cancel, …, primary]; Figma puts the primary on the start side and cancel at the far end.
                child: Row(children: [
                  for (final (i, a) in actions.reversed.indexed) ...[
                    if (i == actions.length - 1 && actions.length > 1) const Spacer() else if (i > 0) const SizedBox(width: BrandTokens.s10),
                    a,
                  ],
                ]),
              ),
            ]),
          ),
        ),
      );
}

/// Vertical stack of form rows with the Figma 16px gap.
class FormRows extends StatelessWidget {
  const FormRows({super.key, required this.children, this.gap = BrandTokens.s16});

  final List<Widget> children;
  final double gap;

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
        for (var i = 0; i < children.length; i++) ...[if (i > 0) SizedBox(height: gap), children[i]],
      ]);
}
