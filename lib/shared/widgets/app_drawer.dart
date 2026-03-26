import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:share_plus/share_plus.dart';
import 'dart:convert';
import 'dart:typed_data';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';
import '../../core/utils/theme_helper.dart';
import '../../core/state/app_state.dart';
import '../../core/services/backup_service.dart';

enum NavItem { dashboard, customers, transactions, search, reports, backup }

class AppDrawer extends StatelessWidget {
  final NavItem selectedItem;
  final Function(NavItem) onItemSelected;
  final VoidCallback onLogout;

  const AppDrawer({
    super.key,
    required this.selectedItem,
    required this.onItemSelected,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: ThemeHelper.getCardBackgroundColor(context),
      child: SafeArea(
        child: Column(
          children: [
            _buildHeader(context),
            const SizedBox(height: AppDimensions.paddingM),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.paddingM,
                ),
                children: [
                  _buildNavItem(
                    context: context,
                    icon: Icons.dashboard_outlined,
                    selectedIcon: Icons.dashboard,
                    label: 'Dashboard',
                    item: NavItem.dashboard,
                  ),
                  _buildNavItem(
                    context: context,
                    icon: Icons.people_outline,
                    selectedIcon: Icons.people,
                    label: 'Customers',
                    item: NavItem.customers,
                  ),
                  _buildNavItem(
                    context: context,
                    icon: Icons.receipt_long_outlined,
                    selectedIcon: Icons.receipt_long,
                    label: 'Transactions',
                    item: NavItem.transactions,
                  ),
                  _buildNavItem(
                    context: context,
                    icon: Icons.search_outlined,
                    selectedIcon: Icons.search,
                    label: 'Search',
                    item: NavItem.search,
                  ),
                  _buildNavItem(
                    context: context,
                    icon: Icons.description_outlined,
                    selectedIcon: Icons.description,
                    label: 'Reports',
                    item: NavItem.reports,
                  ),
                  _buildNavItem(
                    context: context,
                    icon: Icons.backup_outlined,
                    selectedIcon: Icons.backup,
                    label: 'Backup',
                    item: NavItem.backup,
                  ),
                ],
              ),
            ),
            _buildLogoutButton(),
            const SizedBox(height: AppDimensions.paddingM),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.paddingM),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: ThemeHelper.getCardBackgroundColor(context),
              borderRadius: BorderRadius.circular(AppDimensions.radiusM),
              border: Border.all(color: ThemeHelper.getBorderColor(context)),
            ),
            clipBehavior: Clip.antiAlias,
            child: Image.asset(
              'assets/images/logo.png',
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return const Icon(
                  Icons.phone_android,
                  color: AppColors.primaryPurple,
                  size: 20,
                );
              },
            ),
          ),
          const SizedBox(width: AppDimensions.paddingM),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'DigiKhata',
                style: TextStyle(
                  fontSize: AppDimensions.fontL,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryPurple,
                ),
              ),
              Text(
                'Smart Accounting',
                style: TextStyle(
                  fontSize: AppDimensions.fontXS,
                  color: AppColors.textSecondary.withValues(alpha: 0.8),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem({
    required BuildContext context,
    required IconData icon,
    required IconData selectedIcon,
    required String label,
    required NavItem item,
  }) {
    final isSelected = selectedItem == item;

    return Container(
      margin: const EdgeInsets.only(bottom: AppDimensions.paddingXS),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            if (item == NavItem.backup) {
              final rootContext = Navigator.of(
                context,
                rootNavigator: true,
              ).context;
              Navigator.pop(context);
              _showBackupSheet(rootContext);
              return;
            }
            onItemSelected(item);
          },
          borderRadius: BorderRadius.circular(AppDimensions.radiusM),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.paddingM,
              vertical: AppDimensions.paddingM,
            ),
            decoration: BoxDecoration(
              color: isSelected ? AppColors.primaryPurple : Colors.transparent,
              borderRadius: BorderRadius.circular(AppDimensions.radiusM),
            ),
            child: Row(
              children: [
                Icon(
                  isSelected ? selectedIcon : icon,
                  color: isSelected ? AppColors.white : AppColors.textSecondary,
                  size: 22,
                ),
                const SizedBox(width: AppDimensions.paddingM),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: AppDimensions.fontS,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                    color: isSelected
                        ? AppColors.white
                        : AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _showBackupSheet(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppDimensions.radiusL),
        ),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppDimensions.paddingM),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: const Icon(Icons.upload_file_outlined),
                  title: const Text('Export Backup'),
                  subtitle: const Text('Share your customer and transaction data'),
                  onTap: () async {
                    Navigator.pop(sheetContext);
                    await _exportBackup(context);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.restore_outlined),
                  title: const Text('Restore Backup'),
                  subtitle: const Text('Import data from a backup JSON file'),
                  onTap: () async {
                    Navigator.pop(sheetContext);
                    await _restoreBackup(context);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _exportBackup(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final business = appState.currentBusiness;

    if (business == null) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Business data is not loaded yet.')),
      );
      return;
    }

    try {
      final backupJson = BackupService.createBackupJson(
        business: business,
        customers: appState.customers,
        transactions: appState.transactions,
      );

      final now = DateTime.now();
      final fileName =
          'digikhata-backup-${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}-${now.hour.toString().padLeft(2, '0')}${now.minute.toString().padLeft(2, '0')}${now.second.toString().padLeft(2, '0')}.json';

      final bytes = Uint8List.fromList(utf8.encode(backupJson));
      final file = XFile.fromData(
        bytes,
        mimeType: 'application/json',
        name: fileName,
      );

      await Share.shareXFiles(
        [file],
        text: 'DigiKhata backup ($fileName)',
        subject: 'DigiKhata Backup',
      );

      messenger.showSnackBar(
        SnackBar(
          content: Text(
            'Backup ready: ${appState.customers.length} customers, ${appState.transactions.length} transactions',
          ),
        ),
      );
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text('Backup export failed: $e')),
      );
    }
  }

  Future<void> _restoreBackup(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);

    final selected = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['json'],
      withData: true,
    );

    if (selected == null || selected.files.isEmpty) {
      return;
    }

    final data = selected.files.first.bytes;
    if (data == null) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Unable to read selected backup file.')),
      );
      return;
    }

    if (!context.mounted) {
      return;
    }

    final shouldRestore = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Restore Backup'),
          content: const Text(
            'This will replace your current customers and transactions with backup data. Continue?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Restore'),
            ),
          ],
        );
      },
    );

    if (shouldRestore != true) {
      return;
    }

    final businessId = appState.businessId;
    if (businessId.isEmpty) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Business is not loaded. Please retry.')),
      );
      return;
    }

    try {
      final backupJson = utf8.decode(data);
      final result = await BackupService.restoreBackupJson(
        backupJson: backupJson,
        businessId: businessId,
      );

      await appState.refresh();

      messenger.showSnackBar(
        SnackBar(
          content: Text(
            'Restore complete: ${result.restoredCustomers} customers, ${result.restoredTransactions} transactions, ${result.skippedTransactions} skipped',
          ),
        ),
      );
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text('Restore failed: $e')),
      );
    }
  }

  Widget _buildLogoutButton() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppDimensions.paddingM),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onLogout,
          borderRadius: BorderRadius.circular(AppDimensions.radiusM),
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.paddingM,
              vertical: AppDimensions.paddingM,
            ),
            child: const Row(
              children: [
                Icon(Icons.logout, color: AppColors.textSecondary, size: 22),
                SizedBox(width: AppDimensions.paddingM),
                Text(
                  'Logout',
                  style: TextStyle(
                    fontSize: AppDimensions.fontS,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
