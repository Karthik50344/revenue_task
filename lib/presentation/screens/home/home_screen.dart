import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/responsive.dart';
import '../../../core/constants/app_constants.dart';
import '../../bloc/auth/auth_bloc.dart';
import '../../bloc/auth/auth_event.dart';
import '../../bloc/auth/auth_state.dart';
import '../../bloc/wallet/wallet_bloc.dart';
import '../../bloc/wallet/wallet_event.dart';
import '../../bloc/wallet/wallet_state.dart';
import '../../widgets/cards/balance_card.dart';
import '../../widgets/cards/stats_card.dart';
import '../../widgets/cards/quick_action_button.dart';
import '../../widgets/common/no_internet_widget.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    // Load wallet data when home screen mounts
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authState = context.read<AuthBloc>().state;
      if (authState is Authenticated) {
        context.read<WalletBloc>().add(LoadWallet(authState.user.id));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is Unauthenticated) {
          context.go('/login');
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            AppConstants.appName,
            style: AppTextStyles.h5.copyWith(fontWeight: FontWeight.bold),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.notifications_outlined),
              onPressed: () {
                // TODO: Navigate to notifications in Phase 4
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Notifications coming soon!'),
                    duration: Duration(seconds: 2),
                  ),
                );
              },
            ),
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert),
              onSelected: (value) {
                if (value == 'logout') {
                  _showLogoutDialog(context);
                } else if (value == 'profile') {
                  // TODO: Navigate to profile
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Profile coming in future update!'),
                      duration: Duration(seconds: 2),
                    ),
                  );
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'profile',
                  child: Row(
                    children: [
                      Icon(Icons.person_outline),
                      SizedBox(width: 8),
                      Text('Profile'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'logout',
                  child: Row(
                    children: [
                      Icon(Icons.logout, color: AppColors.error),
                      SizedBox(width: 8),
                      Text('Logout', style: TextStyle(color: AppColors.error)),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
        body: BlocBuilder<AuthBloc, AuthState>(
          builder: (context, state) {
            if (state is! Authenticated) {
              return const Center(child: CircularProgressIndicator());
            }
            return BlocBuilder<WalletBloc, WalletState>(
              builder: (context, walletState) {
                final balance = walletState is WalletLoaded
                    ? walletState.wallet.balance
                    : 0.0;
                final totalEarned = walletState is WalletLoaded
                    ? walletState.wallet.totalEarned
                    : 0.0;

                return RefreshIndicator(
                  onRefresh: () async {
                    context
                        .read<WalletBloc>()
                        .add(RefreshWallet(state.user.id));
                  },
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: Responsive.padding(context),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildWelcomeSection(state.user.name),
                        const SizedBox(height: 24),
                        BalanceCard(
                          balance: balance,
                          onWithdraw: () => context.push('/wallet'),
                        ),
                        const SizedBox(height: 24),
                        _buildStatsGrid(context, totalEarned),
                        const SizedBox(height: 24),
                        _buildQuickActions(context),
                        const SizedBox(height: 24),
                        _buildSectionHeader('Recent Activity'),
                        const SizedBox(height: 12),
                        _buildRecentActivity(walletState),
                        const SizedBox(height: 24),
                        _buildInfoCard(),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildWelcomeSection(String userName) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Welcome back,',
          style: AppTextStyles.bodyLarge.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          userName,
          style: AppTextStyles.h3.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildStatsGrid(BuildContext context, double totalEarned) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isSmallScreen = constraints.maxWidth < 400;
        return GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: isSmallScreen ? 2 : 2,
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
          childAspectRatio: isSmallScreen ? 1.3 : 1.4,
          children: [
            StatsCard(
              title: 'Tasks Today',
              value: '0/10',
              icon: Icons.task_alt,
              color: AppColors.primary,
              onTap: () => context.push('/tasks'),
            ),
            StatsCard(
              title: 'Current Points',
              value: '0',
              icon: Icons.stars,
              color: AppColors.secondary,
            ),
            StatsCard(
              title: 'Total Earned',
              value: '${AppConstants.currency}${totalEarned.toStringAsFixed(2)}',
              icon: Icons.account_balance_wallet,
              color: AppColors.success,
              onTap: () => context.push('/wallet'),
            ),
            StatsCard(
              title: 'Tasks Completed',
              value: '0',
              icon: Icons.check_circle,
              color: AppColors.info,
            ),
          ],
        );
      },
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader('Quick Actions'),
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            QuickActionButton(
              label: 'View Tasks',
              icon: Icons.list_alt,
              color: AppColors.primary,
              onTap: () => context.push('/tasks'),
            ),
            QuickActionButton(
              label: 'My Wallet',
              icon: Icons.account_balance_wallet,
              color: AppColors.secondary,
              onTap: () => context.push('/wallet'),
            ),
            QuickActionButton(
              label: 'History',
              icon: Icons.history,
              color: AppColors.info,
              onTap: () => context.push('/wallet'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildRecentActivity(WalletState walletState) {
    if (walletState is WalletLoaded && walletState.transactions.isNotEmpty) {
      final recent = walletState.transactions.take(3).toList();
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
                color: AppColors.shadow,
                blurRadius: 8,
                offset: const Offset(0, 2))
          ],
        ),
        child: Column(
          children: [
            for (int i = 0; i < recent.length; i++) ...[
              _buildActivityItem(
                icon: recent[i].isWithdrawal
                    ? Icons.arrow_upward
                    : Icons.arrow_downward,
                title: recent[i].isWithdrawal ? 'Withdrawal' : 'Task Earning',
                subtitle:
                '${AppConstants.currency}${recent[i].amount.toStringAsFixed(2)} · ${recent[i].status}',
                color: recent[i].isWithdrawal
                    ? AppColors.warning
                    : AppColors.success,
              ),
              if (i < recent.length - 1) const Divider(height: 20),
            ],
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: AppColors.shadow,
              blurRadius: 8,
              offset: const Offset(0, 2))
        ],
      ),
      child: Column(
        children: [
          _buildActivityItem(
            icon: Icons.info_outline,
            title: 'Getting Started',
            subtitle: 'Complete your first task to start earning!',
            color: AppColors.info,
          ),
          const Divider(height: 24),
          _buildActivityItem(
            icon: Icons.check_circle_outline,
            title: 'Account Verified',
            subtitle: 'Your account is ready to go',
            color: AppColors.success,
          ),
        ],
      ),
    );
  }

  Widget _buildActivityItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: color, size: 24),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTextStyles.labelLarge,
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInfoCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.infoLight,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.info.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.info_outline,
            color: AppColors.info,
            size: 24,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'How It Works',
                  style: AppTextStyles.labelLarge.copyWith(
                    color: AppColors.info,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Complete tasks daily to earn points. At month end, 70% of ad revenue is shared based on your points!',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: AppTextStyles.h5.copyWith(
        fontWeight: FontWeight.bold,
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              context.read<AuthBloc>().add(SignOutRequested());
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
            ),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }
}