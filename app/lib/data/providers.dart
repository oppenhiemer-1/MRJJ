import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/errors.dart';
import 'admin_api.dart';
import 'api_client.dart';
import 'models.dart';
import 'session_store.dart';

final sessionStoreProvider = Provider<SessionStore>((ref) => SessionStore());

final apiClientProvider = Provider<ApiClient>((ref) {
  final client = ApiClient(ref.watch(sessionStoreProvider));
  client.onSessionExpired = () => ref.read(sessionProvider.notifier).expire();
  return client;
});

final adminApiProvider = Provider<AdminApi>((ref) => AdminApi(ref.watch(apiClientProvider)));

/// Signed-in user, or null. Restores the session from stored tokens at start-up.
class SessionController extends AsyncNotifier<AppUser?> {
  @override
  Future<AppUser?> build() async {
    final store = ref.read(sessionStoreProvider);
    if (await store.refreshToken == null) return null;
    try {
      return await ref.read(adminApiProvider).me();
    } on ApiException catch (e) {
      if (e.isNetwork) rethrow;
      await store.clearTokens();
      return null;
    }
  }

  Future<void> login(String username, String password) async {
    final store = ref.read(sessionStoreProvider);
    final api = ref.read(adminApiProvider);
    final res = await api.login(username, password, await store.deviceId());
    final user = AppUser.fromJson(Map<String, dynamic>.from(res['user'] as Map));
    if (user.role == Role.rep) {
      // The Windows admin app is for supervisors and admins only (plan 5).
      await api.logout('${res['refresh_token']}');
      throw ApiException('rep_not_allowed', 'rep_not_allowed', status: 403);
    }
    await store.saveTokens('${res['access_token']}', '${res['refresh_token']}');
    state = AsyncData(user);
  }

  Future<void> logout() async {
    final store = ref.read(sessionStoreProvider);
    final refresh = await store.refreshToken;
    if (refresh != null) {
      try {
        await ref.read(adminApiProvider).logout(refresh);
      } on ApiException {
        // Logging out locally is enough when the server is unreachable.
      }
    }
    await store.clearTokens();
    state = const AsyncData(null);
  }

  void expire() {
    unawaited(ref.read(sessionStoreProvider).clearTokens());
    state = const AsyncData(null);
  }
}

final sessionProvider = AsyncNotifierProvider<SessionController, AppUser?>(SessionController.new);

class LocaleController extends Notifier<Locale> {
  @override
  Locale build() {
    unawaited(ref.read(sessionStoreProvider).locale.then((code) {
      if (code != null && code != state.languageCode) state = Locale(code);
    }));
    return const Locale('ar');
  }

  void set(Locale l) {
    state = l;
    unawaited(ref.read(sessionStoreProvider).saveLocale(l.languageCode));
  }
}

final localeProvider = NotifierProvider<LocaleController, Locale>(LocaleController.new);

/// Reference data cached for the session; invalidate after edits.
final lookupsProvider = FutureProvider<List<LookupOption>>((ref) => ref.watch(adminApiProvider).lookups());

final territoriesProvider = FutureProvider<List<Territory>>((ref) {
  final api = ref.watch(adminApiProvider);
  return api.all((c) => api.territories(cursor: c));
});

final repsProvider = FutureProvider<List<AppUser>>((ref) {
  final api = ref.watch(adminApiProvider);
  return api.all((c) => api.users(cursor: c, role: 'rep', limit: 500));
});

final settingsProvider = FutureProvider<Map<String, num>>((ref) => ref.watch(adminApiProvider).settings());

extension LookupList on List<LookupOption> {
  List<LookupOption> ofKind(String kind) => where((l) => l.kind == kind).toList()..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
  String label(String kind, String code, bool ar) {
    for (final l in this) {
      if (l.kind == kind && l.code == code) return l.label(ar);
    }
    return code;
  }
}
