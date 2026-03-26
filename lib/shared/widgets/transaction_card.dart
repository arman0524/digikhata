import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';
import '../../features/transactions/data/models/transaction_model.dart';

class TransactionCard extends StatelessWidget {
  final Transaction transaction;
  final VoidCallback? onTap;
  final bool showDivider;

  const TransactionCard({
    super.key,
    required this.transaction,
    this.onTap,
    this.showDivider = true,
  });

  @override
  Widget build(BuildContext context) {
    final isReceived = transaction.isReceived;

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
                horizontal: AppDimensions.paddingS,
              ),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final isCompact = constraints.maxWidth < 400;
                  return _buildContent(isReceived, isCompact);
                },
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

  Widget _buildContent(bool isReceived, bool isCompact) {
    if (isCompact) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _buildIcon(isReceived),
              const SizedBox(width: AppDimensions.paddingS),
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
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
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
          const SizedBox(height: 4),
          Row(
            children: [
              const SizedBox(width: 44), // Align with text above
              Icon(
                Icons.calendar_today_outlined,
                size: 10,
                color: AppColors.textSecondary.withValues(alpha: 0.7),
              ),
              const SizedBox(width: 3),
              Text(
                '${transaction.formattedDate} \u2022 ${transaction.formattedTime}',
                style: TextStyle(
                  fontSize: 10,
                  color: AppColors.textSecondary.withValues(alpha: 0.7),
                ),
              ),
              const SizedBox(width: AppDimensions.paddingS),
              _buildPaymentBadge(),
            ],
          ),
        ],
      );
    }

    return Row(
      children: [
        _buildIcon(isReceived),
        const SizedBox(width: AppDimensions.paddingM),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                transaction.customerName,
                style: const TextStyle(
                  fontSize: AppDimensions.fontM,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              if (transaction.description != null)
                Text(
                  transaction.description!,
                  style: const TextStyle(
                    fontSize: AppDimensions.fontS,
                    color: AppColors.textSecondary,
                  ),
                ),
              const SizedBox(height: AppDimensions.paddingXS),
              Row(
                children: [
                  Icon(
                    Icons.calendar_today_outlined,
                    size: 12,
                    color: AppColors.textSecondary.withValues(alpha: 0.7),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${transaction.formattedDate} \u2022 ${transaction.formattedTime}',
                    style: TextStyle(
                      fontSize: AppDimensions.fontXS,
                      color: AppColors.textSecondary.withValues(alpha: 0.7),
                    ),
                  ),
                  const SizedBox(width: AppDimensions.paddingM),
                  _buildPaymentBadge(),
                ],
              ),
            ],
          ),
        ),
        Text(
          '${isReceived ? '+' : '-'}\u20B9${_formatAmount(transaction.amount)}',
          style: TextStyle(
            fontSize: AppDimensions.fontL,
            fontWeight: FontWeight.bold,
            color: isReceived ? AppColors.success : AppColors.error,
          ),
        ),
      ],
    );
  }

  Widget _buildIcon(bool isReceived) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: (isReceived ? AppColors.success : AppColors.warning).withValues(
          alpha: 0.1,
        ),
        borderRadius: BorderRadius.circular(AppDimensions.radiusS + 2),
      ),
      child: Icon(
        isReceived ? Icons.south_west : Icons.north_east,
        color: isReceived ? AppColors.success : AppColors.warning,
        size: 18,
      ),
    );
  }

  Widget _buildPaymentBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.paddingS,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(AppDimensions.radiusS),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Text(
        transaction.paymentMethodLabel,
        style: const TextStyle(
          fontSize: AppDimensions.fontXS,
          fontWeight: FontWeight.w500,
          color: AppColors.textPrimary,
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
