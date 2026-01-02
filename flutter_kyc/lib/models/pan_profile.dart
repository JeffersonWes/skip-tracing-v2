/// PAN Profile model for PAN-related data.
/// 
/// Corresponds to Flask pan_mobile.html search results.
/// Data from Go's searchPANMobile() and data_pan_profiles table.
class PanProfile {
  final int? id;
  final String? pan;
  final String? fullName;
  final DateTime? dob;
  final String? linkedMobile;

  PanProfile({
    this.id,
    this.pan,
    this.fullName,
    this.dob,
    this.linkedMobile,
  });

  factory PanProfile.fromJson(Map<String, dynamic> json) {
    return PanProfile(
      id: json['id'] as int?,
      pan: json['pan']?.toString(),
      fullName: json['full_name']?.toString(),
      dob: _parseDate(json['dob']),
      linkedMobile: json['linked_mobile']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'pan': pan,
      'full_name': fullName,
      'dob': dob?.toIso8601String().split('T').first,
    };
  }

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    if (value is String) return DateTime.tryParse(value);
    if (value is Map && value['Valid'] == true) {
      return DateTime.tryParse(value['Time'] as String);
    }
    return null;
  }
}
