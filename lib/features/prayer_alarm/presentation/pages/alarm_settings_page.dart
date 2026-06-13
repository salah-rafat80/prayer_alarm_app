import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_overlay_window/flutter_overlay_window.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../domain/entities/alarm_settings.dart';
import '../../../../features/prayer_times/presentation/cubit/prayer_times_cubit.dart';
import '../cubit/alarm_settings_cubit.dart';
import '../cubit/alarm_settings_state.dart';

class AlarmSettingsPage extends StatefulWidget {
  const AlarmSettingsPage({super.key});

  @override
  State<AlarmSettingsPage> createState() => _AlarmSettingsPageState();
}

class _AlarmSettingsPageState extends State<AlarmSettingsPage> with WidgetsBindingObserver {
  bool _isOverlayPermissionGranted = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _checkOverlayPermission();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _checkOverlayPermission();
    }
  }

  Future<void> _checkOverlayPermission() async {
    try {
      final granted = await FlutterOverlayWindow.isPermissionGranted();
      if (mounted) {
        setState(() {
          _isOverlayPermissionGranted = granted;
        });
      }
    } catch (_) {
      // Handle error gracefully
    }
  }

  Future<void> _requestOverlayPermission() async {
    try {
      await FlutterOverlayWindow.requestPermission();
      await _checkOverlayPermission();
    } catch (_) {
      // Handle error gracefully
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.textWhite,
          title: const Text(
            'إإعدادات التنبيهات',
            style: AppTextStyles.titleMedium,
          ),
          centerTitle: true,
          elevation: 0,
        ),
        body: BlocListener<AlarmSettingsCubit, AlarmSettingsState>(
          listener: (context, state) {
            if (state is AlarmSettingsUpdated) {
              ScaffoldMessenger.of(context).clearSnackBars();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    state.message,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontFamily: 'Cairo'),
                  ),
                  backgroundColor: AppColors.success,
                  duration: const Duration(seconds: 2),
                ),
              );
            }
          },
          child: BlocBuilder<AlarmSettingsCubit, AlarmSettingsState>(
            builder: (context, state) {
              if (state is AlarmSettingsLoading || state is AlarmSettingsInitial) {
                return const Center(child: CircularProgressIndicator());
              }

              if (state is AlarmSettingsFailure) {
                return Center(
                  child: Text(
                    'حدث خطأ: ${state.message}',
                    style: AppTextStyles.bodyLarge.copyWith(color: AppColors.error),
                  ),
                );
              }

              if (state is AlarmSettingsLoaded || state is AlarmSettingsUpdated) {
                final settingsMap = state is AlarmSettingsLoaded
                    ? state.settings
                    : (state as AlarmSettingsUpdated).settings;
                final prayers = AlarmSettingsCubit.prayers;

                // Build item list to dynamically insert permission card
                final List<Widget> listItems = [];

                // 1. Permission request card if not granted
                if (!_isOverlayPermissionGranted) {
                  listItems.add(
                    Card(
                      color: AppColors.error.withValues(alpha: 0.08),
                      margin: const EdgeInsets.only(bottom: 16),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(
                          color: AppColors.error.withValues(alpha: 0.4),
                          width: 1.5,
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          children: [
                            Text(
                              'إذن الظهور فوق التطبيقات مطلوب ⚠️',
                              style: AppTextStyles.titleMedium.copyWith(
                                color: AppColors.error,
                                fontWeight: FontWeight.bold,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'لكي نتمكن من عرض نافذة التنبيه والأذان بالكامل فوق التطبيقات الأخرى وعند قفل الشاشة، يرجى تفعيل إذن "الظهور فوق التطبيقات الأخرى".',
                              style: AppTextStyles.caption,
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 12),
                            ElevatedButton.icon(
                              onPressed: _requestOverlayPermission,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.error,
                                foregroundColor: AppColors.textWhite,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              icon: const Icon(Icons.settings_display_outlined),
                              label: const Text(
                                'تفعيل إذن الظهور فوق التطبيقات',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }

                // 2. Mock mode settings card
                final isMock = context.read<AlarmSettingsCubit>().isMockMode;
                listItems.add(
                  Card(
                    color: isMock 
                        ? Colors.orange.withValues(alpha: 0.08)
                        : AppColors.primary.withValues(alpha: 0.08),
                    margin: const EdgeInsets.only(bottom: 16),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(
                        color: isMock 
                            ? Colors.orange.withValues(alpha: 0.4)
                            : AppColors.primary.withValues(alpha: 0.2),
                        width: 1.5,
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        children: [
                          Text(
                            isMock 
                                ? 'وضع تجربة مواقيت الصلاة نشط حالياً 🧪'
                                : 'تجربة مواقيت الصلاة والأذان 🕌',
                            style: AppTextStyles.titleMedium.copyWith(
                              color: isMock ? Colors.orange.shade800 : AppColors.primary,
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            isMock
                                ? 'تم جدولة مواقيت صلاة افتراضية متقاربة (الفجر بعد دقيقة، الظهر بعد دقيقتين، إلخ) لمراقبة العد التنازلي وتشغيل صوت الأذان ونافذة التنبيه.'
                                : 'اضغط على الزر أدناه لجدولة مواقيت صلاة افتراضية متقاربة بدءاً من الآن (كل دقيقة صلاة) لاختبار عمل المؤقت التنازلي، التنبيهات، والأذان مع نافذة التنبيه.',
                            style: AppTextStyles.caption,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 12),
                          ElevatedButton.icon(
                            onPressed: () {
                              final alarmCubit = context.read<AlarmSettingsCubit>();
                              final prayerCubit = context.read<PrayerTimesCubit>();
                              if (isMock) {
                                alarmCubit.disableMockPrayerTimes(prayerCubit);
                              } else {
                                alarmCubit.enableMockPrayerTimes(prayerCubit);
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: isMock ? Colors.orange.shade700 : AppColors.primary,
                              foregroundColor: AppColors.textWhite,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            icon: Icon(isMock ? Icons.refresh : Icons.alarm),
                            label: Text(
                              isMock
                                  ? 'تعطيل وضع التجربة (الرجوع للمواقيت الحقيقية)'
                                  : 'تفعيل وضع تجربة المواقيت والمنبه',
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );

                // 3. Prayer Settings List
                for (final prayerName in prayers) {
                  final setting = settingsMap[prayerName]!;
                  listItems.add(
                    Card(
                      color: AppColors.cardBg,
                      margin: const EdgeInsets.only(bottom: 16),
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(
                          color: setting.enabled
                              ? AppColors.primary.withValues(alpha: 0.1)
                              : AppColors.divider,
                          width: 1,
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  prayerName,
                                  style: AppTextStyles.titleMedium.copyWith(
                                    color: setting.enabled ? AppColors.primary : AppColors.textPrimary,
                                  ),
                                ),
                                Switch.adaptive(
                                  value: setting.enabled,
                                  activeColor: AppColors.primary,
                                  onChanged: (value) {
                                    context.read<AlarmSettingsCubit>().updatePrayerSettings(
                                      setting.copyWith(enabled: value),
                                    );
                                  },
                                ),
                              ],
                            ),
                            if (setting.enabled) ...[
                              const Divider(height: 24, color: AppColors.divider),
                              const SizedBox(height: 8),
                              // Sound Type Selection
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text(
                                    'صوت التنبيه:',
                                    style: AppTextStyles.bodyMedium,
                                  ),
                                  DropdownButton<AlarmSoundType>(
                                    value: setting.soundType,
                                    underline: const SizedBox(),
                                    style: AppTextStyles.bodyMedium.copyWith(color: AppColors.primary),
                                    items: const [
                                      DropdownMenuItem(
                                        value: AlarmSoundType.silent,
                                        child: Text('صامت'),
                                      ),
                                      DropdownMenuItem(
                                        value: AlarmSoundType.beep,
                                        child: Text('نغمة قصيرة'),
                                      ),
                                      DropdownMenuItem(
                                        value: AlarmSoundType.fullAdhan,
                                        child: Text('أذان كامل'),
                                      ),
                                    ],
                                    onChanged: (value) {
                                      if (value != null) {
                                        context.read<AlarmSettingsCubit>().updatePrayerSettings(
                                          setting.copyWith(soundType: value),
                                        );
                                      }
                                    },
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              // Offset minutes Selection
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: const [
                                        Text(
                                          'تعديل التوقيت (بالدقائق):',
                                          style: AppTextStyles.bodyMedium,
                                        ),
                                        Text(
                                          'السالب للتنبيه المبكر، والموجب للتأخير',
                                          style: AppTextStyles.caption,
                                        ),
                                      ],
                                    ),
                                  ),
                                  Row(
                                    children: [
                                      IconButton(
                                        icon: const Icon(Icons.remove_circle_outline, color: AppColors.primary),
                                        onPressed: () {
                                          context.read<AlarmSettingsCubit>().updatePrayerSettings(
                                            setting.copyWith(offsetMinutes: setting.offsetMinutes - 1),
                                          );
                                        },
                                      ),
                                      SizedBox(
                                        width: 50,
                                        child: TextFormField(
                                          key: ValueKey('${prayerName}_${setting.offsetMinutes}'),
                                          initialValue: '${setting.offsetMinutes}',
                                          keyboardType: const TextInputType.numberWithOptions(signed: true),
                                          textAlign: TextAlign.center,
                                          style: AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.bold),
                                          decoration: const InputDecoration(
                                            isDense: true,
                                            contentPadding: EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                                            border: InputBorder.none,
                                          ),
                                          onFieldSubmitted: (value) {
                                            final parsed = int.tryParse(value) ?? 0;
                                            context.read<AlarmSettingsCubit>().updatePrayerSettings(
                                              setting.copyWith(offsetMinutes: parsed),
                                            );
                                          },
                                        ),
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.add_circle_outline, color: AppColors.primary),
                                        onPressed: () {
                                          context.read<AlarmSettingsCubit>().updatePrayerSettings(
                                            setting.copyWith(offsetMinutes: setting.offsetMinutes + 1),
                                          );
                                        },
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  );
                }

                return ListView(
                  padding: const EdgeInsets.all(16.0),
                  children: listItems,
                );
              }

              return const SizedBox();
            },
          ),
        ),
      ),
    );
  }
}
