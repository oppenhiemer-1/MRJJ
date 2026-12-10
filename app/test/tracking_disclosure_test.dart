import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mrj/core/l10n/app_localizations.dart';
import 'package:mrj/data/local/local_db.dart';
import 'package:mrj/data/local/rep_repository.dart';
import 'package:mrj/features/rep/rep_providers.dart';
import 'package:mrj/features/rep/tracking/shift_tracker.dart';
import 'package:mrj/features/rep/tracking/tracking_disclosure_screen.dart';

/// Permission prompts the test answers by hand.
class _Source extends TrackingSource {
  _Source({required this.perm, required this.exempt});

  LocationPermission perm;
  bool exempt;
  final asked = <String>[];

  @override
  Future<LocationPermission> permission() async => perm;
  @override
  Future<LocationPermission> requestPermission() async => perm;
  @override
  Future<void> requestNotifications() async => asked.add('notifications');
  @override
  Future<void> requestAlways() async => asked.add('always');
  @override
  Future<bool> batteryExempt() async => exempt;
  @override
  Future<void> requestBatteryExempt() async => asked.add('battery');
}

/// Key-value store in a map: drift's futures don't advance inside a widget test's fake clock.
class _Repo extends RepRepository {
  _Repo() : super(LocalDb(NativeDatabase.memory()));

  final kvs = <String, String>{};

  @override
  Future<String?> kv(String key) async => kvs[key];
  @override
  Future<void> setKv(String key, String? value) async => value == null ? kvs.remove(key) : kvs[key] = value;
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true; // one unused database per test
  late _Repo repo;
  setUp(() => repo = _Repo());

  /// Opens the disclosure over a blank page; [result] gets what it pops.
  Future<List<bool?>> open(WidgetTester tester, _Source source) async {
    final result = <bool?>[];
    await tester.pumpWidget(ProviderScope(
      overrides: [
        repRepositoryProvider.overrideWithValue(repo),
        thresholdsProvider.overrideWith((ref) => Stream.value(const Thresholds({}))),
        trackingSourceProvider.overrideWithValue(source),
      ],
      child: MaterialApp(
        locale: const Locale('en'),
        supportedLocales: L10n.supportedLocales,
        localizationsDelegates: const [L10n.delegate, ...GlobalMaterialLocalizations.delegates],
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async => result.add(await Navigator.of(context)
                .push<bool>(MaterialPageRoute(builder: (_) => const TrackingDisclosureScreen()))),
            child: const Text('open'),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    return result;
  }

  testWidgets('asks for notifications, then "always", then the battery exemption', (tester) async {
    final source = _Source(perm: LocationPermission.whileInUse, exempt: false);
    final result = await open(tester, source);
    final l = await L10n.delegate.load(const Locale('en'));

    await tester.tap(find.text(l.trackingContinue));
    await tester.pumpAndSettle();
    expect(source.asked, ['notifications']);
    expect(find.text(l.trackingAlwaysTitle), findsOneWidget);

    await tester.tap(find.text(l.trackingAllowAlways));
    await tester.pumpAndSettle();
    expect(find.text(l.trackingBatteryTitle), findsOneWidget);

    await tester.tap(find.text(l.trackingAllowBattery));
    await tester.pumpAndSettle();
    expect(source.asked, ['notifications', 'always', 'battery']);
    expect(result, [true]);
    expect(repo.kvs, contains(kBatteryAsked));
  });

  testWidgets('skips the battery step when the phone already exempts the app', (tester) async {
    final source = _Source(perm: LocationPermission.always, exempt: true);
    final result = await open(tester, source);
    final l = await L10n.delegate.load(const Locale('en'));

    await tester.tap(find.text(l.trackingContinue));
    await tester.pumpAndSettle();
    expect(find.text(l.trackingBatteryTitle), findsNothing);
    expect(source.asked, ['notifications']);
    expect(result, [true]);
  });

  testWidgets('skipping the battery step still starts the shift', (tester) async {
    final source = _Source(perm: LocationPermission.always, exempt: false);
    final result = await open(tester, source);
    final l = await L10n.delegate.load(const Locale('en'));

    await tester.tap(find.text(l.trackingContinue));
    await tester.pumpAndSettle();
    expect(find.text(l.trackingBatteryTitle), findsOneWidget);
    await tester.tap(find.text(l.trackingSkip));
    await tester.pumpAndSettle();
    expect(source.asked, isNot(contains('battery')));
    expect(result, [true]);
  });
}
