/// LPG Connection model for gas connection data.
/// 
/// Corresponds to Flask mobile_lpg.html search results.
/// Data from Go's searchLPG() and data_lpg_connections table.
class LpgConnection {
  final int? id;
  final String? consumerId;
  final String? name;
  final String? address;
  final String? mobile;
  final String? provider;
  final String? status;
  final String? connectionType;
  final String? distributorCode;
  final String? distributorName;
  final String? distributorContact;

  LpgConnection({
    this.id,
    this.consumerId,
    this.name,
    this.address,
    this.mobile,
    this.provider,
    this.status,
    this.connectionType,
    this.distributorCode,
    this.distributorName,
    this.distributorContact,
  });

  factory LpgConnection.fromJson(Map<String, dynamic> json) {
    return LpgConnection(
      id: json['id'] as int?,
      consumerId: json['consumer_id']?.toString(),
      name: json['name']?.toString(),
      address: json['address']?.toString(),
      mobile: json['mobile']?.toString(),
      provider: json['provider']?.toString(),
      status: json['status']?.toString(),
      connectionType: json['connection_type']?.toString(),
      distributorCode: json['distributor_code']?.toString(),
      distributorName: json['distributor_name']?.toString(),
      distributorContact: json['distributor_contact']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'consumer_id': consumerId,
      'name': name,
      'address': address,
      'provider': provider,
      'status': status,
      'distributor_code': distributorCode,
      'distributor_name': distributorName,
      'distributor_contact': distributorContact,
    };
  }
}
