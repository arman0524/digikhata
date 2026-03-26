import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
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
import '../../../transactions/data/models/transaction_model.dart';
import '../../../search/presentation/screens/search_screen.dart';
import '../../../business/presentation/screens/business_profile_screen.dart';

enum ReportType {
  customerBalance,
  transactionSummary,
  monthlyReport,
  paymentAnalysis,
  customerInsights,
  categoryWise,
}

enum ReportFormat { pdf, excel, csv }

class ReportTemplate {
  final String id;
  final String title;
  final String description;
  final IconData icon;
  final Color iconColor;
  final ReportType type;

  const ReportTemplate({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.iconColor,
    required this.type,
  });
}

class GeneratedReport {
  final String id;
  final String title;
  final String type;
  final DateTime generatedDate;
  final int fileSizeKB;

  const GeneratedReport({
    required this.id,
    required this.title,
    required this.type,
    required this.generatedDate,
    required this.fileSizeKB,
  });

  String get formattedDate {
    return '${generatedDate.year}-${generatedDate.month.toString().padLeft(2, '0')}-${generatedDate.day.toString().padLeft(2, '0')}';
  }

  String get formattedSize => '$fileSizeKB KB';
}

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  NavItem _selectedNavItem = NavItem.reports;

  // Form state
  ReportType? _selectedReportType;
  DateTimeRange? _selectedDateRange;
  ReportFormat? _selectedFormat;
  String? _selectedCustomerId;
  bool _isGenerating = false;

  // Report templates
  final List<ReportTemplate> _templates = [
    const ReportTemplate(
      id: '1',
      title: 'Customer Balance Report',
      description: 'View all customer balances and outstanding amounts',
      icon: Icons.people_outline,
      iconColor: AppColors.primaryPurple,
      type: ReportType.customerBalance,
    ),
    const ReportTemplate(
      id: '2',
      title: 'Transaction Summary',
      description: 'Summary of all transactions in a date range',
      icon: Icons.receipt_long_outlined,
      iconColor: AppColors.success,
      type: ReportType.transactionSummary,
    ),
    const ReportTemplate(
      id: '3',
      title: 'Monthly Report',
      description: 'Monthly income, expenses, and profit analysis',
      icon: Icons.calendar_month_outlined,
      iconColor: AppColors.primaryPurple,
      type: ReportType.monthlyReport,
    ),
    const ReportTemplate(
      id: '4',
      title: 'Payment Analysis',
      description: 'Analyze payment methods and trends',
      icon: Icons.bar_chart_outlined,
      iconColor: AppColors.primaryPurple,
      type: ReportType.paymentAnalysis,
    ),
    const ReportTemplate(
      id: '5',
      title: 'Customer Insights',
      description: 'Top customers, payment patterns, and more',
      icon: Icons.trending_up_outlined,
      iconColor: AppColors.error,
      type: ReportType.customerInsights,
    ),
    const ReportTemplate(
      id: '6',
      title: 'Category-wise Report',
      description: 'Break down transactions by category',
      icon: Icons.access_time_outlined,
      iconColor: AppColors.error,
      type: ReportType.categoryWise,
    ),
  ];

  // Recent reports
  final List<GeneratedReport> _recentReports = [
    GeneratedReport(
      id: '1',
      title: 'December 2025 - Monthly Report',
      type: 'Monthly Report',
      generatedDate: DateTime(2025, 12, 28),
      fileSizeKB: 245,
    ),
    GeneratedReport(
      id: '2',
      title: 'Customer Balance - Q4 2025',
      type: 'Customer Balance Report',
      generatedDate: DateTime(2025, 12, 20),
      fileSizeKB: 189,
    ),
    GeneratedReport(
      id: '3',
      title: 'Transaction Summary - November 2025',
      type: 'Transaction Summary',
      generatedDate: DateTime(2025, 12, 1),
      fileSizeKB: 312,
    ),
  ];
  final Map<String, String> _reportContents = {};

  // Real-time customer data from AppState
  List<Map<String, String>> get _customers {
    final customerList = appState.customers
        .map((c) => {'id': c.id, 'name': c.name})
        .toList();
    return [
      {'id': 'all', 'name': 'All customers'},
      ...customerList,
    ];
  }

  @override
  void initState() {
    super.initState();
    _selectedFormat = ReportFormat.pdf;
    _selectedCustomerId = 'all';
    _selectedDateRange = null;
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
        Navigator.pushReplacement(
          context,
          PageTransitions.fadeIn(const SearchScreen()),
        );
        break;
      case NavItem.reports:
        // Already on reports screen
        break;
      default:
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
    super.dispose();
  }

  Future<void> _selectDateRange() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange: _selectedDateRange,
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
        _selectedDateRange = picked;
      });
    }
  }

  Future<void> _generateReport() async {
    if (_selectedReportType == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a report type')),
      );
      return;
    }

    if (_selectedFormat == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a report format')),
      );
      return;
    }

    setState(() {
      _isGenerating = true;
    });

    final reportType = _selectedReportType!;
    final reportTitle = '${_getReportTypeName(reportType)} - ${_formatDate(DateTime.now())}';
    final reportBody = _buildReportContent(reportType);
    final reportSizeKB = ((reportBody.length / 1024).ceil()).clamp(1, 2048);
    final report = GeneratedReport(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: reportTitle,
      type: _getReportTypeName(reportType),
      generatedDate: DateTime.now(),
      fileSizeKB: reportSizeKB,
    );

    if (!mounted) return;
    setState(() {
      _recentReports.insert(0, report);
      _reportContents[report.id] = reportBody;
      _isGenerating = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Report generated successfully')),
    );
  }

  Future<void> _downloadLatestReport() async {
    if (_recentReports.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No report available to download')),
      );
      return;
    }

    await _downloadReport(_recentReports.first);
  }

  Future<void> _downloadReport(GeneratedReport report) async {
    final reportContent = _reportContents[report.id];

    if (reportContent == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('This report is a legacy entry. Generate again to export.'),
        ),
      );
      return;
    }

    final extension = _selectedFormat == ReportFormat.excel
        ? 'xlsx'
        : _selectedFormat == ReportFormat.csv
            ? 'csv'
            : 'pdf';

    final shareText = 'DigiKhata Report\n\nTitle: ${report.title}\nFormat: ${_getFormatName(_selectedFormat ?? ReportFormat.pdf)}\n\n$reportContent';

    await Share.share(
      shareText,
      subject: '${report.title}.$extension',
    );

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Shared ${report.title}')));
  }

  void _generateFromTemplate(ReportTemplate template) {
    setState(() {
      _selectedReportType = template.type;
    });
    _generateReport();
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
                Expanded(child: _buildContent(isDesktop)),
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
        border: Border(
          bottom: BorderSide(color: ThemeHelper.getBorderColor(context)),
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
              ),
            Text(
              'Reports',
              style: TextStyle(
                fontSize: AppDimensions.fontXL,
                fontWeight: FontWeight.bold,
                color: ThemeHelper.getTextPrimaryColor(context),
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
              style: TextStyle(
                fontSize: AppDimensions.fontS,
                fontWeight: FontWeight.w600,
                color: ThemeHelper.getTextPrimaryColor(context),
              ),
            ),
            Text(
              'Owner: ${appState.ownerNameForDisplay}',
              style: TextStyle(
                fontSize: AppDimensions.fontXS,
                color: ThemeHelper.getTextSecondaryColor(context).withValues(alpha: 0.8),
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

  void _openBusinessProfile() {
    Navigator.push(
      context,
      PageTransitions.slideFromRight(const BusinessProfileScreen()),
    );
  }

  Widget _buildContent(bool isDesktop) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppDimensions.paddingL),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildGenerateReportSection(isDesktop),
              const SizedBox(height: AppDimensions.paddingL),
              _buildReportTemplates(isDesktop),
              const SizedBox(height: AppDimensions.paddingL),
              _buildRecentReports(),
              const SizedBox(height: AppDimensions.paddingL),
              _buildStatistics(isDesktop),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGenerateReportSection(bool isDesktop) {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.paddingL),
      decoration: BoxDecoration(
        color: ThemeHelper.getCardBackgroundColor(context),
        borderRadius: BorderRadius.circular(AppDimensions.radiusL),
        border: Border.all(color: ThemeHelper.getBorderColor(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Generate New Report',
            style: TextStyle(
              fontSize: AppDimensions.fontL,
              fontWeight: FontWeight.bold,
              color: ThemeHelper.getTextPrimaryColor(context),
            ),
          ),
          const SizedBox(height: AppDimensions.paddingL),
          if (isDesktop)
            Row(
              children: [
                Expanded(child: _buildReportTypeDropdown()),
                const SizedBox(width: AppDimensions.paddingM),
                Expanded(child: _buildDateRangeSelector()),
              ],
            )
          else
            Column(
              children: [
                _buildReportTypeDropdown(),
                const SizedBox(height: AppDimensions.paddingM),
                _buildDateRangeSelector(),
              ],
            ),
          const SizedBox(height: AppDimensions.paddingM),
          if (isDesktop)
            Row(
              children: [
                Expanded(child: _buildFormatDropdown()),
                const SizedBox(width: AppDimensions.paddingM),
                Expanded(child: _buildCustomerFilterDropdown()),
              ],
            )
          else
            Column(
              children: [
                _buildFormatDropdown(),
                const SizedBox(height: AppDimensions.paddingM),
                _buildCustomerFilterDropdown(),
              ],
            ),
          const SizedBox(height: AppDimensions.paddingL),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _isGenerating ? null : _generateReport,
                  icon: const Icon(Icons.description_outlined),
                  label: Text(_isGenerating ? 'Generating...' : 'Generate Report'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryPurple,
                    foregroundColor: AppColors.white,
                    padding: const EdgeInsets.symmetric(
                      vertical: AppDimensions.paddingM,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppDimensions.paddingM),
              OutlinedButton.icon(
                onPressed: _downloadLatestReport,
                icon: const Icon(Icons.download_outlined),
                label: const Text('Download'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: ThemeHelper.getTextPrimaryColor(context),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimensions.paddingL,
                    vertical: AppDimensions.paddingM,
                  ),
                  side: BorderSide(color: ThemeHelper.getBorderColor(context)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildReportTypeDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Report Type',
          style: TextStyle(
            fontSize: AppDimensions.fontS,
            fontWeight: FontWeight.w500,
            color: ThemeHelper.getTextSecondaryColor(context),
          ),
        ),
        const SizedBox(height: AppDimensions.paddingS),
        Container(
          decoration: BoxDecoration(
            color: ThemeHelper.getCardBackgroundColor(context),
            border: Border.all(color: ThemeHelper.getBorderColor(context)),
            borderRadius: BorderRadius.circular(AppDimensions.radiusM),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<ReportType>(
              value: _selectedReportType,
              hint: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: AppDimensions.paddingM,
                ),
                child: Text(
                  'Select report type',
                  style: TextStyle(color: ThemeHelper.getTextHintColor(context)),
                ),
              ),
              style: TextStyle(color: ThemeHelper.getTextPrimaryColor(context)),
              iconEnabledColor: ThemeHelper.getTextSecondaryColor(context),
              isExpanded: true,
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.paddingM,
              ),
              items: ReportType.values.map((type) {
                return DropdownMenuItem(
                  value: type,
                  child: Text(_getReportTypeName(type)),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedReportType = value;
                });
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDateRangeSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Date Range',
          style: TextStyle(
            fontSize: AppDimensions.fontS,
            fontWeight: FontWeight.w500,
            color: ThemeHelper.getTextSecondaryColor(context),
          ),
        ),
        const SizedBox(height: AppDimensions.paddingS),
        InkWell(
          onTap: _selectDateRange,
          borderRadius: BorderRadius.circular(AppDimensions.radiusM),
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.paddingM,
              vertical: AppDimensions.paddingM,
            ),
            decoration: BoxDecoration(
              color: ThemeHelper.getCardBackgroundColor(context),
              border: Border.all(color: ThemeHelper.getBorderColor(context)),
              borderRadius: BorderRadius.circular(AppDimensions.radiusM),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    _selectedDateRange != null
                        ? '${_formatDate(_selectedDateRange!.start)} - ${_formatDate(_selectedDateRange!.end)}'
                        : 'Select date range',
                    style: TextStyle(
                      fontSize: AppDimensions.fontS,
                      color: _selectedDateRange != null
                          ? ThemeHelper.getTextPrimaryColor(context)
                          : ThemeHelper.getTextHintColor(context),
                    ),
                  ),
                ),
                Icon(
                  Icons.keyboard_arrow_down,
                  color: ThemeHelper.getTextSecondaryColor(context),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFormatDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Format',
          style: TextStyle(
            fontSize: AppDimensions.fontS,
            fontWeight: FontWeight.w500,
            color: ThemeHelper.getTextSecondaryColor(context),
          ),
        ),
        const SizedBox(height: AppDimensions.paddingS),
        Container(
          decoration: BoxDecoration(
            color: ThemeHelper.getCardBackgroundColor(context),
            border: Border.all(color: ThemeHelper.getBorderColor(context)),
            borderRadius: BorderRadius.circular(AppDimensions.radiusM),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<ReportFormat>(
              value: _selectedFormat,
              hint: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: AppDimensions.paddingM,
                ),
                child: Text(
                  'Select format',
                  style: TextStyle(color: ThemeHelper.getTextHintColor(context)),
                ),
              ),
              style: TextStyle(color: ThemeHelper.getTextPrimaryColor(context)),
              iconEnabledColor: ThemeHelper.getTextSecondaryColor(context),
              isExpanded: true,
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.paddingM,
              ),
              items: ReportFormat.values.map((format) {
                return DropdownMenuItem(
                  value: format,
                  child: Text(_getFormatName(format)),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedFormat = value;
                });
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCustomerFilterDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Customer Filter (Optional)',
          style: TextStyle(
            fontSize: AppDimensions.fontS,
            fontWeight: FontWeight.w500,
            color: ThemeHelper.getTextSecondaryColor(context),
          ),
        ),
        const SizedBox(height: AppDimensions.paddingS),
        Container(
          decoration: BoxDecoration(
            color: ThemeHelper.getCardBackgroundColor(context),
            border: Border.all(color: ThemeHelper.getBorderColor(context)),
            borderRadius: BorderRadius.circular(AppDimensions.radiusM),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _selectedCustomerId,
              hint: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: AppDimensions.paddingM,
                ),
                child: Text(
                  'All customers',
                  style: TextStyle(color: ThemeHelper.getTextHintColor(context)),
                ),
              ),
              style: TextStyle(color: ThemeHelper.getTextPrimaryColor(context)),
              iconEnabledColor: ThemeHelper.getTextSecondaryColor(context),
              isExpanded: true,
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.paddingM,
              ),
              items: _customers.map((customer) {
                return DropdownMenuItem(
                  value: customer['id'],
                  child: Text(customer['name']!),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedCustomerId = value;
                });
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildReportTemplates(bool isDesktop) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Report Templates',
          style: TextStyle(
            fontSize: AppDimensions.fontL,
            fontWeight: FontWeight.bold,
            color: ThemeHelper.getTextPrimaryColor(context),
          ),
        ),
        const SizedBox(height: AppDimensions.paddingM),
        if (isDesktop)
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: AppDimensions.paddingM,
              mainAxisSpacing: AppDimensions.paddingM,
              childAspectRatio: 1.4,
            ),
            itemCount: _templates.length,
            itemBuilder: (context, index) {
              return _buildTemplateCard(_templates[index], isDesktop);
            },
          )
        else
          Column(
            children: _templates
                .map(
                  (template) => Padding(
                    padding: const EdgeInsets.only(
                      bottom: AppDimensions.paddingM,
                    ),
                    child: _buildTemplateCard(template, isDesktop),
                  ),
                )
                .toList(),
          ),
      ],
    );
  }

  Widget _buildTemplateCard(ReportTemplate template, bool isDesktop) {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.paddingM),
      decoration: BoxDecoration(
        color: ThemeHelper.getCardBackgroundColor(context),
        borderRadius: BorderRadius.circular(AppDimensions.radiusL),
        border: Border.all(color: ThemeHelper.getBorderColor(context)),
      ),
      child: isDesktop
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: template.iconColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(AppDimensions.radiusM),
                  ),
                  child: Icon(
                    template.icon,
                    color: template.iconColor,
                    size: 24,
                  ),
                ),
                const SizedBox(height: AppDimensions.paddingM),
                Text(
                  template.title,
                  style: TextStyle(
                    fontSize: AppDimensions.fontM,
                    fontWeight: FontWeight.w600,
                    color: ThemeHelper.getTextPrimaryColor(context),
                  ),
                ),
                const SizedBox(height: AppDimensions.paddingXS),
                Expanded(
                  child: Text(
                    template.description,
                    style: TextStyle(
                      fontSize: AppDimensions.fontXS,
                      color: ThemeHelper.getTextSecondaryColor(context),
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(height: AppDimensions.paddingM),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () => _generateFromTemplate(template),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: ThemeHelper.getTextPrimaryColor(context),
                      side: BorderSide(color: ThemeHelper.getBorderColor(context)),
                      padding: const EdgeInsets.symmetric(
                        vertical: AppDimensions.paddingS,
                      ),
                    ),
                    child: const Text('Generate'),
                  ),
                ),
              ],
            )
          : Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: template.iconColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(AppDimensions.radiusM),
                  ),
                  child: Icon(
                    template.icon,
                    color: template.iconColor,
                    size: 24,
                  ),
                ),
                const SizedBox(width: AppDimensions.paddingM),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        template.title,
                        style: TextStyle(
                          fontSize: AppDimensions.fontM,
                          fontWeight: FontWeight.w600,
                          color: ThemeHelper.getTextPrimaryColor(context),
                        ),
                      ),
                      const SizedBox(height: AppDimensions.paddingXS),
                      Text(
                        template.description,
                        style: TextStyle(
                          fontSize: AppDimensions.fontXS,
                          color: ThemeHelper.getTextSecondaryColor(context),
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppDimensions.paddingM),
                OutlinedButton(
                  onPressed: () => _generateFromTemplate(template),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: ThemeHelper.getTextPrimaryColor(context),
                    side: BorderSide(color: ThemeHelper.getBorderColor(context)),
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppDimensions.paddingM,
                      vertical: AppDimensions.paddingS,
                    ),
                  ),
                  child: const Text('Generate'),
                ),
              ],
            ),
    );
  }

  Widget _buildRecentReports() {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.paddingL),
      decoration: BoxDecoration(
        color: ThemeHelper.getCardBackgroundColor(context),
        borderRadius: BorderRadius.circular(AppDimensions.radiusL),
        border: Border.all(color: ThemeHelper.getBorderColor(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Recent Reports',
            style: TextStyle(
              fontSize: AppDimensions.fontL,
              fontWeight: FontWeight.bold,
              color: ThemeHelper.getTextPrimaryColor(context),
            ),
          ),
          const SizedBox(height: AppDimensions.paddingM),
          if (_recentReports.isEmpty)
            Text(
              'No reports generated yet. Create your first report above.',
              style: TextStyle(
                fontSize: AppDimensions.fontS,
                color: ThemeHelper.getTextSecondaryColor(context),
              ),
            )
          else
            ..._recentReports.map((report) => _buildRecentReportItem(report)),
        ],
      ),
    );
  }

  Widget _buildRecentReportItem(GeneratedReport report) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: AppDimensions.paddingM),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: ThemeHelper.getBorderColor(context)),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: ThemeHelper.getSurfaceColor(context),
              borderRadius: BorderRadius.circular(AppDimensions.radiusM),
            ),
            child: Icon(
              Icons.description_outlined,
              color: ThemeHelper.getTextSecondaryColor(context),
              size: 20,
            ),
          ),
          const SizedBox(width: AppDimensions.paddingM),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  report.title,
                  style: TextStyle(
                    fontSize: AppDimensions.fontS,
                    fontWeight: FontWeight.w600,
                    color: ThemeHelper.getTextPrimaryColor(context),
                  ),
                ),
                Text(
                  report.type,
                  style: TextStyle(
                    fontSize: AppDimensions.fontXS,
                    color: ThemeHelper.getTextSecondaryColor(context),
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                report.formattedDate,
                style: TextStyle(
                  fontSize: AppDimensions.fontXS,
                  color: ThemeHelper.getTextSecondaryColor(context),
                ),
              ),
              Text(
                report.formattedSize,
                style: TextStyle(
                  fontSize: AppDimensions.fontXS,
                  color: ThemeHelper.getTextHintColor(context),
                ),
              ),
            ],
          ),
          const SizedBox(width: AppDimensions.paddingM),
          OutlinedButton.icon(
            onPressed: () => _downloadReport(report),
            icon: const Icon(Icons.download_outlined, size: 16),
            label: const Text('Download'),
            style: OutlinedButton.styleFrom(
              foregroundColor: ThemeHelper.getTextPrimaryColor(context),
              side: BorderSide(color: ThemeHelper.getBorderColor(context)),
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.paddingM,
                vertical: AppDimensions.paddingS,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatistics(bool isDesktop) {
    final now = DateTime.now();
    final reportsThisMonth = _recentReports
        .where(
          (r) =>
              r.generatedDate.month == now.month &&
              r.generatedDate.year == now.year,
        )
        .length;

    final reportUsage = <String, int>{};
    for (final report in _recentReports) {
      reportUsage[report.type] = (reportUsage[report.type] ?? 0) + 1;
    }
    String mostUsedReport = 'N/A';
    int mostUsedCount = 0;
    reportUsage.forEach((type, count) {
      if (count > mostUsedCount) {
        mostUsedReport = type;
        mostUsedCount = count;
      }
    });

    final lastGeneratedText = _recentReports.isEmpty
        ? 'Never'
        : _daysAgo(_recentReports.first.generatedDate);

    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: isDesktop ? 3 : 1,
      crossAxisSpacing: AppDimensions.paddingM,
      mainAxisSpacing: AppDimensions.paddingM,
      childAspectRatio: isDesktop ? 2.5 : 2.8,
      children: [
        _buildStatCard(
          title: 'Reports Generated',
          value: '$reportsThisMonth',
          subtitle: 'This month',
          icon: Icons.description_outlined,
          iconColor: AppColors.primaryPurple,
        ),
        _buildStatCard(
          title: 'Most Used Report',
          value: mostUsedReport,
          subtitle: mostUsedCount > 0 ? '$mostUsedCount times' : 'No usage yet',
          icon: Icons.trending_up,
          iconColor: AppColors.primaryPurple,
        ),
        _buildStatCard(
          title: 'Last Generated',
          value: lastGeneratedText,
          subtitle: _recentReports.isEmpty ? 'No reports yet' : _recentReports.first.title,
          icon: Icons.calendar_today_outlined,
          iconColor: AppColors.primaryPurple,
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    required Color iconColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.paddingM),
      decoration: BoxDecoration(
        color: ThemeHelper.getCardBackgroundColor(context),
        borderRadius: BorderRadius.circular(AppDimensions.radiusL),
        border: Border.all(color: ThemeHelper.getBorderColor(context)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: AppDimensions.fontXS,
                    color: iconColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: AppDimensions.paddingXS),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: AppDimensions.fontXL,
                    fontWeight: FontWeight.bold,
                    color: ThemeHelper.getTextPrimaryColor(context),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: AppDimensions.fontXS,
                    color: ThemeHelper.getTextSecondaryColor(context),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          Icon(icon, size: 32, color: iconColor.withValues(alpha: 0.3)),
        ],
      ),
    );
  }

  String _getReportTypeName(ReportType type) {
    switch (type) {
      case ReportType.customerBalance:
        return 'Customer Balance Report';
      case ReportType.transactionSummary:
        return 'Transaction Summary';
      case ReportType.monthlyReport:
        return 'Monthly Report';
      case ReportType.paymentAnalysis:
        return 'Payment Analysis';
      case ReportType.customerInsights:
        return 'Customer Insights';
      case ReportType.categoryWise:
        return 'Category-wise Report';
    }
  }

  String _getFormatName(ReportFormat format) {
    switch (format) {
      case ReportFormat.pdf:
        return 'PDF';
      case ReportFormat.excel:
        return 'Excel';
      case ReportFormat.csv:
        return 'CSV';
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  String _daysAgo(DateTime date) {
    final difference = DateTime.now().difference(date).inDays;
    if (difference <= 0) return 'Today';
    if (difference == 1) return '1 day ago';
    return '$difference days ago';
  }

  List<Transaction> _getFilteredTransactions() {
    final selectedCustomer = _selectedCustomerId;
    final selectedRange = _selectedDateRange;

    return appState.transactions.where((transaction) {
      final matchesCustomer = selectedCustomer == null ||
          selectedCustomer == 'all' ||
          transaction.customerId == selectedCustomer;

      final matchesDate = selectedRange == null ||
          (!transaction.dateTime.isBefore(selectedRange.start) &&
              !transaction.dateTime.isAfter(selectedRange.end.add(const Duration(days: 1))));

      return matchesCustomer && matchesDate;
    }).toList();
  }

  String _buildReportContent(ReportType type) {
    final businessName = appState.businessNameForDisplay;
    final transactions = _getFilteredTransactions();
    final tillDateTransactions = _getTillDateTransactions();

    final tillDateReceived = tillDateTransactions
      .where((t) => t.isReceived)
      .fold<double>(0, (sum, t) => sum + t.amount);
    final tillDateGiven = tillDateTransactions
      .where((t) => t.isGiven)
      .fold<double>(0, (sum, t) => sum + t.amount);
    final tillDateNet = tillDateReceived - tillDateGiven;

    final rangeReceived = transactions
      .where((t) => t.isReceived)
      .fold<double>(0, (sum, t) => sum + t.amount);
    final rangeGiven = transactions
      .where((t) => t.isGiven)
      .fold<double>(0, (sum, t) => sum + t.amount);
    final rangeNet = rangeReceived - rangeGiven;
    final customerFilter = _selectedCustomerId == null || _selectedCustomerId == 'all'
        ? 'All customers'
        : () {
            for (final customer in appState.customers) {
              if (customer.id == _selectedCustomerId) {
                return customer.name;
              }
            }
            return 'Selected customer';
          }();

    final header = StringBuffer()
      ..writeln('Business: $businessName')
      ..writeln('Report: ${_getReportTypeName(type)}')
      ..writeln('Generated: ${_formatDate(DateTime.now())}')
      ..writeln('Format: ${_getFormatName(_selectedFormat ?? ReportFormat.pdf)}')
      ..writeln('Customer Filter: $customerFilter')
      ..writeln(
        'Date Range: ${_selectedDateRange != null ? '${_formatDate(_selectedDateRange!.start)} - ${_formatDate(_selectedDateRange!.end)}' : 'All dates'}',
      )
      ..writeln('')
      ..writeln('Till Date Summary')
      ..writeln('Total Received: ₹${tillDateReceived.toStringAsFixed(2)}')
      ..writeln('Total Given: ₹${tillDateGiven.toStringAsFixed(2)}')
      ..writeln('Net Amount: ₹${tillDateNet.toStringAsFixed(2)}')
      ..writeln('')
      ..writeln('Selected Range Summary')
      ..writeln('Range Received: ₹${rangeReceived.toStringAsFixed(2)}')
      ..writeln('Range Given: ₹${rangeGiven.toStringAsFixed(2)}')
      ..writeln('Range Net: ₹${rangeNet.toStringAsFixed(2)}')
      ..writeln('')
      ..writeln('----------------------------------------')
      ..writeln('');

    final body = switch (type) {
      ReportType.customerBalance => _buildCustomerBalanceContent(),
      ReportType.transactionSummary => _buildTransactionSummaryContent(transactions),
      ReportType.monthlyReport => _buildMonthlyReportContent(transactions),
      ReportType.paymentAnalysis => _buildPaymentAnalysisContent(transactions),
      ReportType.customerInsights => _buildCustomerInsightsContent(transactions),
      ReportType.categoryWise => _buildCategoryWiseContent(transactions),
    };

    return '$header$body';
  }

  String _buildCustomerBalanceContent() {
    final customers = _selectedCustomerId == null || _selectedCustomerId == 'all'
        ? appState.customers
        : appState.customers.where((c) => c.id == _selectedCustomerId).toList();

    final totalReceive = customers.where((c) => c.toReceive).fold<double>(0, (sum, c) => sum + c.balance);
    final totalPay = customers.where((c) => c.toPay).fold<double>(0, (sum, c) => sum + c.balance);

    final buffer = StringBuffer()
      ..writeln('Customer Balances')
      ..writeln('Total Customers: ${customers.length}')
      ..writeln('Total To Receive: ₹${totalReceive.toStringAsFixed(2)}')
      ..writeln('Total To Pay: ₹${totalPay.toStringAsFixed(2)}')
      ..writeln('Net Balance: ₹${(totalReceive - totalPay).toStringAsFixed(2)}')
      ..writeln('')
      ..writeln('Details:');

    for (final customer in customers) {
      final typeLabel = customer.toReceive ? 'To Receive' : 'To Pay';
      buffer.writeln('- ${customer.name}: ₹${customer.balance.toStringAsFixed(2)} ($typeLabel)');
    }
    return buffer.toString();
  }

  String _buildTransactionSummaryContent(List<Transaction> transactions) {
    final received = transactions.where((t) => t.isReceived).fold<double>(0, (sum, t) => sum + t.amount);
    final given = transactions.where((t) => t.isGiven).fold<double>(0, (sum, t) => sum + t.amount);

    return [
      'Transaction Summary',
      'Total Transactions: ${transactions.length}',
      'Money Received: ₹${received.toStringAsFixed(2)}',
      'Money Given: ₹${given.toStringAsFixed(2)}',
      'Net: ₹${(received - given).toStringAsFixed(2)}',
    ].join('\n');
  }

  String _buildMonthlyReportContent(List<Transaction> transactions) {
    final monthly = <String, List<Transaction>>{};
    for (final tx in transactions) {
      final key = '${tx.dateTime.year}-${tx.dateTime.month.toString().padLeft(2, '0')}';
      monthly.putIfAbsent(key, () => []).add(tx);
    }

    final keys = monthly.keys.toList()..sort();
    if (keys.isEmpty) {
      return 'Monthly Report\nNo transactions found for selected filters.';
    }

    final buffer = StringBuffer()..writeln('Monthly Report');
    double totalReceived = 0;
    double totalGiven = 0;

    for (final key in keys) {
      final monthTransactions = monthly[key]!;
      final received = monthTransactions.where((t) => t.isReceived).fold<double>(0, (sum, t) => sum + t.amount);
      final given = monthTransactions.where((t) => t.isGiven).fold<double>(0, (sum, t) => sum + t.amount);
      totalReceived += received;
      totalGiven += given;
      buffer
        ..writeln('')
        ..writeln('$key')
        ..writeln('  Transactions: ${monthTransactions.length}')
        ..writeln('  Received: ₹${received.toStringAsFixed(2)}')
        ..writeln('  Given: ₹${given.toStringAsFixed(2)}')
        ..writeln('  Net: ₹${(received - given).toStringAsFixed(2)}');
    }

    buffer
      ..writeln('')
      ..writeln('Monthly Totals (For Selected Range)')
      ..writeln('  Total Received: ₹${totalReceived.toStringAsFixed(2)}')
      ..writeln('  Total Given: ₹${totalGiven.toStringAsFixed(2)}')
      ..writeln('  Net Amount: ₹${(totalReceived - totalGiven).toStringAsFixed(2)}');

    return buffer.toString();
  }

  List<Transaction> _getTillDateTransactions() {
    final selectedCustomer = _selectedCustomerId;
    final now = DateTime.now();

    return appState.transactions.where((transaction) {
      final matchesCustomer = selectedCustomer == null ||
          selectedCustomer == 'all' ||
          transaction.customerId == selectedCustomer;
      final isTillDate = !transaction.dateTime.isAfter(now);
      return matchesCustomer && isTillDate;
    }).toList();
  }

  String _buildPaymentAnalysisContent(List<Transaction> transactions) {
    final counts = <String, int>{};
    final amounts = <String, double>{};

    for (final tx in transactions) {
      final key = tx.paymentMethodLabel;
      counts[key] = (counts[key] ?? 0) + 1;
      amounts[key] = (amounts[key] ?? 0) + tx.amount;
    }

    if (counts.isEmpty) {
      return 'Payment Analysis\nNo transactions found for selected filters.';
    }

    final buffer = StringBuffer()..writeln('Payment Analysis');
    for (final entry in counts.entries) {
      buffer.writeln('- ${entry.key}: ${entry.value} transactions, ₹${(amounts[entry.key] ?? 0).toStringAsFixed(2)}');
    }
    return buffer.toString();
  }

  String _buildCustomerInsightsContent(List<Transaction> transactions) {
    final byCustomerAmount = <String, double>{};
    final byCustomerCount = <String, int>{};

    for (final tx in transactions) {
      byCustomerAmount[tx.customerName] = (byCustomerAmount[tx.customerName] ?? 0) + tx.amount;
      byCustomerCount[tx.customerName] = (byCustomerCount[tx.customerName] ?? 0) + 1;
    }

    if (byCustomerAmount.isEmpty) {
      return 'Customer Insights\nNo transactions found for selected filters.';
    }

    final customers = byCustomerAmount.keys.toList()
      ..sort((a, b) => (byCustomerAmount[b] ?? 0).compareTo(byCustomerAmount[a] ?? 0));

    final buffer = StringBuffer()
      ..writeln('Customer Insights')
      ..writeln('Top Customers by Transaction Value:');

    for (final name in customers.take(5)) {
      buffer.writeln(
        '- $name: ₹${(byCustomerAmount[name] ?? 0).toStringAsFixed(2)} across ${byCustomerCount[name] ?? 0} transactions',
      );
    }
    return buffer.toString();
  }

  String _buildCategoryWiseContent(List<Transaction> transactions) {
    final received = transactions.where((t) => t.isReceived).toList();
    final given = transactions.where((t) => t.isGiven).toList();

    final receivedTotal = received.fold<double>(0, (sum, t) => sum + t.amount);
    final givenTotal = given.fold<double>(0, (sum, t) => sum + t.amount);

    return [
      'Category-wise Report (Transaction Type)',
      'Received Category: ${received.length} transactions, ₹${receivedTotal.toStringAsFixed(2)}',
      'Given Category: ${given.length} transactions, ₹${givenTotal.toStringAsFixed(2)}',
      'Net Category Difference: ₹${(receivedTotal - givenTotal).toStringAsFixed(2)}',
    ].join('\n');
  }
}
