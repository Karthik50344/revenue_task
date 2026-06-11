import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/responsive.dart';
import '../../../data/models/user_model.dart';
import '../../bloc/auth/auth_bloc.dart';
import '../../bloc/auth/auth_event.dart';
import '../../bloc/auth/auth_state.dart';
import '../../widgets/common/custom_buttons.dart';
import '../../widgets/common/loading_widget.dart';

class TermsAndConditionsScreen extends StatefulWidget {
  final UserModel user;

  const TermsAndConditionsScreen({
    super.key,
    required this.user,
  });

  @override
  State<TermsAndConditionsScreen> createState() =>
      _TermsAndConditionsScreenState();
}

class _TermsAndConditionsScreenState extends State<TermsAndConditionsScreen> {
  bool _acceptedTerms = false;

  void _handleAccept() {
    if (_acceptedTerms) {
      context.read<AuthBloc>().add(AcceptTermsAndConditions(widget.user.id));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please accept the Terms and Conditions to continue'),
          backgroundColor: AppColors.warning,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(
        title: const Text('Terms and Conditions'),
        centerTitle: true,
      ),
      body: BlocConsumer<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.error,
              ),
            );
          } else if (state is Authenticated) {
            context.go('/home');
          }
        },
        builder: (context, state) {
          if (state is AuthLoading) {
            return const LoadingWidget(message: 'Processing...');
          }

          return SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: Responsive.padding(context),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.successLight,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.check_circle,
                                color: AppColors.success,
                                size: 32,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Welcome, ${widget.user.name}!',
                                      style: AppTextStyles.h6.copyWith(
                                        color: AppColors.success,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'One last step before you start earning',
                                      style: AppTextStyles.bodySmall.copyWith(
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                        const Text(
                          'Terms and Conditions',
                          style: AppTextStyles.h4,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Last updated: February 14, 2026',
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.textTertiary,
                          ),
                        ),
                        const SizedBox(height: 24),
                        _buildTermsSection(
                          '1. Acceptance of Terms',
                          'By accessing and using TaskRevenue, you accept and agree to be bound by these Terms and Conditions.',
                        ),
                        _buildTermsSection(
                          '2. User Accounts',
                          'You are responsible for maintaining the confidentiality of your account credentials and for all activities that occur under your account.',
                        ),
                        _buildTermsSection(
                          '3. Revenue Sharing',
                          '• Monthly revenue from advertisements will be distributed as follows:\n'
                              '  - 30% retained by TaskRevenue for operational costs\n'
                              '  - 70% distributed among active users based on points earned\n'
                              '• Points are earned by completing tasks and watching advertisements\n'
                              '• Revenue distribution occurs at the end of each month',
                        ),
                        _buildTermsSection(
                          '4. Task Completion',
                          '• You must complete tasks honestly and in good faith\n'
                              '• Each user has a daily task limit configured by the platform\n'
                              '• Fraudulent activity will result in account suspension',
                        ),
                        _buildTermsSection(
                          '5. Withdrawals',
                          '• Minimum withdrawal amount: \$10.00\n'
                              '• Withdrawal requests are processed within 3-5 business days\n'
                              '• You must provide valid payment information',
                        ),
                        _buildTermsSection(
                          '6. Prohibited Activities',
                          '• Using bots or automated systems\n'
                              '• Creating multiple accounts\n'
                              '• Manipulating the point system\n'
                              '• Any fraudulent or deceptive practices',
                        ),
                        _buildTermsSection(
                          '7. Account Termination',
                          'We reserve the right to suspend or terminate accounts that violate these terms or engage in fraudulent activity.',
                        ),
                        _buildTermsSection(
                          '8. Privacy',
                          'Your use of TaskRevenue is also governed by our Privacy Policy. We collect and use your data as described in our Privacy Policy.',
                        ),
                        _buildTermsSection(
                          '9. Changes to Terms',
                          'We reserve the right to modify these terms at any time. Users will be notified of significant changes.',
                        ),
                        _buildTermsSection(
                          '10. Contact',
                          'For questions about these Terms and Conditions, please contact us at support@taskrevenue.com',
                        ),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),
                Container(
                  padding: Responsive.padding(context),
                  decoration: const BoxDecoration(
                    color: AppColors.surface,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.shadow,
                        blurRadius: 10,
                        offset: Offset(0, -2),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      InkWell(
                        onTap: () {
                          setState(() {
                            _acceptedTerms = !_acceptedTerms;
                          });
                        },
                        child: Row(
                          children: [
                            Checkbox(
                              value: _acceptedTerms,
                              onChanged: (value) {
                                setState(() {
                                  _acceptedTerms = value ?? false;
                                });
                              },
                            ),
                            const Expanded(
                              child: Text(
                                'I have read and agree to the Terms and Conditions',
                                style: AppTextStyles.bodyMedium,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      CustomButton(
                        text: 'Accept and Continue',
                        onPressed: _acceptedTerms ? _handleAccept : null,
                        width: double.infinity,
                        height: 56,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );

  Widget _buildTermsSection(String title, String content) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppTextStyles.h6,
          ),
          const SizedBox(height: 8),
          Text(
            content,
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.textSecondary,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }
}