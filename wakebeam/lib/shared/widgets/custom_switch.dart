import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../app/theme/app_colors.dart';

class CustomSwitch extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;

  const CustomSwitch({
    super.key,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        onChanged(!value);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOutSine,
        width: 54,
        height: 30,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15),
          color: value ? AppColors.glassSurfaceSolid : const Color(0xFF13161C),
          border: Border.all(
            color: value
                ? AppColors.solarAmberStart.withOpacity(0.6)
                : AppColors.specularBorderBottom,
            width: 1,
          ),
          boxShadow: value
              ? [
                  const BoxShadow(
                    color: AppColors.haloGlow,
                    blurRadius: 16,
                    spreadRadius: -2,
                  )
                ]
              : null,
        ),
        child: AnimatedAlign(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutBack,
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            width: 22,
            height: 22,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: value
                  ? const LinearGradient(
                      colors: [
                        AppColors.solarAmberStart,
                        AppColors.solarAmberEnd,
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    )
                  : null,
              color: value ? null : AppColors.textSecondary.withOpacity(0.4),
              boxShadow: value
                  ? [
                      BoxShadow(
                        color: AppColors.solarAmberStart.withOpacity(0.6),
                        blurRadius: 8,
                        spreadRadius: 0,
                      )
                    ]
                  : null,
            ),
            child: value
                ? const Icon(
                    Icons.wb_sunny_rounded,
                    size: 13,
                    color: AppColors.canvasBase,
                  )
                : null,
          ),
        ),
      ),
    );
  }
}

