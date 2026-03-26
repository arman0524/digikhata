import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/supabase_config.dart';
import '../../features/transactions/data/models/transaction_model.dart';
import 'supabase_service.dart';
import 'customer_service.dart';

/// Transaction service with real-time support
class TransactionService {
  TransactionService._();

  static final _client = SupabaseService.client;
  static RealtimeChannel? _channel;
  static final _transactionsController =
      StreamController<List<Transaction>>.broadcast();
  static String? _currentBusinessId;

  /// Stream of transactions for real-time updates
  static Stream<List<Transaction>> get transactionsStream =>
      _transactionsController.stream;

  /// Subscribe to real-time transaction updates for a business
  static Future<void> subscribeToTransactions(String businessId) async {
    // Avoid resubscribing to the same business
    if (_currentBusinessId == businessId && _channel != null) {
      debugPrint(
        'TransactionService: Already subscribed to business $businessId',
      );
      return;
    }

    // Unsubscribe from previous channel
    await _channel?.unsubscribe();
    _channel = null;
    _currentBusinessId = businessId;

    debugPrint(
      'TransactionService: Subscribing to realtime for business $businessId',
    );

    try {
      _channel = _client
          .channel('transactions_$businessId')
          .onPostgresChanges(
            event: PostgresChangeEvent.all,
            schema: 'public',
            table: SupabaseConfig.transactionsTable,
            filter: PostgresChangeFilter(
              type: PostgresChangeFilterType.eq,
              column: 'business_id',
              value: businessId,
            ),
            callback: (payload) {
              debugPrint(
                'TransactionService: Realtime event received: ${payload.eventType}',
              );
              // Fetch fresh data on any change
              fetchTransactions(businessId);
            },
          )
          .subscribe((status, error) {
            debugPrint(
              'TransactionService: Realtime subscription status: $status',
            );
            if (error != null) {
              debugPrint('TransactionService: Realtime error: $error');
            }
          });
    } catch (e) {
      debugPrint('TransactionService: Error subscribing to realtime: $e');
    }
  }

  /// Unsubscribe from real-time updates
  static Future<void> unsubscribe() async {
    await _channel?.unsubscribe();
    _channel = null;
    _currentBusinessId = null;
    debugPrint('TransactionService: Unsubscribed from realtime');
  }

  /// Fetch all transactions for a business
  static Future<List<Transaction>> fetchTransactions(String businessId) async {
    debugPrint(
      'TransactionService: Fetching transactions for business $businessId',
    );
    try {
      final response = await _client
          .from(SupabaseConfig.transactionsTable)
          .select()
          .eq('business_id', businessId)
          .order('transaction_date', ascending: false);

      final transactions = (response as List)
          .map((json) => Transaction.fromJson(json))
          .toList();

      debugPrint(
        'TransactionService: Fetched ${transactions.length} transactions',
      );
      _transactionsController.add(transactions);
      return transactions;
    } catch (e) {
      debugPrint('TransactionService: Error fetching transactions: $e');
      rethrow;
    }
  }

  /// Get transactions for a specific customer
  static Future<List<Transaction>> getCustomerTransactions(
    String businessId,
    String customerId,
  ) async {
    final response = await _client
        .from(SupabaseConfig.transactionsTable)
        .select()
        .eq('business_id', businessId)
        .eq('customer_id', customerId)
        .order('transaction_date', ascending: false);

    return (response as List)
        .map((json) => Transaction.fromJson(json))
        .toList();
  }

  /// Add a new transaction
  static Future<Transaction> addTransaction(Transaction transaction) async {
    debugPrint('TransactionService: Adding transaction');
    debugPrint('TransactionService: Business ID: ${transaction.businessId}');
    debugPrint(
      'TransactionService: Insert data: ${transaction.toInsertJson()}',
    );

    try {
      final response = await _client
          .from(SupabaseConfig.transactionsTable)
          .insert(transaction.toInsertJson())
          .select()
          .single();

      debugPrint(
        'TransactionService: Transaction added successfully: $response',
      );

      // Update customer balance
      await CustomerService.updateCustomerBalance(
        transaction.customerId,
        transaction.amount,
        transaction.isReceived,
      );

      final newTransaction = Transaction.fromJson(response);

      // Manually trigger a refresh to ensure local state is updated
      final businessId = transaction.businessId;
      if (businessId != null && businessId.isNotEmpty) {
        await fetchTransactions(businessId);
      }

      return newTransaction;
    } catch (e) {
      debugPrint('TransactionService: Error adding transaction: $e');
      rethrow;
    }
  }

  /// Update a transaction
  static Future<Transaction> updateTransaction(Transaction transaction) async {
    debugPrint('TransactionService: Updating transaction ${transaction.id}');

    try {
      final response = await _client
          .from(SupabaseConfig.transactionsTable)
          .update({
            'amount': transaction.amount,
            'transaction_type': transaction.isReceived ? 'received' : 'given',
            'payment_method': transaction.paymentMethod.name,
            'description': transaction.description,
            'invoice_number': transaction.invoiceNumber,
            'notes': transaction.notes,
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', transaction.id)
          .select()
          .single();

      debugPrint('TransactionService: Transaction updated successfully');
      final updatedTransaction = Transaction.fromJson(response);

      // Manually trigger a refresh
      final businessId = transaction.businessId;
      if (businessId != null && businessId.isNotEmpty) {
        await fetchTransactions(businessId);
      }

      return updatedTransaction;
    } catch (e) {
      debugPrint('TransactionService: Error updating transaction: $e');
      rethrow;
    }
  }

  /// Delete a transaction
  static Future<void> deleteTransaction(
    String transactionId, {
    String? businessId,
  }) async {
    debugPrint('TransactionService: Deleting transaction $transactionId');

    try {
      await _client
          .from(SupabaseConfig.transactionsTable)
          .delete()
          .eq('id', transactionId);

      debugPrint('TransactionService: Transaction deleted successfully');

      // Manually trigger a refresh if businessId is provided
      if (businessId != null && businessId.isNotEmpty) {
        await fetchTransactions(businessId);
      }
    } catch (e) {
      debugPrint('TransactionService: Error deleting transaction: $e');
      rethrow;
    }
  }

  /// Get transactions by date range
  static Future<List<Transaction>> getTransactionsByDateRange(
    String businessId,
    DateTime startDate,
    DateTime endDate,
  ) async {
    final response = await _client
        .from(SupabaseConfig.transactionsTable)
        .select()
        .eq('business_id', businessId)
        .gte('transaction_date', startDate.toIso8601String())
        .lte('transaction_date', endDate.toIso8601String())
        .order('transaction_date', ascending: false);

    return (response as List)
        .map((json) => Transaction.fromJson(json))
        .toList();
  }

  /// Get recent transactions (last N days)
  static Future<List<Transaction>> getRecentTransactions(
    String businessId, {
    int days = 7,
  }) async {
    final cutoffDate = DateTime.now().subtract(Duration(days: days));

    final response = await _client
        .from(SupabaseConfig.transactionsTable)
        .select()
        .eq('business_id', businessId)
        .gte('transaction_date', cutoffDate.toIso8601String())
        .order('transaction_date', ascending: false);

    return (response as List)
        .map((json) => Transaction.fromJson(json))
        .toList();
  }

  /// Get large transactions (>= threshold)
  static Future<List<Transaction>> getLargeTransactions(
    String businessId, {
    double threshold = 5000,
  }) async {
    final response = await _client
        .from(SupabaseConfig.transactionsTable)
        .select()
        .eq('business_id', businessId)
        .gte('amount', threshold)
        .order('amount', ascending: false);

    return (response as List)
        .map((json) => Transaction.fromJson(json))
        .toList();
  }

  /// Search transactions
  static Future<List<Transaction>> searchTransactions(
    String businessId,
    String query,
  ) async {
    final response = await _client
        .from(SupabaseConfig.transactionsTable)
        .select()
        .eq('business_id', businessId)
        .or(
          'customer_name.ilike.%$query%,description.ilike.%$query%,invoice_number.ilike.%$query%',
        )
        .order('transaction_date', ascending: false);

    return (response as List)
        .map((json) => Transaction.fromJson(json))
        .toList();
  }

  /// Get transaction statistics
  static Future<Map<String, dynamic>> getTransactionStats(
    String businessId,
  ) async {
    final transactions = await fetchTransactions(businessId);

    double totalReceived = 0;
    double totalGiven = 0;
    int receivedCount = 0;
    int givenCount = 0;

    for (final transaction in transactions) {
      if (transaction.isReceived) {
        totalReceived += transaction.amount;
        receivedCount++;
      } else {
        totalGiven += transaction.amount;
        givenCount++;
      }
    }

    return {
      'totalTransactions': transactions.length,
      'totalReceived': totalReceived,
      'totalGiven': totalGiven,
      'netBalance': totalReceived - totalGiven,
      'receivedCount': receivedCount,
      'givenCount': givenCount,
    };
  }

  /// Get monthly transaction summary
  static Future<Map<String, dynamic>> getMonthlySummary(
    String businessId,
    int year,
    int month,
  ) async {
    final startDate = DateTime(year, month, 1);
    final endDate = DateTime(year, month + 1, 0, 23, 59, 59);

    final transactions = await getTransactionsByDateRange(
      businessId,
      startDate,
      endDate,
    );

    double received = 0;
    double given = 0;

    for (final t in transactions) {
      if (t.isReceived) {
        received += t.amount;
      } else {
        given += t.amount;
      }
    }

    return {
      'month': month,
      'year': year,
      'received': received,
      'given': given,
      'net': received - given,
      'transactionCount': transactions.length,
    };
  }

  /// Dispose resources
  static void dispose() {
    unsubscribe();
    _transactionsController.close();
  }
}
