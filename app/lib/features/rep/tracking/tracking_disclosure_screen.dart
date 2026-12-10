import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n_ext.dart';
import '../../../core/theme/brand_tokens.dart';
import '../../../widgets/feedback.dart';
import '../rep_providers.dart';
import '../widgets/rep_ui.dart';
import 'shift_tracker.dart';

/// Kv key set once the rep has seen the disclosure.
const kTrackingDisclosure = 'tracking.disclosure_seen';

/// Full-screen disclosure shown before the first tracking permission prompt: what is tracked, when,
/// and who sees it (plan sections 9 and 14). Asks for "When In Use", then "Always".
/// Pops true when the rep went on (whatever they chose in the system prompts), false for "Not now".
class TrackingDisclosureScreen extends ConsumerStatefulWidget {
  const TrackingDisclosureScreen({super.key});

  @override
  ConsumerState<TrackingDisclosureScreen> createState() => _TrackingDisclosureScreenState();
}

class _TrackingDisclosureScreenState extends ConsumerState<TrackingDisclosureScreen> {
  bool _askAlways = false;
  bool _busy = false;

  Future<void> _continue() async {
    setState(() => _busy = true);
    final source = ref.read(trackingSourceProvider);
    var p = await source.permission();
    if (p == LocationPermission.denied) p = await source.requestPermission();
    await ref.read(repRepositoryProvider).setKv(kTrackingDisclosure, DateTime.now().toUtc().toIso8601String());
    if (!mounted) return;
    if (p == LocationPermission.whileInUse) {
      setState(() {
        _askAlways = true;
        _busy = false;
      });
      return;
    }
    if (p != LocationPermission.always) toast(context, context.l.trackingDenied, error: true);
    Navigator.of(context).pop(true);
  }

  Future<void> _allowAlways() async {
    setState(() => _busy = true);
    await ref.read(trackingSourceProvider).requestAlways();
    if (mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final t = ref.watch(thresholdsProvider).value ?? const Thresholds({});
    final steps = _askAlways
        ? [
            _Section(icon: Icons.lock_clock, title: l.trackingAlwaysTitle, body: l.trackingAlwaysBody),
          ]
        : [
            _Section(
              icon: Icons.route,
              title: l.trackingWhatTitle,
              body: l.trackingWhatBody(context.n(t.trackingDistanceM), context.n(t.trackingIntervalS), context.n(t.trackingHeartbeatMinutes)),
            ),
            _Section(icon: Icons.schedule, title: l.trackingWhenTitle, body: l.trackingWhenBody),
            _Section(icon: Icons.visibility_outlined, title: l.trackingWhoTitle, body: l.trackingWhoBody),
          ];
    return Scaffold(
      backgroundColor: BrandTokens.ink,
      body: SafeArea(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Expanded(
            child: ListView(padding: const EdgeInsets.fromLTRB(RepTokens.margin, RepTokens.xl, RepTokens.margin, RepTokens.lg), children: [
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: Container(
                  width: 64,
                  height: 64,
                  decoration: repBox(color: BrandTokens.yellow, radius: RepTokens.radiusCard),
                  child: const Icon(Icons.my_location, size: 32, color: BrandTokens.line),
                ),
              ),
              const SizedBox(height: RepTokens.lg),
              Text(l.trackingTitle, style: RepText.headlineLg()),
              const SizedBox(height: RepTokens.sm),
              Text(l.trackingIntro, style: RepText.bodyLg(BrandTokens.mute)),
              for (final s in steps) ...[const SizedBox(height: RepTokens.lg), s],
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(RepTokens.margin, RepTokens.sm, RepTokens.margin, RepTokens.lg),
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              RepButton(
                label: _askAlways ? l.trackingAllowAlways : l.trackingContinue,
                busy: _busy,
                onPressed: _askAlways ? _allowAlways : _continue,
              ),
              const SizedBox(height: RepTokens.md),
              RepButton(
                label: _askAlways ? l.trackingSkip : l.trackingNotNow,
                kind: RepButtonKind.dark,
                onPressed: _busy ? null : () => Navigator.of(context).pop(_askAlways),
              ),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.icon, required this.title, required this.body});

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) => RepCard(
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(icon, color: BrandTokens.yellow, size: 24),
          const SizedBox(width: RepTokens.md),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: RepText.title()),
              const SizedBox(height: RepTokens.xs),
              Text(body, style: RepText.body()),
            ]),
          ),
        ]),
      );
}

/// Starts a shift: the disclosure comes first the first time, then a "When In Use" prompt if
/// permission was never given. The shift starts even without permission; the card then says so.
Future<void> startShift(BuildContext context, WidgetRef ref) async {
  final repo = ref.read(repRepositoryProvider);
  if (await repo.kv(kTrackingDisclosure) == null) {
    if (!context.mounted) return;
    final ok = await Navigator.of(context, rootNavigator: true)
        .push<bool>(MaterialPageRoute(fullscreenDialog: true, builder: (_) => const TrackingDisclosureScreen()));
    if (ok != true) return;
  } else {
    final source = ref.read(trackingSourceProvider);
    if (await source.permission() == LocationPermission.denied) await source.requestPermission();
  }
  await ref.read(trackingStoreProvider).startShift();
  ref.read(syncControllerProvider.notifier).afterLocalWrite();
}

Future<void> endShift(WidgetRef ref) async {
  await ref.read(trackingStoreProvider).endShift();
  ref.read(syncControllerProvider.notifier).afterLocalWrite();
}

