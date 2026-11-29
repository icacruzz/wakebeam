import 'dart:ui';
import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_typography.dart';
import '../../data/models/alarm_model.dart';
import '../../../../shared/widgets/custom_switch.dart';

class AlarmCardWidget extends StatelessWidget {
  final AlarmModel alarm;
  final VoidCallback onTap;
  final ValueChanged<bool> onToggle;
  final VoidCallback onDelete;

  const AlarmCardWidget({
    super.key,
    required this.alarm,
    required this.onTap,
    required this.onToggle,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isEnabled = alarm.isEnabled;

    return Dismissible(
      key: Key('alarm_${alarm.id}'),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        decoration: BoxDecoration(
          color: AppColors.danger.withOpacity(0.15),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.danger.withOpacity(0.3)),
        ),
        child: const Icon(Icons.delete_outline_rounded, color: AppColors.danger, size: 24),
      ),
      onDismissed: (_) => onDelete(),
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 250),
          opacity: isEnabled ? 1.0 : 0.5,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              boxShadow: isEnabled
                  ? [
                      const BoxShadow(
                        color: AppColors.haloGlow,
                        blurRadius: 32,
                        spreadRadius: -4,
                        offset: Offset(4, 0),
                      ),
                    ]
                  : null,
            ),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 20),
              decoration: BoxDecoration(
                color: AppColors.glassSurfaceSolid,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: isEnabled
                      ? AppColors.solarAmberStart.withOpacity(0.4)
                      : AppColors.specularBorderTop,
                  width: 1.0,
                ),
              ),
              child: Row(
                    children: [
                      // Time + Label
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              alarm.formattedTime,
                              style: AppTypography.alarmTime.copyWith(
                                color: isEnabled
                                    ? AppColors.textPrimary
                                    : AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                Text(
                                  alarm.label,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                    color: isEnabled
                                        ? AppColors.textSecondary
                                        : AppColors.textSecondary.withOpacity(0.6),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: isEnabled
                                        ? AppColors.solarAmberStart.withOpacity(0.12)
                                        : AppColors.canvasBase,
                                    borderRadius: BorderRadius.circular(6),
                                    border: Border.all(
                                      color: isEnabled
                                          ? AppColors.solarAmberStart.withOpacity(0.3)
                                          : AppColors.specularBorderBottom,
                                      width: 0.8,
                                    ),
                                  ),
                                  child: Text(
                                    alarm.repeatLabel,
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: isEnabled
                                          ? AppColors.solarAmberStart
                                          : AppColors.textSecondary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            if (alarm.ringtoneLabel.isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  Icon(
                                    Icons.graphic_eq_rounded,
                                    size: 12,
                                    color: isEnabled
                                        ? AppColors.solarAmberStart
                                        : AppColors.textSecondary,
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    alarm.ringtoneLabel,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),

                      // Custom Sun-Toggle Switch
                      CustomSwitch(value: isEnabled, onChanged: onToggle),
                    ],
                  ),
                ),
          ),
        ),
      ),
    );
  }
}

