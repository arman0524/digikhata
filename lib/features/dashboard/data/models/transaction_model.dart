class Transaction {
  final String id;
  final String customerName;
  final double amount;
  final TransactionType type;
  final DateTime dateTime;
  final String? description;

  Transaction({
    required this.id,
    required this.customerName,
    required this.amount,
    required this.type,
    required this.dateTime,
    this.description,
  });

  bool get isReceived => type == TransactionType.received;
  bool get isGiven => type == TransactionType.given;
}

enum TransactionType { received, given }
