import 'package:flutter/material.dart';
import '../theme/colors.dart';
import '../theme/typography.dart';

class StepProgressBar extends StatelessWidget {
  final int currentStep; // 1-indexed
  final int totalSteps;
  final String title;
  final String helperText;

  const StepProgressBar({
    super.key,
    required this.currentStep,
    required this.totalSteps,
    required this.title,
    required this.helperText,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final double percentage = (currentStep / totalSteps).clamp(0.0, 1.0);
    final int percentInt = (percentage * 100).round();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Step $currentStep of $totalSteps',
              style: AppTypography.titleMedium(isDark: isDark).copyWith(
                color: AppColors.secondaryGold,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              '$percentInt%',
              style: AppTypography.titleMedium(isDark: isDark).copyWith(
                color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                fontSize: 14,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: percentage,
            minHeight: 8,
            backgroundColor: isDark ? AppColors.borderDark : AppColors.borderLight,
            valueColor: const AlwaysStoppedAnimation<Color>(AppColors.secondaryGold),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          title,
          style: AppTypography.headlineMedium(isDark: isDark),
        ),
        const SizedBox(height: 4),
        Text(
          helperText,
          style: AppTypography.bodyMedium(isDark: isDark),
        ),
      ],
    );
  }
}
