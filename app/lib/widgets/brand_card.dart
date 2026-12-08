import 'package:material_ui/material_ui.dart';

import '../core/theme/brand_tokens.dart';

/// Figma card surface: ink-2, radius 14, padding 20/16.
class BrandCard extends StatelessWidget {
  const BrandCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.symmetric(horizontal: BrandTokens.cardPadH, vertical: BrandTokens.cardPadV),
    this.color = BrandTokens.ink2,
    this.border,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color color;
  final BoxBorder? border;

  @override
  Widget build(BuildContext context) => Container(
        padding: padding,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(BrandTokens.radiusCard), border: border),
        child: child,
      );
}

/// Card heading row: title (Black 16) at the start, caption or action at the end.
class CardHeading extends StatelessWidget {
  const CardHeading({super.key, required this.title, this.trailing});

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 28,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(child: Text(title, style: BrandText.cardTitle(), overflow: TextOverflow.ellipsis)),
            ?trailing,
          ],
        ),
      );
}

/// Page heading: title (Black 28) + subtitle on the start side, actions on the end side. Height 60.
class PageHeading extends StatelessWidget {
  const PageHeading({super.key, required this.title, this.subtitle, this.actions = const []});

  final String title;
  final String? subtitle;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 60,
        child: Row(
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: BrandText.pageTitle()),
                if (subtitle != null) Text(subtitle!, style: BrandText.cell(BrandTokens.mute)),
              ],
            ),
            const Spacer(),
            for (var i = 0; i < actions.length; i++) ...[
              if (i > 0) const SizedBox(width: BrandTokens.s10),
              actions[i],
            ],
          ],
        ),
      );
}
