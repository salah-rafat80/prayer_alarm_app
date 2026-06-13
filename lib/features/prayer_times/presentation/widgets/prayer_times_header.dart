import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/constants/app_strings.dart';
import '../../domain/entities/prayer_time.dart';
import '../utils/prayer_times_helper.dart';

class PrayerTimesHeader extends StatelessWidget {
  final PrayerTime prayerTime;
  final Map<String, dynamic> settings;
  final VoidCallback onSettingsPressed;

  const PrayerTimesHeader({
    super.key,
    required this.prayerTime,
    required this.settings,
    required this.onSettingsPressed,
  });

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final nextPrayerData = prayerTime.getNextPrayer(now);
    final String nextPrayerName = nextPrayerData['name'] as String;
    final DateTime nextPrayerTime = nextPrayerData['time'] as DateTime;

    final durationLeft = nextPrayerTime.difference(now);
    final countdownText = PrayerTimesHelper.formatDuration(durationLeft);

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.primaryDark, AppColors.primary],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(36),
          bottomRight: Radius.circular(36),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.glow,
            blurRadius: 16,
            offset: Offset(0, 8),
          )
        ],
      ),
      padding: const EdgeInsets.fromLTRB(24, 60, 24, 40),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    prayerTime.hijriWeekday,
                    style: AppTextStyles.titleMedium.copyWith(color: AppColors.accent),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    prayerTime.hijriDate,
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.textWhite.withValues(alpha: 0.8),
                    ),
                  ),
                ],
              ),
              IconButton(
                onPressed: onSettingsPressed,
                icon: const Icon(
                  Icons.settings_suggest_rounded,
                  color: AppColors.accent,
                  size: 28,
                ),
              ),
            ],
          ),
          const SizedBox(height: 32),

          // Next Prayer Highlight Container
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.textWhite.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: AppColors.textWhite.withValues(alpha: 0.2),
                width: 1,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${AppStrings.nextPrayer}: $nextPrayerName',
                      style: AppTextStyles.titleLarge.copyWith(color: AppColors.textWhite),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${AppStrings.remainingTime}: $countdownText',
                      style: AppTextStyles.bodyLarge.copyWith(color: AppColors.accent),
                    ),
                  ],
                ),
                const Icon(
                  Icons.alarm_on_rounded,
                  color: AppColors.accent,
                  size: 48,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
