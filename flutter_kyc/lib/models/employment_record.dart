/// Employment Record model for employment/EPFO data.
/// 
/// Corresponds to Flask mobile_employment.html search results.
/// Data from Go's searchEmployment() and data_employment_records table.
class EmploymentRecord {
  final int? id;
  final String? uan;
  final String? memberName;
  final String? employerName;
  final String? employerCode;
  final DateTime? dateOfJoining;
  final String? status;
  final String? lastContributionMonth;

  EmploymentRecord({
    this.id,
    this.uan,
    this.memberName,
    this.employerName,
    this.employerCode,
    this.dateOfJoining,
    this.status,
    this.lastContributionMonth,
  });

  factory EmploymentRecord.fromJson(Map<String, dynamic> json) {
    return EmploymentRecord(
      id: json['id'] as int?,
      uan: json['uan']?.toString(),
      memberName: json['member_name']?.toString(),
      employerName: json['employer_name']?.toString(),
      employerCode: json['employer_code']?.toString(),
      dateOfJoining: _parseDate(json['date_of_joining']),
      status: json['status']?.toString(),
      lastContributionMonth: json['last_contribution_month']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'uan': uan,
      'member_name': memberName,
      'employer_name': employerName,
      'employer_code': employerCode,
      'date_of_joining': dateOfJoining?.toIso8601String().split('T').first,
      'status': status,
      'last_contribution_month': lastContributionMonth,
    };
  }

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    if (value is String) return DateTime.tryParse(value);
    return null;
  }
}
