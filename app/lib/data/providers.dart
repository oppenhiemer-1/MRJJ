import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/app_mode.dart';
import '../core/env.dart';
import '../core/errors.dart';
import 'admin_api.dart';
import 'api_client.dart';
import 'models.dart';
import 'session_store.dart';

final sessionStoreProvider = Provider<SessionStore>((ref) => SessionStore());

/// Server address saved on this device at start-up (read in main), or null for the build's API_BASE.
final savedServerProvider = Provider<String?>((_) => null);

/// The server the app talks to. Testers can change it on the phone's sign-in screen.
class ServerController extends Notifier<String> {
  @override
  String build() => ref.read(savedServerProvider) ?? Env.apiBase;

  /// Saves [url] (already normalised) or, when null, returns to the build's default.
  Future<void> set(String? url) async {
    await ref.read(sessionStoreProvider).saveServer(url);
    state = url ?? Env.apiBase;
    ref.read(apiClientProvider).useServer(state);
  }
}

final serverProvider = NotifierProvider<ServerController, String>(ServerController.new);

final apiClientProvider = Provider<ApiClient>((ref) {
  final client = ApiClient(ref.watch(sessionStoreProvider), server: ref.read(serverProvider));
  client.onSessionExpired = () => ref.read(sessionProvider.notifier).expire();
  return client;
});

final adminApiProvider = Provider<AdminApi>((ref) => AdminApi(ref.watch(apiClientProvider)));

/// Signed-in user, or null. Restores the session from stored tokens at start-up.
class SessionController extends AsyncNotifier<AppUser?> {
  @override
  Future<AppUser?> build() async {
    final store = ref.read(sessionStoreProvider);
    final rep = ref.read(appModeProvider) == AppMode.rep;
    if (await store.refreshToken == null) return null;
    try {
      final json = await ref.read(adminApiProvider).meJson();
      final user = AppUser.fromJson(json);
      if (_wrongApp(user)) return null;
      if (rep) await store.saveUser(jsonEncode(json));
      return user;
    } on ApiException catch (e) {
      if (e.isNetwork && rep) {
        // The rep works offline after the first sign-in (plan 10.1).
        final cached = await store.cachedUser;
        if (cached != null) return AppUser.fromJson(Map<String, dynamic>.from(jsonDecode(cached) as Map));
      }
      if (e.isNetwork) rethrow;
      await store.clearTokens();
      return null;
    }
  }

  /// The Windows admin app is for supervisors and admins (plan 5). The phone app takes every role:
  /// reps get the rep tabs, supervisors and admins the read-only manager tabs (plan 11).
  bool _wrongApp(AppUser u) => ref.read(appModeProvider) == AppMode.admin && u.role == Role.rep;

  Future<void> login(String username, String password) async {
    final store = ref.read(sessionStoreProvider);
    final api = ref.read(adminApiProvider);
    final res = await api.login(username, password, await store.deviceId());
    final json = Map<String, dynamic>.from(res['user'] as Map);
    final user = AppUser.fromJson(json);
    if (_wrongApp(user)) {
      await api.logout('${res['refresh_token']}');
      throw ApiException('rep_not_allowed', 'rep_not_allowed', status: 403);
    }
    await store.saveTokens('${res['access_token']}', '${res['refresh_token']}');
    if (ref.read(appModeProvider) == AppMode.rep) await store.saveUser(jsonEncode(json));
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
