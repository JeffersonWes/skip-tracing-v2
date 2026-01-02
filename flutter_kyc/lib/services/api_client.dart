import 'package:dio/dio.dart';
import '../config/api_config.dart';

/// Custom exception for API errors.
class ApiException implements Exception {
  final String message;
  final int? statusCode;
  
  ApiException(this.message, [this.statusCode]);
  
  @override
  String toString() => message;
}

/// Base API client using Dio with interceptors for logging and error handling.
/// 
/// Provides common HTTP methods (GET, POST, PUT, DELETE) with:
/// - Automatic JSON encoding/decoding
/// - Timeout configuration
/// - Error handling with custom exceptions
/// - Request/Response logging
class ApiClient {
  late final Dio _dio;
  
  static final ApiClient _instance = ApiClient._internal();
  
  factory ApiClient() => _instance;
  
  ApiClient._internal() {
    _dio = Dio(
      BaseOptions(
        baseUrl: ApiConfig.baseUrl,
        connectTimeout: Duration(milliseconds: ApiConfig.connectTimeout),
        receiveTimeout: Duration(milliseconds: ApiConfig.receiveTimeout),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );
    
    // Add logging interceptor
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          print('🌐 ${options.method} ${options.uri}');
          if (options.data != null) {
            print('📤 Request: ${options.data}');
          }
          return handler.next(options);
        },
        onResponse: (response, handler) {
          print('✅ Response [${response.statusCode}]: ${response.requestOptions.uri}');
          return handler.next(response);
        },
        onError: (error, handler) {
          print('❌ Error [${error.response?.statusCode}]: ${error.message}');
          return handler.next(error);
        },
      ),
    );
  }
  
  /// Performs a GET request.
  Future<dynamic> get(String path, {Map<String, dynamic>? queryParams}) async {
    try {
      final response = await _dio.get(path, queryParameters: queryParams);
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }
  
  /// Performs a POST request.
  Future<dynamic> post(String path, {dynamic data}) async {
    try {
      final response = await _dio.post(path, data: data);
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }
  
  /// Performs a PUT request.
  Future<dynamic> put(String path, {dynamic data}) async {
    try {
      final response = await _dio.put(path, data: data);
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }
  
  /// Performs a DELETE request.
  Future<dynamic> delete(String path) async {
    try {
      final response = await _dio.delete(path);
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }
  
  /// Handles Dio errors and converts to ApiException.
  ApiException _handleError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return ApiException('Connection timeout. Please try again.', 408);
      
      case DioExceptionType.badResponse:
        final statusCode = error.response?.statusCode;
        final data = error.response?.data;
        
        String message = 'An error occurred';
        if (data is String) {
          message = data;
        } else if (data is Map && data['error'] != null) {
          message = data['error'].toString();
        } else if (statusCode == 404) {
          message = 'Resource not found';
        } else if (statusCode == 403) {
          message = 'Consent is required';
        } else if (statusCode == 500) {
          message = 'Server error. Please try again later.';
        }
        
        return ApiException(message, statusCode);
      
      case DioExceptionType.connectionError:
        return ApiException(
          'Cannot connect to server. Please check if the Go backend is running.',
          0,
        );
      
      case DioExceptionType.cancel:
        return ApiException('Request was cancelled', 0);
      
      default:
        return ApiException(
          error.message ?? 'An unexpected error occurred',
          error.response?.statusCode,
        );
    }
  }
}
