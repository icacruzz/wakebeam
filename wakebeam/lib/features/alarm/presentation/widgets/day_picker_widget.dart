import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../app/theme/app_colors.dart';

class DayPickerWidget extends StatelessWidget {
  final List<bool> selectedDays; // [Mon, Tue, Wed, Thu, Fri, Sat, Sun]
  final ValueChanged<List<bool>> onChanged;

  const DayPickerWidget({
    super.key,
    required this.selectedDays,
    required this.onChanged,
  });

  static const _labels = ['S', 'S', 'R', 'K', 'J', 'S', 'M'];

  void _toggle(int index) {
    HapticFeedback.selectionClick();
    final updated = List<bool>.from(selectedDays);
    updated[index] = !updated[index];
    onChanged(updated);
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(7, (i) {
        final active = selectedDays[i];
        return GestureDetector(
          onTap: () => _toggle(i),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: active
                  ? AppColors.solarAmberStart.withOpacity(0.15)
                  : AppColors.glassSurfaceSolid,
              border: Border.all(
                color: active
                    ? AppColors.solarAmberStart.withOpacity(0.8)
                    : AppColors.specularBorderBottom,
                width: active ? 1.5 : 1.0,
              ),
              boxShadow: active
                  ? [
                      const BoxShadow(
                        color: AppColors.haloGlow,
                        blurRadius: 10,
                        spreadRadius: -2,
                      )
                    ]
                  : null,
            ),
            child: Center(
              child: Text(
                _labels[i],
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                  color: active ? AppColors.solarAmberStart : AppColors.textSecondary,
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}

