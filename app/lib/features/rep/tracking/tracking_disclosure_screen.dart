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

/// Kv key holding the day the battery exemption was last asked for, so it is asked at most daily.
const kBatteryAsked = 'tracking.battery_asked';

enum _Step { intro, always, battery }

/// Full-screen disclosure shown before the first tracking permission prompt: what is tracked, when,
/// and who sees it (plan sections 9 and 14). Asks for notifications, "When In Use", "Always", then to be
/// left out of battery optimisation.
/// Pops true when the rep went on (whatever they chose in the system prompts), false for "Not now".
class TrackingDisclosureScreen extends ConsumerStatefulWidget {
  const TrackingDisclosureScreen({super.key});

  @override
  ConsumerState<TrackingDisclosureScreen> createState() => _TrackingDisclosureScreenState();
}

class _TrackingDisclosureScreenState extends ConsumerState<TrackingDisclosureScreen> {
  _Step _step = _Step.intro;
  bool _busy = false;

  Future<void> _continue() async {
    setState(() => _busy = true);
    final source = ref.read(trackingSourceProvider);
    await source.requestNotifications();
    var p = await source.permission();
    if (p == LocationPermission.denied) p = await source.requestPermission();
    await ref.read(repRepositoryProvider).setKv(kTrackingDisclosure, DateTime.now().toUtc().toIso8601String());
    if (!mounted) return;
    if (p == LocationPermission.whileInUse) return _show(_Step.always);
    if (p != LocationPermission.always) {
      toast(context, context.l.trackingDenied, error: true);
      return Navigator.of(context).pop(true);
    }
    await _batteryOrDone();
  }

  Future<void> _allowAlways() async {
    setState(() => _busy = true);
    await ref.read(trackingSourceProvider).requestAlways();
    await _batteryOrDone();
  }

  /// The battery step comes only when the phone still optimises the app. It is ready by the time the
  /// rep comes back from the "Allow all the time" setting.
  Future<void> _batteryOrDone() async {
    final exempt = await ref.read(trackingSourceProvider).batteryExempt();
    if (!mounted) return;
    if (exempt) return Navigator.of(context).pop(true);
    _show(_Step.battery);
  }

  Future<void> _allowBattery() async {
    setState(() => _busy = true);
    await ref.read(repRepositoryProvider).setKv(kBatteryAsked, _today());
    await ref.read(trackingSourceProvider).requestBatteryExempt();
    if (mounted) Navigator.of(context).pop(true);
  }

  void _show(_Step step) => setState(() {
        _step = step;
        _busy = false;
      });

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final t = ref.watch(thresholdsProvider).value ?? const Thresholds({});
    final steps = switch (_step) {
      _Step.always => [_Section(icon: Icons.lock_clock, title: l.trackingAlwaysTitle, body: l.trackingAlwaysBody)],
      _Step.battery => [_Section(icon: Icons.battery_charging_full, title: l.trackingBatteryTitle, body: l.trackingBatteryBody)],
      _Step.intro => [
            _Section(
              icon: Icons.route,
              title: l.trackingWhatTitle,
              body: l.trackingWhatBody(context.n(t.trackingDistanceM), context.n(t.trackingIntervalS), context.n(t.trackingHeartbeatMinutes)),
            ),
            _Section(icon: Icons.schedule, title: l.trackingWhenTitle, body: l.trackingWhenBody),
            _Section(icon: Icons.visibility_outlined, title: l.trackingWhoTitle, body: l.trackingWhoBody),
          ],
    };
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
                label: switch (_step) { _Step.intro => l.trackingContinue, _Step.always => l.trackingAllowAlways, _Step.battery => l.trackingAllowBattery },
                busy: _busy,
                onPressed: switch (_step) { _Step.intro => _continue, _Step.always => _allowAlways, _Step.battery => _allowBattery },
              ),
              const SizedBox(height: RepTokens.md),
              RepButton(
                label: _step == _Step.intro ? l.trackingNotNow : l.trackingSkip,
                kind: RepButtonKind.dark,
                // Skipping a later step still starts the shift; only "Not now" on the intro cancels it.
                onPressed: _busy
                    ? null
                    : _step == _Step.always
                        ? _batteryOrDone
                        : () => Navigator.of(context).pop(_step != _Step.intro),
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
/// Later shifts ask again, at most once a day, to be left out of battery optimisation.
Future<void> startShift(BuildContext context, WidgetRef ref) async {
  final repo = ref.read(repRepositoryProvider);
  final source = ref.read(trackingSourceProvider);
  var firstTime = false;
  if (await repo.kv(kTrackingDisclosure) == null) {
    if (!context.mounted) return;
    final ok = await Navigator.of(context, rootNavigator: true)
        .push<bool>(MaterialPageRoute(fullscreenDialog: true, builder: (_) => const TrackingDisclosureScreen()));
    if (ok != true) return;
    firstTime = true;
  } else {
    await source.requestNotifications();
    if (await source.permission() == LocationPermission.denied) await source.requestPermission();
  }
  await ref.read(trackingStoreProvider).startShift();
  ref.read(syncControllerProvider.notifier).afterLocalWrite();
  // Last, so the system prompt never meets another one.
  if (!firstTime && !await source.batteryExempt() && await repo.kv(kBatteryAsked) != _today()) {
    await repo.setKv(kBatteryAsked, _today());
    await source.requestBatteryExempt();
  }
}

String _today() => DateTime.now().toIso8601String().substring(0, 10);

Future<void> endShift(WidgetRef ref) async {
  await ref.read(trackingStoreProvider).endShift();
  ref.read(syncControllerProvider.notifier).afterLocalWrite();
}

