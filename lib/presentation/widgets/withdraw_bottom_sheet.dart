import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/validators.dart';
import '../bloc/wallet/wallet_bloc.dart';
import '../bloc/wallet/wallet_event.dart';
import 'common/custom_buttons.dart';

class WithdrawBottomSheet extends StatefulWidget {
  final double availableBalance;
  final String userId;

  const WithdrawBottomSheet({
    super.key,
    required this.availableBalance,
    required this.userId,
  });

  @override
  State<WithdrawBottomSheet> createState() => _WithdrawBottomSheetState();
}

class _WithdrawBottomSheetState extends State<WithdrawBottomSheet> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _paymentDetailsController = TextEditingController();
  String _selectedMethod = 'PayPal';
  final List<String> _paymentMethods = ['PayPal', 'Bank Transfer', 'Crypto'];

  @override
  void dispose() {
    _amountController.dispose();
    _paymentDetailsController.dispose();
    super.dispose();
  }

  void _handleWithdraw() {
    if (_formKey.currentState!.validate()) {
      context.read<WalletBloc>().add(RequestWithdrawal(
        userId: widget.userId,
        amount: double.parse(_amountController.text),
        paymentMethod: _selectedMethod,
        paymentDetails: _paymentDetailsController.text.trim(),
      ));
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Title
            Text('Withdraw Funds', style: AppTextStyles.h4),
            const SizedBox(height: 4),
            Text(
              'Available: ${AppConstants.currency}${widget.availableBalance.toStringAsFixed(2)}',
              style: AppTextStyles.bodyMedium
                  .copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 24),

            // Amount Field
            TextFormField(
              controller: _amountController,
              keyboardType:
              const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: 'Amount',
                prefixIcon: Padding(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                  child: Text(AppConstants.currency,
                      style: AppTextStyles.h5
                          .copyWith(color: AppColors.textSecondary)),
                ),
                prefixIconConstraints:
                const BoxConstraints(minWidth: 0, minHeight: 0),
                hintText: '10.00',
                helperText:
                'Min: ${AppConstants.currency}${AppConstants.minWithdrawalAmount}',
              ),
              validator: (v) =>
                  Validators.validateWithdrawalAmount(v, widget.availableBalance),
            ),
            const SizedBox(height: 16),

            // Payment Method Selector
            Text('Payment Method', style: AppTextStyles.labelLarge),
            const SizedBox(height: 8),
            Row(
              children: _paymentMethods.map((method) {
                final selected = method == _selectedMethod;
                return Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _selectedMethod = method),
                    child: Container(
                      margin: EdgeInsets.only(
                          right: method == _paymentMethods.last ? 0 : 8),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: selected
                            ? AppColors.primary
                            : AppColors.background,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: selected
                              ? AppColors.primary
                              : AppColors.border,
                        ),
                      ),
                      child: Text(
                        method,
                        textAlign: TextAlign.center,
                        style: AppTextStyles.labelSmall.copyWith(
                          color:
                          selected ? AppColors.white : AppColors.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),

            // Payment Details
            TextFormField(
              controller: _paymentDetailsController,
              decoration: InputDecoration(
                labelText: _paymentDetailsLabel(),
                hintText: _paymentDetailsHint(),
                prefixIcon: Icon(_paymentDetailsIcon()),
              ),
              validator: (v) => Validators.validateRequired(
                  v, _paymentDetailsLabel()),
            ),
            const SizedBox(height: 24),

            // Warning Notice
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.warningLight,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline,
                      color: AppColors.warning, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Withdrawals are processed within 3-5 business days.',
                      style: AppTextStyles.caption
                          .copyWith(color: AppColors.textSecondary),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Submit Button
            CustomButton(
              text: 'Request Withdrawal',
              onPressed: _handleWithdraw,
              width: double.infinity,
              icon: Icons.payments,
            ),
          ],
        ),
      ),
    );
  }

  String _paymentDetailsLabel() {
    switch (_selectedMethod) {
      case 'Bank Transfer':
        return 'Bank Account Number';
      case 'Crypto':
        return 'Wallet Address';
      default:
        return 'PayPal Email';
    }
  }

  String _paymentDetailsHint() {
    switch (_selectedMethod) {
      case 'Bank Transfer':
        return 'Enter your bank account number';
      case 'Crypto':
        return 'Enter your wallet address';
      default:
        return 'you@example.com';
    }
  }

  IconData _paymentDetailsIcon() {
    switch (_selectedMethod) {
      case 'Bank Transfer':
        return Icons.account_balance;
      case 'Crypto':
        return Icons.currency_bitcoin;
      default:
        return Icons.email_outlined;
    }
  }
}