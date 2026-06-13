import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/app_text_styles.dart';

class PrayerTimesLoadingWidget extends StatelessWidget {
  const PrayerTimesLoadingWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(color: AppColors.primary),
          SizedBox(height: 16),
          Text(
            AppStrings.loadingPrayerTimes,
            style: AppTextStyles.bodyMedium,
          ),
        ],
      ),
    );
  }
}
