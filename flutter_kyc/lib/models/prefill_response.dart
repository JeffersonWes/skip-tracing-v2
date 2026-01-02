import 'address.dart';

/// Prefill Response model for comprehensive prefill data.
/// 
/// Corresponds to Flask mobile_prefill.html with profile, documents,
/// alternate contacts, and addresses.
/// Data from Go's searchPrefill() combining user and profile data.
class PrefillResponse {
  final PrefillProfile profile;
  final List<Address> addresses;

  PrefillResponse({
    required this.profile,
    required this.addresses,
  });

  factory PrefillResponse.fromJson(Map<String, dynamic> json) {
    final profileData = json['profile'] as Map<String, dynamic>? ?? {};
    final addressList = json['addresses'] as List<dynamic>? ?? [];
    
    return PrefillResponse(
      profile: PrefillProfile.fromJson(profileData),
      addresses: addressList
          .map((a) => Address.fromJson(a as Map<String, dynamic>))
          .toList(),
    );
  }
}

/// Profile data within prefill response.
class PrefillProfile {
  final String? mobile;
  final String? firstName;
  final String? lastName;
  final String? pan;
  final String? email;
  final String? gender;
  final DateTime? dob;
  final int? creditScore;
  final List<String> alternateMobiles;
  final List<String> alternateEmails;

  PrefillProfile({
    this.mobile,
    this.firstName,
    this.lastName,
    this.pan,
    this.email,
    this.gender,
    this.dob,
    this.creditScore,
    this.alternateMobiles = const [],
    this.alternateEmails = const [],
  });

  String get fullName {
    final parts = [firstName, lastName].where((s) => s != null && s.isNotEmpty);
    return parts.isEmpty ? '-' : parts.join(' ');
  }

  factory PrefillProfile.fromJson(Map<String, dynamic> json) {
    return PrefillProfile(
      mobile: json['mobile']?.toString(),
      firstName: _extractNullableString(json['first_name']),
      lastName: _extractNullableString(json['last_name']),
      pan: _extractNullableString(json['pan']),
      email: _extractNullableString(json['email']),
      gender: _extractNullableString(json['gender']),
      dob: _parseDate(json['dob']),
      creditScore: json['credit_score'] as int?,
      alternateMobiles: _parseStringList(json['alternate_mobiles']),
      alternateEmails: _parseStringList(json['alternate_emails']),
    );
  }

  static String? _extractNullableString(dynamic value) {
    if (value == null) return null;
    if (value is String) return value.isEmpty ? null : value;
    if (value is Map && value['Valid'] == true) {
      return value['String'] as String?;
    }
    return null;
  }

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    if (value is String) return DateTime.tryParse(value);
    if (value is Map && value['Valid'] == true) {
      return DateTime.tryParse(value['Time'] as String);
    }
    return null;
  }

  static List<String> _parseStringList(dynamic value) {
    if (value == null) return [];
    if (value is List) {
      return value.map((e) => e.toString()).toList();
    }
    if (value is String) {
      if (value.isEmpty || value == 'null') return [];
      try {
        // Parse JSON string if needed
        return value.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
      } catch (_) {
        return [];
      }
    }
    return [];
  }
}
