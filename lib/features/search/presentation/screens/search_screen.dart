import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/utils/theme_helper.dart';
import '../../../../core/state/app_state.dart';
import '../../../../shared/widgets/app_drawer.dart';
import '../../../../shared/widgets/business_avatar.dart';
import '../../../../core/utils/page_transitions.dart';
import '../../../auth/presentation/screens/login_screen.dart';
import '../../../dashboard/presentation/screens/dashboard_screen.dart';
import '../../../customers/presentation/screens/customers_screen.dart';
import '../../../transactions/presentation/screens/transactions_screen.dart';
import '../../../reports/presentation/screens/reports_screen.dart';
import '../../../business/presentation/screens/business_profile_screen.dart';
import '../../../dashboard/data/models/customer_model.dart';
import '../../../transactions/data/models/transaction_model.dart';

enum SearchResultTab { all, customers, transactions }

enum RecordFilter { all, customers, transactions }

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final TextEditingController _searchController = TextEditingController();
  NavItem _selectedNavItem = NavItem.search;
  SearchResultTab _selectedTab = SearchResultTab.all;
  RecordFilter _recordFilter = RecordFilter.all;
  String _searchQuery = '';

  // Date range filter
  DateTimeRange? _dateRange;

  // Amount range filter
  double? _minAmount;
  double? _maxAmount;

  // Quick filter states
  bool _recentTransactions = false;
  bool _highBalanceCustomers = false;
  bool _thisMonth = false;
  bool _largePayments = false;

  // Real-time data from AppState
  List<Customer> get _customers => appState.customers;
  List<Transaction> get _transactions => appState.transactions;

  @override
  void initState() {
    super.initState();
    appState.addListener(_onStateChanged);
  }

  void _onStateChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  String _getBusinessInitials() {
    return appState.ownerInitialsForDisplay;
  }

  void _openBusinessProfile() {
    Navigator.push(
      context,
      PageTransitions.slideFromRight(const BusinessProfileScreen()),
    );
  }

  List<Customer> get _filteredCustomers {
    List<Customer> results = _customers;

    // Apply search query
    if (_searchQuery.isNotEmpty) {
      final query = _searchQuery.toLowerCase();
      results = results.where((customer) {
        return customer.name.toLowerCase().contains(query) ||
            (customer.phone?.toLowerCase().contains(query) ?? false) ||
            (customer.email?.toLowerCase().contains(query) ?? false);
      }).toList();
    }

    // Apply high balance filter
    if (_highBalanceCustomers) {
      results = results.where((c) => c.balance >= 10000).toList();
    }

    // Apply amount range filter
    if (_minAmount != null || _maxAmount != null) {
      results = results.where((c) {
        if (_minAmount != null && c.balance < _minAmount!) return false;
        if (_maxAmount != null && c.balance > _maxAmount!) return false;
        return true;
      }).toList();
    }

    return results;
  }

  List<Transaction> get _filteredTransactions {
    List<Transaction> results = _transactions;

    // Apply search query
    if (_searchQuery.isNotEmpty) {
      final query = _searchQuery.toLowerCase();
      results = results.where((transaction) {
        return transaction.customerName.toLowerCase().contains(query) ||
            (transaction.description?.toLowerCase().contains(query) ?? false) ||
            transaction.amount.toString().contains(query);
      }).toList();
    }

    // Apply recent transactions filter (last 7 days)
    if (_recentTransactions) {
      final cutoff = DateTime.now().subtract(const Duration(days: 7));
      results = results.where((t) => t.dateTime.isAfter(cutoff)).toList();
    }

    // Apply this month filter
    if (_thisMonth) {
      final now = DateTime.now();
      results = results
          .where(
            (t) => t.dateTime.month == now.month && t.dateTime.year == now.year,
          )
          .toList();
    }

    // Apply large payments filter (>= 5000)
    if (_largePayments) {
      results = results.where((t) => t.amount >= 5000).toList();
    }

    // Apply date range filter
    if (_dateRange != null) {
      results = results
          .where(
            (t) =>
                t.dateTime.isAfter(_dateRange!.start) &&
                t.dateTime.isBefore(
                  _dateRange!.end.add(const Duration(days: 1)),
                ),
          )
          .toList();
    }

    // Apply amount range filter
    if (_minAmount != null || _maxAmount != null) {
      results = results.where((t) {
        if (_minAmount != null && t.amount < _minAmount!) return false;
        if (_maxAmount != null && t.amount > _maxAmount!) return false;
        return true;
      }).toList();
    }

    return results;
  }

  int get _customerCount => _filteredCustomers.length;
  int get _transactionCount => _filteredTransactions.length;

  void _onNavItemSelected(NavItem item) {
    setState(() {
      _selectedNavItem = item;
    });
    Navigator.pop(context);

    switch (item) {
      case NavItem.dashboard:
        Navigator.pushReplacement(
          context,
          PageTransitions.fadeIn(const DashboardScreen()),
        );
        break;
      case NavItem.customers:
        Navigator.pushReplacement(
          context,
          PageTransitions.fadeIn(const CustomersScreen()),
        );
        break;
      case NavItem.transactions:
        Navigator.pushReplacement(
          context,
          PageTransitions.fadeIn(const TransactionsScreen()),
        );
        break;
      case NavItem.search:
        // Already on search screen
        break;
      case NavItem.reports:
        Navigator.pushReplacement(
          context,
          PageTransitions.fadeIn(const ReportsScreen()),
        );
        break;
      default:
        // TODO: Handle other navigation items
        break;
    }
  }

  void _onLogout() async {
    await appState.logout();
    if (mounted) {
      Navigator.pushAndRemoveUntil(
        context,
        PageTransitions.fadeIn(const LoginScreen()),
        (route) => false,
      );
    }
  }

  @override
  void dispose() {
    appState.removeListener(_onStateChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onQuickFilterTap(String filter) {
    setState(() {
      switch (filter) {
        case 'recent':
          _recentTransactions = !_recentTransactions;
          break;
        case 'highBalance':
          _highBalanceCustomers = !_highBalanceCustomers;
          break;
        case 'thisMonth':
          _thisMonth = !_thisMonth;
          break;
        case 'largePayments':
          _largePayments = !_largePayments;
          break;
      }
    });
  }

  Future<void> _showDateRangePicker() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange: _dateRange,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primaryPurple,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _dateRange = picked;
      });
    }
  }

  void _showAmountRangeDialog() {
    final minController = TextEditingController(
      text: _minAmount?.toString() ?? '',
    );
    final maxController = TextEditingController(
      text: _maxAmount?.toString() ?? '',
    );

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Amount Range'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: minController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Minimum Amount',
                prefixText: '\u20B9 ',
              ),
            ),
            const SizedBox(height: AppDimensions.paddingM),
            TextField(
              controller: maxController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Maximum Amount',
                prefixText: '\u20B9 ',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              setState(() {
                _minAmount = null;
                _maxAmount = null;
              });
              Navigator.pop(context);
            },
            child: const Text('Clear'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _minAmount = double.tryParse(minController.text);
                _maxAmount = double.tryParse(maxController.text);
              });
              Navigator.pop(context);
            },
            child: const Text('Apply'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 800;

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: ThemeHelper.getBackgroundColor(context),
      drawer: isDesktop
          ? null
          : AppDrawer(
              selectedItem: _selectedNavItem,
              onItemSelected: _onNavItemSelected,
              onLogout: _onLogout,
            ),
      body: Row(
        children: [
          if (isDesktop)
            AppDrawer(
              selectedItem: _selectedNavItem,
              onItemSelected: _onNavItemSelected,
              onLogout: _onLogout,
            ),
          Expanded(
            child: Column(
              children: [
                _buildTopBar(isDesktop),
                Expanded(child: _buildContent()),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopBar(bool isDesktop) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? AppDimensions.paddingL : AppDimensions.paddingM,
        vertical: AppDimensions.paddingM,
      ),
      decoration: BoxDecoration(
        color: ThemeHelper.getBackgroundColor(context),
        border: Border(bottom: BorderSide(color: ThemeHelper.getBorderColor(context))),
      ),
      child: SafeArea(
        bottom: false,
        child: Row(
          children: [
            if (!isDesktop)
              IconButton(
                icon: const Icon(Icons.menu),
                onPressed: () => _scaffoldKey.currentState?.openDrawer(),
              ),
            const Text(
              'Search',
              style: TextStyle(
                fontSize: AppDimensions.fontXL,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const Spacer(),
            _buildBusinessInfo(),
          ],
        ),
      ),
    );
  }

  Widget _buildBusinessInfo() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              appState.businessNameForDisplay,
              style: const TextStyle(
                fontSize: AppDimensions.fontS,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            Text(
              'Owner: ${appState.ownerNameForDisplay}',
              style: TextStyle(
                fontSize: AppDimensions.fontXS,
                color: AppColors.textSecondary.withValues(alpha: 0.8),
              ),
            ),
          ],
        ),
        const SizedBox(width: AppDimensions.paddingM),
        BusinessAvatar(
          photoBytes: appState.businessProfilePhotoBytes,
          fallbackText: _getBusinessInitials(),
          size: 40,
          fontSize: AppDimensions.fontS,
          onTap: _openBusinessProfile,
        ),
      ],
    );
  }

  Widget _buildContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppDimensions.paddingL),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1000),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSearchBar(),
              const SizedBox(height: AppDimensions.paddingM),
              _buildFilterRow(),
              const SizedBox(height: AppDimensions.paddingM),
              _buildQuickFilters(),
              const SizedBox(height: AppDimensions.paddingL),
              _buildSearchResults(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      decoration: BoxDecoration(
        color: ThemeHelper.getCardBackgroundColor(context),
        borderRadius: BorderRadius.circular(AppDimensions.radiusM),
        border: Border.all(color: ThemeHelper.getBorderColor(context)),
      ),
      child: TextField(
        controller: _searchController,
        onChanged: (value) {
          setState(() {
            _searchQuery = value;
          });
        },
        decoration: InputDecoration(
          hintText: 'Search customers, transactions, dates, amounts...',
          hintStyle: TextStyle(
            color: AppColors.textHint,
            fontSize: AppDimensions.fontS,
          ),
          prefixIcon: const Icon(Icons.search, color: AppColors.textHint),
          suffixIcon: _searchQuery.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear, color: AppColors.textHint),
                  onPressed: () {
                    setState(() {
                      _searchController.clear();
                      _searchQuery = '';
                    });
                  },
                )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.paddingM,
            vertical: AppDimensions.paddingM,
          ),
        ),
      ),
    );
  }

  Widget _buildFilterRow() {
    return Wrap(
      spacing: AppDimensions.paddingM,
      runSpacing: AppDimensions.paddingS,
      children: [
        _buildDropdownFilter(
          label: _recordFilter == RecordFilter.all
              ? 'All Records'
              : _recordFilter == RecordFilter.customers
              ? 'Customers Only'
              : 'Transactions Only',
          onTap: () => _showRecordFilterMenu(),
        ),
        _buildDropdownFilter(
          label: _dateRange != null
              ? '${_formatDateShort(_dateRange!.start)} - ${_formatDateShort(_dateRange!.end)}'
              : 'Date Range',
          onTap: _showDateRangePicker,
          isActive: _dateRange != null,
        ),
        _buildDropdownFilter(
          label: _minAmount != null || _maxAmount != null
              ? '\u20B9${_minAmount?.toStringAsFixed(0) ?? '0'} - \u20B9${_maxAmount?.toStringAsFixed(0) ?? '\u221E'}'
              : 'Amount Range',
          onTap: _showAmountRangeDialog,
          isActive: _minAmount != null || _maxAmount != null,
        ),
      ],
    );
  }

  void _showRecordFilterMenu() {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(AppDimensions.paddingM),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.all_inclusive),
              title: const Text('All Records'),
              trailing: _recordFilter == RecordFilter.all
                  ? const Icon(Icons.check, color: AppColors.primaryPurple)
                  : null,
              onTap: () {
                setState(() => _recordFilter = RecordFilter.all);
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.people_outline),
              title: const Text('Customers Only'),
              trailing: _recordFilter == RecordFilter.customers
                  ? const Icon(Icons.check, color: AppColors.primaryPurple)
                  : null,
              onTap: () {
                setState(() => _recordFilter = RecordFilter.customers);
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.receipt_long_outlined),
              title: const Text('Transactions Only'),
              trailing: _recordFilter == RecordFilter.transactions
                  ? const Icon(Icons.check, color: AppColors.primaryPurple)
                  : null,
              onTap: () {
                setState(() => _recordFilter = RecordFilter.transactions);
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDropdownFilter({
    required String label,
    required VoidCallback onTap,
    bool isActive = false,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppDimensions.radiusM),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.paddingM,
          vertical: AppDimensions.paddingS,
        ),
        decoration: BoxDecoration(
          color: isActive
              ? AppColors.primaryPurple.withValues(alpha: 0.1)
              : ThemeHelper.getCardBackgroundColor(context),
          borderRadius: BorderRadius.circular(AppDimensions.radiusM),
          border: Border.all(
            color: isActive ? AppColors.primaryPurple : ThemeHelper.getBorderColor(context),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: AppDimensions.fontS,
                color: isActive
                    ? AppColors.primaryPurple
                    : AppColors.textSecondary,
              ),
            ),
            const SizedBox(width: AppDimensions.paddingXS),
            Icon(
              Icons.keyboard_arrow_down,
              size: 18,
              color: isActive
                  ? AppColors.primaryPurple
                  : AppColors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickFilters() {
    return Wrap(
      spacing: AppDimensions.paddingS,
      runSpacing: AppDimensions.paddingS,
      children: [
        _buildQuickFilterChip(
          icon: Icons.filter_list,
          label: 'Recent Transactions',
          isSelected: _recentTransactions,
          onTap: () => _onQuickFilterTap('recent'),
        ),
        _buildQuickFilterChip(
          icon: Icons.people_outline,
          label: 'High Balance Customers',
          isSelected: _highBalanceCustomers,
          onTap: () => _onQuickFilterTap('highBalance'),
        ),
        _buildQuickFilterChip(
          icon: Icons.calendar_today,
          label: 'This Month',
          isSelected: _thisMonth,
          onTap: () => _onQuickFilterTap('thisMonth'),
        ),
        _buildQuickFilterChip(
          icon: Icons.attach_money,
          label: 'Large Payments',
          isSelected: _largePayments,
          onTap: () => _onQuickFilterTap('largePayments'),
        ),
      ],
    );
  }

  Widget _buildQuickFilterChip({
    required IconData icon,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppDimensions.radiusXL),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.paddingM,
          vertical: AppDimensions.paddingS,
        ),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryPurple : ThemeHelper.getCardBackgroundColor(context),
          borderRadius: BorderRadius.circular(AppDimensions.radiusXL),
          border: Border.all(
            color: isSelected ? AppColors.primaryPurple : ThemeHelper.getBorderColor(context),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 16,
              color: isSelected ? AppColors.white : AppColors.textSecondary,
            ),
            const SizedBox(width: AppDimensions.paddingXS),
            Text(
              label,
              style: TextStyle(
                fontSize: AppDimensions.fontXS,
                fontWeight: FontWeight.w500,
                color: isSelected ? AppColors.white : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchResults() {
    return Container(
      decoration: BoxDecoration(
        color: ThemeHelper.getCardBackgroundColor(context),
        borderRadius: BorderRadius.circular(AppDimensions.radiusL),
        border: Border.all(color: ThemeHelper.getBorderColor(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(AppDimensions.paddingM),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Search Results',
                  style: TextStyle(
                    fontSize: AppDimensions.fontL,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: AppDimensions.paddingM),
                _buildResultTabs(),
              ],
            ),
          ),
          const Divider(height: 1, color: AppColors.borderLight),
          _buildResultsList(),
        ],
      ),
    );
  }

  Widget _buildResultTabs() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _buildTab(
            label: 'All Results',
            isSelected: _selectedTab == SearchResultTab.all,
            onTap: () => setState(() => _selectedTab = SearchResultTab.all),
          ),
          const SizedBox(width: AppDimensions.paddingM),
          _buildTab(
            label: 'Customers ($_customerCount)',
            isSelected: _selectedTab == SearchResultTab.customers,
            onTap: () =>
                setState(() => _selectedTab = SearchResultTab.customers),
          ),
          const SizedBox(width: AppDimensions.paddingM),
          _buildTab(
            label: 'Transactions ($_transactionCount)',
            isSelected: _selectedTab == SearchResultTab.transactions,
            onTap: () =>
                setState(() => _selectedTab = SearchResultTab.transactions),
          ),
        ],
      ),
    );
  }

  Widget _buildTab({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.paddingS,
          vertical: AppDimensions.paddingXS,
        ),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: isSelected ? AppColors.primaryPurple : Colors.transparent,
              width: 2,
            ),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: AppDimensions.fontS,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
            color: isSelected
                ? AppColors.primaryPurple
                : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }

  Widget _buildResultsList() {
    final showCustomers =
        _selectedTab == SearchResultTab.all ||
        _selectedTab == SearchResultTab.customers;
    final showTransactions =
        _selectedTab == SearchResultTab.all ||
        _selectedTab == SearchResultTab.transactions;
    final customers = _filteredCustomers;
    final transactions = _filteredTransactions;

    // Apply record filter
    final displayCustomers = _recordFilter == RecordFilter.transactions
        ? <Customer>[]
        : customers;
    final displayTransactions = _recordFilter == RecordFilter.customers
        ? <Transaction>[]
        : transactions;

    if (displayCustomers.isEmpty && displayTransactions.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(AppDimensions.paddingXL),
        child: Center(
          child: Column(
            children: [
              Icon(
                Icons.search_off,
                size: 64,
                color: AppColors.textHint.withValues(alpha: 0.5),
              ),
              const SizedBox(height: AppDimensions.paddingM),
              const Text(
                'No results found',
                style: TextStyle(
                  fontSize: AppDimensions.fontM,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: AppDimensions.paddingS),
              Text(
                'Try adjusting your search or filters',
                style: TextStyle(
                  fontSize: AppDimensions.fontS,
                  color: AppColors.textHint,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.all(AppDimensions.paddingM),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (showCustomers && displayCustomers.isNotEmpty) ...[
            const Text(
              'CUSTOMERS',
              style: TextStyle(
                fontSize: AppDimensions.fontXS,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
                letterSpacing: 1,
              ),
            ),
            const SizedBox(height: AppDimensions.paddingS),
            ...displayCustomers.map(
              (customer) => _buildCustomerResultItem(customer),
            ),
            const SizedBox(height: AppDimensions.paddingL),
          ],
          if (showTransactions && displayTransactions.isNotEmpty) ...[
            const Text(
              'TRANSACTIONS',
              style: TextStyle(
                fontSize: AppDimensions.fontXS,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
                letterSpacing: 1,
              ),
            ),
            const SizedBox(height: AppDimensions.paddingS),
            ...displayTransactions.map(
              (transaction) => _buildTransactionResultItem(transaction),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildCustomerResultItem(Customer customer) {
    final isToReceive = customer.toReceive;

    return Container(
      margin: const EdgeInsets.only(bottom: AppDimensions.paddingS),
      padding: const EdgeInsets.all(AppDimensions.paddingM),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppDimensions.radiusM),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.primaryPurple.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Center(
              child: Text(
                customer.name.substring(0, 1).toUpperCase(),
                style: const TextStyle(
                  color: AppColors.primaryPurple,
                  fontWeight: FontWeight.bold,
                  fontSize: AppDimensions.fontM,
                ),
              ),
            ),
          ),
          const SizedBox(width: AppDimensions.paddingM),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  customer.name,
                  style: const TextStyle(
                    fontSize: AppDimensions.fontS,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                if (customer.phone != null)
                  Text(
                    customer.phone!,
                    style: const TextStyle(
                      fontSize: AppDimensions.fontXS,
                      color: AppColors.textSecondary,
                    ),
                  ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.paddingS,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: isToReceive
                      ? AppColors.success.withValues(alpha: 0.1)
                      : AppColors.error.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppDimensions.radiusS),
                ),
                child: Text(
                  isToReceive ? 'To Receive' : 'To Pay',
                  style: TextStyle(
                    fontSize: AppDimensions.fontXS,
                    fontWeight: FontWeight.w600,
                    color: isToReceive ? AppColors.success : AppColors.error,
                  ),
                ),
              ),
              const SizedBox(height: AppDimensions.paddingXS),
              Text(
                '\u20B9${_formatAmount(customer.balance)}',
                style: TextStyle(
                  fontSize: AppDimensions.fontM,
                  fontWeight: FontWeight.bold,
                  color: isToReceive ? AppColors.success : AppColors.error,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionResultItem(Transaction transaction) {
    final isReceived = transaction.isReceived;

    return Container(
      margin: const EdgeInsets.only(bottom: AppDimensions.paddingS),
      padding: const EdgeInsets.all(AppDimensions.paddingM),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppDimensions.radiusM),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: isReceived
                  ? AppColors.success.withValues(alpha: 0.1)
                  : AppColors.warning.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppDimensions.radiusM),
            ),
            child: Icon(
              Icons.receipt_long,
              color: isReceived ? AppColors.success : AppColors.warning,
              size: 20,
            ),
          ),
          const SizedBox(width: AppDimensions.paddingM),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  transaction.customerName,
                  style: const TextStyle(
                    fontSize: AppDimensions.fontS,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                if (transaction.description != null)
                  Text(
                    transaction.description!,
                    style: const TextStyle(
                      fontSize: AppDimensions.fontXS,
                      color: AppColors.textSecondary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Icon(
                      Icons.calendar_today_outlined,
                      size: 12,
                      color: AppColors.textHint,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      transaction.formattedDate,
                      style: const TextStyle(
                        fontSize: AppDimensions.fontXS,
                        color: AppColors.textHint,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Text(
            '${isReceived ? '+' : '-'}\u20B9${_formatAmount(transaction.amount)}',
            style: TextStyle(
              fontSize: AppDimensions.fontM,
              fontWeight: FontWeight.bold,
              color: isReceived ? AppColors.success : AppColors.error,
            ),
          ),
        ],
      ),
    );
  }

  String _formatAmount(double amount) {
    if (amount >= 10000000) {
      return '${(amount / 10000000).toStringAsFixed(2)}Cr';
    } else if (amount >= 100000) {
      return '${(amount / 100000).toStringAsFixed(2)}L';
    } else if (amount >= 1000) {
      return '${(amount / 1000).toStringAsFixed(1)}K';
    }
    return amount.toStringAsFixed(0);
  }

  String _formatDateShort(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}
