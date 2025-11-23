import 'package:dio/dio.dart';

import 'api_client.dart';

class AuthApiService {
  final ApiClient client;

  AuthApiService(this.client);

  Future<Map<String, dynamic>> register({
    required String email,
    required String password,
  }) async {
    try {
      final response = await client.post<Map<String, dynamic>>(
        '/auth/register',
        data: {'email': email, 'password': password},
      );
      return response.data ?? {};
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      final Response<Map<String, dynamic>> response = await client.post(
        '/auth/login',
        data: {'email': email, 'password': password},
      );
      return response.data ?? {};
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
