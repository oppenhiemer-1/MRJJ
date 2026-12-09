import 'dart:math';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Tokens and device id in the platform credential store (Keychain / Windows Credential Manager).
class SessionStore {
  SessionStore([FlutterSecureStorage? storage]) : _s = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _s;
  static const _kAccess = 'mrj.access';
  static const _kRefresh = 'mrj.refresh';
  static const _kDevice = 'mrj.device';
  static const _kLocale = 'mrj.locale';

  Future<String?> get accessToken => _s.read(key: _kAccess);
  Future<String?> get refreshToken => _s.read(key: _kRefresh);

  Future<void> saveTokens(String access, String refresh) async {
    await _s.write(key: _kAccess, value: access);
    await _s.write(key: _kRefresh, value: refresh);
  }

  Future<void> clearTokens() async {
    await _s.delete(key: _kAccess);
    await _s.delete(key: _kRefresh);
  }

  Future<String> deviceId() async {
    final existing = await _s.read(key: _kDevice);
    if (existing != null) return existing;
    final r = Random.secure();
    final id = List.generate(16, (_) => r.nextInt(256).toRadixString(16).padLeft(2, '0')).join();
    await _s.write(key: _kDevice, value: id);
    return id;
  }

  /// Last /auth/me payload, so the rep app can start offline with the cached session (plan 10.1).
  static const _kUser = 'mrj.user';
  Future<String?> get cachedUser => _s.read(key: _kUser);
  Future<void> saveUser(String json) => _s.write(key: _kUser, value: json);

  /// Server address chosen on the phone's sign-in screen; null means the build's API_BASE.
  static const _kServer = 'mrj.server';
  Future<String?> get server => _s.read(key: _kServer);
  Future<void> saveServer(String? url) => url == null ? _s.delete(key: _kServer) : _s.write(key: _kServer, value: url);

  Future<String?> get locale => _s.read(key: _kLocale);
  Future<void> saveLocale(String code) => _s.write(key: _kLocale, value: code);
}
