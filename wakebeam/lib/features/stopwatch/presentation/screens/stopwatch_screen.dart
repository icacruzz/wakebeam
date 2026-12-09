import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';

class StopwatchScreen extends StatelessWidget {
  const StopwatchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvasBase,
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.glassSurfaceSolid,
                  border: Border.all(color: AppColors.specularBorderTop),
                ),
                child: const Icon(
                  Icons.timer_outlined,
                  size: 40,
                  color: AppColors.solarAmberStart,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Stopwatch',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Segera hadir',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
