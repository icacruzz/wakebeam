import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../data/models/alarm_model.dart';
import '../controllers/alarm_controller.dart';
import '../widgets/alarm_card_widget.dart';
import 'set_alarm_screen.dart';

class AlarmListScreen extends ConsumerWidget {
  const AlarmListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final alarms = ref.watch(alarmsProvider);
    final notifier = ref.read(alarmsProvider.notifier);

    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 32, 24, 0),
              child: _buildHeader(context),
            ),

            const SizedBox(height: 24),

            // Alarm List
            Expanded(
              child: alarms.isEmpty
                  ? _buildEmptyState()
                  : ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      itemCount: alarms.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final alarm = alarms[index];
                        return AlarmCardWidget(
                          alarm: alarm,
                          onTap: () => _openSetAlarm(context, ref, alarm: alarm),
                          onToggle: (_) => notifier.toggleAlarm(alarm.id),
                          onDelete: () => notifier.deleteAlarm(alarm.id),
                        );
                      },
                    ),
            ),

            const SizedBox(height: 16),
          ],
        ),
      ),
      floatingActionButton: _buildFab(context, ref),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppColors.glowAmberSoft,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.glowAmber),
          ),
          child: const Icon(Icons.alarm_rounded, color: AppColors.primary, size: 22),
        ),
        const SizedBox(width: 14),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Alarm',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
            ),
            Text(
              'Kelola jadwal bangun tidurmu',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: AppColors.glowAmberSoft,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.alarm_add_rounded, color: AppColors.primary, size: 48),
          ),
          const SizedBox(height: 20),
          const Text(
            'Belum ada alarm',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Ketuk tombol + untuk menambahkan alarm baru',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildFab(BuildContext context, WidgetRef ref) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: AppColors.glowAmber,
            blurRadius: 16,
            spreadRadius: 2,
          ),
        ],
      ),
      child: FloatingActionButton.extended(
        onPressed: () => _openSetAlarm(context, ref),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.backgroundDark,
        elevation: 0,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Tambah Alarm', style: TextStyle(fontWeight: FontWeight.w700)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
    );
  }

  void _openSetAlarm(BuildContext context, WidgetRef ref, {AlarmModel? alarm}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SetAlarmScreen(existingAlarm: alarm),
      ),
    );
  }
}
