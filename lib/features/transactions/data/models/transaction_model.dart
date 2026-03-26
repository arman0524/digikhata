enum TransactionType { received, given }

enum PaymentMethod { cash, upi, bankTransfer, cheque, card, other }

class Transaction {
  final String id;
  final String? businessId;
  final String customerId;
  final String customerName;
  final double amount;
  final TransactionType type;
  final PaymentMethod paymentMethod;
  final String? description;
  final DateTime dateTime;
  final String? invoiceNumber;
  final String? notes;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Transaction({
    required this.id,
    this.businessId,
    required this.customerId,
    required this.customerName,
    required this.amount,
    required this.type,
    required this.paymentMethod,
    this.description,
    required this.dateTime,
    this.invoiceNumber,
    this.notes,
    this.createdAt,
    this.updatedAt,
  });

  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      id: json['id'] as String,
      businessId: json['business_id'] as String?,
      customerId: json['customer_id'] as String,
      customerName: json['customer_name'] as String? ?? 'Unknown',
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      type: json['transaction_type'] == 'received'
          ? TransactionType.received
          : TransactionType.given,
      paymentMethod: _parsePaymentMethod(json['payment_method'] as String?),
      description: json['description'] as String?,
      dateTime: json['transaction_date'] != null
          ? DateTime.parse(json['transaction_date'] as String)
          : DateTime.now(),
      invoiceNumber: json['invoice_number'] as String?,
      notes: json['notes'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : null,
    );
  }

  static PaymentMethod _parsePaymentMethod(String? method) {
    switch (method) {
      case 'cash':
        return PaymentMethod.cash;
      case 'upi':
        return PaymentMethod.upi;
      case 'bank_transfer':
        return PaymentMethod.bankTransfer;
      case 'cheque':
        return PaymentMethod.cheque;
      case 'card':
        return PaymentMethod.card;
      default:
        return PaymentMethod.other;
    }
  }

  String _paymentMethodToString() {
    switch (paymentMethod) {
      case PaymentMethod.cash:
        return 'cash';
      case PaymentMethod.upi:
        return 'upi';
      case PaymentMethod.bankTransfer:
        return 'bank_transfer';
      case PaymentMethod.cheque:
        return 'cheque';
      case PaymentMethod.card:
        return 'card';
      case PaymentMethod.other:
        return 'other';
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'business_id': businessId,
      'customer_id': customerId,
      'customer_name': customerName,
      'amount': amount,
      'transaction_type': isReceived ? 'received' : 'given',
      'payment_method': _paymentMethodToString(),
      'description': description,
      'transaction_date': dateTime.toIso8601String(),
      'invoice_number': invoiceNumber,
      'notes': notes,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  Map<String, dynamic> toInsertJson() {
    return {
      'business_id': businessId,
      'customer_id': customerId,
      'customer_name': customerName,
      'amount': amount,
      'transaction_type': isReceived ? 'received' : 'given',
      'payment_method': _paymentMethodToString(),
      'description': description,
      'transaction_date': dateTime.toIso8601String(),
      'invoice_number': invoiceNumber,
      'notes': notes,
    };
  }

  Transaction copyWith({
    String? id,
    String? businessId,
    String? customerId,
    String? customerName,
    double? amount,
    TransactionType? type,
    PaymentMethod? paymentMethod,
    String? description,
    DateTime? dateTime,
    String? invoiceNumber,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Transaction(
      id: id ?? this.id,
      businessId: businessId ?? this.businessId,
      customerId: customerId ?? this.customerId,
      customerName: customerName ?? this.customerName,
      amount: amount ?? this.amount,
      type: type ?? this.type,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      description: description ?? this.description,
      dateTime: dateTime ?? this.dateTime,
      invoiceNumber: invoiceNumber ?? this.invoiceNumber,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  bool get isReceived => type == TransactionType.received;
  bool get isGiven => type == TransactionType.given;

  String get paymentMethodLabel {
    switch (paymentMethod) {
      case PaymentMethod.cash:
        return 'Cash';
      case PaymentMethod.upi:
        return 'UPI';
      case PaymentMethod.bankTransfer:
        return 'Bank Transfer';
      case PaymentMethod.cheque:
        return 'Cheque';
      case PaymentMethod.card:
        return 'Card';
      case PaymentMethod.other:
        return 'Other';
    }
  }

  String get formattedDate {
    final day = dateTime.day.toString().padLeft(2, '0');
    final month = dateTime.month.toString().padLeft(2, '0');
    final year = dateTime.year;
    return '$year-$month-$day';
  }

  String get formattedTime {
    final hour = dateTime.hour;
    final minute = dateTime.minute.toString().padLeft(2, '0');
    final period = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
    return '$displayHour:$minute $period';
  }
}
