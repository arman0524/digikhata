import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';
import '../../features/dashboard/data/models/customer_model.dart';

class CustomerCard extends StatelessWidget {
  final Customer customer;
  final VoidCallback? onViewDetails;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final VoidCallback? onTap;
  final bool showDivider;

  const CustomerCard({
    super.key,
    required this.customer,
    this.onViewDetails,
    this.onEdit,
    this.onDelete,
    this.onTap,
    this.showDivider = true,
  });

  @override
  Widget build(BuildContext context) {
    final isToReceive = customer.toReceive;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                vertical: AppDimensions.paddingS,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildCustomerInfo(isToReceive),
                  const SizedBox(height: AppDimensions.paddingS),
                  _buildActionButtons(),
                ],
              ),
            ),
          ),
        ),
        if (showDivider)
          Divider(
            color: AppColors.borderLight.withValues(alpha: 0.5),
            height: 1,
          ),
      ],
    );
  }

  Widget _buildCustomerInfo(bool isToReceive) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompact = constraints.maxWidth < 400;

        if (isCompact) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _buildAvatar(),
                  const SizedBox(width: AppDimensions.paddingS),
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
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (customer.phone != null)
                          _buildInfoRow(Icons.phone_outlined, customer.phone!),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppDimensions.paddingS),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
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
                          borderRadius: BorderRadius.circular(
                            AppDimensions.radiusS,
                          ),
                        ),
                        child: Text(
                          isToReceive ? 'To Receive' : 'To Pay',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: isToReceive
                                ? AppColors.success
                                : AppColors.error,
                          ),
                        ),
                      ),
                      if (customer.lastTransactionDate != null)
                        Padding(
                          padding: const EdgeInsets.only(
                            left: AppDimensions.paddingS,
                          ),
                          child: Text(
                            'Last: ${_formatDate(customer.lastTransactionDate!)}',
                            style: const TextStyle(
                              fontSize: AppDimensions.fontXS,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                    ],
                  ),
                  Text(
                    '\u20B9${_formatAmount(customer.balance)}',
                    style: TextStyle(
                      fontSize: AppDimensions.fontL,
                      fontWeight: FontWeight.bold,
                      color: isToReceive ? AppColors.success : AppColors.error,
                    ),
                  ),
                ],
              ),
            ],
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildAvatar(),
            const SizedBox(width: AppDimensions.paddingM),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    customer.name,
                    style: const TextStyle(
                      fontSize: AppDimensions.fontM,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: AppDimensions.paddingXS),
                  if (customer.phone != null)
                    _buildInfoRow(Icons.phone_outlined, customer.phone!),
                  if (customer.email != null)
                    _buildInfoRow(Icons.email_outlined, customer.email!),
                  if (customer.address != null)
                    _buildInfoRow(
                      Icons.location_on_outlined,
                      customer.address!,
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
                    vertical: AppDimensions.paddingXS,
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
                const SizedBox(height: AppDimensions.paddingS),
                Text(
                  '\u20B9${_formatAmount(customer.balance)}',
                  style: TextStyle(
                    fontSize: AppDimensions.fontL,
                    fontWeight: FontWeight.bold,
                    color: isToReceive ? AppColors.success : AppColors.error,
                  ),
                ),
                if (customer.lastTransactionDate != null)
                  Padding(
                    padding: const EdgeInsets.only(
                      top: AppDimensions.paddingXS,
                    ),
                    child: Text(
                      'Last: ${_formatDate(customer.lastTransactionDate!)}',
                      style: const TextStyle(
                        fontSize: AppDimensions.fontXS,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _buildAvatar() {
    final colors = [
      AppColors.primaryPurple,
      AppColors.success,
      AppColors.warning,
      AppColors.error,
      const Color(0xFF3B82F6),
    ];
    final colorIndex = customer.name.hashCode % colors.length;

    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        color: colors[colorIndex.abs()],
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Text(
          customer.initials[0],
          style: const TextStyle(
            color: AppColors.white,
            fontWeight: FontWeight.bold,
            fontSize: AppDimensions.fontM,
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Row(
        children: [
          Icon(icon, size: 12, color: AppColors.textSecondary),
          const SizedBox(width: 4),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 11,
                color: AppColors.textSecondary,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompact = constraints.maxWidth < 350;
        final isVeryCompact = constraints.maxWidth < 280;

        if (isVeryCompact) {
          return Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              _buildIconButton(
                icon: Icons.visibility_outlined,
                tooltip: 'View Details',
                onTap: onViewDetails,
              ),
              const SizedBox(width: AppDimensions.paddingS),
              _buildIconButton(
                icon: Icons.edit_outlined,
                tooltip: 'Edit',
                onTap: onEdit,
              ),
              const SizedBox(width: AppDimensions.paddingS),
              _buildIconButton(
                icon: Icons.delete_outline,
                tooltip: 'Delete',
                color: AppColors.error,
                onTap: onDelete,
              ),
            ],
          );
        }

        if (isCompact) {
          return Wrap(
            spacing: AppDimensions.paddingS,
            runSpacing: AppDimensions.paddingS,
            children: [
              _buildActionButton(
                icon: Icons.visibility_outlined,
                label: 'View',
                onTap: onViewDetails,
              ),
              _buildActionButton(
                icon: Icons.edit_outlined,
                label: 'Edit',
                onTap: onEdit,
              ),
              _buildActionButton(
                icon: Icons.delete_outline,
                label: 'Delete',
                color: AppColors.error,
                onTap: onDelete,
              ),
            ],
          );
        }

        return Row(
          children: [
            _buildActionButton(
              icon: Icons.visibility_outlined,
              label: 'View Details',
              onTap: onViewDetails,
            ),
            const SizedBox(width: AppDimensions.paddingM),
            _buildActionButton(
              icon: Icons.edit_outlined,
              label: 'Edit',
              onTap: onEdit,
            ),
            const SizedBox(width: AppDimensions.paddingM),
            _buildActionButton(
              icon: Icons.delete_outline,
              label: 'Delete',
              color: AppColors.error,
              onTap: onDelete,
            ),
          ],
        );
      },
    );
  }

  Widget _buildIconButton({
    required IconData icon,
    required String tooltip,
    Color? color,
    VoidCallback? onTap,
  }) {
    final buttonColor = color ?? AppColors.textSecondary;

    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppDimensions.radiusS),
        child: Container(
          padding: const EdgeInsets.all(AppDimensions.paddingS),
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.borderLight),
            borderRadius: BorderRadius.circular(AppDimensions.radiusS),
          ),
          child: Icon(icon, size: 18, color: buttonColor),
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    Color? color,
    VoidCallback? onTap,
  }) {
    final buttonColor = color ?? AppColors.textSecondary;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppDimensions.radiusS),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.paddingS,
          vertical: AppDimensions.paddingXS,
        ),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.borderLight),
          borderRadius: BorderRadius.circular(AppDimensions.radiusS),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: buttonColor),
            const SizedBox(width: AppDimensions.paddingXS),
            Text(
              label,
              style: TextStyle(
                fontSize: AppDimensions.fontXS,
                fontWeight: FontWeight.w500,
                color: buttonColor,
              ),
            ),
          ],
        ),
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

  String _formatDate(DateTime dateTime) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final date = DateTime(dateTime.year, dateTime.month, dateTime.day);

    if (date == today) {
      return 'Today';
    } else if (date == yesterday) {
      return 'Yesterday';
    } else {
      final diff = today.difference(date).inDays;
      if (diff < 7) {
        return '$diff days ago';
      }
      return '${dateTime.day}/${dateTime.month}/${dateTime.year}';
    }
  }
}
