import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../data/models/transaction_model.dart';

class TransactionItem extends StatelessWidget {
  final TransactionModel transaction;

  const TransactionItem({super.key, required this.transaction});

  @override
  Widget build(BuildContext context) {
    final isEarning = transaction.isEarning || transaction.isBonus;
    final color = _statusColor();
    final icon = _icon();

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
              color: AppColors.shadowLight,
              blurRadius: 4,
              offset: const Offset(0, 1))
        ],
      ),
      child: Row(
        children: [
          // Icon
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 12),

          // Description + Date
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  transaction.description.isNotEmpty
                      ? transaction.description
                      : _defaultDescription(),
                  style: AppTextStyles.labelLarge,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 3),
                Row(
                  children: [
                    Text(
                      DateFormat('hh:mm a').format(transaction.createdAt),
                      style: AppTextStyles.caption
                          .copyWith(color: AppColors.textTertiary),
                    ),
                    const SizedBox(width: 8),
                    _buildStatusBadge(),
                  ],
                ),
              ],
            ),
          ),

          // Amount
          Text(
            '${isEarning ? '+' : '-'}${AppConstants.currency}${transaction.amount.toStringAsFixed(2)}',
            style: AppTextStyles.labelLarge.copyWith(
              color: isEarning ? AppColors.success : AppColors.error,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge() {
    Color badgeColor;
    String label;

    if (transaction.isCompleted) {
      badgeColor = AppColors.success;
      label = 'Completed';
    } else if (transaction.isPending) {
      badgeColor = AppColors.warning;
      label = 'Pending';
    } else {
      badgeColor = AppColors.error;
      label = 'Failed';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: badgeColor.withOpacity(0.12),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        label,
        style: AppTextStyles.caption
            .copyWith(color: badgeColor, fontWeight: FontWeight.w600),
      ),
    );
  }

  Color _statusColor() {
    if (transaction.isEarning || transaction.isBonus) return AppColors.success;
    if (transaction.isWithdrawal) return AppColors.warning;
    return AppColors.primary;
  }

  IconData _icon() {
    if (transaction.isBonus) return Icons.card_giftcard;
    if (transaction.isEarning) return Icons.arrow_downward_rounded;
    if (transaction.isWithdrawal) return Icons.arrow_upward_rounded;
    return Icons.swap_horiz;
  }

  String _defaultDescription() {
    if (transaction.isBonus) return 'Bonus reward';
    if (transaction.isEarning) return 'Task earnings';
    if (transaction.isWithdrawal) return 'Withdrawal';
    return 'Transaction';
  }
}