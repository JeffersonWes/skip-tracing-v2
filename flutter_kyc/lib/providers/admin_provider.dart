import 'package:flutter/foundation.dart';
import '../services/admin_service.dart';
import '../services/api_client.dart';
import '../models/user.dart';

/// Provider for managing admin state (users and feature data).
///
/// Handles CRUD operations for users and attached feature data.
class AdminProvider extends ChangeNotifier {
  final AdminService _service = AdminService();

  bool _isLoading = false;
  String? _error;

  List<User> _users = [];
  User? _selectedUser;
  Map<String, List<Map<String, dynamic>>> _featureData = {};

  // Getters
  bool get isLoading => _isLoading;
  String? get error => _error;
  List<User> get users => _users;
  User? get selectedUser => _selectedUser;

  /// Gets feature data for a specific feature type.
  List<Map<String, dynamic>> getFeatureDataForType(String feature) {
    return _featureData[feature] ?? [];
  }

  /// Clears error.
  void clearError() {
    _error = null;
    notifyListeners();
  }

  // ============ User Operations ============

  /// Load all users.
  Future<void> loadUsers() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _users = await _service.getUsers();
    } on ApiException catch (e) {
      _error = e.message;
    } catch (e) {
      _error = 'Failed to load users';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Load a single user by ID.
  Future<void> loadUser(int userId) async {
    _isLoading = true;
    _error = null;
    _selectedUser = null;
    _featureData = {};
    notifyListeners();

    try {
      _selectedUser = await _service.getUser(userId);
    } on ApiException catch (e) {
      _error = e.message;
    } catch (e) {
      _error = 'Failed to load user';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Create a new user.
  Future<bool> createUser(User user) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _service.createUser(user);
      await loadUsers();
      return true;
    } on ApiException catch (e) {
      _error = e.message;
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _error = 'Failed to create user';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Update an existing user.
  Future<bool> updateUser(int userId, User user) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _service.updateUser(userId, user);
      await loadUser(userId);
      return true;
    } on ApiException catch (e) {
      _error = e.message;
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _error = 'Failed to update user';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Delete a user.
  Future<bool> deleteUser(int userId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _service.deleteUser(userId);
      await loadUsers();
      return true;
    } on ApiException catch (e) {
      _error = e.message;
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _error = 'Failed to delete user';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // ============ Feature Data Operations ============

  /// Load feature data for user.
  Future<void> loadFeatureData(int userId, String feature) async {
    print('🔄 [Provider] Loading feature data for $feature...');
    try {
      final data = await _service.getFeatureData(userId, feature);
      print('✅ [Provider] Loaded ${data.length} records for $feature');
      _featureData[feature] = data;
      notifyListeners();
    } on ApiException catch (e) {
      print('❌ [Provider] API Error loading $feature: ${e.message}');
      _error = e.message;
      notifyListeners();
    } catch (e) {
      print('❌ [Provider] Unexpected Error loading $feature: $e');
      // Silently fail for feature loading
    }
  }

  /// Add feature data.
  Future<bool> addFeatureData(
    int userId,
    String feature,
    Map<String, dynamic> data,
  ) async {
    try {
      await _service.addFeatureData(userId, feature, data);
      await loadFeatureData(userId, feature);
      return true;
    } on ApiException catch (e) {
      _error = e.message;
      notifyListeners();
      return false;
    } catch (e) {
      _error = 'Failed to add record';
      notifyListeners();
      return false;
    }
  }

  /// Update feature data.
  Future<bool> updateFeatureData(
    int userId,
    String feature,
    int recordId,
    Map<String, dynamic> data,
  ) async {
    print('🔄 [Provider] Updating $feature record $recordId...');
    try {
      await _service.updateFeatureData(userId, feature, recordId, data);
      print('✅ [Provider] Update success. Reloading data...');
      await loadFeatureData(userId, feature);
      return true;
    } on ApiException catch (e) {
      print('❌ [Provider] Update failed: ${e.message}');
      _error = e.message;
      notifyListeners();
      return false;
    } catch (e) {
      print('❌ [Provider] Update failed (unexpected): $e');
      _error = 'Failed to update record';
      notifyListeners();
      return false;
    }
  }

  /// Delete feature data.
  Future<bool> deleteFeatureData(
    int userId,
    String feature,
    int recordId,
  ) async {
    try {
      await _service.deleteFeatureData(userId, feature, recordId);
      await loadFeatureData(userId, feature);
      return true;
    } on ApiException catch (e) {
      _error = e.message;
      notifyListeners();
      return false;
    } catch (e) {
      _error = 'Failed to delete record';
      notifyListeners();
      return false;
    }
  }
}
