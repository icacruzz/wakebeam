import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../core/services/audio_service.dart';

class RingtonePickerScreen extends StatefulWidget {
  const RingtonePickerScreen({super.key});

  @override
  State<RingtonePickerScreen> createState() => _RingtonePickerScreenState();
}

class _RingtonePickerScreenState extends State<RingtonePickerScreen> {
  final _audio = AudioService.instance;
  String? _playingPath;

  final List<Map<String, String>> _builtinTones = [
    {'label': 'Default', 'path': ''},
    {'label': 'Gentle Rise', 'path': 'audio/gentle_rise.mp3'},
    {'label': 'Morning Glow', 'path': 'audio/morning_glow.mp3'},
    {'label': 'Sunrise Beam', 'path': 'audio/sunrise_beam.mp3'},
    {'label': 'Soft Chime', 'path': 'audio/soft_chime.mp3'},
  ];

  List<Map<String, String>> _customTones = [];

  Future<void> _pickCustomFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['mp3', 'wav', 'aac', 'ogg'],
    );
    if (result != null && result.files.single.path != null) {
      final file = result.files.single;
      setState(() {
        _customTones.add({
          'label': file.name,
          'path': file.path!,
        });
      });
    }
  }

  Future<void> _togglePreview(String path, String label) async {
    if (_playingPath == path) {
      await _audio.stop();
      setState(() => _playingPath = null);
    } else {
      if (_playingPath != null) await _audio.stop();
      setState(() => _playingPath = path);
      if (path.isEmpty) return;

      if (path.startsWith('/') || path.contains(':\\')) {
        await _audio.playFile(path);
      } else {
        await _audio.playAsset(path);
      }
    }
  }

  void _selectTone(String path, String label) async {
    await _audio.stop();
    if (mounted) {
      Navigator.pop(context, {'path': path, 'label': label});
    }
  }

  @override
  void dispose() {
    _audio.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      appBar: AppBar(
        backgroundColor: AppColors.backgroundDark,
        title: const Text(
          'Pilih Nada Dering',
          style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w700),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.textPrimary),
          onPressed: () {
            _audio.stop();
            Navigator.pop(context);
          },
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Built-in
          _sectionHeader('Nada Bawaan'),
          const SizedBox(height: 10),
          ..._builtinTones.map((t) => _AudioTile(
                label: t['label']!,
                path: t['path']!,
                isPlaying: _playingPath == t['path'],
                onPreview: () => _togglePreview(t['path']!, t['label']!),
                onSelect: () => _selectTone(t['path']!, t['label']!),
              )),

          const SizedBox(height: 20),

          // Custom
          _sectionHeader('File Kustom'),
          const SizedBox(height: 10),

          // Pick file button
          GestureDetector(
            onTap: _pickCustomFile,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
              decoration: BoxDecoration(
                color: AppColors.glowAmberSoft,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.primary.withOpacity(0.4)),
              ),
              child: const Row(
                children: [
                  Icon(Icons.folder_open_rounded, color: AppColors.primary),
                  SizedBox(width: 12),
                  Text(
                    'Pilih dari Penyimpanan',
                    style: TextStyle(
                        color: AppColors.primary, fontWeight: FontWeight.w600, fontSize: 14),
                  ),
                ],
              ),
            ),
          ),

          if (_customTones.isNotEmpty) ...[
            const SizedBox(height: 12),
            ..._customTones.map((t) => _AudioTile(
                  label: t['label']!,
                  path: t['path']!,
                  isPlaying: _playingPath == t['path'],
                  onPreview: () => _togglePreview(t['path']!, t['label']!),
                  onSelect: () => _selectTone(t['path']!, t['label']!),
                )),
          ],

          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _sectionHeader(String text) {
    return Text(
      text.toUpperCase(),
      style: const TextStyle(
        color: AppColors.textSecondary,
        fontSize: 11,
        fontWeight: FontWeight.w600,
        letterSpacing: 1.5,
      ),
    );
  }
}

class _AudioTile extends StatelessWidget {
  final String label;
  final String path;
  final bool isPlaying;
  final VoidCallback onPreview;
  final VoidCallback onSelect;

  const _AudioTile({
    required this.label,
    required this.path,
    required this.isPlaying,
    required this.onPreview,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Container(
        decoration: BoxDecoration(
          color: isPlaying ? AppColors.glowAmberSoft : AppColors.surfaceDark,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isPlaying ? AppColors.primary : AppColors.border,
          ),
        ),
        child: Row(
          children: [
            // Play/Stop
            IconButton(
              onPressed: onPreview,
              icon: AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: Icon(
                  isPlaying ? Icons.stop_circle_rounded : Icons.play_circle_outline_rounded,
                  key: ValueKey(isPlaying),
                  color: isPlaying ? AppColors.primary : AppColors.textSecondary,
                  size: 28,
                ),
              ),
            ),

            // Label
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      color: isPlaying ? AppColors.primary : AppColors.textPrimary,
                      fontSize: 14,
                      fontWeight: isPlaying ? FontWeight.w600 : FontWeight.w400,
                    ),
                  ),
                  if (isPlaying)
                    const Text(
                      'Memutar...',
                      style: TextStyle(color: AppColors.primary, fontSize: 11),
                    ),
                ],
              ),
            ),

            // Select
            TextButton(
              onPressed: onSelect,
              style: TextButton.styleFrom(foregroundColor: AppColors.primary),
              child: const Text('Pilih', style: TextStyle(fontWeight: FontWeight.w600)),
            ),
          ],
        ),
      ),
    );
  }
}
