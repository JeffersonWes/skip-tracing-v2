/// Credit Profile model for credit score and alternate contacts.
/// 
/// Part of Admin user detail (credit section).
/// Data from data_mobile_profiles table.
class CreditProfile {
  final int? id;
  final int? creditScore;
  final List<String> alternateMobiles;
  final List<String> alternateEmails;

  CreditProfile({
    this.id,
    this.creditScore,
    this.alternateMobiles = const [],
    this.alternateEmails = const [],
  });

  factory CreditProfile.fromJson(Map<String, dynamic> json) {
    return CreditProfile(
      id: json['id'] as int?,
      creditScore: json['credit_score'] as int?,
      alternateMobiles: _parseStringList(json['alternate_mobiles']),
      alternateEmails: _parseStringList(json['alternate_emails']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'credit_score': creditScore,
      'alternate_mobiles': alternateMobiles,
      'alternate_emails': alternateEmails,
    };
  }

  /// Parses JSON array string or list to List<String>
  static List<String> _parseStringList(dynamic value) {
    if (value == null) return [];
    if (value is List) {
      return value.map((e) => e.toString()).toList();
    }
    if (value is String) {
      if (value.isEmpty || value == 'null') return [];
      // Try parsing as JSON array
      try {
        final List<dynamic> parsed = value.startsWith('[') 
            ? (value as dynamic) // Already parsed by Dio
            : [];
        return parsed.map((e) => e.toString()).toList();
      } catch (_) {
        // Fallback: treat as comma-separated
        return value.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
      }
    }
    return [];
  }
}
