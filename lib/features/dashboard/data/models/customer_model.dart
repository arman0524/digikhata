/// Customer model for Supabase with real-time support
class Customer {
  final String id;
  final String? businessId;
  final String name;
  final double balance;
  final CustomerBalanceType balanceType;
  final String? phone;
  final String? email;
  final String? address;
  final DateTime? lastTransactionDate;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Customer({
    required this.id,
    this.businessId,
    required this.name,
    required this.balance,
    required this.balanceType,
    this.phone,
    this.email,
    this.address,
    this.lastTransactionDate,
    this.createdAt,
    this.updatedAt,
  });

  factory Customer.fromJson(Map<String, dynamic> json) {
    return Customer(
      id: json['id'] as String,
      businessId: json['business_id'] as String?,
      name: json['name'] as String,
      balance: (json['balance'] as num?)?.toDouble() ?? 0.0,
      balanceType: json['balance_type'] == 'to_receive'
          ? CustomerBalanceType.toReceive
          : CustomerBalanceType.toPay,
      phone: json['phone'] as String?,
      email: json['email'] as String?,
      address: json['address'] as String?,
      lastTransactionDate: json['last_transaction_date'] != null
          ? DateTime.parse(json['last_transaction_date'] as String)
          : null,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'business_id': businessId,
      'name': name,
      'balance': balance,
      'balance_type': balanceType == CustomerBalanceType.toReceive
          ? 'to_receive'
          : 'to_pay',
      'phone': phone,
      'email': email,
      'address': address,
      'last_transaction_date': lastTransactionDate?.toIso8601String(),
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  Map<String, dynamic> toInsertJson() {
    return {
      'business_id': businessId,
      'name': name,
      'balance': balance,
      'balance_type': balanceType == CustomerBalanceType.toReceive
          ? 'to_receive'
          : 'to_pay',
      'phone': phone,
      'email': email,
      'address': address,
    };
  }

  Map<String, dynamic> toUpdateJson() {
    return {
      'name': name,
      'balance': balance,
      'balance_type': balanceType == CustomerBalanceType.toReceive
          ? 'to_receive'
          : 'to_pay',
      'phone': phone,
      'email': email,
      'address': address,
      'updated_at': DateTime.now().toIso8601String(),
    };
  }

  Customer copyWith({
    String? id,
    String? businessId,
    String? name,
    double? balance,
    CustomerBalanceType? balanceType,
    String? phone,
    String? email,
    String? address,
    DateTime? lastTransactionDate,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Customer(
      id: id ?? this.id,
      businessId: businessId ?? this.businessId,
      name: name ?? this.name,
      balance: balance ?? this.balance,
      balanceType: balanceType ?? this.balanceType,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      address: address ?? this.address,
      lastTransactionDate: lastTransactionDate ?? this.lastTransactionDate,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  bool get toReceive => balanceType == CustomerBalanceType.toReceive;
  bool get toPay => balanceType == CustomerBalanceType.toPay;

  String get initials {
    final parts = name.split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name.substring(0, name.length >= 2 ? 2 : 1).toUpperCase();
  }
}

enum CustomerBalanceType { toReceive, toPay }
