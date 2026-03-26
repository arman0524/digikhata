import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';
import '../../core/utils/theme_helper.dart';
import '../../features/dashboard/data/models/customer_model.dart';

class CustomerTile extends StatelessWidget {
  final Customer customer;
  final VoidCallback? onTap;

  const CustomerTile({super.key, required this.customer, this.onTap});

  @override
  Widget build(BuildContext context) {
    final isToReceive = customer.toReceive;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppDimensions.radiusM),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          vertical: AppDimensions.paddingS + 4,
          horizontal: AppDimensions.paddingS,
        ),
        child: Row(
          children: [
            _buildAvatar(),
            const SizedBox(width: AppDimensions.paddingM),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    customer.name,
                    style: TextStyle(
                      fontSize: AppDimensions.fontS,
                      fontWeight: FontWeight.w600,
                      color: ThemeHelper.getTextPrimaryColor(context),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    isToReceive ? 'To Receive' : 'To Pay',
                    style: TextStyle(
                      fontSize: AppDimensions.fontXS,
                      color: isToReceive ? AppColors.success : AppColors.error,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              '₹${_formatAmount(customer.balance)}',
              style: TextStyle(
                fontSize: AppDimensions.fontS,
                fontWeight: FontWeight.w600,
                color: ThemeHelper.getTextPrimaryColor(context),
              ),
            ),
          ],
        ),
      ),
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
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: colors[colorIndex.abs()],
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Text(
          customer.initials[0],
          style: const TextStyle(
            color: AppColors.white,
            fontWeight: FontWeight.w600,
            fontSize: AppDimensions.fontS,
          ),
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
}
