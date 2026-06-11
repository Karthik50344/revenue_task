import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/models/task_model.dart';
import '../../../services/ad_service.dart';
import '../../bloc/auth/auth_bloc.dart';
import '../../bloc/auth/auth_state.dart';
import '../../bloc/tasks/tasks_bloc.dart';
import '../../bloc/tasks/tasks_event.dart';
import '../../bloc/tasks/tasks_state.dart';
import '../../bloc/wallet/wallet_bloc.dart';
import '../../bloc/wallet/wallet_event.dart';
import '../../widgets/common/loading_widget.dart';
import '../../widgets/common/no_internet_widget.dart';
import '../../widgets/daily_progress_banner.dart';
import '../../widgets/task_card.dart';

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  String? _activeTaskId;

  @override
  void initState() {
    super.initState();
    _loadTasks();
    // Pre-load rewarded ad for fast display
    if (!kIsWeb) {
      AdService.instance.loadRewardedAd();
      AdService.instance.loadInterstitialAd();
    }
  }

  void _loadTasks() {
    final auth = context.read<AuthBloc>().state;
    if (auth is Authenticated) {
      context.read<TasksBloc>().add(LoadTasks(auth.user.id));
    }
  }

  String _userId() {
    final auth = context.read<AuthBloc>().state;
    return auth is Authenticated ? auth.user.id : '';
  }

  // ─── Ad Handlers ──────────────────────────────────────────────────────────

  Future<void> _startTask(TaskModel task) async {
    if (_userId().isEmpty) return;
    setState(() => _activeTaskId = task.id);
    context.read<TasksBloc>().add(
        StartTask(taskId: task.id, userId: _userId()));

    if (kIsWeb) {
      // Web: simulate ad on debug
      await Future.delayed(const Duration(seconds: 2));
      if (mounted) {
        context.read<TasksBloc>().add(AdWatched(
            taskId: task.id, userId: _userId(), points: task.points));
      }
      setState(() => _activeTaskId = null);
      return;
    }

    if (task.isRewarded) {
      await _showRewardedAd(task);
    } else if (task.isInterstitial) {
      await _showInterstitialAd(task);
    } else {
      // Banner — just award points immediately
      context.read<TasksBloc>().add(
          AdWatched(taskId: task.id, userId: _userId(), points: task.points));
      setState(() => _activeTaskId = null);
    }
  }

  Future<void> _showRewardedAd(TaskModel task) async {
    final loaded = AdService.instance.hasRewarded;

    if (!loaded) {
      // Load first, then try again
      bool adLoaded = false;
      await AdService.instance.loadRewardedAd(
        onLoaded: () => adLoaded = true,
      );
      if (!adLoaded) {
        _onAdFailed(task, 'Could not load ad. Please try again.');
        return;
      }
    }

    await AdService.instance.showRewardedAd(
      onRewarded: (reward) {
        if (mounted) {
          context.read<TasksBloc>().add(AdWatched(
              taskId: task.id, userId: _userId(), points: task.points));
        }
      },
      onDismissed: () {
        setState(() => _activeTaskId = null);
        // Pre-load next ad
        AdService.instance.loadRewardedAd();
      },
      onFailed: () => _onAdFailed(task, 'Ad failed to show. Please try again.'),
    );
  }

  Future<void> _showInterstitialAd(TaskModel task) async {
    final loaded = AdService.instance.hasInterstitial;

    if (!loaded) {
      bool adLoaded = false;
      await AdService.instance.loadInterstitialAd(
        onLoaded: () => adLoaded = true,
      );
      if (!adLoaded) {
        _onAdFailed(task, 'Could not load ad. Please try again.');
        return;
      }
    }

    await AdService.instance.showInterstitialAd(
      onDismissed: () {
        if (mounted) {
          context.read<TasksBloc>().add(AdWatched(
              taskId: task.id, userId: _userId(), points: task.points));
        }
        setState(() => _activeTaskId = null);
        AdService.instance.loadInterstitialAd();
      },
      onFailed: () =>
          _onAdFailed(task, 'Ad failed to show. Please try again.'),
    );
  }

  void _onAdFailed(TaskModel task, String msg) {
    setState(() => _activeTaskId = null);
    context.read<TasksBloc>().add(AdFailed(msg));
  }

  // ─── Build ────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Tasks', style: AppTextStyles.h5),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadTasks,
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: BlocConsumer<TasksBloc, TasksState>(
        listener: (context, state) {
          if (state is TaskCompleted) {
            // Refresh wallet balance too
            final auth = context.read<AuthBloc>().state;
            if (auth is Authenticated) {
              context
                  .read<WalletBloc>()
                  .add(RefreshWallet(auth.user.id));
            }
            setState(() => _activeTaskId = null);
            _showEarnedSnackbar(state.pointsEarned);
          } else if (state is TaskCompletionError) {
            setState(() => _activeTaskId = null);
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
              content: Text(state.message),
              backgroundColor: AppColors.error,
            ));
          }
        },
        builder: (context, state) {
          if (state is TasksLoading) {
            return const LoadingWidget(message: 'Loading tasks...');
          }

          if (state is TasksError) {
            return state.message.contains('internet')
                ? NoInternetWidget(onRetry: _loadTasks)
                : Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline,
                      size: 60, color: AppColors.error),
                  const SizedBox(height: 12),
                  Text(state.message, style: AppTextStyles.bodyMedium),
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    onPressed: _loadTasks,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          // Resolve loaded state (also from TaskCompleted / TaskCompletionError)
          TasksLoaded? loaded;
          if (state is TasksLoaded) loaded = state;
          if (state is TaskCompleted) loaded = state.updatedState;
          if (state is TaskCompletionError) loaded = state.previousState;

          if (loaded == null) return const SizedBox.shrink();

          return RefreshIndicator(
            onRefresh: () async {
              final auth = context.read<AuthBloc>().state;
              if (auth is Authenticated) {
                context
                    .read<TasksBloc>()
                    .add(RefreshTasks(auth.user.id));
              }
            },
            child: CustomScrollView(
              slivers: [
                // Progress banner
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(0, 16, 0, 8),
                    child: DailyProgressBanner(
                      completed: loaded.completedTodayCount,
                      limit: loaded.dailyLimit,
                      totalPoints: loaded.totalPoints,
                    ),
                  ),
                ),

                // Daily limit reached banner
                if (loaded.dailyLimitReached)
                  SliverToBoxAdapter(child: _buildLimitBanner()),

                // Tasks header
                SliverToBoxAdapter(
                  child: Padding(
                    padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Available Tasks',
                            style: AppTextStyles.h5
                                .copyWith(fontWeight: FontWeight.bold)),
                        Text('${loaded.tasks.length} tasks',
                            style: AppTextStyles.bodySmall
                                .copyWith(color: AppColors.textSecondary)),
                      ],
                    ),
                  ),
                ),

                // Empty state
                if (loaded.tasks.isEmpty)
                  SliverFillRemaining(child: _buildEmptyTasks()),
                // Task list
                if (loaded.tasks.isNotEmpty)
                  SliverList(
                    delegate: SliverChildBuilderDelegate(
                          (ctx, i) {
                        final task = loaded!.tasks[i];
                        final isCompleted =
                        loaded.isTaskCompletedToday(task.id);
                        return TaskCard(
                          task: task,
                          isCompleted: isCompleted,
                          isLoading: _activeTaskId == task.id,
                          onStart: (!isCompleted &&
                              !loaded.dailyLimitReached &&
                              _activeTaskId == null)
                              ? () => _startTask(task)
                              : null,
                        );
                      },
                      childCount: loaded.tasks.length,
                    ),
                  ),

                const SliverToBoxAdapter(child: SizedBox(height: 32)),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildLimitBanner() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.infoLight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.info.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.schedule, color: AppColors.info, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Daily limit reached! Come back tomorrow for more tasks.',
              style: AppTextStyles.bodySmall
                  .copyWith(color: AppColors.textSecondary),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyTasks() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: const BoxDecoration(
                color: AppColors.background, shape: BoxShape.circle),
            child: const Icon(Icons.task_alt,
                size: 64, color: AppColors.textTertiary),
          ),
          const SizedBox(height: 16),
          Text('No tasks available', style: AppTextStyles.h5),
          const SizedBox(height: 8),
          Text('Check back soon for new tasks!',
              style: AppTextStyles.bodyMedium
                  .copyWith(color: AppColors.textSecondary)),
        ],
      ),
    );
  }

  void _showEarnedSnackbar(int points) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.stars, color: AppColors.white),
            const SizedBox(width: 10),
            Text('You earned +$points points! 🎉',
                style: AppTextStyles.labelLarge
                    .copyWith(color: AppColors.white)),
          ],
        ),
        backgroundColor: AppColors.success,
        duration: const Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
        shape:
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}