import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mrj/core/app_mode.dart';
import 'package:mrj/core/l10n/l10n_ext.dart';
import 'package:mrj/data/models.dart';
import 'package:mrj/features/admin/shell/version_gate.dart';

AppVersionInfo _server({String latest = '1.2.0', String min = '1.0.0'}) => AppVersionInfo.fromJson(
    {'platform': 'android', 'latest': latest, 'min_supported': min, 'download_url': 'https://example.com/MRJ.apk', 'notes': null});

/// The phone version check (plan 14) around a stand-in app.
Future<void> _pump(WidgetTester tester, VersionCheck check) async {
  await tester.pumpWidget(ProviderScope(
    overrides: [versionCheckProvider.overrideWith((ref) async => check)],
    child: MaterialApp(
      locale: const Locale('ar'),
      supportedLocales: L10n.supportedLocales,
      localizationsDelegates: const [L10n.delegate, ...GlobalMaterialLocalizations.delegates],
      builder: (_, child) => PhoneVersionGate(child: child!),
      home: const Scaffold(body: Text('store list')),
    ),
  ));
  await tester.pumpAndSettle();
}

void main() {
  final l = lookupL10n(const Locale('ar'));

  testWidgets('below min_supported the phone app is blocked with a download button', (tester) async {
    await _pump(tester, VersionCheck(VersionStatus.blocked, '0.9.0', _server()));
    expect(find.text('store list'), findsNothing);
    expect(find.text(l.updateRequiredTitle), findsOneWidget);
    expect(find.text(l.download), findsOneWidget);
  });

  testWidgets('below latest a banner sits above the app until dismissed', (tester) async {
    await _pump(tester, VersionCheck(VersionStatus.updateAvailable, '1.1.0', _server()));
    expect(find.text('store list'), findsOneWidget);
    expect(find.text(l.updateAvailable('1.2.0')), findsOneWidget);
    await tester.tap(find.text(l.dismiss));
    await tester.pumpAndSettle();
    expect(find.text(l.updateAvailable('1.2.0')), findsNothing);
    expect(find.text('store list'), findsOneWidget);
  });

  testWidgets('an up-to-date or offline phone sees only the app', (tester) async {
    await _pump(tester, const VersionCheck(VersionStatus.ok, '1.2.0', null));
    expect(find.text('store list'), findsOneWidget);
    expect(find.text(l.updateRequiredTitle), findsNothing);
  });

  test('the server platform name follows the app mode', () {
    final admin = ProviderContainer(overrides: [appModeProvider.overrideWithValue(AppMode.admin)]);
    final phone = ProviderContainer(overrides: [appModeProvider.overrideWithValue(AppMode.rep)]);
    addTearDown(admin.dispose);
    addTearDown(phone.dispose);
    expect(admin.read(versionPlatformProvider), 'windows');
    expect(phone.read(versionPlatformProvider), 'android'); // the test host is not iOS
  });
}
