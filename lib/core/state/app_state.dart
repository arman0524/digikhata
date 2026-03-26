import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/business_model.dart';
import '../../features/dashboard/data/models/customer_model.dart';
import '../../features/transactions/data/models/transaction_model.dart';
import '../services/auth_service.dart';
import '../services/customer_service.dart';
import '../services/transaction_service.dart';
import '../services/supabase_service.dart';

/// Global state manager for the app
class AppState extends ChangeNotifier {
  static final AppState _instance = AppState._internal();
  factory AppState() => _instance;
  AppState._internal();

  Business? _currentBusiness;
  Uint8List? _businessProfilePhotoBytes;
  List<Customer> _customers = [];
  List<Transaction> _transactions = [];
  bool _isLoading = false;
  String? _error;

  // Subscriptions
  StreamSubscription? _customerSubscription;
  StreamSubscription? _transactionSubscription;

  // Getters
  Business? get currentBusiness => _currentBusiness;
  List<Customer> get customers => _customers;
  List<Transaction> get transactions => _transactions;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => SupabaseService.isAuthenticated;
  String get businessId => _currentBusiness?.id ?? '';
  Uint8List? get businessProfilePhotoBytes => _businessProfilePhotoBytes;
  String get businessNameForDisplay {
    final value = _currentBusiness?.name.trim() ?? '';
    return value.isEmpty ? 'My Business' : value;
  }

  String get ownerNameForDisplay {
    final value = _currentBusiness?.ownerName.trim() ?? '';
    return value.isEmpty ? 'Owner' : value;
  }

  String get ownerInitialsForDisplay {
    final parts = ownerNameForDisplay
        .split(' ')
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    final owner = ownerNameForDisplay;
    return owner.substring(0, owner.length >= 2 ? 2 : 1).toUpperCase();
  }

  // Computed properties
  double get totalToReceive =>
      _customers.where((c) => c.toReceive).fold(0, (sum, c) => sum + c.balance);

  double get totalToPay =>
      _customers.where((c) => c.toPay).fold(0, (sum, c) => sum + c.balance);

  double get netBalance => totalToReceive - totalToPay;

  int get customerCount => _customers.length;

  double get totalReceived => _transactions
      .where((t) => t.isReceived)
      .fold(0, (sum, t) => sum + t.amount);

  double get totalGiven =>
      _transactions.where((t) => t.isGiven).fold(0, (sum, t) => sum + t.amount);

  List<Customer> get topCustomers {
    final sorted = List<Customer>.from(_customers);
    sorted.sort((a, b) => b.balance.compareTo(a.balance));
    return sorted.take(5).toList();
  }

  List<Transaction> get recentTransactions {
    final sorted = List<Transaction>.from(_transactions);
    sorted.sort((a, b) => b.dateTime.compareTo(a.dateTime));
    return sorted.take(10).toList();
  }

  /// Initialize the app state after login
  Future<void> initialize() async {
    debugPrint('AppState: Initializing...');
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Fetch current business (will auto-create if needed)
      debugPrint('AppState: Fetching current business...');
      _currentBusiness = await AuthService.getCurrentBusiness();
      debugPrint(
        'AppState: Business fetched: ${_currentBusiness?.id ?? "NULL"}',
      );
      debugPrint(
        'AppState: Business name: ${_currentBusiness?.name ?? "NULL"}',
      );

      if (_currentBusiness != null) {
        debugPrint('AppState: Business found, subscribing to updates...');
        await _loadBusinessProfilePhoto(_currentBusiness!.id);
        // Subscribe to real-time updates
        await _subscribeToUpdates();

        // Fetch initial data
        await Future.wait([_fetchCustomers(), _fetchTransactions()]);
        debugPrint(
          'AppState: Initial data fetched. Customers: ${_customers.length}, Transactions: ${_transactions.length}',
        );
      } else {
        debugPrint(
          'AppState: WARNING - No business found/created for current user!',
        );
        _error =
            'Failed to load business. Please check your connection and try again.';
      }
    } catch (e) {
      debugPrint('AppState: ERROR during initialization: $e');
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _subscribeToUpdates() async {
    if (_currentBusiness == null) return;

    // Subscribe to customers
    await CustomerService.subscribeToCustomers(_currentBusiness!.id);
    _customerSubscription = CustomerService.customersStream.listen((customers) {
      _customers = customers;
      notifyListeners();
    });

    // Subscribe to transactions
    await TransactionService.subscribeToTransactions(_currentBusiness!.id);
    _transactionSubscription = TransactionService.transactionsStream.listen((
      transactions,
    ) {
      _transactions = transactions;
      notifyListeners();
    });
  }

  Future<void> _fetchCustomers() async {
    if (_currentBusiness == null) return;
    _customers = await CustomerService.fetchCustomers(_currentBusiness!.id);
    notifyListeners();
  }

  Future<void> _fetchTransactions() async {
    if (_currentBusiness == null) return;
    _transactions = await TransactionService.fetchTransactions(
      _currentBusiness!.id,
    );
    notifyListeners();
  }

  /// Refresh all data
  Future<void> refresh() async {
    if (_currentBusiness == null) return;

    _isLoading = true;
    notifyListeners();

    try {
      await Future.wait([_fetchCustomers(), _fetchTransactions()]);
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _loadBusinessProfilePhoto(String businessId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = prefs.getString('business_profile_photo_$businessId');
      if (encoded == null || encoded.isEmpty) {
        _businessProfilePhotoBytes = null;
        return;
      }
      _businessProfilePhotoBytes = base64Decode(encoded);
    } catch (_) {
      _businessProfilePhotoBytes = null;
    }
  }

  Future<void> saveBusinessProfilePhoto(Uint8List bytes) async {
    if (_currentBusiness == null) return;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      'business_profile_photo_${_currentBusiness!.id}',
      base64Encode(bytes),
    );
    _businessProfilePhotoBytes = bytes;
    notifyListeners();
  }

  Future<void> removeBusinessProfilePhoto() async {
    if (_currentBusiness == null) return;

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('business_profile_photo_${_currentBusiness!.id}');
    _businessProfilePhotoBytes = null;
    notifyListeners();
  }

  /// Update current business profile
  Future<Business?> updateBusinessProfile(Business business) async {
    try {
      final updatedBusiness = await AuthService.updateBusiness(business);
      _currentBusiness = updatedBusiness;
      notifyListeners();
      return updatedBusiness;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return null;
    }
  }

  /// Add a new customer
  Future<Customer?> addCustomer(Customer customer) async {
    try {
      final newCustomer = await CustomerService.addCustomer(customer);
      return newCustomer;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return null;
    }
  }

  /// Update a customer
  Future<Customer?> updateCustomer(Customer customer) async {
    try {
      final updatedCustomer = await CustomerService.updateCustomer(customer);
      return updatedCustomer;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return null;
    }
  }

  /// Delete a customer
  Future<bool> deleteCustomer(String customerId) async {
    try {
      await CustomerService.deleteCustomer(customerId);
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Add a new transaction
  Future<Transaction?> addTransaction(Transaction transaction) async {
    try {
      final newTransaction = await TransactionService.addTransaction(
        transaction,
      );
      return newTransaction;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return null;
    }
  }

  /// Delete a transaction
  Future<bool> deleteTransaction(String transactionId) async {
    try {
      await TransactionService.deleteTransaction(transactionId);
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Search customers
  Future<List<Customer>> searchCustomers(String query) async {
    if (_currentBusiness == null) return [];
    return await CustomerService.searchCustomers(_currentBusiness!.id, query);
  }

  /// Search transactions
  Future<List<Transaction>> searchTransactions(String query) async {
    if (_currentBusiness == null) return [];
    return await TransactionService.searchTransactions(
      _currentBusiness!.id,
      query,
    );
  }

  /// Get transactions by date range
  Future<List<Transaction>> getTransactionsByDateRange(
    DateTime startDate,
    DateTime endDate,
  ) async {
    if (_currentBusiness == null) return [];
    return await TransactionService.getTransactionsByDateRange(
      _currentBusiness!.id,
      startDate,
      endDate,
    );
  }

  /// Logout and clear state
  Future<void> logout() async {
    await AuthService.signOut();
    _clear();
  }

  void _clear() {
    _customerSubscription?.cancel();
    _transactionSubscription?.cancel();
    CustomerService.unsubscribe();
    TransactionService.unsubscribe();

    _currentBusiness = null;
    _businessProfilePhotoBytes = null;
    _customers = [];
    _transactions = [];
    _error = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _customerSubscription?.cancel();
    _transactionSubscription?.cancel();
    super.dispose();
  }
}

/// Global app state instance
final appState = AppState();
