import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/responsive.dart';
import '../../../data/models/transaction_model.dart';
import '../../bloc/auth/auth_state.dart';
import '../../bloc/auth/auth_bloc.dart';
import '../../bloc/wallet/wallet_bloc.dart';
import '../../bloc/wallet/wallet_event.dart';
import '../../bloc/wallet/wallet_state.dart';
import '../../widgets/cards/balance_card.dart';
import '../../widgets/common/loading_widget.dart';
import '../../widgets/common/no_internet_widget.dart';
import '../../widgets/transaction_item.dart';
import '../../widgets/withdraw_bottom_sheet.dart';

class WalletScreen extends StatefulWidget {
  const WalletScreen({super.key});

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _activeFilter = 'all';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadWallet();
  }

  void _loadWallet() {
    final authState = context.read<AuthBloc>().state;
    if (authState is Authenticated) {
      context.read<WalletBloc>().add(LoadWallet(authState.user.id));
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _showWithdrawSheet(double balance) {
    final authState = context.read<AuthBloc>().state;
    if (authState is! Authenticated) return;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => BlocProvider.value(
        value: context.read<WalletBloc>(),
        child: WithdrawBottomSheet(
          availableBalance: balance,
          userId: authState.user.id,
        ),
      ),
    );
  }

  List<TransactionModel> _filteredTransactions(
      List<TransactionModel> transactions) {
    switch (_activeFilter) {
      case 'earnings':
        return transactions
            .where((t) => t.type == AppConstants.transactionTypeEarning)
            .toList();
      case 'withdrawals':
        return transactions
            .where((t) => t.type == AppConstants.transactionTypeWithdrawal)
            .toList();
      default:
        return transactions;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('My Wallet', style: AppTextStyles.h5),
        centerTitle: true,
      ),
      body: BlocConsumer<WalletBloc, WalletState>(
        listener: (context, state) {
          if (state is WithdrawalSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Row(children: [
                  Icon(Icons.check_circle, color: AppColors.white),
                  SizedBox(width: 8),
                  Text(AppConstants.withdrawalRequestSuccess),
                ]),
                backgroundColor: AppColors.success,
              ),
            );
          } else if (state is WithdrawalError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.error,
              ),
            );
          }
        },
        builder: (context, state) {
          if (state is WalletLoading || state is WithdrawalLoading) {
            return const LoadingWidget(message: 'Loading wallet...');
          }

          if (state is WalletError) {
            return state.message.contains('internet')
                ? NoInternetWidget(onRetry: _loadWallet)
                : Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline,
                      size: 64, color: AppColors.error),
                  const SizedBox(height: 16),
                  Text(state.message, style: AppTextStyles.bodyMedium),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: _loadWallet,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          if (state is WalletLoaded) {
            final filtered = _filteredTransactions(state.transactions);
            return RefreshIndicator(
              onRefresh: () async {
                final authState = context.read<AuthBloc>().state;
                if (authState is Authenticated) {
                  context
                      .read<WalletBloc>()
                      .add(RefreshWallet(authState.user.id));
                }
              },
              child: CustomScrollView(
                slivers: [
                  // Balance + Stats
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: Responsive.padding(context),
                      child: Column(
                        children: [
                          BalanceCard(
                            balance: state.wallet.balance,
                            onWithdraw: () =>
                                _showWithdrawSheet(state.wallet.balance),
                          ),
                          const SizedBox(height: 20),
                          _buildSummaryRow(state.wallet.totalEarned,
                              state.wallet.totalWithdrawn),
                          const SizedBox(height: 20),
                          _buildFilterChips(),
                          const SizedBox(height: 8),
                        ],
                      ),
                    ),
                  ),

                  // Transactions header
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Transactions',
                              style: AppTextStyles.h5
                                  .copyWith(fontWeight: FontWeight.bold)),
                          Text('${filtered.length} records',
                              style: AppTextStyles.bodySmall.copyWith(
                                  color: AppColors.textSecondary)),
                        ],
                      ),
                    ),
                  ),

                  // Empty state
                  if (filtered.isEmpty)
                    SliverFillRemaining(
                      child: _buildEmptyTransactions(),
                    )
                  else
                  // Transaction list
                    SliverList(
                      delegate: SliverChildBuilderDelegate(
                            (ctx, i) {
                          final tx = filtered[i];
                          final showDate = i == 0 ||
                              !_isSameDay(
                                  tx.createdAt, filtered[i - 1].createdAt);
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (showDate)
                                Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                      16, 12, 16, 4),
                                  child: Text(
                                    _formatDateHeader(tx.createdAt),
                                    style: AppTextStyles.labelSmall.copyWith(
                                        color: AppColors.textTertiary,
                                        letterSpacing: 1.2),
                                  ),
                                ),
                              TransactionItem(transaction: tx),
                            ],
                          );
                        },
                        childCount: filtered.length,
                      ),
                    ),

                  const SliverToBoxAdapter(child: SizedBox(height: 32)),
                ],
              ),
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildSummaryRow(double totalEarned, double totalWithdrawn) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: AppColors.shadow, blurRadius: 8, offset: const Offset(0, 2))
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildSummaryItem(
              'Total Earned',
              '${AppConstants.currency}${totalEarned.toStringAsFixed(2)}',
              Icons.trending_up,
              AppColors.success,
            ),
          ),
          Container(width: 1, height: 48, color: AppColors.divider),
          Expanded(
            child: _buildSummaryItem(
              'Total Withdrawn',
              '${AppConstants.currency}${totalWithdrawn.toStringAsFixed(2)}',
              Icons.payments_outlined,
              AppColors.warning,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryItem(
      String label, String value, IconData icon, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(height: 6),
        Text(value,
            style: AppTextStyles.h5
                .copyWith(color: color, fontWeight: FontWeight.bold)),
        const SizedBox(height: 2),
        Text(label,
            style:
            AppTextStyles.caption.copyWith(color: AppColors.textSecondary)),
      ],
    );
  }

  Widget _buildFilterChips() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _chip('All', 'all'),
          const SizedBox(width: 8),
          _chip('Earnings', 'earnings'),
          const SizedBox(width: 8),
          _chip('Withdrawals', 'withdrawals'),
        ],
      ),
    );
  }

  Widget _chip(String label, String value) {
    final selected = _activeFilter == value;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => setState(() => _activeFilter = value),
      selectedColor: AppColors.primary,
      labelStyle: AppTextStyles.labelMedium.copyWith(
          color: selected ? AppColors.white : AppColors.textSecondary),
    );
  }

  Widget _buildEmptyTransactions() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.background,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.receipt_long,
                size: 64, color: AppColors.textTertiary),
          ),
          const SizedBox(height: 16),
          Text('No transactions yet', style: AppTextStyles.h5),
          const SizedBox(height: 8),
          Text(
            'Complete tasks to start earning!',
            style:
            AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  String _formatDateHeader(DateTime date) {
    final now = DateTime.now();
    if (_isSameDay(date, now)) return 'TODAY';
    if (_isSameDay(date, now.subtract(const Duration(days: 1)))) return 'YESTERDAY';
    return DateFormat('MMM dd, yyyy').format(date).toUpperCase();
  }
}