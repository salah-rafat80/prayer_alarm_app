import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart' hide NotificationVisibility;
import 'package:flutter_overlay_window/flutter_overlay_window.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;
import '../../../../core/utils/logger.dart';

abstract class NotificationDatasource {
  Future<void> initialize();
  Future<void> schedulePrayerNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDateTime,
    required String soundType, // 'silent', 'beep', 'fullAdhan'
  });
  Future<void> cancelAll();
  Future<void> cancel(int id);
}

class NotificationDatasourceImpl implements NotificationDatasource {
  final FlutterLocalNotificationsPlugin _localNotifications = FlutterLocalNotificationsPlugin();

  @override
  Future<void> initialize() async {
    tz_data.initializeTimeZones();
    AppLogger.info('Before setting local: ${tz.local.name}');
    try {
      final loc = tz.getLocation('Africa/Cairo');
      AppLogger.info('Location retrieved: ${loc.name}');
      tz.setLocalLocation(loc);
      AppLogger.info('After setting local: ${tz.local.name}');
    } catch (e, s) {
      AppLogger.error('Error setting local location to Africa/Cairo', e, s);
    }

    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const InitializationSettings initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    try {
      await _localNotifications.initialize(
        initSettings,
        onDidReceiveNotificationResponse: (NotificationResponse details) {
          AppLogger.info('Notification clicked: ${details.payload}');
          if (details.payload != null && details.payload!.startsWith('prayer_alarm_')) {
            _handlePrayerAlarmTrigger(details.payload!);
          }
        },
      );

      // Handle launch from notification
      final launchDetails = await _localNotifications.getNotificationAppLaunchDetails();
      if (launchDetails != null && launchDetails.didNotificationLaunchApp) {
        final payload = launchDetails.notificationResponse?.payload;
        if (payload != null && payload.startsWith('prayer_alarm_')) {
          AppLogger.info('App launched from prayer notification: $payload');
          Future.delayed(const Duration(milliseconds: 500), () {
            _handlePrayerAlarmTrigger(payload);
          });
        }
      }

      AppLogger.info('NotificationDatasource initialized successfully.');
    } catch (e, stackTrace) {
      AppLogger.error('Failed to initialize NotificationDatasource', e, stackTrace);
    }
  }

  Future<void> _handlePrayerAlarmTrigger(String payload) async {
    final parts = payload.split('_');
    if (parts.length < 3) return;
    
    final idStr = parts[2];
    final id = int.tryParse(idStr);
    if (id == null) return;
    
    final prayerId = id % 10;
    String prayerName;
    switch (prayerId) {
      case 1:
        prayerName = 'الفجر';
        break;
      case 2:
        prayerName = 'الظهر';
        break;
      case 3:
        prayerName = 'العصر';
        break;
      case 4:
        prayerName = 'المغرب';
        break;
      case 5:
        prayerName = 'العشاء';
        break;
      default:
        prayerName = 'الصلاة';
    }

    try {
      final hasPermission = await FlutterOverlayWindow.isPermissionGranted();
      if (!hasPermission) {
        AppLogger.warning('Overlay permission not granted. Cannot show overlay window.');
        return;
      }

      final isOverlayActive = await FlutterOverlayWindow.isActive();
      if (!isOverlayActive) {
        await FlutterOverlayWindow.showOverlay(
          height: WindowSize.matchParent,
          width: WindowSize.matchParent,
          alignment: OverlayAlignment.center,
          visibility: NotificationVisibility.visibilitySecret,
          flag: OverlayFlag.focusPointer,
        );
      }
      
      await FlutterOverlayWindow.shareData(jsonEncode({
        "id": id,
        "prayer": prayerName,
      }));

      const methodChannel = MethodChannel('com.prayer.alarm.app/background');
      await methodChannel.invokeMethod('moveToBackground');
      AppLogger.info('Overlay shown and app minimized to background successfully.');
    } catch (e, s) {
      AppLogger.error('Failed to trigger prayer alarm overlay', e, s);
    }
  }

  @override
  Future<void> schedulePrayerNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDateTime,
    required String soundType,
  }) async {
    AppLogger.info('Scheduling notification ID $id. Now: ${DateTime.now()}, Scheduled local: $scheduledDateTime, Scheduled UTC: ${scheduledDateTime.toUtc()}');
    AppLogger.info('Current tz.local timezone: ${tz.local.name}');
    if (scheduledDateTime.isBefore(DateTime.now())) {
      AppLogger.warning('Cannot schedule notification in past: $scheduledDateTime');
      return;
    }

    final tz.TZDateTime tzScheduledTime = tz.TZDateTime.from(scheduledDateTime.toUtc(), tz.UTC);
    AppLogger.info('tzScheduledTime in UTC: $tzScheduledTime');

    AndroidNotificationDetails androidDetails;
    DarwinNotificationDetails iosDetails;

    if (soundType == 'silent') {
      androidDetails = const AndroidNotificationDetails(
        'prayer_alarms_silent_v3',
        'تنبيهات صامتة',
        channelDescription: 'قناة لإشعارات مواقيت الصلاة بدون صوت',
        importance: Importance.max,
        priority: Priority.high,
        playSound: false,
        enableVibration: false,
      );
      iosDetails = const DarwinNotificationDetails(
        presentAlert: true,
        presentSound: false,
        presentBadge: true,
      );
    } else if (soundType == 'beep') {
      androidDetails = const AndroidNotificationDetails(
        'prayer_alarms_beep_v3',
        'تنبيهات بنغمة قصيرة',
        channelDescription: 'قناة لإشعارات مواقيت الصلاة بنغمة قصيرة',
        importance: Importance.max,
        priority: Priority.high,
        sound: RawResourceAndroidNotificationSound('beep'),
        playSound: true,
        fullScreenIntent: true,
        category: AndroidNotificationCategory.alarm,
      );
      iosDetails = const DarwinNotificationDetails(
        sound: 'beep.caf',
        presentAlert: true,
        presentSound: true,
        presentBadge: true,
      );
    } else {
      // fullAdhan
      androidDetails = const AndroidNotificationDetails(
        'prayer_alarms_full_adhan_v3',
        'تنبيهات الأذان الكامل',
        channelDescription: 'قناة لإشعارات مواقيت الصلاة مع الأذان الكامل',
        importance: Importance.max,
        priority: Priority.high,
        sound: RawResourceAndroidNotificationSound('adhan'),
        playSound: true,
        fullScreenIntent: true,
        category: AndroidNotificationCategory.alarm,
      );
      iosDetails = const DarwinNotificationDetails(
        sound: 'adhan.caf',
        presentAlert: true,
        presentSound: true,
        presentBadge: true,
      );
    }

    final NotificationDetails notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _scheduleZonedNotificationWithFallback(
      id: id,
      title: title,
      body: body,
      tzScheduledTime: tzScheduledTime,
      notificationDetails: notificationDetails,
      scheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      soundType: soundType,
      androidDetails: androidDetails,
      iosDetails: iosDetails,
    );
  }

  Future<void> _scheduleZonedNotificationWithFallback({
    required int id,
    required String title,
    required String body,
    required tz.TZDateTime tzScheduledTime,
    required NotificationDetails notificationDetails,
    required AndroidScheduleMode scheduleMode,
    required String soundType,
    required AndroidNotificationDetails androidDetails,
    required DarwinNotificationDetails iosDetails,
  }) async {
    try {
      await _localNotifications.zonedSchedule(
        id,
        title,
        body,
        tzScheduledTime,
        notificationDetails,
        androidScheduleMode: scheduleMode,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        payload: 'prayer_alarm_$id',
      );
      AppLogger.info('Scheduled notification ID $id with mode: $scheduleMode, sound: $soundType');
    } catch (e, stackTrace) {
      final errorStr = e.toString();
      if (errorStr.contains('invalid_sound')) {
        AppLogger.warning('Custom sound $soundType not found. Retrying with default system sound...');
        final fallbackDetails = NotificationDetails(
          android: const AndroidNotificationDetails(
            'prayer_alarms_default_v3',
            'تنبيهات افتراضية',
            channelDescription: 'قناة احتياطية للتنبيهات بالصوت الافتراضي',
            importance: Importance.max,
            priority: Priority.high,
            playSound: true,
            fullScreenIntent: true,
            category: AndroidNotificationCategory.alarm,
          ),
          iOS: DarwinNotificationDetails(
            presentAlert: iosDetails.presentAlert,
            presentSound: true,
            presentBadge: iosDetails.presentBadge,
          ),
        );
        await _scheduleZonedNotificationWithFallback(
          id: id,
          title: title,
          body: body,
          tzScheduledTime: tzScheduledTime,
          notificationDetails: fallbackDetails,
          scheduleMode: scheduleMode,
          soundType: 'default',
          androidDetails: androidDetails,
          iosDetails: iosDetails,
        );
      } else if (errorStr.contains('exact_alarms_not_permitted')) {
        AppLogger.warning('Exact alarms not permitted. Retrying with inexact schedule mode...');
        if (scheduleMode != AndroidScheduleMode.inexactAllowWhileIdle) {
          await _scheduleZonedNotificationWithFallback(
            id: id,
            title: title,
            body: body,
            tzScheduledTime: tzScheduledTime,
            notificationDetails: notificationDetails,
            scheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
            soundType: soundType,
            androidDetails: androidDetails,
            iosDetails: iosDetails,
          );
        } else {
          AppLogger.error('Failed to schedule notification ID $id even with inexact mode', e, stackTrace);
        }
      } else {
        AppLogger.error('Failed to schedule notification ID $id', e, stackTrace);
      }
    }
  }

  @override
  Future<void> cancelAll() async {
    try {
      await _localNotifications.cancelAll();
      AppLogger.info('All notifications cancelled.');
    } catch (e, stackTrace) {
      AppLogger.error('Failed to cancel all notifications', e, stackTrace);
    }
  }

  @override
  Future<void> cancel(int id) async {
    try {
      await _localNotifications.cancel(id);
      AppLogger.info('Cancelled notification ID $id');
    } catch (e, stackTrace) {
      AppLogger.error('Failed to cancel notification ID $id', e, stackTrace);
    }
  }
}
