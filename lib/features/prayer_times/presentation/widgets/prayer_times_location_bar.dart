import 'package:flutter/material.dart';
import 'package:intl/intl.dart' hide TextDirection;
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../utils/prayer_times_helper.dart';

class PrayerTimesLocationBar extends StatelessWidget {
  final String timezone;

  const PrayerTimesLocationBar({
    super.key,
    required this.timezone,
  });

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final formattedGregorian = DateFormat('EEEE، d MMMM yyyy', 'ar').format(now);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                AppStrings.prayerTimesForToday,
                style: AppTextStyles.titleMedium,
              ),
              const SizedBox(height: 4),
              Text(
                formattedGregorian,
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        Row(
          children: [
            const Icon(
              Icons.location_on_rounded,
              color: AppColors.primary,
              size: 18,
            ),
            const SizedBox(width: 4),
            Text(
              PrayerTimesHelper.getLocationName(timezone),
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
