import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../data/services/monochrome_image_processor.dart';
import '../controllers/hardware_controller.dart';

class HardwareConnectScreen extends ConsumerStatefulWidget {
  const HardwareConnectScreen({super.key});

  @override
  ConsumerState<HardwareConnectScreen> createState() =>
      _HardwareConnectScreenState();
}

class _HardwareConnectScreenState extends ConsumerState<HardwareConnectScreen> {
  late final TextEditingController _urlController;

  int _alarmHour = 6;
  int _alarmMinute = 30;
  bool _alarmEnabled = true;
  int _rpm = 120;

  Uint8List? _selectedSourceBytes;
  ProcessedWallpaper? _processedWallpaper;
  int _threshold = 128;
  bool _invertColors = false;

  static const _buzzerPresets = [
    (0, 'Sirine Klasik'),
    (1, 'Beep Cepat'),
    (2, 'Chime Lembut'),
    (3, 'Melodi WakeUp'),
  ];

  static const _facePresets = [
    (0, 'Normal'),
    (1, 'Happy'),
    (2, 'Cool'),
    (3, 'Sleepy'),
    (4, 'Love'),
    (5, 'Focus'),
  ];

  @override
  void initState() {
    super.initState();
    final initialUrl = ref.read(hardwareControllerProvider).baseUrl;
    _urlController = TextEditingController(text: initialUrl);
    Future.microtask(_refreshStatus);
  }

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  Future<void> _refreshStatus() async {
    final ok = await ref
        .read(hardwareControllerProvider.notifier)
        .fetchStatus(overrideUrl: _urlController.text);
    if (!mounted) return;
    final status = ref.read(hardwareControllerProvider).status;
    if (ok && status != null) {
      setState(() {
        _alarmHour = status.alarm.hour;
        _alarmMinute = status.alarm.minute;
        _alarmEnabled = status.alarm.enabled;
        _rpm = ((status.beamRpm.clamp(30, 300) / 15).round() * 15)
            .clamp(30, 300);
      });
    }
  }

  void _showSnack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _pickManualDateTime() async {
    final now = DateTime.now();
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (pickedDate == null || !mounted) return;

    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(now),
    );
    if (pickedTime == null || !mounted) return;

    final target = DateTime(
      pickedDate.year,
      pickedDate.month,
      pickedDate.day,
      pickedTime.hour,
      pickedTime.minute,
      0,
    );
    final ok = await ref
        .read(hardwareControllerProvider.notifier)
        .setManualTime(target);
    _showSnack(ok ? 'Waktu manual dikirim ke perangkat.' : 'Gagal mengirim waktu.');
  }

  Future<void> _pickAlarmTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: _alarmHour, minute: _alarmMinute),
    );
    if (picked != null) {
      setState(() {
        _alarmHour = picked.hour;
        _alarmMinute = picked.minute;
      });
    }
  }

  Future<void> _pickWallpaperImage() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['png', 'jpg', 'jpeg', 'gif', 'bmp'],
      withData: true,
    );
    if (result == null || result.files.isEmpty) return;

    final file = result.files.single;
    Uint8List? bytes = file.bytes;
    if (bytes == null && file.path != null) {
      bytes = await File(file.path!).readAsBytes();
    }
    if (bytes == null) {
      _showSnack('Gagal membaca file gambar.');
      return;
    }

    _selectedSourceBytes = bytes;
    _reprocessWallpaper();
  }

  void _reprocessWallpaper() {
    final source = _selectedSourceBytes;
    if (source == null) return;
    try {
      final processed = MonochromeImageProcessor.process(
        sourceBytes: source,
        threshold: _threshold,
        invert: _invertColors,
      );
      setState(() => _processedWallpaper = processed);
      if (processed.wasClamped) {
        _showSnack(
          'GIF memiliki ${processed.originalFrameCount} frame; otomatis dipotong menjadi 16 frame pertama.',
        );
      }
    } catch (e) {
      _showSnack('Gagal memproses gambar: $e');
    }
  }

  Future<void> _uploadWallpaper() async {
    final processed = _processedWallpaper;
    if (processed == null) return;
    final ok = await ref
        .read(hardwareControllerProvider.notifier)
        .uploadWallpaper(
          binaryData: processed.binaryData,
          frames: processed.frameCount,
          delayMs: processed.delayMs,
        );
    _showSnack(
      ok
          ? 'Wallpaper kustom (${processed.frameCount} frame) berhasil diunggah.'
          : 'Gagal mengunggah wallpaper.',
    );
  }

  String _rpmLabel(int rpm) {
    if (rpm <= 90) return 'Pelan';
    if (rpm <= 180) return 'Normal';
    return 'Cepat';
  }

  @override
  Widget build(BuildContext context) {
    final hwState = ref.watch(hardwareControllerProvider);
    final status = hwState.status;

    return Scaffold(
      backgroundColor: AppColors.canvasBase,
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          color: AppColors.solarAmberStart,
          backgroundColor: AppColors.glassSurfaceSolid,
          onRefresh: _refreshStatus,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 110),
            children: [
              const Text(
                'Hardware WakeBeam',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Kontrol perangkat via Wi-Fi Local REST API.',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
              ),
              const SizedBox(height: 18),
              _buildConnectionCard(hwState),
              if (hwState.errorMessage != null) ...[
                const SizedBox(height: 12),
                _buildErrorBanner(hwState.errorMessage!),
              ],
              if (status != null) ...[
                if (status.alarm.ringing) ...[
                  const SizedBox(height: 14),
                  _buildRingingBanner(hwState.isLoading),
                ],
                const SizedBox(height: 16),
                _buildTimeCard(status, hwState.isLoading),
                const SizedBox(height: 16),
                _buildAlarmRpmCard(hwState.isLoading),
                const SizedBox(height: 16),
                _buildBuzzerCard(status.buzzerTone, hwState.isLoading),
                const SizedBox(height: 16),
                _buildFaceAndWallpaperCard(status, hwState.isLoading),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCard({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.glassSurfaceSolid,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.specularBorderTop),
      ),
      child: child,
    );
  }

  Widget _buildConnectionCard(HardwareState hwState) {
    final status = hwState.status;
    return _buildCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                hwState.isConnected ? Icons.wifi_rounded : Icons.wifi_off_rounded,
                color: hwState.isConnected
                    ? AppColors.syncEmerald
                    : AppColors.solarAmberStart,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  hwState.isConnected
                      ? '${status?.device ?? 'WakeBeam'} Terhubung'
                      : 'Belum Terhubung',
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (hwState.isLoading)
                const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.solarAmberStart,
                  ),
                ),
            ],
          ),
          if (status != null) ...[
            const SizedBox(height: 8),
            Text(
              'IP: ${status.ip}  •  RSSI: ${status.wifiRssi} dBm',
              style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
            ),
          ],
          const SizedBox(height: 14),
          TextField(
            controller: _urlController,
            style: const TextStyle(color: AppColors.textPrimary, fontSize: 14),
            decoration: InputDecoration(
              labelText: 'URL / IP Perangkat (contoh: http://172.22.2.44)',
              labelStyle:
                  const TextStyle(color: AppColors.textSecondary, fontSize: 12),
              filled: true,
              fillColor: AppColors.canvasBase,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: AppColors.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: AppColors.border),
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 46,
            child: ElevatedButton.icon(
              onPressed: hwState.isLoading ? null : _refreshStatus,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.solarAmberStart,
                foregroundColor: AppColors.canvasBase,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              icon: const Icon(Icons.sync_rounded),
              label: const Text(
                'Hubungkan / Refresh Status',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorBanner(String message) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.danger.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.danger.withValues(alpha: 0.4)),
      ),
      child: Text(
        message,
        style: const TextStyle(color: AppColors.textPrimary, fontSize: 12),
      ),
    );
  }

  Widget _buildRingingBanner(bool isLoading) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton.icon(
        onPressed: isLoading
            ? null
            : () => ref.read(hardwareControllerProvider.notifier).stopBeam(),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.danger,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        icon: const Icon(Icons.stop_circle_rounded),
        label: const Text(
          'MATIKAN ALARM / STOP',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
    );
  }

  Widget _buildTimeCard(dynamic status, bool isLoading) {
    return _buildCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Kalibrasi Jam & Kalender',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Perangkat: ${status.date}  ${status.time}',
            style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: isLoading
                      ? null
                      : () async {
                          final ok = await ref
                              .read(hardwareControllerProvider.notifier)
                              .syncPhoneTime();
                          _showSnack(ok
                              ? 'Waktu HP berhasil disinkronkan.'
                              : 'Gagal sinkronisasi waktu.');
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.glowAmberSoft,
                    foregroundColor: AppColors.solarAmberStart,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                  ),
                  child: const FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text('Sync Waktu HP', maxLines: 1),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton(
                  onPressed: isLoading ? null : _pickManualDateTime,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.textPrimary,
                    side: const BorderSide(color: AppColors.border),
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                  ),
                  child: const FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text('Atur Manual', maxLines: 1),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAlarmRpmCard(bool isLoading) {
    final timeText =
        '${_alarmHour.toString().padLeft(2, '0')}:${_alarmMinute.toString().padLeft(2, '0')}';
    return _buildCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Alarm & Kecepatan Kedip (RPM)',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Switch(
                value: _alarmEnabled,
                activeThumbColor: AppColors.solarAmberStart,
                onChanged: (v) => setState(() => _alarmEnabled = v),
              ),
            ],
          ),
          InkWell(
            onTap: _pickAlarmTime,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Text(
                timeText,
                style: const TextStyle(
                  color: AppColors.solarAmberStart,
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Kecepatan Kedip: $_rpm RPM (${_rpmLabel(_rpm)})',
            style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
          ),
          Slider(
            value: _rpm.toDouble(),
            min: 30,
            max: 300,
            divisions: 18,
            activeColor: AppColors.solarAmberStart,
            onChanged: (val) => setState(() => _rpm = (val / 15).round() * 15),
          ),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: ElevatedButton(
              onPressed: isLoading
                  ? null
                  : () async {
                      final ok = await ref
                          .read(hardwareControllerProvider.notifier)
                          .updateAlarm(
                            hour: _alarmHour,
                            minute: _alarmMinute,
                            enabled: _alarmEnabled,
                            rpm: _rpm,
                          );
                      _showSnack(ok
                          ? 'Alarm hardware diperbarui.'
                          : 'Gagal menyimpan alarm.');
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.solarAmberStart,
                foregroundColor: AppColors.canvasBase,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: const Text(
                'Simpan Alarm',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: isLoading
                      ? null
                      : () => ref
                          .read(hardwareControllerProvider.notifier)
                          .testBeam(),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.solarAmberStart,
                    side: const BorderSide(color: AppColors.solarAmberStart),
                  ),
                  child: const Text('Tes Beam'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton(
                  onPressed: isLoading
                      ? null
                      : () => ref
                          .read(hardwareControllerProvider.notifier)
                          .stopBeam(),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.danger,
                    side: const BorderSide(color: AppColors.danger),
                  ),
                  child: const Text('Stop'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBuzzerCard(int activeTone, bool isLoading) {
    return _buildCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Preset Nada Buzzer',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _buzzerPresets.map((preset) {
              final selected = preset.$1 == activeTone;
              return ChoiceChip(
                label: Text(preset.$2),
                selected: selected,
                selectedColor: AppColors.solarAmberStart,
                labelStyle: TextStyle(
                  color: selected ? AppColors.canvasBase : AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
                backgroundColor: AppColors.canvasBase,
                onSelected: isLoading
                    ? null
                    : (_) => ref
                        .read(hardwareControllerProvider.notifier)
                        .setBuzzerTone(toneId: preset.$1, preview: false),
              );
            }).toList(),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: isLoading
                ? null
                : () => ref
                    .read(hardwareControllerProvider.notifier)
                    .setBuzzerTone(toneId: activeTone, preview: true),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.solarAmberStart,
              side: const BorderSide(color: AppColors.solarAmberStart),
            ),
            icon: const Icon(Icons.volume_up_rounded, size: 18),
            label: const Text('Preview Bunyi'),
          ),
        ],
      ),
    );
  }

  Widget _buildFaceAndWallpaperCard(dynamic status, bool isLoading) {
    return _buildCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Ekspresi OLED & Wallpaper Kustom',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 2.2,
            children: _facePresets.map((face) {
              final selected = status.faceId == face.$1;
              return OutlinedButton(
                onPressed: isLoading
                    ? null
                    : () => ref
                        .read(hardwareControllerProvider.notifier)
                        .setFace(face.$1),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  backgroundColor:
                      selected ? AppColors.glowAmberSoft : AppColors.canvasBase,
                  foregroundColor: selected
                      ? AppColors.solarAmberStart
                      : AppColors.textPrimary,
                  side: BorderSide(
                    color: selected
                        ? AppColors.solarAmberStart
                        : AppColors.border,
                  ),
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    face.$2,
                    maxLines: 1,
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
              );
            }).toList(),
          ),
          if (status.hasCustomWp) ...[
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: isLoading
                    ? null
                    : () => ref
                        .read(hardwareControllerProvider.notifier)
                        .setFace(99),
                style: OutlinedButton.styleFrom(
                  backgroundColor: status.faceId == 99
                      ? AppColors.glowAmberSoft
                      : AppColors.canvasBase,
                  foregroundColor: AppColors.solarAmberStart,
                  side: const BorderSide(color: AppColors.solarAmberStart),
                ),
                child: const Text('Custom Wallpaper (Aktifkan)'),
              ),
            ),
          ],
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: isLoading ? null : _pickWallpaperImage,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.canvasBase,
                foregroundColor: AppColors.textPrimary,
              ),
              icon: const Icon(Icons.image_rounded),
              label: const Text('Upload Gambar / GIF (128x64)'),
            ),
          ),
          if (_processedWallpaper != null) ...[
            const SizedBox(height: 12),
            Center(
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Colors.black,
                  border: Border.all(color: AppColors.solarAmberStart),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Image.memory(
                  _processedWallpaper!.previewPng,
                  width: 256,
                  height: 128,
                  filterQuality: FilterQuality.none,
                  fit: BoxFit.contain,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Threshold Hitam-Putih: $_threshold',
              style:
                  const TextStyle(color: AppColors.textSecondary, fontSize: 12),
            ),
            Slider(
              value: _threshold.toDouble(),
              min: 0,
              max: 255,
              activeColor: AppColors.solarAmberStart,
              onChanged: (v) {
                setState(() => _threshold = v.round());
                _reprocessWallpaper();
              },
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text(
                'Invert Warna',
                style: TextStyle(color: AppColors.textPrimary, fontSize: 13),
              ),
              value: _invertColors,
              activeThumbColor: AppColors.solarAmberStart,
              onChanged: (v) {
                setState(() => _invertColors = v);
                _reprocessWallpaper();
              },
            ),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isLoading ? null : _uploadWallpaper,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.solarAmberStart,
                  foregroundColor: AppColors.canvasBase,
                ),
                child: Text(
                  'Kirim ke OLED (${_processedWallpaper!.frameCount} frame)',
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
