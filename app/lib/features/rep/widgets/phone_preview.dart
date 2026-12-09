import 'package:material_ui/material_ui.dart';

import '../../../core/theme/brand_tokens.dart';

/// Windows-only preview of the rep app: an iPhone-sized (390x844) viewport centred in the window,
/// so screens can be checked against the Stitch frames without a Mac.
class PhonePreview extends StatelessWidget {
  const PhonePreview({super.key, required this.child});

  final Widget child;

  static const size = Size(390, 844);

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    return ColoredBox(
      color: BrandTokens.inkDim,
      child: Center(
        child: FittedBox(
          child: Container(
            width: size.width,
            height: size.height,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: BrandTokens.ink3, width: 2),
            ),
            child: MediaQuery(
              data: mq.copyWith(size: size, padding: const EdgeInsets.only(top: 20), viewPadding: const EdgeInsets.only(top: 20)),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}
