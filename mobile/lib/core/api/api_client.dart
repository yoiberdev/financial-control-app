import 'dart:io';
import 'package:dio/dio.dart';

class ApiClient {
  static final ApiClient _instance = ApiClient._internal();
  factory ApiClient() => _instance;
  
  late final Dio _dio;
  
  // Usar tu IP local para dispositivos físicos y emuladores
  static const String baseUrl = 'http://192.168.5.108:3000/api';
  // Alternativas:
  // static const String baseUrl = 'http://10.0.2.2:3000/api'; // Solo emulador Android
  // static const String baseUrl = 'http://localhost:3000/api'; // Solo iOS Simulator/Desktop
  
  ApiClient._internal() {
    _dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
        headers: {
          'Content-Type': 'application/json',
        },
      ),
    );
    
    // Interceptor para logging
    _dio.interceptors.add(
      LogInterceptor(
        requestBody: true,
        responseBody: true,
        error: true,
      ),
    );
  }
  
  Dio get dio => _dio;
  
  // Métodos genéricos para peticiones
  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    return await _dio.get<T>(path, queryParameters: queryParameters);
  }
  
  Future<Response<T>> post<T>(
    String path, {
    dynamic data,
  }) async {
    return await _dio.post<T>(path, data: data);
  }
  
  Future<Response<T>> patch<T>(
    String path, {
    dynamic data,
  }) async {
    return await _dio.patch<T>(path, data: data);
  }
  
  Future<Response<T>> delete<T>(String path) async {
    return await _dio.delete<T>(path);
  }
}
