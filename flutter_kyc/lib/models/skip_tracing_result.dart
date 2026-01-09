/// Skip Tracing Result model.
///
/// Represents the comprehensive skip tracing data returned by the API.
/// API endpoint: POST /api/mobile/skip-tracing
class SkipTracingResult {
  final String? mobile;
  final String? currentAddress;
  final String? previousAddress;
  final String? courtRecord;
  final String? employmentHistory;
  final List<String>? phoneNumbers;
  final List<String>? ecommercePlatforms;
  final String? ecommerceDeliveryAddress;

  SkipTracingResult({
    this.mobile,
    this.currentAddress,
    this.previousAddress,
    this.courtRecord,
    this.employmentHistory,
    this.phoneNumbers,
    this.ecommercePlatforms,
    this.ecommerceDeliveryAddress,
  });

  factory SkipTracingResult.fromJson(Map<String, dynamic> json) {
    return SkipTracingResult(
      mobile: json['mobile'] as String?,
      currentAddress: json['current_address'] as String?,
      previousAddress: json['previous_address'] as String?,
      courtRecord: json['court_record'] as String?,
      employmentHistory: json['employment_history'] as String?,
      phoneNumbers: json['phone_numbers'] != null
          ? List<String>.from(json['phone_numbers'])
          : null,
      ecommercePlatforms: json['ecommerce_platforms'] != null
          ? List<String>.from(json['ecommerce_platforms'])
          : null,
      ecommerceDeliveryAddress: json['ecommerce_delivery_address'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'mobile': mobile,
      'current_address': currentAddress,
      'previous_address': previousAddress,
      'court_record': courtRecord,
      'employment_history': employmentHistory,
      'phone_numbers': phoneNumbers,
      'ecommerce_platforms': ecommercePlatforms,
      'ecommerce_delivery_address': ecommerceDeliveryAddress,
    };
  }

  /// Returns formatted e-commerce data string
  String get formattedEcommerceData {
    if (ecommercePlatforms == null && ecommerceDeliveryAddress == null) {
      return '-';
    }
    final platforms = ecommercePlatforms?.join(', ') ?? '';
    if (ecommerceDeliveryAddress != null &&
        ecommerceDeliveryAddress!.isNotEmpty) {
      return '$platforms, (Delivery Address: $ecommerceDeliveryAddress)';
    }
    return platforms.isEmpty ? '-' : platforms;
  }
}
