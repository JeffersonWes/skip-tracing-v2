/// API Configuration for the Flutter KYC application.
/// 
/// This file contains the base URL configuration for connecting
/// to the Go backend server.
class ApiConfig {
  /// Base URL for the Go backend API.
  /// In production, this would be configured via environment variables.
  /// 
  /// Note: For Android emulator, use 10.0.2.2 instead of localhost.
  /// For iOS simulator, localhost works fine.
  /// For physical devices, use the machine's IP address.
  static const String baseUrl = 'http://localhost:8080/api';
  
  /// Connection timeout in milliseconds
  static const int connectTimeout = 30000;
  
  /// Receive timeout in milliseconds
  static const int receiveTimeout = 30000;
}
