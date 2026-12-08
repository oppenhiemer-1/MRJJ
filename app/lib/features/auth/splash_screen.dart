import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/brand_tokens.dart';
import '../../data/providers.dart';
import '../../widgets/states.dart';

/// Plan 4.4: logo centred on ink while the stored session is restored.
class SplashScreen extends ConsumerWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider);
    return Scaffold(
      backgroundColor: BrandTokens.ink,
      body: Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Image.asset('assets/brand/logo.png', width: 280),
          const SizedBox(height: BrandTokens.s28),
          if (session.hasError)
            ErrorView(error: session.error!, onRetry: () => ref.invalidate(sessionProvider))
          else
            const LoadingView(),
        ]),
      ),
    );
  }
}
