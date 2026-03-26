import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/supabase_config.dart';
import '../../features/dashboard/data/models/customer_model.dart';
import 'supabase_service.dart';

/// Customer service with real-time support
class CustomerService {
  CustomerService._();

  static final _client = SupabaseService.client;
  static RealtimeChannel? _channel;
  static final _customersController =
      StreamController<List<Customer>>.broadcast();
  static String? _currentBusinessId;

  /// Stream of customers for real-time updates
  static Stream<List<Customer>> get customersStream =>
      _customersController.stream;

  /// Subscribe to real-time customer updates for a business
  static Future<void> subscribeToCustomers(String businessId) async {
    // Avoid resubscribing to the same business
    if (_currentBusinessId == businessId && _channel != null) {
      debugPrint('CustomerService: Already subscribed to business $businessId');
      return;
    }

    // Unsubscribe from previous channel
    await _channel?.unsubscribe();
    _channel = null;
    _currentBusinessId = businessId;

    debugPrint(
      'CustomerService: Subscribing to realtime for business $businessId',
    );

    try {
      _channel = _client
          .channel('customers_$businessId')
          .onPostgresChanges(
            event: PostgresChangeEvent.all,
            schema: 'public',
            table: SupabaseConfig.customersTable,
            filter: PostgresChangeFilter(
              type: PostgresChangeFilterType.eq,
              column: 'business_id',
              value: businessId,
            ),
            callback: (payload) {
              debugPrint(
                'CustomerService: Realtime event received: ${payload.eventType}',
              );
              debugPrint('CustomerService: Payload: ${payload.newRecord}');
              // Fetch fresh data on any change
              fetchCustomers(businessId);
            },
          )
          .subscribe((status, error) {
            debugPrint(
              'CustomerService: Realtime subscription status: $status',
            );
            if (error != null) {
              debugPrint('CustomerService: Realtime error: $error');
            }
          });
    } catch (e) {
      debugPrint('CustomerService: Error subscribing to realtime: $e');
    }
  }

  /// Unsubscribe from real-time updates
  static Future<void> unsubscribe() async {
    await _channel?.unsubscribe();
    _channel = null;
    _currentBusinessId = null;
    debugPrint('CustomerService: Unsubscribed from realtime');
  }

  /// Fetch all customers for a business
  static Future<List<Customer>> fetchCustomers(String businessId) async {
    debugPrint('CustomerService: Fetching customers for business $businessId');
    try {
      final response = await _client
          .from(SupabaseConfig.customersTable)
          .select()
          .eq('business_id', businessId)
          .order('name');

      final customers = (response as List)
          .map((json) => Customer.fromJson(json))
          .toList();

      debugPrint('CustomerService: Fetched ${customers.length} customers');
      _customersController.add(customers);
      return customers;
    } catch (e) {
      debugPrint('CustomerService: Error fetching customers: $e');
      rethrow;
    }
  }

  /// Get a single customer by ID
  static Future<Customer?> getCustomer(String customerId) async {
    final response = await _client
        .from(SupabaseConfig.customersTable)
        .select()
        .eq('id', customerId)
        .maybeSingle();

    if (response != null) {
      return Customer.fromJson(response);
    }
    return null;
  }

  /// Add a new customer
  static Future<Customer> addCustomer(Customer customer) async {
    debugPrint('CustomerService: Adding customer ${customer.name}');
    debugPrint('CustomerService: Business ID: ${customer.businessId}');
    debugPrint('CustomerService: Insert data: ${customer.toInsertJson()}');

    try {
      final response = await _client
          .from(SupabaseConfig.customersTable)
          .insert(customer.toInsertJson())
          .select()
          .single();

      debugPrint('CustomerService: Customer added successfully: $response');
      final newCustomer = Customer.fromJson(response);

      // Manually trigger a refresh to ensure local state is updated
      // This is a fallback in case realtime doesn't fire
      if (customer.businessId != null) {
        await fetchCustomers(customer.businessId!);
      }

      return newCustomer;
    } catch (e) {
      debugPrint('CustomerService: Error adding customer: $e');
      rethrow;
    }
  }

  /// Update a customer
  static Future<Customer> updateCustomer(Customer customer) async {
    debugPrint('CustomerService: Updating customer ${customer.id}');
    debugPrint('CustomerService: Update data: ${customer.toUpdateJson()}');

    try {
      final response = await _client
          .from(SupabaseConfig.customersTable)
          .update(customer.toUpdateJson())
          .eq('id', customer.id)
          .select()
          .single();

      debugPrint('CustomerService: Customer updated successfully: $response');
      final updatedCustomer = Customer.fromJson(response);

      // Manually trigger a refresh to ensure local state is updated
      if (customer.businessId != null) {
        await fetchCustomers(customer.businessId!);
      }

      return updatedCustomer;
    } catch (e) {
      debugPrint('CustomerService: Error updating customer: $e');
      rethrow;
    }
  }

  /// Delete a customer
  static Future<void> deleteCustomer(String customerId) async {
    debugPrint('CustomerService: Deleting customer $customerId');

    try {
      // Get the customer first to know the business_id for refresh
      final customer = await getCustomer(customerId);

      await _client
          .from(SupabaseConfig.customersTable)
          .delete()
          .eq('id', customerId);

      debugPrint('CustomerService: Customer deleted successfully');

      // Manually trigger a refresh
      if (customer?.businessId != null) {
        await fetchCustomers(customer!.businessId!);
      }
    } catch (e) {
      debugPrint('CustomerService: Error deleting customer: $e');
      rethrow;
    }
  }

  /// Search customers
  static Future<List<Customer>> searchCustomers(
    String businessId,
    String query,
  ) async {
    final response = await _client
        .from(SupabaseConfig.customersTable)
        .select()
        .eq('business_id', businessId)
        .or('name.ilike.%$query%,phone.ilike.%$query%,email.ilike.%$query%')
        .order('name');

    return (response as List).map((json) => Customer.fromJson(json)).toList();
  }

  /// Get customers with high balance (>= threshold)
  static Future<List<Customer>> getHighBalanceCustomers(
    String businessId, {
    double threshold = 10000,
  }) async {
    final response = await _client
        .from(SupabaseConfig.customersTable)
        .select()
        .eq('business_id', businessId)
        .gte('balance', threshold)
        .order('balance', ascending: false);

    return (response as List).map((json) => Customer.fromJson(json)).toList();
  }

  /// Get summary statistics
  static Future<Map<String, dynamic>> getCustomerStats(
    String businessId,
  ) async {
    final customers = await fetchCustomers(businessId);

    double totalToReceive = 0;
    double totalToPay = 0;

    for (final customer in customers) {
      if (customer.toReceive) {
        totalToReceive += customer.balance;
      } else {
        totalToPay += customer.balance;
      }
    }

    return {
      'totalCustomers': customers.length,
      'totalToReceive': totalToReceive,
      'totalToPay': totalToPay,
      'netBalance': totalToReceive - totalToPay,
    };
  }

  /// Update customer balance after a transaction
  static Future<void> updateCustomerBalance(
    String customerId,
    double amount,
    bool isReceived,
  ) async {
    final customer = await getCustomer(customerId);
    if (customer == null) return;

    double newBalance = customer.balance;

    if (customer.toReceive) {
      // Customer owes us money
      if (isReceived) {
        newBalance -= amount; // They paid us
      } else {
        newBalance += amount; // We gave them more credit
      }
    } else {
      // We owe customer money
      if (isReceived) {
        newBalance +=
            amount; // We received more from them (shouldn't happen often)
      } else {
        newBalance -= amount; // We paid them
      }
    }

    // Determine new balance type
    CustomerBalanceType newType = customer.balanceType;
    if (newBalance < 0) {
      newBalance = newBalance.abs();
      newType = customer.toReceive
          ? CustomerBalanceType.toPay
          : CustomerBalanceType.toReceive;
    }

    await _client
        .from(SupabaseConfig.customersTable)
        .update({
          'balance': newBalance,
          'balance_type': newType == CustomerBalanceType.toReceive
              ? 'to_receive'
              : 'to_pay',
          'last_transaction_date': DateTime.now().toIso8601String(),
          'updated_at': DateTime.now().toIso8601String(),
        })
        .eq('id', customerId);
  }

  /// Dispose resources
  static void dispose() {
    unsubscribe();
    _customersController.close();
  }
}
