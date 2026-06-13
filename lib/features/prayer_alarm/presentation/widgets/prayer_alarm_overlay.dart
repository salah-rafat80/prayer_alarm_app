import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_overlay_window/flutter_overlay_window.dart';

class PrayerAlarmOverlay extends StatefulWidget {
  const PrayerAlarmOverlay({super.key});

  @override
  State<PrayerAlarmOverlay> createState() => _PrayerAlarmOverlayState();
}

class _PrayerAlarmOverlayState extends State<PrayerAlarmOverlay> with SingleTickerProviderStateMixin {
  String _prayerName = 'الصلاة';
  int? _notificationId;
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    // Listen for data from the main app
    FlutterOverlayWindow.overlayListener.listen((event) {
      if (event != null && event is String) {
        try {
          final data = jsonDecode(event);
          if (data is Map) {
            setState(() {
              _prayerName = data['prayer'] ?? 'الصلاة';
              _notificationId = data['id'];
            });
          }
        } catch (_) {
          setState(() {
            _prayerName = event;
          });
        }
      }
    });
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _stopAlarm() async {
    try {
      final localNotifications = FlutterLocalNotificationsPlugin();
      if (_notificationId != null) {
        await localNotifications.cancel(_notificationId!);
      } else {
        await localNotifications.cancelAll();
      }
    } catch (_) {
      // Ignore errors in overlay isolate
    }
    await FlutterOverlayWindow.closeOverlay();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Center(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 24),
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  Color(0xFF00332C), // Extremely dark teal
                  Color(0xFF004D40), // Classic dark teal
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(32),
              border: Border.all(
                color: const Color(0xFFD4AF37).withValues(alpha: 0.3), // Gold border
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.5),
                  blurRadius: 25,
                  spreadRadius: 5,
                  offset: const Offset(0, 10),
                ),
                BoxShadow(
                  color: const Color(0xFF00695C).withValues(alpha: 0.3),
                  blurRadius: 15,
                  spreadRadius: 2,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Mosque arch/dome decoration icon
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFD4AF37).withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: const Color(0xFFD4AF37).withValues(alpha: 0.3),
                      width: 1,
                    ),
                  ),
                  child: const Icon(
                    Icons.notifications_active_outlined,
                    color: Color(0xFFD4AF37),
                    size: 48,
                  ),
                ),
                const SizedBox(height: 24),
                
                // Alert Title
                const Text(
                  'حان موعد الأذان',
                  style: TextStyle(
                    color: Color(0xFFFAF9F6),
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Cairo',
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),

                // Prayer Name (with pulse scale animation)
                AnimatedBuilder(
                  animation: _pulseController,
                  builder: (context, child) {
                    final scale = 1.0 + (_pulseController.value * 0.05);
                    return Transform.scale(
                      scale: scale,
                      child: Text(
                        'صلاة $_prayerName',
                        style: const TextStyle(
                          color: Color(0xFFD4AF37), // Warm Gold
                          fontSize: 32,
                          fontWeight: FontWeight.w900,
                          fontFamily: 'Cairo',
                          shadows: [
                            Shadow(
                              color: Color(0x66D4AF37),
                              blurRadius: 8,
                            ),
                          ],
                        ),
                        textAlign: TextAlign.center,
                      ),
                    );
                  },
                ),
                const SizedBox(height: 16),
                
                // Helpful instruction text
                const Text(
                  'أقم صلاتك تُرْحَمْ، وتَقَبَّل اللهُ مِنَّا ومِنْكم صالحَ الأعمال.',
                  style: TextStyle(
                    color: Color(0xFFBDC3C7),
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    fontFamily: 'Cairo',
                    height: 1.5,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),

                // Cancel Button with Pulsing Gold Rings
                AnimatedBuilder(
                  animation: _pulseController,
                  builder: (context, child) {
                    return Stack(
                      alignment: Alignment.center,
                      children: [
                        // Outer pulsing circle
                        Container(
                          width: 84 + (_pulseController.value * 16),
                          height: 84 + (_pulseController.value * 16),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: const Color(0xFFE74C3C).withValues(alpha: 0.3 - (_pulseController.value * 0.3)),
                              width: 2,
                            ),
                          ),
                        ),
                        // Inner pulsing circle
                        Container(
                          width: 76 + (_pulseController.value * 8),
                          height: 76 + (_pulseController.value * 8),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: const Color(0xFFE74C3C).withValues(alpha: 0.5 - (_pulseController.value * 0.5)),
                              width: 1.5,
                            ),
                          ),
                        ),
                        // The button itself
                        GestureDetector(
                          onTap: _stopAlarm,
                          child: Container(
                            width: 68,
                            height: 68,
                            decoration: const BoxDecoration(
                              color: Color(0xFFE74C3C), // Crimson red for cancel
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Color(0x66E74C3C),
                                  blurRadius: 10,
                                  offset: Offset(0, 4),
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.close_rounded,
                              color: Colors.white,
                              size: 36,
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 16),
                
                // Mute text
                const Text(
                  'إيقاف الأذان والتنبيه',
                  style: TextStyle(
                    color: Color(0xFFE74C3C),
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Cairo',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
