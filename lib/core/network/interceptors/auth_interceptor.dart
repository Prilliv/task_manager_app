import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../error/app_exception.dart';

class AuthInterceptor extends Interceptor {
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  @override
  Future<void> onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    final token = await _storage.read(key: 'jwt_token');
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (err.response?.statusCode == 401) {
      // Тут можна додати логіку refresh token (ReqRes не підтримує повноцінний refresh)
      handler.reject(DioException(
        requestOptions: err.requestOptions,
        error: AppException('Неавторизовано. Увійдіть знову.', statusCode: 401),
      ));
      return;
    }
    handler.next(err);
  }
}
