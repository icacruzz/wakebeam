import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_typography.dart';

class OffsetBadgeWidget extends StatelessWidget {
  final int offsetMs;
  final bool isSyncing;
  final String status;

  const OffsetBadgeWidget({
    super.key,
    required this.offsetMs,
    this.isSyncing = false,
    this.status = '',
  });

  @override
  Widget build(BuildContext context) {
    final isGood = offsetMs.abs() < 500;
    final color = isSyncing
        ? AppColors.textSecondary
        : isGood
            ? AppColors.success
            : AppColors.warning;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.4), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isSyncing)
            SizedBox(
              width: 12,
              height: 12,
              child: CircularProgressIndicator(
                strokeWidth: 1.5,
                valueColor: AlwaysStoppedAnimation(color),
              ),
            )
          else
            Icon(
              isGood ? Icons.check_circle_outline : Icons.info_outline,
              size: 14,
              color: color,
            ),
          const SizedBox(width: 6),
          Text(
            isSyncing ? 'Menyinkronkan...' : status,
            style: AppTypography.offsetBadge.copyWith(color: color),
          ),
        ],
      ),
    );
  }
}
