/// User model representing a user in the KYC system.
///
/// Corresponds to the Flask admin_users.html and Go User struct.
/// Used in admin screens for user management.
class User {
  final int? id;
  final String mobile;
  final String? firstName;
  final String? lastName;
  final String? pan;
  final String? email;
  final String? gender;
  final DateTime? dob;
  final DateTime? createdAt;

  User({
    this.id,
    required this.mobile,
    this.firstName,
    this.lastName,
    this.pan,
    this.email,
    this.gender,
    this.dob,
    this.createdAt,
  });

  String get fullName {
    final parts = [firstName, lastName].where((s) => s != null && s.isNotEmpty);
    return parts.isEmpty ? 'User' : parts.join(' ');
  }

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as int?,
      mobile: json['mobile'] as String? ?? '',
      firstName: _extractNullableString(json['first_name']),
      lastName: _extractNullableString(json['last_name']),
      pan: _extractNullableString(json['pan']),
      email: _extractNullableString(json['email']),
      gender: _extractNullableString(json['gender']),
      dob: _parseDate(json['dob']),
      createdAt: _parseDate(json['created_at']),
    );
  }

  /// Converts to JSON format expected by Go backend.
  /// Uses wrapper format for sql.NullString/NullTime fields.
  Map<String, dynamic> toJson() {
    return {
      'mobile': mobile,
      'first_name': {'String': firstName ?? '', 'Valid': firstName != null},
      'last_name': {'String': lastName ?? '', 'Valid': lastName != null},
      'pan': {'String': pan ?? '', 'Valid': pan != null},
      'email': {'String': email ?? '', 'Valid': email != null},
      'gender': {'String': gender ?? '', 'Valid': gender != null},
      'dob': {
        'Time': dob != null
            ? '${dob!.toIso8601String().split('T').first}T00:00:00Z'
            : null,
        'Valid': dob != null,
      },
    };
  }

  /// Extracts string from various Go sql.NullString formats
  static String? _extractNullableString(dynamic value) {
    if (value == null) return null;
    if (value is String) return value.isEmpty ? null : value;
    if (value is Map) {
      if (value['Valid'] == true) {
        return value['String'] as String?;
      }
    }
    return null;
  }

  /// Parses date from various formats (string or NullTime object)
  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    if (value is String) {
      return DateTime.tryParse(value);
    }
    if (value is Map) {
      if (value['Valid'] == true && value['Time'] != null) {
        return DateTime.tryParse(value['Time'] as String);
      }
    }
    return null;
  }
}
