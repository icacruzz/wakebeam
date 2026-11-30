import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../core/services/hardware_bridge_service.dart';
import '../controllers/time_sync_controller.dart';
import '../widgets/analog_clock_widget.dart';

class TimeSyncScreen extends ConsumerStatefulWidget {
  const TimeSyncScreen({super.key});

  @override
  ConsumerState<TimeSyncScreen> createState() => _TimeSyncScreenState();
}

class _TimeSyncScreenState extends ConsumerState<TimeSyncScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _breathingController;

  @override
  void initState() {
    super.initState();
    // Ambient breathing cycle: 4000ms Curves.easeInOutSine
    _breathingController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4000),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _breathingController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(timeSyncProvider);
    final now = state.currentTime;

    final screenWidth = MediaQuery.of(context).size.width;
    final clockSize = screenWidth * 0.72;

    return Scaffold(
      backgroundColor: AppColors.canvasBase,
      body: Stack(
        alignment: Alignment.center,
        children: [
          // 1. Ambient Breathing Radial Gradient Horizon
          AnimatedBuilder(
            animation: _breathingController,
            builder: (context, child) {
              final breathValue =
                  Curves.easeInOutSine.transform(_breathingController.value);
              final scale = 0.85 + (breathValue * 0.35);
              final opacity = 0.25 + (breathValue * 0.25);

              return Positioned(
                top: MediaQuery.of(context).size.height * 0.16,
                child: Container(
                  width: clockSize * 1.5 * scale,
                  height: clockSize * 1.5 * scale,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        AppColors.solarAmberStart.withOpacity(opacity * 0.6),
                        AppColors.ambientHorizon.withOpacity(opacity),
                        Colors.transparent,
                      ],
                      stops: const [0.0, 0.5, 1.0],
                    ),
                  ),
                ),
              );
            },
          ),

          // 2. Main Foreground Scrollable Body
          SafeArea(
            bottom: false,
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  const SizedBox(height: 24),

                  // Header Bar
                  _buildHeader(),

                  const SizedBox(height: 60),

                  // Hero Chronometer Widget
                  Center(
                    child: AnalogClockWidget(time: now, size: clockSize),
                  ),

                  const SizedBox(height: 36),

                  // Date Label (Horological style)
                  Text(
                    _formatDate(now).toUpperCase(),
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 2.0,
                    ),
                  ),

                  const SizedBox(height: 120), // Padding for floating nav bar
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    final bridge = ref.read(hardwareBridgeProvider);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text(
          'Wakebeam',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 26,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.5,
          ),
        ),
        OutlinedButton.icon(
          onPressed: () => _toggleHardware(bridge),
          icon: Icon(bridge.isConnected
              ? Icons.bluetooth_connected
              : Icons.bluetooth_searching),
          label: Text(bridge.isConnected ? 'Terhubung' : 'Hubungkan'),
          style: OutlinedButton.styleFrom(
            foregroundColor:
                bridge.isConnected ? Colors.tealAccent : AppColors.textPrimary,
            side: BorderSide(
                color: bridge.isConnected
                    ? Colors.tealAccent
                    : AppColors.textSecondary),
          ),
        ),
      ],
    );
  }

  Future<void> _toggleHardware(HardwareBridgeService bridge) async {
    try {
      if (bridge.isConnected) {
        await bridge.disconnect();
      } else {
        final devices = await bridge.scanDevices();
        if (!mounted) return;
        if (devices.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('WakeBeam-Clock tidak ditemukan.')),
          );
          return;
        }
        final connected = await bridge.connect(devices.first.id);
        if (!connected) throw StateError('Karakteristik BLE tidak ditemukan.');
      }
      if (mounted) setState(() {});
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Koneksi perangkat gagal: $error')),
        );
      }
    }
  }

  String _formatDate(DateTime dt) {
    const days = [
      'SENIN',
      'SELASA',
      'RABU',
      'KAMIS',
      'JUMAT',
      'SABTU',
      'MINGGU'
    ];
    const months = [
      'JAN',
      'FEB',
      'MAR',
      'APR',
      'MEI',
      'JUN',
      'JUL',
      'AGU',
      'SEP',
      'OKT',
      'NOV',
      'DES'
    ];
    final day = days[dt.weekday - 1];
    final month = months[dt.month - 1];
    return '$day, ${dt.day} $month ${dt.year}';
  }
}
