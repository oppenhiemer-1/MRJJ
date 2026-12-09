import 'dart:async';
import 'dart:typed_data';

import 'package:dio/dio.dart';

import '../core/env.dart';
import '../core/errors.dart';
import 'models.dart';
import 'session_store.dart';



/// Thin HTTP client: bearer auth, one-flight token refresh, server error mapping.
class ApiClient {
  ApiClient(this._store, {Dio? dio, this.onSessionExpired, String server = Env.apiBase})
      : _dio = dio ??
            Dio(BaseOptions(
              baseUrl: '$server${Env.apiPrefix}',
              connectTimeout: const Duration(seconds: 10),
              receiveTimeout: const Duration(seconds: 60),
            )) {
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await _store.accessToken;
        if (token != null && options.extra['noAuth'] != true) options.headers['Authorization'] = 'Bearer $token';
        handler.next(options);
      },
      onError: (e, handler) async {
        final req = e.requestOptions;
        if (e.response?.statusCode == 401 && req.extra['retried'] != true && req.extra['noAuth'] != true) {
          final ok = await _refresh();
          if (ok) {
            req.extra['retried'] = true;
            req.headers['Authorization'] = 'Bearer ${await _store.accessToken}';
            try {
              return handler.resolve(await _dio.fetch<dynamic>(req));
            } on DioException catch (err) {
              return handler.next(err);
            }
          }
          onSessionExpired?.call();
        }
        handler.next(e);
      },
    ));
  }

  final Dio _dio;
  final SessionStore _store;

  /// Points every later request at another server, e.g. a test tunnel picked on the phone.
  void useServer(String server) => _dio.options.baseUrl = '$server${Env.apiPrefix}';
  void Function()? onSessionExpired;
  Future<bool>? _refreshing;

  Future<bool> _refresh() => _refreshing ??= _doRefresh().whenComplete(() => _refreshing = null);

  Future<bool> _doRefresh() async {
    final refresh = await _store.refreshToken;
    if (refresh == null) return false;
    try {
      final res = await _dio.post<Json>('/auth/refresh',
          data: {'refresh_token': refresh, 'device_id': await _store.deviceId()},
          options: Options(extra: {'noAuth': true}));
      final data = res.data!;
      await _store.saveTokens('${data['access_token']}', '${data['refresh_token']}');
      return true;
    } on DioException {
      await _store.clearTokens();
      return false;
    }
  }

  Future<T> _wrap<T>(Future<T> Function() f) async {
    try {
      return await f();
    } catch (e) {
      throw ApiException.from(e);
    }
  }

  static Map<String, dynamic>? _q(Map<String, Object?>? query) {
    if (query == null) return null;
    final out = <String, dynamic>{};
    query.forEach((k, v) {
      if (v == null) return;
      if (v is String && v.isEmpty) return;
      out[k] = v is DateTime ? v.toUtc().toIso8601String() : '$v';
    });
    return out;
  }

  Future<Json> get(String path, {Map<String, Object?>? query, bool noAuth = false}) => _wrap(() async {
        final r = await _dio.get<Json>(path, queryParameters: _q(query), options: Options(extra: {'noAuth': noAuth}));
        return r.data ?? <String, dynamic>{};
      });

  Future<Json> post(String path, [Object? body, bool noAuth = false]) => _wrap(() async {
        final r = await _dio.post<Json>(path, data: body ?? <String, dynamic>{}, options: Options(extra: {'noAuth': noAuth}));
        return r.data ?? <String, dynamic>{};
      });

  Future<Json> patch(String path, Object body) => _wrap(() async {
        final r = await _dio.patch<Json>(path, data: body);
        return r.data ?? <String, dynamic>{};
      });

  Future<Json> put(String path, Object body) => _wrap(() async {
        final r = await _dio.put<Json>(path, data: body);
        return r.data ?? <String, dynamic>{};
      });

  Future<Json> delete(String path) => _wrap(() async {
        final r = await _dio.delete<Json>(path);
        return r.data ?? <String, dynamic>{};
      });

  /// Multipart upload of one file (photo binaries, plan section 8).
  Future<Json> upload(String path, String filePath, String field, {String contentType = 'image/jpeg'}) => _wrap(() async {
        final form = FormData.fromMap({field: await MultipartFile.fromFile(filePath, contentType: DioMediaType.parse(contentType))});
        final r = await _dio.post<Json>(path, data: form);
        return r.data ?? <String, dynamic>{};
      });

  Future<Uint8List> bytes(String path, {Map<String, Object?>? query}) => _wrap(() async {
        final r = await _dio.get<List<int>>(path, queryParameters: _q(query), options: Options(responseType: ResponseType.bytes));
        return Uint8List.fromList(r.data ?? const []);
      });
}
