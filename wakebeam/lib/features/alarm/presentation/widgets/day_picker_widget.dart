import 'package:flutter/material.dart';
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
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: active ? AppColors.primary : AppColors.surfaceDark,
              border: Border.all(
                color: active ? AppColors.primary : AppColors.border,
                width: 1.5,
              ),
              boxShadow: active
                  ? [BoxShadow(color: AppColors.glowAmber, blurRadius: 8, spreadRadius: -1)]
                  : [],
            ),
            child: Center(
              child: Text(
                _labels[i],
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: active ? AppColors.backgroundDark : AppColors.textSecondary,
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}
