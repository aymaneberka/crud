import 'dart:async';

import 'package:dio/dio.dart';

/// Lightweight API client with optional in-app mock backend to avoid CORS issues on web.
class ApiClient {
  final Dio _dio;
  final Future<String?> Function() tokenProvider;

  ApiClient({
    required String baseUrl,
    required this.tokenProvider,
    bool enableMockBackend = true,
  }) : _dio = Dio(
         BaseOptions(
           baseUrl: baseUrl,
           connectTimeout: const Duration(seconds: 15),
           receiveTimeout: const Duration(seconds: 15),
         ),
       ) {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await tokenProvider();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
      ),
    );

    if (enableMockBackend && baseUrl.contains('mock.devops.api')) {
      _dio.interceptors.add(_MockBackendInterceptor());
    }
  }

  Future<Response<T>> get<T>(String path) => _dio.get<T>(path);
  Future<Response<T>> post<T>(String path, {Object? data}) =>
      _dio.post<T>(path, data: data);
  Future<Response<T>> put<T>(String path, {Object? data}) =>
      _dio.put<T>(path, data: data);
  Future<Response<T>> delete<T>(String path) => _dio.delete<T>(path);
}

/// Very small in-memory mock backend to let the app run without a real server (especially on web/CORS).
class _MockBackendInterceptor extends Interceptor {
  static int _idCounter = 1;
  static final List<Map<String, dynamic>> _tasks = [];

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final path = options.path;
    if (path.startsWith('/auth/login') || path.startsWith('/auth/register')) {
      handler.resolve(
        Response(
          requestOptions: options,
          statusCode: 200,
          data: {
            'token': 'mock-token',
            'user': {
              'id': 1,
              'email': options.data['email'] ?? 'mock@devops.local',
            },
          },
        ),
      );
      return;
    }

    if (path == '/tasks' && options.method == 'GET') {
      handler.resolve(
        Response(requestOptions: options, statusCode: 200, data: _tasks),
      );
      return;
    }

    if (path == '/tasks' && options.method == 'POST') {
      final body = Map<String, dynamic>.from(options.data as Map);
      body['id'] = _idCounter++;
      _tasks.add(body);
      handler.resolve(
        Response(requestOptions: options, statusCode: 200, data: body),
      );
      return;
    }

    final taskId = int.tryParse(path.split('/').last);
    if (taskId != null) {
      final index = _tasks.indexWhere((t) => t['id'] == taskId);
      if (index != -1) {
        if (options.method == 'PUT') {
          final body = Map<String, dynamic>.from(options.data as Map);
          body['id'] = taskId;
          _tasks[index] = body;
          handler.resolve(
            Response(requestOptions: options, statusCode: 200, data: body),
          );
          return;
        }
        if (options.method == 'DELETE') {
          _tasks.removeAt(index);
          handler.resolve(Response(requestOptions: options, statusCode: 204));
          return;
        }
      }
    }

    handler.next(options);
  }
}
