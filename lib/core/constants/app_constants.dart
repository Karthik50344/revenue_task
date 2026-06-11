class AppConstants {
  AppConstants._();

  // App Info
  static const String appName = 'TaskRevenue';
  static const String appVersion = '1.0.0';

  // Revenue Distribution
  static const double adminRevenuePercentage = 30.0;
  static const double userRevenuePercentage = 70.0;

  // Withdrawal
  static const double minWithdrawalAmount = 10.0;
  static const String currency = '\$';
  static const String currencyCode = 'USD';

  // Session
  static const Duration sessionTimeout = Duration(days: 30);
  static const String sessionTokenKey = 'session_token';
  static const String userIdKey = 'user_id';
  static const String isLoggedInKey = 'is_logged_in';
  static const String hasAcceptedTermsKey = 'has_accepted_terms';

  // Firebase Collections
  static const String usersCollection = 'users';
  static const String walletsCollection = 'wallets';
  static const String tasksCollection = 'tasks';
  static const String transactionsCollection = 'transactions';
  static const String configCollection = 'app_config';
  static const String revenueCollection = 'monthly_revenue';

  // Remote Config Keys
  static const String dailyTaskLimitKey = 'daily_task_limit';
  static const String adProviderKey = 'ad_provider';
  static const String pointsPerTaskKey = 'points_per_task';
  static const String enableAdsKey = 'enable_ads';
  static const String maintenanceModeKey = 'maintenance_mode';

  // Ad Types
  static const String bannerAdType = 'banner';
  static const String interstitialAdType = 'interstitial';
  static const String rewardedAdType = 'rewarded';

  // Error Messages
  static const String noInternetError = 'No internet connection. Please check your network.';
  static const String sessionExpiredError = 'Session expired. Please login again.';
  static const String genericError = 'Something went wrong. Please try again.';
  static const String insufficientBalanceError = 'Insufficient balance for withdrawal.';
  static const String dailyLimitReachedError = 'Daily task limit reached. Try again tomorrow.';

  // Success Messages
  static const String loginSuccess = 'Login successful!';
  static const String logoutSuccess = 'Logged out successfully';
  static const String taskCompletedSuccess = 'Task completed successfully!';
  static const String withdrawalRequestSuccess = 'Withdrawal request submitted successfully';

  // Validation
  static const int minPasswordLength = 6;
  static const int maxPasswordLength = 20;
  static const String emailPattern = r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$';

  // Animation Durations
  static const Duration shortAnimationDuration = Duration(milliseconds: 200);
  static const Duration normalAnimationDuration = Duration(milliseconds: 300);
  static const Duration longAnimationDuration = Duration(milliseconds: 500);

  // Timeouts
  static const Duration apiTimeout = Duration(seconds: 30);
  static const Duration adLoadTimeout = Duration(seconds: 10);

  // Pagination
  static const int tasksPerPage = 20;
  static const int transactionsPerPage = 15;

  // Task Status
  static const String taskStatusPending = 'pending';
  static const String taskStatusCompleted = 'completed';
  static const String taskStatusExpired = 'expired';

  // Transaction Status
  static const String transactionStatusPending = 'pending';
  static const String transactionStatusCompleted = 'completed';
  static const String transactionStatusFailed = 'failed';

  // Transaction Types
  static const String transactionTypeEarning = 'earning';
  static const String transactionTypeWithdrawal = 'withdrawal';
  static const String transactionTypeBonus = 'bonus';

  // User Tasks Collection
  static const String userTasksCollection = 'user_tasks';

  // Points → Dollar conversion rate
  // e.g. 10 points = $0.10  (1 pt = $0.01)
  static const double pointToDollarRate = 0.01;

  // App Router Paths (kept in one place)
  static const String routeTasks = '/tasks';
  static const String routeWallet = '/wallet';
}