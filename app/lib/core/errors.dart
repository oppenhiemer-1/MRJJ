import 'package:dio/dio.dart';

/// API error with the server's `{error: {code, message}}` payload.
class ApiException implements Exception {
  ApiException(this.code, this.message, {this.status});

  final String code;
  final String message;
  final int? status;

  bool get isNetwork => code == 'network';

  factory ApiException.from(Object error) {
    if (error is ApiException) return error;
    if (error is DioException) {
      final data = error.response?.data;
      if (data is Map && data['error'] is Map) {
        final e = data['error'] as Map;
        return ApiException('${e['code']}', '${e['message']}', status: error.response?.statusCode);
      }
      if (error.type == DioExceptionType.connectionError ||
          error.type == DioExceptionType.connectionTimeout ||
          error.type == DioExceptionType.receiveTimeout) {
        return ApiException('network', error.message ?? 'network', status: null);
      }
      return ApiException('http_${error.response?.statusCode ?? 0}', error.message ?? '', status: error.response?.statusCode);
    }
    return ApiException('unknown', error.toString());
  }

  @override
  String toString() => '$code: $message';
}
