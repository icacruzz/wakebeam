import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/theme/app_colors.dart';
import '../app/theme/app_theme.dart';
import '../features/onboarding/presentation/screens/welcome_screen.dart';
import '../features/alarm/presentation/screens/alarm_list_screen.dart';
import '../features/world_clock/presentation/screens/indonesia_world_clock_screen.dart';
import '../features/hardware/presentation/screens/hardware_connect_screen.dart';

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
        theme: AppTheme.darkTheme,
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
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        systemNavigationBarColor: AppColors.canvasBase,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: AppColors.canvasBase,
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: Center(
                  child: Container(
                    width: 176,
                    height: 176,
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.solarAmberStart.withValues(alpha: 0.45),
                        width: 2,
                      ),
                      boxShadow: const [
                        BoxShadow(
                          color: AppColors.haloGlow,
                          blurRadius: 48,
                          spreadRadius: 8,
                        ),
                      ],
                    ),
                    child: ClipOval(
                      child: Image.asset(
                        'assets/images/wakebeam_splash_mascot.png',
                        fit: BoxFit.cover,
                      ),
                    ),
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
                        color: AppColors.textSecondary,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      '</>Aseli',
                      style: TextStyle(
                        color: AppColors.solarAmberStart,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.0,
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
    AlarmListScreen(),
    IndonesiaWorldClockScreen(),
    HardwareConnectScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvasBase,
      extendBody: true, // Allows content behind floating pill nav
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: _buildFloatingGlassPillNav(),
    );
  }

  // PRD 4.1: Floating Glass Pill Navigation Bar
  Widget _buildFloatingGlassPillNav() {
    final navItems = [
      {'icon': Icons.alarm_rounded, 'label': 'Alarm'},
      {'icon': Icons.public_rounded, 'label': 'Jam Dunia'},
      {'icon': Icons.wifi_rounded, 'label': 'Hardware'},
    ];

    return Container(
      margin: const EdgeInsets.fromLTRB(24, 0, 24, 20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(32),
        boxShadow: const [
          BoxShadow(
            color: Color(0x3D000000),
            blurRadius: 28,
            spreadRadius: -4,
          ),
          BoxShadow(
            color: AppColors.haloGlow,
            blurRadius: 24,
            spreadRadius: -10,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(32),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
          child: Container(
            height: 64,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: AppColors.glassSurface,
              borderRadius: BorderRadius.circular(32),
              border: Border.all(
                color: AppColors.specularBorderTop,
                width: 1,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: List.generate(navItems.length, (index) {
                final isSelected = _currentIndex == index;
                final item = navItems[index];

                return GestureDetector(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    setState(() => _currentIndex = index);
                  },
                  behavior: HitTestBehavior.opaque,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeOutCubic,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          item['icon'] as IconData,
                          size: 22,
                          color: isSelected
                              ? AppColors.solarAmberStart
                              : AppColors.textSecondary,
                        ),
                        const SizedBox(height: 4),
                        // Glowing amber dot below active tab
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: isSelected ? 5 : 0,
                          height: isSelected ? 5 : 0,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.solarAmberStart,
                            boxShadow: isSelected
                                ? const [
                                    BoxShadow(
                                      color: AppColors.solarAmberStart,
                                      blurRadius: 8,
                                      spreadRadius: 1,
                                    )
                                  ]
                                : null,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}

