import 'dart:ui';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../data/models/alarm_model.dart';
import '../controllers/alarm_controller.dart';
import '../widgets/day_picker_widget.dart';
import '../../../../shared/widgets/custom_text_field.dart';
import '../../../ringtone/presentation/screens/ringtone_picker_screen.dart';

class SetAlarmScreen extends ConsumerStatefulWidget {
  final AlarmModel? existingAlarm;

  const SetAlarmScreen({super.key, this.existingAlarm});

  @override
  ConsumerState<SetAlarmScreen> createState() => _SetAlarmScreenState();
}

class _SetAlarmScreenState extends ConsumerState<SetAlarmScreen> {
  late int _selectedHour;
  late int _selectedMinute;
  late List<bool> _repeatDays;
  late TextEditingController _labelController;
  String _ringtonePath = '';
  String _ringtoneLabel = 'Default';
  int _sunriseDurationMinutes = 15; // 0, 10, 15, 20, 30 min before alarm

  bool get _isEditing => widget.existingAlarm != null;

  @override
  void initState() {
    super.initState();
    final alarm = widget.existingAlarm;
    if (alarm != null) {
      _selectedHour = alarm.hour;
      _selectedMinute = alarm.minute;
      _repeatDays = List.from(alarm.repeatDays);
      _labelController = TextEditingController(text: alarm.label);
      _ringtonePath = alarm.ringtonePath;
      _ringtoneLabel = alarm.ringtoneLabel;
    } else {
      final now = DateTime.now();
      _selectedHour = (now.hour + 1) % 24;
      _selectedMinute = 0;
      _repeatDays = List.filled(7, false);
      _labelController = TextEditingController(text: 'Alarm Pagi');
      _ringtonePath = '';
      _ringtoneLabel = 'Default';
    }
  }

  @override
  void dispose() {
    _labelController.dispose();
    super.dispose();
  }

  Future<void> _pickRingtone() async {
    HapticFeedback.lightImpact();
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
    HapticFeedback.mediumImpact();
    final notifier = ref.read(alarmsProvider.notifier);
    final alarm = AlarmModel(
      id: widget.existingAlarm?.id ?? notifier.nextId,
      label: _labelController.text.trim().isEmpty ? 'Alarm' : _labelController.text.trim(),
      hour: _selectedHour,
      minute: _selectedMinute,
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
        content: Text(_isEditing ? 'Alarm diperbarui' : 'Alarm berhasil diset'),
        backgroundColor: AppColors.glassSurfaceSolid,
      ),
    );
  }

  void _confirmDelete() {
    if (widget.existingAlarm == null) return;
    HapticFeedback.heavyImpact();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.glassSurfaceSolid,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Hapus Alarm', style: TextStyle(color: AppColors.textPrimary)),
        content: const Text(
          'Apakah kamu yakin ingin menghapus jadwal alarm ini?',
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
                  backgroundColor: AppColors.glassSurfaceSolid,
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
    return Container(
      height: MediaQuery.of(context).size.height * 0.88,
      decoration: const BoxDecoration(
        color: AppColors.canvasBase,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        border: Border(
          top: BorderSide(color: AppColors.specularBorderTop, width: 1.5),
        ),
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Column(
            children: [
              // Grab handle
              Center(
                child: Container(
                  margin: const EdgeInsets.only(top: 12, bottom: 8),
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.specularBorderTop,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),

              // Modal Top Bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text(
                        'Batal',
                        style: TextStyle(color: AppColors.textSecondary, fontSize: 15),
                      ),
                    ),
                    Text(
                      _isEditing ? 'Edit Alarm' : 'Atur Alarm Baru',
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                    ),
                    TextButton(
                      onPressed: _save,
                      child: const Text(
                        'Simpan',
                        style: TextStyle(
                          color: AppColors.solarAmberStart,
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const Divider(color: AppColors.specularBorderBottom, height: 1),

              // Content Body
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Tactile Time Drum Picker
                      _buildTimeDrumPicker(),

                      const SizedBox(height: 28),

                      // Sunrise Duration Slider (Hardware Readiness)
                      _buildSunriseDurationSection(),

                      const SizedBox(height: 24),

                      // Label
                      _sectionLabel('LABEL ALARM'),
                      const SizedBox(height: 10),
                      CustomTextField(
                        controller: _labelController,
                        hint: 'Contoh: Bangun Pagi',
                        prefixIcon: Icons.edit_note_rounded,
                        maxLength: 30,
                      ),

                      const SizedBox(height: 24),

                      // Repeat
                      _sectionLabel('PENGULANGAN HARI'),
                      const SizedBox(height: 12),
                      DayPickerWidget(
                        selectedDays: _repeatDays,
                        onChanged: (days) => setState(() => _repeatDays = days),
                      ),

                      const SizedBox(height: 24),

                      // Ringtone Selection Tile
                      _sectionLabel('NADA DERING'),
                      const SizedBox(height: 10),
                      _buildOptionTile(
                        icon: Icons.graphic_eq_rounded,
                        title: _ringtoneLabel,
                        subtitle: _ringtonePath.isEmpty ? 'Nada dering fajar default' : _ringtonePath,
                        onTap: _pickRingtone,
                      ),

                      if (_isEditing) ...[
                        const SizedBox(height: 28),
                        Center(
                          child: TextButton.icon(
                            onPressed: _confirmDelete,
                            icon: const Icon(Icons.delete_outline_rounded, color: AppColors.danger, size: 20),
                            label: const Text(
                              'Hapus Alarm Ini',
                              style: TextStyle(
                                color: AppColors.danger,
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTimeDrumPicker() {
    return Container(
      height: 190,
      decoration: BoxDecoration(
        color: AppColors.glassSurface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.specularBorderTop),
        boxShadow: const [
          BoxShadow(
            color: AppColors.haloGlow,
            blurRadius: 30,
            spreadRadius: -8,
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Center highlight glow bar
          Container(
            height: 52,
            margin: const EdgeInsets.symmetric(horizontal: 20),
            decoration: BoxDecoration(
              color: AppColors.solarAmberStart.withOpacity(0.12),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: AppColors.solarAmberStart.withOpacity(0.4),
                width: 1,
              ),
            ),
          ),

          // Pickers Row
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Hours Wheel
              SizedBox(
                width: 80,
                child: CupertinoPicker(
                  itemExtent: 50,
                  scrollController: FixedExtentScrollController(initialItem: _selectedHour),
                  selectionOverlay: const SizedBox.shrink(),
                  onSelectedItemChanged: (index) {
                    HapticFeedback.selectionClick();
                    setState(() => _selectedHour = index);
                  },
                  children: List.generate(24, (index) {
                    final isSelected = index == _selectedHour;
                    final text = index.toString().padLeft(2, '0');
                    return Center(
                      child: Text(
                        text,
                        style: TextStyle(
                          fontFamily: 'JetBrainsMono',
                          fontSize: isSelected ? 38 : 24,
                          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
                          color: isSelected ? AppColors.solarAmberStart : AppColors.textSecondary.withOpacity(0.5),
                        ),
                      ),
                    );
                  }),
                ),
              ),

              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  ':',
                  style: TextStyle(
                    fontFamily: 'JetBrainsMono',
                    fontSize: 34,
                    fontWeight: FontWeight.w700,
                    color: AppColors.solarAmberStart,
                  ),
                ),
              ),

              // Minutes Wheel
              SizedBox(
                width: 80,
                child: CupertinoPicker(
                  itemExtent: 50,
                  scrollController: FixedExtentScrollController(initialItem: _selectedMinute),
                  selectionOverlay: const SizedBox.shrink(),
                  onSelectedItemChanged: (index) {
                    HapticFeedback.selectionClick();
                    setState(() => _selectedMinute = index);
                  },
                  children: List.generate(60, (index) {
                    final isSelected = index == _selectedMinute;
                    final text = index.toString().padLeft(2, '0');
                    return Center(
                      child: Text(
                        text,
                        style: TextStyle(
                          fontFamily: 'JetBrainsMono',
                          fontSize: isSelected ? 38 : 24,
                          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
                          color: isSelected ? AppColors.solarAmberStart : AppColors.textSecondary.withOpacity(0.5),
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSunriseDurationSection() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.glassSurface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.specularBorderBottom),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: const [
                  Icon(Icons.wb_twilight_rounded, color: AppColors.solarAmberStart, size: 18),
                  SizedBox(width: 8),
                  Text(
                    'Simulasi Cahaya Fajar',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
              Text(
                '$_sunriseDurationMinutes mnt sebelum',
                style: const TextStyle(
                  color: AppColors.solarAmberStart,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Sunrise color spectrum gradient bar
          Container(
            height: 12,
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(6),
              gradient: const LinearGradient(
                colors: [
                  Color(0xFF3E0A08), // Red dim
                  Color(0xFF8B2B04), // Crimson dusk
                  Color(0xFFD97706), // Warm amber
                  Color(0xFFFFB300), // Solar glow
                  Color(0xFFFEF3C7), // Bright dawn daylight
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),

          // Slider
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: AppColors.solarAmberStart,
              inactiveTrackColor: AppColors.specularBorderTop,
              thumbColor: AppColors.solarAmberStart,
              overlayColor: AppColors.haloGlow,
              trackHeight: 3,
            ),
            child: Slider(
              value: _sunriseDurationMinutes.toDouble(),
              min: 0,
              max: 45,
              divisions: 9,
              onChanged: (val) {
                HapticFeedback.selectionClick();
                setState(() => _sunriseDurationMinutes = val.toInt());
              },
            ),
          ),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Mati', style: TextStyle(color: AppColors.textSecondary, fontSize: 11)),
              Text('15 mnt', style: TextStyle(color: AppColors.textSecondary, fontSize: 11)),
              Text('30 mnt', style: TextStyle(color: AppColors.textSecondary, fontSize: 11)),
              Text('45 mnt', style: TextStyle(color: AppColors.textSecondary, fontSize: 11)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _sectionLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        color: AppColors.textSecondary,
        fontSize: 11,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.5,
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
          color: AppColors.glassSurface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.specularBorderBottom),
        ),
        child: Row(
          children: [
            Icon(icon, color: AppColors.solarAmberStart, size: 20),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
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

