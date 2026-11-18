import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../data/models/alarm_model.dart';
import '../controllers/alarm_controller.dart';
import '../widgets/day_picker_widget.dart';
import '../../../../shared/widgets/custom_text_field.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../../../ringtone/presentation/screens/ringtone_picker_screen.dart';

class SetAlarmScreen extends ConsumerStatefulWidget {
  final AlarmModel? existingAlarm;

  const SetAlarmScreen({super.key, this.existingAlarm});

  @override
  ConsumerState<SetAlarmScreen> createState() => _SetAlarmScreenState();
}

class _SetAlarmScreenState extends ConsumerState<SetAlarmScreen> {
  late TimeOfDay _selectedTime;
  late List<bool> _repeatDays;
  late TextEditingController _labelController;
  String _ringtonePath = '';
  String _ringtoneLabel = 'Default';

  bool get _isEditing => widget.existingAlarm != null;

  @override
  void initState() {
    super.initState();
    final alarm = widget.existingAlarm;
    if (alarm != null) {
      _selectedTime = TimeOfDay(hour: alarm.hour, minute: alarm.minute);
      _repeatDays = List.from(alarm.repeatDays);
      _labelController = TextEditingController(text: alarm.label);
      _ringtonePath = alarm.ringtonePath;
      _ringtoneLabel = alarm.ringtoneLabel;
    } else {
      _selectedTime = TimeOfDay.now();
      _repeatDays = List.filled(7, false);
      _labelController = TextEditingController(text: 'Alarm');
      _ringtonePath = '';
      _ringtoneLabel = 'Default';
    }
  }

  @override
  void dispose() {
    _labelController.dispose();
    super.dispose();
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.dark(
            primary: AppColors.primary,
            onPrimary: AppColors.backgroundDark,
            surface: AppColors.surfaceDark,
            onSurface: AppColors.textPrimary,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      setState(() => _selectedTime = picked);
    }
  }

  Future<void> _pickRingtone() async {
    final result = await Navigator.push<Map<String, String>>(
      context,
      MaterialPageRoute(builder: (_) => const RingtonePickerScreen()),
    );
    if (result != null) {
      setState(() {
        _ringtonePath = result['path'] ?? '';
        _ringtoneLabel = result['label'] ?? 'Default';
      });
    }
  }

  void _save() {
    final notifier = ref.read(alarmsProvider.notifier);
    final alarm = AlarmModel(
      id: widget.existingAlarm?.id ?? notifier.nextId,
      label: _labelController.text.trim().isEmpty ? 'Alarm' : _labelController.text.trim(),
      hour: _selectedTime.hour,
      minute: _selectedTime.minute,
      isEnabled: true,
      repeatDays: _repeatDays,
      ringtonePath: _ringtonePath,
      ringtoneLabel: _ringtoneLabel,
    );

    if (_isEditing) {
      notifier.updateAlarm(alarm);
    } else {
      notifier.addAlarm(alarm);
    }

    Navigator.pop(context);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(_isEditing ? 'Alarm diperbarui' : 'Alarm ditambahkan'),
        backgroundColor: AppColors.surfaceDark,
      ),
    );
  }

  void _confirmDelete() {
    if (widget.existingAlarm == null) return;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surfaceDark,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Hapus Alarm', style: TextStyle(color: AppColors.textPrimary)),
        content: const Text(
          'Apakah kamu yakin ingin menghapus alarm ini?',
          style: TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal', style: TextStyle(color: AppColors.textSecondary)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              ref.read(alarmsProvider.notifier).deleteAlarm(widget.existingAlarm!.id);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Alarm berhasil dihapus'),
                  backgroundColor: AppColors.surfaceDark,
                ),
              );
            },
            child: const Text('Hapus', style: TextStyle(color: AppColors.danger, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final h = _selectedTime.hour.toString().padLeft(2, '0');
    final m = _selectedTime.minute.toString().padLeft(2, '0');

    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      appBar: AppBar(
        backgroundColor: AppColors.backgroundDark,
        title: Text(
          _isEditing ? 'Edit Alarm' : 'Alarm Baru',
          style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w700),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          if (_isEditing)
            IconButton(
              icon: const Icon(Icons.delete_outline_rounded, color: AppColors.danger),
              tooltip: 'Hapus Alarm',
              onPressed: _confirmDelete,
            ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Time Picker Display
              GestureDetector(
                onTap: _pickTime,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 32),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceDark,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: AppColors.glowAmber),
                    boxShadow: [
                      BoxShadow(color: AppColors.glowAmberSoft, blurRadius: 20),
                    ],
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '$h:$m',
                            style: TextStyle(
                              fontFamily: 'JetBrainsMono',
                              fontSize: 72,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                              letterSpacing: 4,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.edit_rounded, color: AppColors.primary, size: 14),
                          SizedBox(width: 6),
                          Text(
                            'Ketuk untuk mengubah waktu',
                            style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 28),

              // Label
              _sectionLabel('Nama Alarm'),
              const SizedBox(height: 10),
              CustomTextField(
                controller: _labelController,
                hint: 'Contoh: Bangun Pagi',
                prefixIcon: Icons.label_outline_rounded,
                maxLength: 30,
              ),

              const SizedBox(height: 24),

              // Repeat
              _sectionLabel('Ulangi'),
              const SizedBox(height: 12),
              DayPickerWidget(
                selectedDays: _repeatDays,
                onChanged: (days) => setState(() => _repeatDays = days),
              ),

              const SizedBox(height: 24),

              // Ringtone
              _sectionLabel('Nada Dering'),
              const SizedBox(height: 10),
              _buildOptionTile(
                icon: Icons.music_note_rounded,
                title: _ringtoneLabel,
                subtitle: _ringtonePath.isEmpty ? 'Nada default sistem' : _ringtonePath,
                onTap: _pickRingtone,
              ),

              const SizedBox(height: 40),

              // Save Button
              CustomButton(
                label: _isEditing ? 'Perbarui Alarm' : 'Simpan Alarm',
                onPressed: _save,
                width: double.infinity,
                icon: Icons.check_rounded,
              ),

              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        color: AppColors.textSecondary,
        fontSize: 12,
        fontWeight: FontWeight.w600,
        letterSpacing: 1.2,
      ),
    );
  }

  Widget _buildOptionTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        decoration: BoxDecoration(
          color: AppColors.surfaceDark,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Icon(icon, color: AppColors.primary, size: 20),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          color: AppColors.textPrimary, fontSize: 14, fontWeight: FontWeight.w500)),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: AppColors.textSecondary),
          ],
        ),
      ),
    );
  }
}
