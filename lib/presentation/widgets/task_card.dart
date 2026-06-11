import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../data/models/task_model.dart';

class TaskCard extends StatelessWidget {
  final TaskModel task;
  final bool isCompleted;
  final bool isLoading;
  final VoidCallback? onStart;

  const TaskCard({
    super.key,
    required this.task,
    required this.isCompleted,
    this.isLoading = false,
    this.onStart,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 300),
      opacity: isCompleted ? 0.6 : 1.0,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: isCompleted
              ? Border.all(color: AppColors.success.withOpacity(0.5), width: 1.5)
              : null,
          boxShadow: [
            BoxShadow(
                color: AppColors.shadow,
                blurRadius: 8,
                offset: const Offset(0, 2)),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Ad type icon
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: _adColor().withOpacity(0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: isCompleted
                    ? Icon(Icons.check_circle, color: AppColors.success, size: 28)
                    : Icon(_adIcon(), color: _adColor(), size: 28),
              ),
              const SizedBox(width: 14),

              // Title + description
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(task.title,
                        style: AppTextStyles.labelLarge.copyWith(
                            decoration: isCompleted
                                ? TextDecoration.lineThrough
                                : null)),
                    const SizedBox(height: 3),
                    Text(
                      task.description.isNotEmpty
                          ? task.description
                          : _adTypeLabel(),
                      style: AppTextStyles.bodySmall
                          .copyWith(color: AppColors.textSecondary),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.stars,
                            size: 14, color: AppColors.secondary),
                        const SizedBox(width: 4),
                        Text('+${task.points} pts',
                            style: AppTextStyles.labelSmall.copyWith(
                                color: AppColors.secondary,
                                fontWeight: FontWeight.bold)),
                        const SizedBox(width: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: _adColor().withOpacity(0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            _adTypeLabel(),
                            style: AppTextStyles.caption.copyWith(
                                color: _adColor(),
                                fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),

              // Action button
              if (isLoading)
                const SizedBox(
                    width: 36,
                    height: 36,
                    child: CircularProgressIndicator(strokeWidth: 2))
              else if (isCompleted)
                Container(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.successLight,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text('Done',
                      style: AppTextStyles.labelSmall
                          .copyWith(color: AppColors.success)),
                )
              else
                ElevatedButton(
                  onPressed: onStart,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _adColor(),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 8),
                    minimumSize: Size.zero,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                  child: Text('Start',
                      style: AppTextStyles.labelSmall
                          .copyWith(color: AppColors.white)),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Color _adColor() {
    if (task.isBanner) return AppColors.info;
    if (task.isInterstitial) return AppColors.warning;
    return AppColors.primary; // rewarded
  }

  IconData _adIcon() {
    if (task.isBanner) return Icons.view_stream;
    if (task.isInterstitial) return Icons.fullscreen;
    return Icons.ondemand_video;
  }

  String _adTypeLabel() {
    if (task.isBanner) return 'Banner Ad';
    if (task.isInterstitial) return 'Full-screen Ad';
    return 'Reward Video';
  }
}