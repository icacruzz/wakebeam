import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_typography.dart';

class OffsetBadgeWidget extends StatefulWidget {
  final int offsetMs;
  final bool isSyncing;
  final String status;
  final VoidCallback? onResync;

  const OffsetBadgeWidget({
    super.key,
    required this.offsetMs,
    this.isSyncing = false,
    this.status = '',
    this.onResync,
  });

  @override
  State<OffsetBadgeWidget> createState() => _OffsetBadgeWidgetState();
}

class _OffsetBadgeWidgetState extends State<OffsetBadgeWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final offsetSeconds = (widget.offsetMs / 1000).toStringAsFixed(2);
    final sign = widget.offsetMs >= 0 ? '+' : '';
    final displayText = widget.offsetMs == 0
        ? 'NTP SYNCED • ±0.00s'
        : 'NTP SYNCED • $sign${offsetSeconds}s';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.glassSurface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: AppColors.specularBorderTop,
          width: 1,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1A000000),
            blurRadius: 16,
            spreadRadius: -2,
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Emerald pulsating dot
          FadeTransition(
            opacity: Tween(begin: 0.4, end: 1.0).animate(_pulseController),
            child: Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(
                color: AppColors.syncEmerald,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.syncEmerald,
                    blurRadius: 6,
                    spreadRadius: 1,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 10),
          Text(
            widget.isSyncing ? 'SYNCING ATOMIC CLOCK...' : displayText,
            style: AppTypography.offsetBadge.copyWith(
              color: AppColors.textPrimary,
              fontSize: 11,
              letterSpacing: 1.0,
            ),
          ),
        ],
      ),
    );
  }
}

