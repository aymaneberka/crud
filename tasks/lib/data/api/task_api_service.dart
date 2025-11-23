import 'package:dio/dio.dart';

import 'api_client.dart';
import '../models/devops_task.dart';

class TaskApiService {
  final ApiClient client;

  TaskApiService(this.client);

  Future<List<DevOpsTask>> getTasks() async {
    try {
      final response = await client.get<List<dynamic>>('/tasks');
      final data = response.data ?? [];
      return data
          .map(
            (e) => DevOpsTask.fromJson(
              Map<String, dynamic>.from(e as Map<dynamic, dynamic>),
            ),
          )
          .toList();
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  Future<DevOpsTask> createTask(DevOpsTask task) async {
    try {
      final response = await client.post<Map<String, dynamic>>(
        '/tasks',
        data: task.toJson(),
      );
      return DevOpsTask.fromJson(response.data ?? {});
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  Future<DevOpsTask> updateTask(DevOpsTask task) async {
    try {
      final response = await client.put<Map<String, dynamic>>(
        '/tasks/${task.id}',
        data: task.toJson(),
      );
      return DevOpsTask.fromJson(response.data ?? {});
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  Future<void> deleteTask(int id) async {
    try {
      await client.delete<void>('/tasks/$id');
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  Exception _mapError(DioException e) {
    final code = e.response?.statusCode;
    if (code == 401) return Exception('401: Token invalide ou expiré');
    if (code == 500) return Exception('500: Erreur backend');
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout) {
      return Exception('408: Délai dépassé');
    }
    return Exception(e.message ?? 'Erreur réseau');
  }
}
