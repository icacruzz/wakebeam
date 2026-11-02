import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_typography.dart';
import '../controllers/time_sync_controller.dart';
import '../widgets/analog_clock_widget.dart';
import '../widgets/offset_badge_widget.dart';

class TimeSyncScreen extends ConsumerWidget {
  const TimeSyncScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(timeSyncProvider);
    final notifier = ref.read(timeSyncProvider.notifier);
    final now = state.currentTime;

    final hour = now.hour.toString().padLeft(2, '0');
    final minute = now.minute.toString().padLeft(2, '0');
    final second = now.second.toString().padLeft(2, '0');

    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              const SizedBox(height: 40),

              // Header
              _buildHeader(),

              const SizedBox(height: 48),

              // Analog Clock
              AnalogClockWidget(time: now, size: 220),

              const SizedBox(height: 36),

              // Digital Clock
              _buildDigitalClock(hour, minute, second),

              const SizedBox(height: 16),

              // Date
              Text(
                _formatDate(now),
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondary,
                    ),
              ),

              const SizedBox(height: 28),

              // NTP Status Badge
              OffsetBadgeWidget(
                offsetMs: state.offsetMs,
                isSyncing: state.isSyncing,
                status: state.syncStatus,
              ),

              const SizedBox(height: 32),

              // Sync Info Card
              _buildSyncCard(state),

              const SizedBox(height: 24),

              // Sync Button
              _buildSyncButton(notifier, state.isSyncing),

              const SizedBox(height: 48),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppColors.glowAmberSoft,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.glowAmber),
          ),
          child: const Icon(Icons.access_time_rounded, color: AppColors.primary, size: 22),
        ),
        const SizedBox(width: 14),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Sinkronisasi Waktu',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            Text(
              'NTP • pool.ntp.org',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDigitalClock(String hour, String minute, String second) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(hour, style: AppTypography.clockDisplay.copyWith(color: AppColors.textPrimary)),
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(
            ':',
            style: AppTypography.clockDisplay.copyWith(color: AppColors.primary),
          ),
        ),
        Text(minute, style: AppTypography.clockDisplay.copyWith(color: AppColors.textPrimary)),
        Padding(
          padding: const EdgeInsets.only(bottom: 6, left: 6),
          child: Text(
            second,
            style: AppTypography.clockSeconds.copyWith(color: AppColors.textSecondary),
          ),
        ),
      ],
    );
  }

  Widget _buildSyncCard(TimeSyncState state) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surfaceDark,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          _infoRow(
            icon: Icons.schedule_rounded,
            label: 'Server NTP',
            value: 'pool.ntp.org',
          ),
          const SizedBox(height: 14),
          const Divider(color: AppColors.border, height: 0),
          const SizedBox(height: 14),
          _infoRow(
            icon: Icons.swap_horiz_rounded,
            label: 'Selisih Waktu',
            value: state.offsetMs == 0
                ? '±0.00s'
                : '${state.offsetMs > 0 ? '+' : ''}${(state.offsetMs / 1000).toStringAsFixed(3)}s',
            valueColor: state.offsetMs.abs() < 500 ? AppColors.success : AppColors.warning,
          ),
          const SizedBox(height: 14),
          const Divider(color: AppColors.border, height: 0),
          const SizedBox(height: 14),
          _infoRow(
            icon: Icons.wifi_rounded,
            label: 'Status',
            value: state.syncStatus,
            valueColor: state.isSyncing ? AppColors.textSecondary : AppColors.success,
          ),
        ],
      ),
    );
  }

  Widget _infoRow({
    required IconData icon,
    required String label,
    required String value,
    Color? valueColor,
  }) {
    return Row(
      children: [
        Icon(icon, color: AppColors.primary, size: 18),
        const SizedBox(width: 12),
        Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
        const Spacer(),
        Text(
          value,
          style: AppTypography.offsetBadge.copyWith(
            color: valueColor ?? AppColors.textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _buildSyncButton(TimeSyncNotifier notifier, bool isSyncing) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: isSyncing ? null : () => notifier.syncNow(),
        icon: isSyncing
            ? const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation(AppColors.backgroundDark),
                ),
              )
            : const Icon(Icons.sync_rounded, size: 18),
        label: Text(isSyncing ? 'Menyinkronkan...' : 'Sinkronkan Sekarang'),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.backgroundDark,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
        ),
      ),
    );
  }

  String _formatDate(DateTime dt) {
    const days = ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'];
    const months = [
      'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
      'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
    ];
    final day = days[dt.weekday - 1];
    final month = months[dt.month - 1];
    return '$day, ${dt.day} $month ${dt.year}';
  }
}
