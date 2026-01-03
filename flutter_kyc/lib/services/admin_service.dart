import 'api_client.dart';
import '../models/user.dart';

/// Service for admin API calls (user and feature management).
/// 
/// Maps to Flask admin proxy routes and Go backend admin endpoints:
/// - GET/POST /api/admin/users
/// - GET/PUT/DELETE /api/admin/users/{id}
/// - GET/POST/PUT/DELETE /api/admin/users/{id}/{feature}[/{recordId}]
class AdminService {
  final ApiClient _client = ApiClient();
  
  // ============ User CRUD Operations ============
  
  /// Get all users.
  /// 
  /// Flask equivalent: GET /proxy/admin/users
  /// Go endpoint: GET /api/admin/users
  Future<List<User>> getUsers() async {
    final response = await _client.get('/admin/users');
    
    if (response is List) {
      return response
          .map((item) => User.fromJson(item as Map<String, dynamic>))
          .toList();
    }
    return [];
  }
  
  /// Create a new user.
  /// 
  /// Flask equivalent: POST /proxy/admin/users
  /// Go endpoint: POST /api/admin/users
  Future<User?> createUser(User user) async {
    final response = await _client.post(
      '/admin/users',
      data: user.toJson(),
    );
    
    // Parse the response if possible, but don't fail if parsing fails
    // (the user was already created at this point)
    try {
      if (response is Map<String, dynamic>) {
        return User.fromJson(response);
      }
    } catch (_) {
      // Response parsing failed but user was created
    }
    return null;
  }
  
  /// Get a single user by ID.
  /// 
  /// Flask equivalent: GET /proxy/admin/users/{id}
  /// Go endpoint: GET /api/admin/users/{id}
  Future<User> getUser(int userId) async {
    final response = await _client.get('/admin/users/$userId');
    return User.fromJson(response as Map<String, dynamic>);
  }
  
  /// Update an existing user.
  /// 
  /// Flask equivalent: PUT /proxy/admin/users/{id}
  /// Go endpoint: PUT /api/admin/users/{id}
  Future<void> updateUser(int userId, User user) async {
    await _client.put(
      '/admin/users/$userId',
      data: user.toJson(),
    );
  }
  
  /// Delete a user.
  /// 
  /// Flask equivalent: DELETE /proxy/admin/users/{id}
  /// Go endpoint: DELETE /api/admin/users/{id}
  Future<void> deleteUser(int userId) async {
    await _client.delete('/admin/users/$userId');
  }
  
  // ============ Feature Data Operations ============
  
  /// Get feature data for a user.
  /// 
  /// Flask equivalent: GET /proxy/admin/users/{id}/{feature}
  /// Go endpoint: GET /api/admin/users/{id}/{feature}
  /// 
  /// Features: lpg, upi, employment, address, pan, credit
  Future<List<Map<String, dynamic>>> getFeatureData(
    int userId,
    String feature,
  ) async {
    final response = await _client.get('/admin/users/$userId/$feature');
    
    if (response is List) {
      return response.cast<Map<String, dynamic>>();
    }
    return [];
  }
  
  /// Add feature data for a user.
  /// 
  /// Flask equivalent: POST /proxy/admin/users/{id}/{feature}
  /// Go endpoint: POST /api/admin/users/{id}/{feature}
  Future<void> addFeatureData(
    int userId,
    String feature,
    Map<String, dynamic> data,
  ) async {
    await _client.post(
      '/admin/users/$userId/$feature',
      data: data,
    );
  }
  
  /// Update feature data record.
  /// 
  /// Flask equivalent: PUT /proxy/admin/users/{id}/{feature}/{recordId}
  /// Go endpoint: PUT /api/admin/users/{id}/{feature}/{recordId}
  Future<void> updateFeatureData(
    int userId,
    String feature,
    int recordId,
    Map<String, dynamic> data,
  ) async {
    await _client.put(
      '/admin/users/$userId/$feature/$recordId',
      data: data,
    );
  }
  
  /// Delete feature data record.
  /// 
  /// Flask equivalent: DELETE /proxy/admin/users/{id}/{feature}/{recordId}
  /// Go endpoint: DELETE /api/admin/users/{id}/{feature}/{recordId}
  Future<void> deleteFeatureData(
    int userId,
    String feature,
    int recordId,
  ) async {
    await _client.delete('/admin/users/$userId/$feature/$recordId');
  }
}
