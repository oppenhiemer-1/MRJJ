import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import 'core/app_mode.dart';
import 'core/l10n/l10n_ext.dart';
import 'core/router.dart';
import 'core/theme/app_theme.dart';
import 'data/providers.dart';
import 'data/session_store.dart';
import 'features/admin/shell/version_gate.dart';
import 'features/rep/lock/app_lock.dart';
import 'features/rep/tracking/shift_tracker.dart';
import 'features/rep/widgets/phone_preview.dart';

/// Accepts `--route=/stores` (or any app path) to open that screen after sign-in, and `--rep` to run
/// the rep app on Windows inside a 390x844 phone frame.
Future<void> main(List<String> args) async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting();
  const flag = '--route=';
  final route = args.where((a) => a.startsWith(flag)).map((a) => a.substring(flag.length)).firstOrNull;
  final server = await SessionStore().server;
  final container = ProviderContainer(overrides: [
    if (server != null) savedServerProvider.overrideWithValue(server),
    if (route != null && route.startsWith('/')) launchRouteProvider.overrideWithValue(route),
    if (args.contains('--rep')) appModeProvider.overrideWithValue(AppMode.rep),
  ]);
  // Shift tracking runs outside any screen, so it also resumes when the system starts the app in
  // the background during a shift (plan section 9).
  if (container.read(appModeProvider) == AppMode.rep) container.listen(shiftTrackerProvider, (_, _) {});
  runApp(UncontrolledProviderScope(container: container, child: const MrjApp()));
}

class MrjApp extends ConsumerWidget {
  const MrjApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeProvider);
    return MaterialApp.router(
      title: 'MRJ',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      locale: locale,
      supportedLocales: L10n.supportedLocales,
      localizationsDelegates: const [
        L10n.delegate,
        // Material, Cupertino (iPhone text selection) and widgets localizations.
        ...GlobalMaterialLocalizations.delegates,
      ],
      routerConfig: ref.watch(routerProvider),
      builder: ref.watch(appModeProvider) == AppMode.rep
          ? (_, child) {
              final app = AppLockGate(child: PhoneVersionGate(child: child!)); // phone lock on reopen (plan 10.1), version check (plan 14)
              return Platform.isIOS || Platform.isAndroid ? app : PhonePreview(child: app);
            }
          : null,
    );
  }
}
