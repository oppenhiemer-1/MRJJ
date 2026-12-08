import 'package:flutter_localizations/flutter_localizations.dart' show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import 'core/l10n/l10n_ext.dart';
import 'core/router.dart';
import 'core/theme/app_theme.dart';
import 'data/providers.dart';

/// Accepts `--route=/stores` (or any app path) to open that screen after sign-in.
Future<void> main(List<String> args) async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting();
  const flag = '--route=';
  final route = args.where((a) => a.startsWith(flag)).map((a) => a.substring(flag.length)).firstOrNull;
  runApp(ProviderScope(
    overrides: [if (route != null && route.startsWith('/')) launchRouteProvider.overrideWithValue(route)],
    child: const MrjApp(),
  ));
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
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ],
      routerConfig: ref.watch(routerProvider),
    );
  }
}
