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

  Map<String, dynamic> toJson() {
    return {
      'mobile': mobile,
      'first_name': firstName != null 
          ? {'String': firstName, 'Valid': true} 
          : {'String': '', 'Valid': false},
      'last_name': lastName != null 
          ? {'String': lastName, 'Valid': true} 
          : {'String': '', 'Valid': false},
      'pan': pan != null 
          ? {'String': pan, 'Valid': true} 
          : {'String': '', 'Valid': false},
      'email': email != null 
          ? {'String': email, 'Valid': true} 
          : {'String': '', 'Valid': false},
      'gender': gender != null 
          ? {'String': gender, 'Valid': true} 
          : {'String': '', 'Valid': false},
      'dob': dob != null 
          ? {'Time': dob!.toIso8601String(), 'Valid': true} 
          : {'Time': null, 'Valid': false},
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
