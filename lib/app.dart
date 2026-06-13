import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/constants/app_strings.dart';
import 'core/constants/app_colors.dart';
import 'core/di/injection.dart';
import 'features/prayer_times/presentation/pages/home_page.dart';
import 'features/prayer_times/presentation/cubit/prayer_times_cubit.dart';
import 'features/location/presentation/cubit/location_cubit.dart';
import 'features/prayer_alarm/presentation/pages/alarm_settings_page.dart';
import 'features/prayer_alarm/presentation/cubit/alarm_settings_cubit.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<LocationCubit>(
          create: (context) => sl<LocationCubit>(),
        ),
        BlocProvider<PrayerTimesCubit>(
          create: (context) => sl<PrayerTimesCubit>(),
        ),
        BlocProvider<AlarmSettingsCubit>(
          create: (context) => sl<AlarmSettingsCubit>()..loadSettings(),
        ),
      ],
      child: MaterialApp(
        title: AppStrings.appName,
        debugShowCheckedModeBanner: false,
        locale: const Locale('ar', 'AE'), // Default to Arabic RTL
        supportedLocales: const [
          Locale('ar', 'AE'),
        ],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: AppColors.primary,
            brightness: Brightness.light,
          ),
          useMaterial3: true,
        ),
        initialRoute: '/',
        routes: {
          '/': (context) => const AppShell(),
          '/home': (context) => const HomePage(),
          '/settings': (context) => const AlarmSettingsPage(),
        },
      ),
    );
  }
}

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _currentIndex = 0;

  final List<Widget> _pages = const [
    HomePage(),
    AlarmSettingsPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: IndexedStack(
          index: _currentIndex,
          children: _pages,
        ),
        bottomNavigationBar: Container(
          decoration: const BoxDecoration(
            boxShadow: [
              BoxShadow(
                color: AppColors.shadow,
                blurRadius: 10,
                offset: Offset(0, -2),
              ),
            ],
          ),
          child: BottomNavigationBar(
            currentIndex: _currentIndex,
            onTap: (index) {
              setState(() {
                _currentIndex = index;
              });
            },
            backgroundColor: AppColors.cardBg,
            selectedItemColor: AppColors.primary,
            unselectedItemColor: AppColors.textSecondary,
            selectedLabelStyle: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
            unselectedLabelStyle: const TextStyle(
              fontSize: 12,
            ),
            type: BottomNavigationBarType.fixed,
            elevation: 0,
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.access_time_rounded),
                activeIcon: Icon(Icons.access_time_filled_rounded),
                label: 'مواقيت الصلاة',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.settings_rounded),
                activeIcon: Icon(Icons.settings_applications_rounded),
                label: 'إعدادات المنبه',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
