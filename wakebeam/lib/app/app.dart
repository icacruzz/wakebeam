import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/theme/app_colors.dart';
import '../app/theme/app_theme.dart';
import '../features/time_sync/presentation/screens/time_sync_screen.dart';
import '../features/alarm/presentation/screens/alarm_list_screen.dart';
import '../features/wallpaper/presentation/screens/wallpaper_screen.dart';

class WakebeamApp extends StatelessWidget {
  const WakebeamApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ProviderScope(
      child: MaterialApp(
        title: 'Wakebeam',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.dark,
        home: const _WakebeamShell(),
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
