import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
      backgroundColor: AppColors.canvasBase,
      body: Stack(
        children: [
          // Ambient glow at top right
          Positioned(
            top: -100,
            right: -60,
            child: Container(
              width: 300,
              height: 300,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppColors.ambientHorizon,
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),

          SafeArea(
            bottom: false,
            child: CustomScrollView(
              slivers: [
                // Header
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 28, 24, 0),
                    child: _buildHeader(context, alarms),
                  ),
                ),

                const SliverToBoxAdapter(child: SizedBox(height: 20)),

                // Next Wakeup Hero Card
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: _buildNextWakeupCard(alarms),
                  ),
                ),

                const SliverToBoxAdapter(child: SizedBox(height: 24)),

                // Section Label
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'SEMUA ALARM',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.5,
                          ),
                        ),
                        Text(
                          '${alarms.where((a) => a.isEnabled).length} aktif',
                          style: const TextStyle(
                            color: AppColors.solarAmberStart,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SliverToBoxAdapter(child: SizedBox(height: 12)),

                // Alarm List or Empty State
                if (alarms.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: _buildEmptyState(context, ref),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(24, 0, 24, 120),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final alarm = alarms[index];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: AlarmCardWidget(
                              alarm: alarm,
                              onTap: () => _openSetAlarm(context, ref, alarm: alarm),
                              onToggle: (_) => notifier.toggleAlarm(alarm.id),
                              onDelete: () => notifier.deleteAlarm(alarm.id),
                            ),
                          );
                        },
                        childCount: alarms.length,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: _buildFab(context, ref),
    );
  }

  Widget _buildHeader(BuildContext context, List<AlarmModel> alarms) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Alarms',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.5,
                  ),
            ),
            const SizedBox(height: 2),
            const Text(
              'Simulasi fajar & presisi bangun',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
              ),
            ),
          ],
        ),
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppColors.glassSurface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.specularBorderTop),
          ),
          child: const Icon(
            Icons.wb_twilight_rounded,
            color: AppColors.solarAmberStart,
            size: 22,
          ),
        ),
      ],
    );
  }

  Widget _buildNextWakeupCard(List<AlarmModel> alarms) {
    final enabledAlarms = alarms.where((a) => a.isEnabled).toList();
    final nextText = _calculateNextWakeup(enabledAlarms);

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: AppColors.haloGlow,
            blurRadius: 28,
            spreadRadius: -6,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.solarAmberStart.withOpacity(0.18),
                  AppColors.glassSurface,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: AppColors.solarAmberStart.withOpacity(0.35),
                width: 1,
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.solarAmberStart, AppColors.solarAmberEnd],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.solarAmberStart.withOpacity(0.5),
                        blurRadius: 16,
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.wb_sunny_rounded,
                    color: AppColors.canvasBase,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'WAKTU BANGUN TERDEKAT',
                        style: TextStyle(
                          color: AppColors.solarAmberStart,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        nextText,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _calculateNextWakeup(List<AlarmModel> enabledAlarms) {
    if (enabledAlarms.isEmpty) return 'Belum ada alarm aktif';

    final now = DateTime.now();
    DateTime? soonest;

    for (final a in enabledAlarms) {
      var candidate = DateTime(now.year, now.month, now.day, a.hour, a.minute);
      if (candidate.isBefore(now)) {
        candidate = candidate.add(const Duration(days: 1));
      }
      if (soonest == null || candidate.isBefore(soonest)) {
        soonest = candidate;
      }
    }

    if (soonest == null) return 'Semua alarm non-aktif';
    final diff = soonest.difference(now);
    final hours = diff.inHours;
    final mins = diff.inMinutes % 60;

    if (hours == 0 && mins == 0) return 'Cahaya fajar menyala kurang dari semenit lagi';
    if (hours == 0) return 'Cahaya fajar menyala dalam $mins menit';
    return 'Cahaya fajar menyala dalam $hours jam $mins menit';
  }

  Widget _buildEmptyState(BuildContext context, WidgetRef ref) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(28),
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.glassSurface,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.haloGlow,
                    blurRadius: 32,
                    spreadRadius: -4,
                  ),
                ],
              ),
              child: const Icon(
                Icons.wb_twilight_rounded,
                color: AppColors.solarAmberStart,
                size: 48,
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Belum Ada Alarm',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Mulai bangun alami dengan simulasi fajar bertahap Wakebeam.',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 13, height: 1.4),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => _openSetAlarm(context, ref),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Buat Alarm Pertama'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.solarAmberStart,
                foregroundColor: AppColors.canvasBase,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFab(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 80), // Above floating pill nav bar
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          boxShadow: const [
            BoxShadow(
              color: AppColors.haloGlow,
              blurRadius: 24,
              spreadRadius: -2,
            ),
          ],
        ),
        child: FloatingActionButton.extended(
          onPressed: () {
            HapticFeedback.lightImpact();
            _openSetAlarm(context, ref);
          },
          backgroundColor: AppColors.solarAmberStart,
          foregroundColor: AppColors.canvasBase,
          elevation: 0,
          icon: const Icon(Icons.add_rounded, size: 22),
          label: const Text(
            'Tambah Alarm',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
          ),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        ),
      ),
    );
  }

  void _openSetAlarm(BuildContext context, WidgetRef ref, {AlarmModel? alarm}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => SetAlarmScreen(existingAlarm: alarm),
    );
  }
}

