import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

class DailyProgressBanner extends StatelessWidget {
  final int completed;
  final int limit;
  final int totalPoints;

  const DailyProgressBanner({
    super.key,
    required this.completed,
    required this.limit,
    required this.totalPoints,
  });

  @override
  Widget build(BuildContext context) {
    final progress = (completed / limit).clamp(0.0, 1.0);
    final isDone = completed >= limit;

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: isDone
            ? const LinearGradient(
          colors: [AppColors.success, Color(0xFF00B386)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        )
            : AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: AppColors.primary.withOpacity(0.25),
              blurRadius: 12,
              offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isDone ? '🎉 Daily Goal Complete!' : 'Daily Progress',
                    style: AppTextStyles.labelLarge
                        .copyWith(color: AppColors.white),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '$completed / $limit tasks completed',
                    style: AppTextStyles.bodySmall
                        .copyWith(color: AppColors.white.withOpacity(0.85)),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.stars, color: AppColors.white, size: 16),
                      const SizedBox(width: 4),
                      Text(
                        '$totalPoints pts',
                        style: AppTextStyles.h5
                            .copyWith(color: AppColors.white),
                      ),
                    ],
                  ),
                  Text(
                    'total points',
                    style: AppTextStyles.caption
                        .copyWith(color: AppColors.white.withOpacity(0.75)),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: AppColors.white.withOpacity(0.25),
              valueColor:
              const AlwaysStoppedAnimation<Color>(AppColors.white),
            ),
          ),
        ],
      ),
    );
  }
}