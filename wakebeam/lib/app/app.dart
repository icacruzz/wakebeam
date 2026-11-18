import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';

import '../app/theme/app_colors.dart';
import '../app/theme/app_theme.dart';
import '../features/onboarding/presentation/screens/welcome_screen.dart';
import '../features/time_sync/presentation/screens/time_sync_screen.dart';
import '../features/alarm/presentation/screens/alarm_list_screen.dart';
import '../features/wallpaper/presentation/screens/wallpaper_screen.dart';

class WakebeamApp extends StatelessWidget {
  const WakebeamApp({
    super.key,
    required this.showWelcome,
    required this.onWelcomeComplete,
  });

  final bool showWelcome;
  final Future<void> Function() onWelcomeComplete;

  @override
  Widget build(BuildContext context) {
    return ProviderScope(
      child: MaterialApp(
        title: 'Wakebeam',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.dark,
        home: _WakebeamEntry(
          showWelcome: showWelcome,
          onWelcomeComplete: onWelcomeComplete,
        ),
      ),
    );
  }
}

class _WakebeamEntry extends StatefulWidget {
  const _WakebeamEntry({
    required this.showWelcome,
    required this.onWelcomeComplete,
  });

  final bool showWelcome;
  final Future<void> Function() onWelcomeComplete;

  @override
  State<_WakebeamEntry> createState() => _WakebeamEntryState();
}

class _WakebeamEntryState extends State<_WakebeamEntry> {
  Widget? _destination;

  @override
  void initState() {
    super.initState();
    Future<void>.delayed(const Duration(milliseconds: 1200), () {
      if (!mounted) return;
      setState(() {
        _destination = widget.showWelcome
            ? WelcomeScreen(onStart: _finishWelcome)
            : const _WakebeamShell();
      });
    });
  }

  Future<void> _finishWelcome() async {
    await widget.onWelcomeComplete();
    if (!mounted) return;
    setState(() => _destination = const _WakebeamShell());
  }

  @override
  Widget build(BuildContext context) =>
      _destination ?? const _WakebeamSplashScreen();
}

class _WakebeamSplashScreen extends StatelessWidget {
  const _WakebeamSplashScreen();

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.white,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: Center(
                  child: Image.asset(
                    'assets/images/wakebeam_splash_mascot.png',
                    width: 160,
                    height: 182,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
              const Padding(
                padding: EdgeInsets.only(bottom: 48),
                child: Column(
                  children: [
                    Text(
                      'dari',
                      style: TextStyle(
                        color: Color(0xFF858585),
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      '</>Aseli',
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        height: 1.1,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WakebeamShell extends StatefulWidget {
  const _WakebeamShell();

  @override
  State<_WakebeamShell> createState() => _WakebeamShellState();
}

class _WakebeamShellState extends State<_WakebeamShell> {
  int _currentIndex = 0;

  static const _screens = [
    TimeSyncScreen(),
    AlarmListScreen(),
    WallpaperScreen(),
  ];

  static const _navItems = [
    NavigationDestination(
      icon: Icon(Icons.access_time_outlined),
      selectedIcon: Icon(Icons.access_time_filled_rounded),
      label: 'Waktu',
    ),
    NavigationDestination(
      icon: Icon(Icons.alarm_outlined),
      selectedIcon: Icon(Icons.alarm_rounded),
      label: 'Alarm',
    ),
    NavigationDestination(
      icon: Icon(Icons.wallpaper_outlined),
      selectedIcon: Icon(Icons.wallpaper_rounded),
      label: 'Wallpaper',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.border, width: 1)),
      ),
      child: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (i) => setState(() => _currentIndex = i),
        destinations: _navItems,
        backgroundColor: AppColors.surfaceDark,
        indicatorColor: AppColors.glowAmberSoft,
        surfaceTintColor: Colors.transparent,
        shadowColor: Colors.transparent,
        elevation: 0,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      ),
    );
  }
}
