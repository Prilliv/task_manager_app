import 'package:dio/dio.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../../../core/network/api_endpoints.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/storage/cache_service.dart';
import '../../../core/error/app_exception.dart';
import '../domain/task.dart';

class TasksRepository {
  final Dio _dio = DioClient.create();
  static const String _cacheKey = 'todos_cache';

  Future<List<Task>> getTasks() async {
    final results = await Connectivity().checkConnectivity();
    final isOnline = results.any((r) => r != ConnectivityResult.none);

    if (!isOnline) {
      final cached = CacheService.get(_cacheKey);
      if (cached != null) {
        return (cached as List).map((e) => Task.fromJson(Map<String, dynamic>.from(e))).toList();
      }
      throw AppException('Немає з\'єднання та кешу');
    }

    try {
      final response = await _dio.get(ApiEndpoints.todos);
      final tasks = (response.data as List).map((e) => Task.fromJson(e)).toList();
      await CacheService.put(_cacheKey, response.data);
      return tasks;
    } on DioException catch (e) {
      final cached = CacheService.get(_cacheKey);
      if (cached != null) {
        return (cached as List).map((e) => Task.fromJson(Map<String, dynamic>.from(e))).toList();
      }
      throw AppException(e.message ?? 'Помилка завантаження задач');
    }
  }

  Future<Task> createTask(String title, int userId) async {
    final response = await _dio.post(ApiEndpoints.todos, data: {
      'userId': userId,
      'title': title,
      'completed': false,
    });
    return Task.fromJson(response.data);
  }

  Future<Task> updateTask(Task task) async {
    final response = await _dio.put(ApiEndpoints.todo(task.id), data: task.toJson());
    return Task.fromJson(response.data);
  }

  Future<void> deleteTask(int id) async {
    await _dio.delete(ApiEndpoints.todo(id));
  }
}
