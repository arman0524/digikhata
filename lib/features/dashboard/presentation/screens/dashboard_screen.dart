import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/utils/page_transitions.dart';
import '../../../../core/utils/theme_helper.dart';
import '../../../../core/state/app_state.dart';
import '../../data/models/customer_model.dart';
import '../../../../shared/widgets/app_drawer.dart';
import '../../../../shared/widgets/summary_card.dart';
import '../../../../shared/widgets/customer_tile.dart';
import '../../../../shared/widgets/quick_action_card.dart';
import '../../../../shared/widgets/business_avatar.dart';
import '../../../auth/presentation/screens/login_screen.dart';
import '../../../customers/presentation/screens/customers_screen.dart';
import '../../../transactions/presentation/screens/transactions_screen.dart';
import '../../../search/presentation/screens/search_screen.dart';
import '../../../reports/presentation/screens/reports_screen.dart';
import '../../../business/presentation/screens/business_profile_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  NavItem _selectedNavItem = NavItem.dashboard;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _initializeData();
    // Listen to app state changes
    appState.addListener(_onStateChange);
  }

  @override
  void dispose() {
    appState.removeListener(_onStateChange);
    super.dispose();
  }

  void _onStateChange() {
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _initializeData() async {
    if (!_isInitialized) {
      await appState.initialize();
      _isInitialized = true;
    }
  }

  // Computed properties from app state
  double get _totalToReceive => appState.totalToReceive;
  double get _totalToPay => appState.totalToPay;
  double get _netBalance => appState.netBalance;
  int get _customerCount => appState.customerCount;
  List<Customer> get _topCustomers => appState.topCustomers;
  String get _businessName => appState.businessNameForDisplay;
  String get _ownerName => appState.ownerNameForDisplay;
  String get _ownerInitials => appState.ownerInitialsForDisplay;

  void _openBusinessProfile() {
    Navigator.push(
      context,
      PageTransitions.slideFromRight(const BusinessProfileScreen()),
    );
  }

  void _onNavItemSelected(NavItem item) {
    setState(() {
      _selectedNavItem = item;
    });
    Navigator.pop(context); // Close drawer

    if (item == NavItem.customers) {
      Navigator.pushReplacement(
        context,
        PageTransitions.fadeIn(const CustomersScreen()),
      );
    } else if (item == NavItem.transactions) {
      Navigator.pushReplacement(
        context,
        PageTransitions.fadeIn(const TransactionsScreen()),
      );
    } else if (item == NavItem.search) {
      Navigator.pushReplacement(
        context,
        PageTransitions.fadeIn(const SearchScreen()),
      );
    } else if (item == NavItem.reports) {
      Navigator.pushReplacement(
        context,
        PageTransitions.fadeIn(const ReportsScreen()),
      );
    }
  }

  Future<void> _onLogout() async {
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
            SizedBox(
              width: 220,
              child: AppDrawer(
                selectedItem: _selectedNavItem,
                onItemSelected: (item) {
                  setState(() {
                    _selectedNavItem = item;
                  });
                  if (item == NavItem.customers) {
                    Navigator.pushReplacement(
                      context,
                      PageTransitions.fadeIn(const CustomersScreen()),
                    );
                  } else if (item == NavItem.transactions) {
                    Navigator.pushReplacement(
                      context,
                      PageTransitions.fadeIn(const TransactionsScreen()),
                    );
                  } else if (item == NavItem.search) {
                    Navigator.pushReplacement(
                      context,
                      PageTransitions.fadeIn(const SearchScreen()),
                    );
                  } else if (item == NavItem.reports) {
                    Navigator.pushReplacement(
                      context,
                      PageTransitions.fadeIn(const ReportsScreen()),
                    );
                  }
                },
                onLogout: _onLogout,
              ),
            ),
          if (isDesktop) Container(width: 1, color: ThemeHelper.getBorderColor(context)),
          Expanded(
            child: Column(
              children: [
                _buildAppBar(isDesktop),
                Expanded(child: _buildContent()),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppBar(bool isDesktop) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? AppDimensions.paddingL : AppDimensions.paddingS,
        vertical: isDesktop ? AppDimensions.paddingM : AppDimensions.paddingS,
      ),
      decoration: BoxDecoration(
        color: ThemeHelper.getCardBackgroundColor(context),
        border: Border(
          bottom: BorderSide(
            color: ThemeHelper.getBorderColor(context).withValues(alpha: 0.5),
          ),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Row(
          children: [
            if (!isDesktop)
              IconButton(
                icon: const Icon(Icons.menu),
                onPressed: () => _scaffoldKey.currentState?.openDrawer(),
                color: ThemeHelper.getTextPrimaryColor(context),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            if (!isDesktop) const SizedBox(width: AppDimensions.paddingS),
            Text(
              'Dashboard',
              style: TextStyle(
                fontSize: AppDimensions.fontXL,
                fontWeight: FontWeight.bold,
                color: ThemeHelper.getTextPrimaryColor(context),
              ),
            ),
            const Spacer(),
            _buildUserInfo(isDesktop),
          ],
        ),
      ),
    );
  }

  Widget _buildUserInfo(bool isDesktop) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (isDesktop)
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _businessName,
                style: TextStyle(
                  fontSize: AppDimensions.fontS,
                  fontWeight: FontWeight.w600,
                  color: ThemeHelper.getTextPrimaryColor(context),
                ),
              ),
              Text(
                'Owner: $_ownerName',
                style: TextStyle(
                  fontSize: AppDimensions.fontXS,
                  color: ThemeHelper.getTextSecondaryColor(context).withValues(alpha: 0.8),
                ),
              ),
            ],
          )
        else
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _businessName,
                  style: TextStyle(
                    fontSize: AppDimensions.fontS,
                    fontWeight: FontWeight.w600,
                    color: ThemeHelper.getTextPrimaryColor(context),
                  ),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
                Text(
                  'Owner: $_ownerName',
                  style: TextStyle(
                    fontSize: AppDimensions.fontXS,
                    color: ThemeHelper.getTextSecondaryColor(context).withValues(alpha: 0.8),
                  ),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
              ],
            ),
          ),
        const SizedBox(width: AppDimensions.paddingS),
        BusinessAvatar(
          photoBytes: appState.businessProfilePhotoBytes,
          fallbackText: _ownerInitials,
          size: 36,
          fontSize: AppDimensions.fontXS,
          onTap: _openBusinessProfile,
        ),
      ],
    );
  }

  Widget _buildContent() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth > 900;
        final isCompact = constraints.maxWidth < 400;
        final horizontalPadding = isCompact
            ? AppDimensions.paddingS
            : AppDimensions.paddingM;

        return SingleChildScrollView(
          padding: EdgeInsets.all(horizontalPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSummaryCards(isWide, constraints.maxWidth),
              const SizedBox(height: AppDimensions.paddingS),
              _buildQuickActions(),
              const SizedBox(height: AppDimensions.paddingM),
              _buildTopCustomersCard(),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSummaryCards(bool isWide, double maxWidth) {
    final cards = [
      SummaryCard(
        title: 'Total Balance',
        value: '\u20B9${_formatAmount(_netBalance)}',
        changeText: _netBalance >= 0 ? 'Net receivable' : 'Net payable',
        isPositiveChange: _netBalance >= 0,
        iconBackgroundColor: AppColors.primaryPurple,
        icon: Icons.currency_rupee,
      ),
      SummaryCard(
        title: 'To Receive',
        value: '\u20B9${_formatAmount(_totalToReceive)}',
        changeText: 'From $_customerCount customers',
        isPositiveChange: true,
        iconBackgroundColor: AppColors.success,
        icon: Icons.south_west,
      ),
      SummaryCard(
        title: 'To Pay',
        value: '\u20B9${_formatAmount(_totalToPay)}',
        changeText: 'To suppliers',
        isPositiveChange: false,
        iconBackgroundColor: AppColors.warning,
        icon: Icons.north_east,
      ),
      SummaryCard(
        title: 'Total Customers',
        value: _customerCount.toString(),
        changeText: 'Active customers',
        isPositiveChange: true,
        iconBackgroundColor: const Color(0xFF3B82F6),
        icon: Icons.people,
      ),
    ];

    if (isWide) {
      return Row(
        children: cards
            .map(
              (card) => Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    right: cards.indexOf(card) < cards.length - 1
                        ? AppDimensions.paddingM
                        : 0,
                  ),
                  child: card,
                ),
              ),
            )
            .toList(),
      );
    }

    // Calculate appropriate aspect ratio based on available width
    final cardWidth = (maxWidth - AppDimensions.paddingM) / 2;
    final cardHeight = cardWidth / 1.3; // Slightly taller cards
    final aspectRatio = cardWidth / cardHeight;

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: AppDimensions.paddingS,
      crossAxisSpacing: AppDimensions.paddingS,
      childAspectRatio: aspectRatio.clamp(1.1, 1.6),
      children: cards,
    );
  }

  Widget _buildTopCustomersCard() {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.paddingL),
      decoration: BoxDecoration(
        color: ThemeHelper.getCardBackgroundColor(context),
        borderRadius: BorderRadius.circular(AppDimensions.radiusL),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: ThemeHelper.isDarkTheme(context) ? 0.2 : 0.04),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Top Customers',
            style: TextStyle(
              fontSize: AppDimensions.fontL,
              fontWeight: FontWeight.bold,
              color: ThemeHelper.getTextPrimaryColor(context),
            ),
          ),
          const SizedBox(height: AppDimensions.paddingM),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _topCustomers.length,
            separatorBuilder: (context, index) => Divider(
              color: ThemeHelper.getBorderColor(context).withValues(alpha: 0.5),
              height: 1,
            ),
            itemBuilder: (context, index) {
              return CustomerTile(
                customer: _topCustomers[index],
                onTap: () {
                  // TODO: Navigate to customer details
                },
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions() {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.paddingL),
      decoration: BoxDecoration(
        color: ThemeHelper.getCardBackgroundColor(context),
        borderRadius: BorderRadius.circular(AppDimensions.radiusL),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: ThemeHelper.isDarkTheme(context) ? 0.2 : 0.04),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Quick Actions',
            style: TextStyle(
              fontSize: AppDimensions.fontL,
              fontWeight: FontWeight.bold,
              color: ThemeHelper.getTextPrimaryColor(context),
            ),
          ),
          const SizedBox(height: AppDimensions.paddingM),
          LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth > 700;
              final cardWidth = isWide
                  ? (constraints.maxWidth - 3 * AppDimensions.paddingM) / 4
                  : (constraints.maxWidth - AppDimensions.paddingM) / 2;

              return Wrap(
                spacing: AppDimensions.paddingM,
                runSpacing: AppDimensions.paddingM,
                children: [
                  SizedBox(
                    width: cardWidth,
                    child: QuickActionCard(
                      icon: Icons.south_west,
                      iconBackgroundColor: AppColors.success,
                      title: 'Receive Payment',
                      subtitle: 'Record money received',
                      onTap: () {
                        Navigator.push(
                          context,
                          PageTransitions.slideFromRight(
                            const TransactionsScreen(
                              initialFilter: TransactionFilter.received,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  SizedBox(
                    width: cardWidth,
                    child: QuickActionCard(
                      icon: Icons.north_east,
                      iconBackgroundColor: AppColors.warning,
                      title: 'Make Payment',
                      subtitle: 'Record money given',
                      onTap: () {
                        Navigator.push(
                          context,
                          PageTransitions.slideFromRight(
                            const TransactionsScreen(
                              initialFilter: TransactionFilter.given,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  SizedBox(
                    width: cardWidth,
                    child: QuickActionCard(
                      icon: Icons.people,
                      iconBackgroundColor: AppColors.primaryPurple,
                      title: 'Add Customer',
                      subtitle: 'Create new customer',
                      onTap: () {
                        Navigator.push(
                          context,
                          PageTransitions.slideFromRight(
                            const CustomersScreen(),
                          ),
                        );
                      },
                    ),
                  ),
                  SizedBox(
                    width: cardWidth,
                    child: QuickActionCard(
                      icon: Icons.trending_up,
                      iconBackgroundColor: const Color(0xFFEC4899),
                      title: 'View Reports',
                      subtitle: 'Generate insights',
                      onTap: () {
                        Navigator.push(
                          context,
                          PageTransitions.slideFromRight(
                            const ReportsScreen(),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  String _formatAmount(double amount) {
    if (amount >= 1000) {
      return amount
          .toStringAsFixed(0)
          .replaceAllMapped(
            RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
            (Match m) => '${m[1]},',
          );
    }
    return amount.toStringAsFixed(0);
  }
}
