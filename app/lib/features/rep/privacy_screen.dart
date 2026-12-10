import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n_ext.dart';
import '../../core/theme/brand_tokens.dart';
import 'widgets/rep_ui.dart';

/// In-app privacy policy (plan 14). Opened from the sign-in screen and the Sync tab, signed in or not,
/// so it is pushed on top of the router rather than being a route behind the sign-in redirect.
class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  static Future<void> open(BuildContext context) =>
      Navigator.of(context, rootNavigator: true).push(MaterialPageRoute<void>(builder: (_) => const PrivacyScreen()));

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final sections = [
      (l.privacyCollectTitle, l.privacyCollectBody),
      (l.privacyUseTitle, l.privacyUseBody),
      (l.privacyShareTitle, l.privacyShareBody),
      (l.privacyKeepTitle, l.privacyKeepBody),
      (l.privacyChoicesTitle, l.privacyChoicesBody),
      (l.privacySecurityTitle, l.privacySecurityBody),
      (l.privacyContactTitle, l.privacyContactBody),
    ];
    return Scaffold(
      backgroundColor: BrandTokens.ink,
      appBar: AppBar(
        backgroundColor: BrandTokens.ink,
        foregroundColor: BrandTokens.white,
        surfaceTintColor: Colors.transparent,
        title: Text(l.privacyTitle, style: RepText.headline()),
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(RepTokens.margin, RepTokens.sm, RepTokens.margin, RepTokens.xl),
          children: [
            Text(l.privacyIntro, style: RepText.bodyLg()),
            const SizedBox(height: RepTokens.xs),
            Text(l.privacyUpdated, style: RepText.labelSm(BrandTokens.mute)),
            for (final (title, body) in sections) ...[
              const SizedBox(height: RepTokens.md),
              RepCard(
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Text(title, style: RepText.title(BrandTokens.yellow)),
                  const SizedBox(height: RepTokens.sm),
                  Text(body, style: RepText.bodyLg(BrandTokens.mute)),
                ]),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// "Privacy policy" link used on the sign-in screen and the Sync tab.
class PrivacyLink extends StatelessWidget {
  const PrivacyLink({super.key, this.color = BrandTokens.mute});

  final Color color;

  @override
  Widget build(BuildContext context) => TextButton.icon(
        onPressed: () => PrivacyScreen.open(context),
        icon: Icon(Icons.privacy_tip_outlined, size: 18, color: color),
        label: Text(context.l.privacyTitle, style: RepText.labelSm(color)),
      );
}
