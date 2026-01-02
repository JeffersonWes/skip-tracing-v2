/// UPI Account model for bank/UPI data.
/// 
/// Corresponds to Flask mobile_upi.html search results.
/// Data from Go's searchUPI() and data_upi_accounts table.
class UpiAccount {
  final int? id;
  final String? upiId;
  final String? accountHolderName;
  final String? accountType;
  final String? ifscCode;
  final String? bankName;
  final String? bankAddress;

  UpiAccount({
    this.id,
    this.upiId,
    this.accountHolderName,
    this.accountType,
    this.ifscCode,
    this.bankName,
    this.bankAddress,
  });

  factory UpiAccount.fromJson(Map<String, dynamic> json) {
    return UpiAccount(
      id: json['id'] as int?,
      upiId: json['upi_id']?.toString(),
      accountHolderName: json['account_holder_name']?.toString(),
      accountType: json['account_type']?.toString(),
      ifscCode: json['ifsc_code']?.toString(),
      bankName: json['bank_name']?.toString(),
      bankAddress: json['bank_address']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'upi_id': upiId,
      'account_holder_name': accountHolderName,
      'account_type': accountType,
      'ifsc_code': ifscCode,
      'bank_name': bankName,
      'bank_address': bankAddress,
    };
  }
}
