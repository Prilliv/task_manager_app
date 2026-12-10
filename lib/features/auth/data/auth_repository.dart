import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../../core/network/api_endpoints.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/error/app_exception.dart';
import '../domain/user.dart';

class AuthRepository {
  final Dio _dio = DioClient.create();
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  Future<User> login(String email, String password) async {
    try {
      final response = await _dio.post(ApiEndpoints.login, data: {
        'email': email,
        'password': password,
      });
      final user = User.fromJson(response.data, email);
      await _storage.write(key: 'jwt_token', value: user.token);
      await _storage.write(key: 'user_email', value: email);
      return user;
    } on DioException catch (e) {
      throw AppException(e.response?.data['error'] ?? 'Помилка входу');
    }
  }

  Future<User> register(String email, String password) async {
    try {
      final response = await _dio.post(ApiEndpoints.register, data: {
        'email': email,
        'password': password,
      });
      final user = User.fromJson(response.data, email);
      await _storage.write(key: 'jwt_token', value: user.token);
      await _storage.write(key: 'user_email', value: email);
      return user;
    } on DioException catch (e) {
      throw AppException(e.response?.data['error'] ?? 'Помилка реєстрації');
    }
  }

  Future<void> logout() async {
    await _storage.deleteAll();
  }

  Future<User?> getCurrentUser() async {
    final token = await _storage.read(key: 'jwt_token');
    final email = await _storage.read(key: 'user_email');
    if (token != null && email != null) {
      return User(id: '1', email: email, token: token);
    }
    return null;
  }
}
