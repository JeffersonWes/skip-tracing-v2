import 'package:flutter/foundation.dart';
import '../services/search_service.dart';
import '../services/api_client.dart';
import '../models/lpg_connection.dart';
import '../models/upi_account.dart';
import '../models/employment_record.dart';
import '../models/address.dart';
import '../models/pan_profile.dart';
import '../models/prefill_response.dart';
import '../models/skip_tracing_result.dart';
import '../models/social_handles_result.dart';

/// Provider for managing search feature state.
///
/// Handles loading states, results, and errors for all 6 search features.
class SearchProvider extends ChangeNotifier {
  final SearchService _service = SearchService();

  bool _isLoading = false;
  String? _error;

  // Results for each feature
  List<LpgConnection> _lpgResults = [];
  List<UpiAccount> _upiResults = [];
  List<EmploymentRecord> _employmentResults = [];
  List<Address> _addressResults = [];
  PrefillResponse? _prefillResult;
  PanProfile? _panResult;
  SkipTracingResult? _skipTracingResult;
  SocialHandlesResult? _socialHandlesResult;

  // Getters
  bool get isLoading => _isLoading;
  String? get error => _error;
  List<LpgConnection> get lpgResults => _lpgResults;
  List<UpiAccount> get upiResults => _upiResults;
  List<EmploymentRecord> get employmentResults => _employmentResults;
  List<Address> get addressResults => _addressResults;
  PrefillResponse? get prefillResult => _prefillResult;
  PanProfile? get panResult => _panResult;
  SkipTracingResult? get skipTracingResult => _skipTracingResult;
  SocialHandlesResult? get socialHandlesResult => _socialHandlesResult;

  /// Clears any previous error.
  void clearError() {
    _error = null;
    notifyListeners();
  }

  /// Clears all results.
  void clearResults() {
    _lpgResults = [];
    _upiResults = [];
    _employmentResults = [];
    _addressResults = [];
    _prefillResult = null;
    _panResult = null;
    _skipTracingResult = null;
    _socialHandlesResult = null;
    _error = null;
    notifyListeners();
  }

  /// Search for LPG connections.
  Future<void> searchLPG(String mobile, bool consent) async {
    _isLoading = true;
    _error = null;
    _lpgResults = [];
    notifyListeners();

    try {
      _lpgResults = await _service.searchLPG(mobile: mobile, consent: consent);
    } on ApiException catch (e) {
      _error = e.message;
    } catch (e) {
      _error = 'An unexpected error occurred';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Search for UPI accounts.
  Future<void> searchUPI(String mobile, bool consent) async {
    _isLoading = true;
    _error = null;
    _upiResults = [];
    notifyListeners();

    try {
      _upiResults = await _service.searchUPI(mobile: mobile, consent: consent);
    } on ApiException catch (e) {
      _error = e.message;
    } catch (e) {
      _error = 'An unexpected error occurred';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Search for employment records.
  Future<void> searchEmployment(String mobile, bool consent) async {
    _isLoading = true;
    _error = null;
    _employmentResults = [];
    notifyListeners();

    try {
      _employmentResults = await _service.searchEmployment(
        mobile: mobile,
        consent: consent,
      );
    } on ApiException catch (e) {
      _error = e.message;
    } catch (e) {
      _error = 'An unexpected error occurred';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Search for addresses.
  Future<void> searchAddress(String mobile, bool consent) async {
    _isLoading = true;
    _error = null;
    _addressResults = [];
    notifyListeners();

    try {
      _addressResults = await _service.searchAddress(
        mobile: mobile,
        consent: consent,
      );
    } on ApiException catch (e) {
      _error = e.message;
    } catch (e) {
      _error = 'An unexpected error occurred';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Search for prefill data.
  Future<void> searchPrefill(
    String mobile,
    String firstName,
    String? lastName,
    bool consent,
  ) async {
    _isLoading = true;
    _error = null;
    _prefillResult = null;
    notifyListeners();

    try {
      _prefillResult = await _service.searchPrefill(
        mobile: mobile,
        firstName: firstName,
        lastName: lastName,
        consent: consent,
      );
    } on ApiException catch (e) {
      _error = e.message;
    } catch (e) {
      _error = 'An unexpected error occurred';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Search for PAN to Mobile.
  Future<void> searchPANMobile(String pan, bool consent) async {
    _isLoading = true;
    _error = null;
    _panResult = null;
    notifyListeners();

    try {
      _panResult = await _service.searchPANMobile(pan: pan, consent: consent);
    } on ApiException catch (e) {
      _error = e.message;
    } catch (e) {
      _error = 'An unexpected error occurred';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Search for skip tracing data.
  Future<void> searchSkipTracing(String mobile, bool consent) async {
    _isLoading = true;
    _error = null;
    _skipTracingResult = null;
    notifyListeners();

    try {
      _skipTracingResult = await _service.searchSkipTracing(
        mobile: mobile,
        consent: consent,
      );
    } on ApiException catch (e) {
      _error = e.message;
    } catch (e) {
      _error = 'An unexpected error occurred';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Search for social media handles.
  Future<void> searchSocialHandles({
    required String name,
    String? dob,
    String? location,
    String? number,
    String? email,
    required bool consent,
  }) async {
    _isLoading = true;
    _error = null;
    _socialHandlesResult = null;
    notifyListeners();

    try {
      _socialHandlesResult = await _service.searchSocialHandles(
        name: name,
        dob: dob,
        location: location,
        number: number,
        email: email,
        consent: consent,
      );
    } on ApiException catch (e) {
      _error = e.message;
    } catch (e) {
      _error = 'An unexpected error occurred';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
