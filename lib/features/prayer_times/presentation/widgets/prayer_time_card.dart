import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/constants/app_strings.dart';

class PrayerTimeCard extends StatelessWidget {
  final String name;
  final String time;
  final IconData icon;
  final bool isNext;
  final bool isAlarmEnabled;

  const PrayerTimeCard({
    super.key,
    required this.name,
    required this.time,
    required this.icon,
    required this.isNext,
    this.isAlarmEnabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: isNext ? 4 : 0,
      shadowColor: AppColors.primary.withValues(alpha: 0.2),
      color: isNext ? AppColors.primary.withValues(alpha: 0.05) : AppColors.cardBg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: isNext ? AppColors.accent : AppColors.divider,
          width: isNext ? 2 : 1,
        ),
      ),
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Row(
          children: [
            // Prayer Icon
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isNext ? AppColors.primary.withValues(alpha: 0.1) : AppColors.background,
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                color: isNext ? AppColors.primary : AppColors.textSecondary,
                size: 24,
              ),
            ),
            const SizedBox(width: 16),

            // Prayer Name
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: AppTextStyles.bodyLarge.copyWith(
                      fontWeight: isNext ? FontWeight.bold : FontWeight.w500,
                      color: isNext ? AppColors.primary : AppColors.textPrimary,
                    ),
                  ),
                  if (isNext)
                    Text(
                      AppStrings.nextPrayer,
                      style: AppTextStyles.captionBold.copyWith(color: AppColors.accent),
                    ),
                ],
              ),
            ),

            // Time display
            Text(
              time,
              style: AppTextStyles.bodyLarge.copyWith(
                fontWeight: isNext ? FontWeight.bold : FontWeight.w500,
                color: isNext ? AppColors.primary : AppColors.textPrimary,
              ),
            ),
            const SizedBox(width: 16),

            // Notification state icon
            Icon(
              isAlarmEnabled ? Icons.notifications_active_rounded : Icons.notifications_off_outlined,
              color: isAlarmEnabled
                  ? (isNext ? AppColors.accent : AppColors.primary.withValues(alpha: 0.6))
                  : AppColors.textLight,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}
