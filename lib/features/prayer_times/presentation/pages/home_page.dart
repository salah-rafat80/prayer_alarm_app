import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/di/injection.dart';
import '../cubit/prayer_times_cubit.dart';
import '../cubit/prayer_times_state.dart';
import '../widgets/prayer_time_card.dart';
import '../widgets/location_status_widget.dart';
import '../widgets/prayer_times_error_widget.dart';
import '../widgets/prayer_times_header.dart';
import '../widgets/prayer_times_location_bar.dart';
import '../widgets/prayer_times_loading_widget.dart';
import '../utils/prayer_times_helper.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../location/presentation/cubit/location_cubit.dart';
import '../../../location/presentation/cubit/location_state.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    context.read<LocationCubit>().fetchLocation();

    // Start a periodic 1-second timer to update the countdown
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _navigateToSettings(BuildContext context) {
    Navigator.pushNamed(context, '/settings').then((_) {
      if (mounted) {
        setState(() {});
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: BlocListener<LocationCubit, LocationState>(
          listener: (context, state) {
            if (state is LocationGranted) {
              context.read<PrayerTimesCubit>().fetchTodayPrayerTimes(
                    state.location.latitude,
                    state.location.longitude,
                  );
            }
          },
          child: BlocBuilder<LocationCubit, LocationState>(
            builder: (context, locationState) {
              if (locationState is! LocationGranted) {
                return LocationStatusWidget(state: locationState);
              }

              return BlocBuilder<PrayerTimesCubit, PrayerTimesState>(
                builder: (context, state) {
                  if (state is PrayerTimesInitial || state is PrayerTimesLoading) {
                    return const PrayerTimesLoadingWidget();
                  }

                  if (state is PrayerTimesError) {
                    return PrayerTimesErrorWidget(
                      failure: state.failure,
                      latitude: locationState.location.latitude,
                      longitude: locationState.location.longitude,
                    );
                  }

                  if (state is PrayerTimesLoaded) {
                    final prayerTime = state.prayerTime;
                    final nextPrayerData = prayerTime.getNextPrayer(DateTime.now());
                    final String nextPrayerName = nextPrayerData['name'] as String;

                    final prayers = [
                      {
                        'name': AppStrings.fajr,
                        'englishName': 'Fajr',
                        'time': prayerTime.fajr,
                        'icon': Icons.wb_twilight_outlined
                      },
                      {
                        'name': AppStrings.dhuhr,
                        'englishName': 'Dhuhr',
                        'time': prayerTime.dhuhr,
                        'icon': Icons.wb_sunny_outlined
                      },
                      {
                        'name': AppStrings.asr,
                        'englishName': 'Asr',
                        'time': prayerTime.asr,
                        'icon': Icons.cloud_queue
                      },
                      {
                        'name': AppStrings.maghrib,
                        'englishName': 'Maghrib',
                        'time': prayerTime.maghrib,
                        'icon': Icons.sunny_snowing
                      },
                      {
                        'name': AppStrings.isha,
                        'englishName': 'Isha',
                        'time': prayerTime.isha,
                        'icon': Icons.nights_stay_outlined
                      },
                    ];

                    return CustomScrollView(
                      slivers: [
                        SliverToBoxAdapter(
                          child: PrayerTimesHeader(
                            prayerTime: prayerTime,
                            settings: const {},
                            onSettingsPressed: () => _navigateToSettings(context),
                          ),
                        ),
                        SliverPadding(
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                          sliver: SliverList(
                            delegate: SliverChildListDelegate(
                              [
                                PrayerTimesLocationBar(timezone: prayerTime.timezone),
                                const SizedBox(height: 16),
                                ...prayers.map((prayer) {
                                  final String arabicName = prayer['name'] as String;
                                  final String rawTime = prayer['time'] as String;
                                  final IconData icon = prayer['icon'] as IconData;

                                  final bool isNext = arabicName == nextPrayerName;
                                  final bool isAlarmEnabled =
                                      sl<SharedPreferences>().getBool('alarm_enabled_$arabicName') ?? true;

                                  return PrayerTimeCard(
                                    name: arabicName,
                                    time: PrayerTimesHelper.formatTime12Hour(rawTime),
                                    icon: icon,
                                    isNext: isNext,
                                    isAlarmEnabled: isAlarmEnabled,
                                  );
                                }),
                              ],
                            ),
                          ),
                        ),
                      ],
                    );
                  }

                  return const SizedBox.shrink();
                },
              );
            },
          ),
        ),
      ),
    );
  }
}
