/// Address model for address data.
/// 
/// Corresponds to Flask mobile_address.html and mobile_prefill.html.
/// Data from Go's searchAddress() and data_addresses table.
class Address {
  final int? id;
  final String? address;
  final String? city;
  final String? state;
  final String? pincode;
  final DateTime? reportedDate;
  final String? category;

  Address({
    this.id,
    this.address,
    this.city,
    this.state,
    this.pincode,
    this.reportedDate,
    this.category,
  });

  String get fullAddress {
    final parts = [address, city, state, pincode]
        .where((s) => s != null && s.isNotEmpty);
    return parts.join(', ');
  }

  factory Address.fromJson(Map<String, dynamic> json) {
    return Address(
      id: json['id'] as int?,
      address: json['address']?.toString(),
      city: json['city']?.toString(),
      state: json['state']?.toString(),
      pincode: json['pincode']?.toString(),
      reportedDate: _parseDate(json['reported_date']),
      category: json['category']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'address': address,
      'city': city,
      'state': state,
      'pincode': pincode,
      'reported_date': reportedDate?.toIso8601String().split('T').first,
      'category': category,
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
