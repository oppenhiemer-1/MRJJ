import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/app_mode.dart';
import '../../../core/l10n/l10n_ext.dart';
import '../../../core/theme/brand_tokens.dart';
import '../../../data/models.dart';
import '../../../data/providers.dart';
import '../../../widgets/brand_button.dart';

final installedVersionProvider = FutureProvider<String>((ref) async => (await PackageInfo.fromPlatform()).version);

/// The server's name for this app (plan 14): the admin app is 'windows'; the phone app is 'ios' or 'android'.
final versionPlatformProvider = Provider<String>(
    (ref) => ref.watch(appModeProvider) == AppMode.admin ? 'windows' : (Platform.isIOS ? 'ios' : 'android'));

/// Compares dotted versions numerically ("1.10.0" > "1.9.3").
int compareVersions(String a, String b) {
  List<int> p(String v) => v.split('.').map((e) => int.tryParse(e) ?? 0).toList();
  final x = p(a), y = p(b);
  for (var i = 0; i < 3; i++) {
    final d = (i < x.length ? x[i] : 0) - (i < y.length ? y[i] : 0);
    if (d != 0) return d.sign;
  }
  return 0;
}

enum VersionStatus { ok, updateAvailable, blocked }

class VersionCheck {
  const VersionCheck(this.status, this.installed, this.server);
  final VersionStatus status;
  final String installed;
  final AppVersionInfo? server;
}

/// Plan 14: on launch, below min_supported blocks with a download link; below latest shows a banner.
final versionCheckProvider = FutureProvider<VersionCheck>((ref) async {
  final installed = await ref.watch(installedVersionProvider.future);
  try {
    final server = await ref.watch(adminApiProvider).appVersion(ref.watch(versionPlatformProvider));
    if (compareVersions(installed, server.minSupported) < 0) return VersionCheck(VersionStatus.blocked, installed, server);
    if (compareVersions(installed, server.latest) < 0) return VersionCheck(VersionStatus.updateAvailable, installed, server);
    return VersionCheck(VersionStatus.ok, installed, server);
  } catch (_) {
    // Unreachable server: the login screen reports connectivity; do not block here.
    return VersionCheck(VersionStatus.ok, installed, null);
  }
});

class _Dismissed extends Notifier<bool> {
  @override
  bool build() => false;
  void dismiss() => state = true;
}

final _bannerDismissed = NotifierProvider<_Dismissed, bool>(_Dismissed.new);

Future<void> openDownload(String? url) async {
  if (url == null) return;
  final uri = Uri.tryParse(url);
  if (uri != null) await launchUrl(uri);
}

class UpdateBanner extends ConsumerWidget {
  const UpdateBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final check = ref.watch(versionCheckProvider).value;
    if (check == null || check.status != VersionStatus.updateAvailable || ref.watch(_bannerDismissed)) return const SizedBox.shrink();
    return Container(
      color: BrandTokens.orange,
      padding: const EdgeInsets.symmetric(horizontal: BrandTokens.pagePadH, vertical: BrandTokens.s6),
      child: Row(children: [
        Expanded(child: Text(context.l.updateAvailable(check.server!.latest), style: BrandText.bodyStrong(BrandTokens.ink))),
        if (check.server!.downloadUrl != null)
          TextButton(
            onPressed: () => openDownload(check.server!.downloadUrl),
            child: Text(context.l.download, style: BrandText.bodyStrong(BrandTokens.ink)),
          ),
        TextButton(
          onPressed: () => ref.read(_bannerDismissed.notifier).dismiss(),
          child: Text(context.l.dismiss, style: BrandText.body(BrandTokens.ink)),
        ),
      ]),
    );
  }
}

/// Full-screen block shown instead of the app when the installed version is too old.
class UpdateRequired extends StatelessWidget {
  const UpdateRequired({super.key, required this.check});

  final VersionCheck check;

  @override
  Widget build(BuildContext context) => Center(
        child: SizedBox(
          width: 420,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Image.asset('assets/brand/logo.png', width: 220),
            const SizedBox(height: BrandTokens.s24),
            Text(context.l.updateRequiredTitle, style: BrandText.modalTitle()),
            const SizedBox(height: BrandTokens.s10),
            Text(context.l.updateRequiredBody(check.installed, check.server!.minSupported),
                textAlign: TextAlign.center, style: BrandText.body(BrandTokens.mute)),
            const SizedBox(height: BrandTokens.s24),
            if (check.server!.downloadUrl != null)
              BrandButton(label: context.l.download, onPressed: () => openDownload(check.server!.downloadUrl), width: 200),
          ]),
        ),
      );
}

/// The phone app's version check (plan 14), around the whole app: a full-screen block below
/// min_supported, a dismissible banner above the app below latest. Offline it lets the app run.
class PhoneVersionGate extends ConsumerWidget {
  const PhoneVersionGate({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final check = ref.watch(versionCheckProvider).value;
    if (check?.status == VersionStatus.blocked) {
      return Material(
        color: BrandTokens.ink,
        child: SafeArea(child: Padding(padding: const EdgeInsets.all(BrandTokens.s24), child: UpdateRequired(check: check!))),
      );
    }
    if (check?.status != VersionStatus.updateAvailable || ref.watch(_bannerDismissed)) return child;
    return Column(children: [
      const Material(color: BrandTokens.orange, child: SafeArea(bottom: false, child: UpdateBanner())),
      Expanded(child: MediaQuery.removePadding(context: context, removeTop: true, child: child)),
    ]);
  }
}
