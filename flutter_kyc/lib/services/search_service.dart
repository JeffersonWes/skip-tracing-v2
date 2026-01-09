import 'package:uuid/uuid.dart';
import 'api_client.dart';
import '../models/lpg_connection.dart';
import '../models/upi_account.dart';
import '../models/employment_record.dart';
import '../models/address.dart';
import '../models/pan_profile.dart';
import '../models/prefill_response.dart';
import '../models/skip_tracing_result.dart';

/// Service for all search feature API calls.
///
/// Maps to Flask proxy routes and Go backend search endpoints:
/// - POST /api/mobile/lpg
/// - POST /api/mobile/upi
/// - POST /api/mobile/employment
/// - POST /api/mobile/address
/// - POST /api/mobile/prefill
/// - POST /api/pan/mobile
class SearchService {
  final ApiClient _client = ApiClient();
  final Uuid _uuid = const Uuid();

  /// Generates a unique check ID for tracking searches.
  String generateCheckId() =>
      'CHECK-${_uuid.v4().substring(0, 8).toUpperCase()}';

  /// Search for LPG connections by mobile number.
  ///
  /// Flask equivalent: POST /proxy/mobile/lpg
  /// Go endpoint: POST /api/mobile/lpg
  Future<List<LpgConnection>> searchLPG({
    required String mobile,
    required bool consent,
    String? checkId,
  }) async {
    final response = await _client.post(
      '/mobile/lpg',
      data: {
        'mobile': mobile,
        'consent': consent,
        'check_id': checkId ?? generateCheckId(),
      },
    );

    if (response is List) {
      return response
          .map((item) => LpgConnection.fromJson(item as Map<String, dynamic>))
          .toList();
    }
    return [];
  }

  /// Search for UPI accounts by mobile number.
  ///
  /// Flask equivalent: POST /proxy/mobile/upi
  /// Go endpoint: POST /api/mobile/upi
  Future<List<UpiAccount>> searchUPI({
    required String mobile,
    required bool consent,
    String? checkId,
  }) async {
    final response = await _client.post(
      '/mobile/upi',
      data: {
        'mobile': mobile,
        'consent': consent,
        'check_id': checkId ?? generateCheckId(),
      },
    );

    if (response is List) {
      return response
          .map((item) => UpiAccount.fromJson(item as Map<String, dynamic>))
          .toList();
    }
    return [];
  }

  /// Search for employment records by mobile number.
  ///
  /// Flask equivalent: POST /proxy/mobile/employment
  /// Go endpoint: POST /api/mobile/employment
  Future<List<EmploymentRecord>> searchEmployment({
    required String mobile,
    required bool consent,
    String? checkId,
  }) async {
    final response = await _client.post(
      '/mobile/employment',
      data: {
        'mobile': mobile,
        'consent': consent,
        'check_id': checkId ?? generateCheckId(),
      },
    );

    if (response is List) {
      return response
          .map(
            (item) => EmploymentRecord.fromJson(item as Map<String, dynamic>),
          )
          .toList();
    }
    return [];
  }

  /// Search for addresses by mobile number.
  ///
  /// Flask equivalent: POST /proxy/mobile/address
  /// Go endpoint: POST /api/mobile/address
  Future<List<Address>> searchAddress({
    required String mobile,
    required bool consent,
    String? checkId,
  }) async {
    final response = await _client.post(
      '/mobile/address',
      data: {
        'mobile': mobile,
        'consent': consent,
        'check_id': checkId ?? generateCheckId(),
      },
    );

    if (response is List) {
      return response
          .map((item) => Address.fromJson(item as Map<String, dynamic>))
          .toList();
    }
    return [];
  }

  /// Search for comprehensive prefill data by mobile number.
  ///
  /// Flask equivalent: POST /proxy/mobile/prefill
  /// Go endpoint: POST /api/mobile/prefill
  Future<PrefillResponse> searchPrefill({
    required String mobile,
    required String firstName,
    String? lastName,
    required bool consent,
    String? checkId,
  }) async {
    final response = await _client.post(
      '/mobile/prefill',
      data: {
        'mobile': mobile,
        'first_name': firstName,
        'last_name': lastName ?? '',
        'consent': consent,
        'check_id': checkId ?? generateCheckId(),
      },
    );

    return PrefillResponse.fromJson(response as Map<String, dynamic>);
  }

  /// Search for mobile number linked to PAN.
  ///
  /// Flask equivalent: POST /proxy/pan/mobile
  /// Go endpoint: POST /api/pan/mobile
  Future<PanProfile> searchPANMobile({
    required String pan,
    required bool consent,
    String? checkId,
  }) async {
    final response = await _client.post(
      '/pan/mobile',
      data: {
        'pan': pan.toUpperCase(),
        'consent': consent,
        'check_id': checkId ?? generateCheckId(),
      },
    );

    return PanProfile.fromJson(response as Map<String, dynamic>);
  }

  /// Search for comprehensive skip tracing data by mobile number.
  ///
  /// Flask equivalent: POST /proxy/mobile/skip-tracing
  /// Go endpoint: POST /api/mobile/skip-tracing
  Future<SkipTracingResult> searchSkipTracing({
    required String mobile,
    required bool consent,
    String? checkId,
  }) async {
    final response = await _client.post(
      '/mobile/skip-tracing',
      data: {
        'mobile': mobile,
        'consent': consent,
        'check_id': checkId ?? generateCheckId(),
      },
    );

    return SkipTracingResult.fromJson(response as Map<String, dynamic>);
  }
}
