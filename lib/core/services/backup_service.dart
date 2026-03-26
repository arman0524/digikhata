import 'dart:convert';

import '../config/supabase_config.dart';
import '../../features/dashboard/data/models/customer_model.dart';
import '../../features/transactions/data/models/transaction_model.dart';
import '../models/business_model.dart';
import 'supabase_service.dart';

class BackupRestoreResult {
  final int restoredCustomers;
  final int restoredTransactions;
  final int skippedTransactions;

  const BackupRestoreResult({
    required this.restoredCustomers,
    required this.restoredTransactions,
    required this.skippedTransactions,
  });
}

class BackupService {
  BackupService._();

  static const int schemaVersion = 1;
  static final _client = SupabaseService.client;

  static String createBackupJson({
    required Business business,
    required List<Customer> customers,
    required List<Transaction> transactions,
  }) {
    final payload = <String, dynamic>{
      'schema_version': schemaVersion,
      'exported_at': DateTime.now().toUtc().toIso8601String(),
      'business': business.toJson(),
      'customers': customers.map((customer) => customer.toJson()).toList(),
      'transactions': transactions
          .map((transaction) => transaction.toJson())
          .toList(),
    };

    return const JsonEncoder.withIndent('  ').convert(payload);
  }

  static Future<BackupRestoreResult> restoreBackupJson({
    required String backupJson,
    required String businessId,
  }) async {
    final decoded = jsonDecode(backupJson);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Invalid backup format');
    }

    final rawCustomers = decoded['customers'];
    final rawTransactions = decoded['transactions'];

    if (rawCustomers is! List || rawTransactions is! List) {
      throw const FormatException('Backup is missing customers/transactions');
    }

    final customers = <Map<String, dynamic>>[];
    for (final item in rawCustomers) {
      if (item is! Map<String, dynamic>) continue;
      final mapped = _toCustomerInsertRow(item, businessId);
      if (mapped != null) {
        customers.add(mapped);
      }
    }

    final customerIds = customers
        .map((customer) => customer['id'] as String)
        .toSet();

    final transactions = <Map<String, dynamic>>[];
    var skippedTransactions = 0;

    for (final item in rawTransactions) {
      if (item is! Map<String, dynamic>) continue;
      final mapped = _toTransactionInsertRow(item, businessId);
      if (mapped == null) {
        skippedTransactions++;
        continue;
      }
      final customerId = mapped['customer_id'] as String;
      if (!customerIds.contains(customerId)) {
        skippedTransactions++;
        continue;
      }
      transactions.add(mapped);
    }

    await _client
        .from(SupabaseConfig.transactionsTable)
        .delete()
        .eq('business_id', businessId);

    await _client
        .from(SupabaseConfig.customersTable)
        .delete()
        .eq('business_id', businessId);

    if (customers.isNotEmpty) {
      await _upsertInChunks(
        SupabaseConfig.customersTable,
        customers,
        onConflict: 'id',
      );
    }

    if (transactions.isNotEmpty) {
      await _upsertInChunks(
        SupabaseConfig.transactionsTable,
        transactions,
        onConflict: 'id',
      );
    }

    return BackupRestoreResult(
      restoredCustomers: customers.length,
      restoredTransactions: transactions.length,
      skippedTransactions: skippedTransactions,
    );
  }

  static Map<String, dynamic>? _toCustomerInsertRow(
    Map<String, dynamic> source,
    String businessId,
  ) {
    final id = source['id']?.toString();
    final name = source['name']?.toString();

    if (id == null || id.isEmpty || name == null || name.trim().isEmpty) {
      return null;
    }

    final balance = _toDouble(source['balance']);
    final balanceType = source['balance_type']?.toString() == 'to_pay'
        ? 'to_pay'
        : 'to_receive';

    return {
      'id': id,
      'business_id': businessId,
      'name': name.trim(),
      'balance': balance,
      'balance_type': balanceType,
      'phone': source['phone']?.toString(),
      'email': source['email']?.toString(),
      'address': source['address']?.toString(),
      'last_transaction_date': _toIsoString(source['last_transaction_date']),
    };
  }

  static Map<String, dynamic>? _toTransactionInsertRow(
    Map<String, dynamic> source,
    String businessId,
  ) {
    final id = source['id']?.toString();
    final customerId = source['customer_id']?.toString();
    final customerName = source['customer_name']?.toString();

    if (id == null || id.isEmpty) {
      return null;
    }
    if (customerId == null || customerId.isEmpty) {
      return null;
    }
    if (customerName == null || customerName.trim().isEmpty) {
      return null;
    }

    final transactionDate = _toIsoString(source['transaction_date']);
    if (transactionDate == null) {
      return null;
    }

    final transactionType = source['transaction_type']?.toString() == 'given'
        ? 'given'
        : 'received';

    final paymentMethod = _normalizePaymentMethod(
      source['payment_method']?.toString(),
    );

    return {
      'id': id,
      'business_id': businessId,
      'customer_id': customerId,
      'customer_name': customerName.trim(),
      'amount': _toDouble(source['amount']),
      'transaction_type': transactionType,
      'payment_method': paymentMethod,
      'description': source['description']?.toString(),
      'transaction_date': transactionDate,
      'invoice_number': source['invoice_number']?.toString(),
      'notes': source['notes']?.toString(),
    };
  }

  static Future<void> _upsertInChunks(
    String table,
    List<Map<String, dynamic>> rows, {
    required String onConflict,
  }) async {
    const chunkSize = 150;

    for (var i = 0; i < rows.length; i += chunkSize) {
      final end = (i + chunkSize > rows.length) ? rows.length : i + chunkSize;
      final chunk = rows.sublist(i, end);
      await _client.from(table).upsert(chunk, onConflict: onConflict);
    }
  }

  static double _toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  static String? _toIsoString(dynamic value) {
    if (value == null) return null;
    if (value is String) {
      final parsed = DateTime.tryParse(value);
      return parsed?.toIso8601String();
    }
    return null;
  }

  static String _normalizePaymentMethod(String? method) {
    switch (method) {
      case 'cash':
      case 'upi':
      case 'bank_transfer':
      case 'cheque':
      case 'card':
      case 'other':
        return method!;
      default:
        return 'other';
    }
  }
}
