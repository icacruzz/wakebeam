import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:file_picker/file_picker.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../core/services/audio_service.dart';
import '../../../../core/services/default_audio_helper.dart';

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
  ];

  @override
  void initState() {
    super.initState();
    _loadDefaultTones();
  }

  Future<void> _loadDefaultTones() async {
    final tracks = await DefaultAudioHelper.loadDefaultAudios();
    if (!mounted) return;
    setState(() {
      _builtinTones
        ..clear()
        ..add({'label': 'Default', 'path': ''})
        ..addAll(
          tracks.map((t) => {'label': t.displayName, 'path': t.assetPath}),
        );
    });
  }

  final List<Map<String, String>> _customTones = [];

  Future<void> _pickCustomFile() async {
    HapticFeedback.lightImpact();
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
    HapticFeedback.selectionClick();
    if (_playingPath == path) {
      await _audio.stop();
      setState(() => _playingPath = null);
    } else {
      if (_playingPath != null) await _audio.stop();
      setState(() => _playingPath = path);
      if (path.isEmpty) return;

      try {
        if (path.startsWith('/') || path.contains(':\\')) {
          await _audio.playFile(path);
        } else {
          await _audio.playAsset(path);
        }
      } catch (e) {
        if (mounted) {
          setState(() => _playingPath = null);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Gagal memutar audio: $e')),
          );
        }
      }
    }
  }

  void _selectTone(String path, String label) async {
    HapticFeedback.mediumImpact();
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
      backgroundColor: AppColors.canvasBase,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'Pilih Nada Dering',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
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
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        children: [
          // Section header
          _sectionHeader('NADA DERINGS BAWAAN WAKEBEAM'),
          const SizedBox(height: 12),

          ..._builtinTones.map((t) => _LuminousAudioTile(
                label: t['label']!,
                path: t['path']!,
                isPlaying: _playingPath == t['path'],
                onPreview: () => _togglePreview(t['path']!, t['label']!),
                onSelect: () => _selectTone(t['path']!, t['label']!),
              )),

          const SizedBox(height: 28),

          // Custom Section
          _sectionHeader('BERKAS AUDIO KUSTOM'),
          const SizedBox(height: 12),

          // Pick custom audio button
          GestureDetector(
            onTap: _pickCustomFile,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
              decoration: BoxDecoration(
                color: AppColors.glassSurface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.solarAmberStart.withOpacity(0.4)),
              ),
              child: Row(
                children: const [
                  Icon(Icons.folder_open_rounded, color: AppColors.solarAmberStart),
                  SizedBox(width: 12),
                  Text(
                    'Pilih Berkas dari Penyimpanan',
                    style: TextStyle(
                      color: AppColors.solarAmberStart,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ),

          if (_customTones.isNotEmpty) ...[
            const SizedBox(height: 14),
            ..._customTones.map((t) => _LuminousAudioTile(
                  label: t['label']!,
                  path: t['path']!,
                  isPlaying: _playingPath == t['path'],
                  onPreview: () => _togglePreview(t['path']!, t['label']!),
                  onSelect: () => _selectTone(t['path']!, t['label']!),
                )),
          ],

          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _sectionHeader(String text) {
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
}

class _LuminousAudioTile extends StatelessWidget {
  final String label;
  final String path;
  final bool isPlaying;
  final VoidCallback onPreview;
  final VoidCallback onSelect;

  const _LuminousAudioTile({
    required this.label,
    required this.path,
    required this.isPlaying,
    required this.onPreview,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Container(
            decoration: BoxDecoration(
              color: isPlaying
                  ? AppColors.solarAmberStart.withOpacity(0.12)
                  : AppColors.glassSurface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: isPlaying
                    ? AppColors.solarAmberStart.withOpacity(0.6)
                    : AppColors.specularBorderBottom,
                width: 1,
              ),
              boxShadow: isPlaying
                  ? const [
                      BoxShadow(
                        color: AppColors.haloGlow,
                        blurRadius: 16,
                        spreadRadius: -4,
                      )
                    ]
                  : null,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                // Play / Pause Circle
                GestureDetector(
                  onTap: onPreview,
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isPlaying
                          ? AppColors.solarAmberStart
                          : AppColors.canvasBase,
                      border: Border.all(
                        color: isPlaying
                            ? AppColors.solarAmberStart
                            : AppColors.specularBorderTop,
                      ),
                    ),
                    child: Icon(
                      isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                      color: isPlaying ? AppColors.canvasBase : AppColors.textPrimary,
                      size: 22,
                    ),
                  ),
                ),

                const SizedBox(width: 14),

                // Title + Visualizer Equalizer Bars
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: TextStyle(
                          color: isPlaying
                              ? AppColors.solarAmberStart
                              : AppColors.textPrimary,
                          fontSize: 14,
                          fontWeight: isPlaying ? FontWeight.w700 : FontWeight.w500,
                        ),
                      ),
                      if (isPlaying) ...[
                        const SizedBox(height: 6),
                        _AmberEqualizerVisualizer(),
                      ],
                    ],
                  ),
                ),

                // Select Button
                TextButton(
                  onPressed: onSelect,
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.solarAmberStart,
                    textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                  ),
                  child: const Text('Pilih'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// 5-bar dynamic vertical amber equalizer visualizer
class _AmberEqualizerVisualizer extends StatefulWidget {
  @override
  State<_AmberEqualizerVisualizer> createState() => _AmberEqualizerVisualizerState();
}

class _AmberEqualizerVisualizerState extends State<_AmberEqualizerVisualizer>
    with SingleTickerProviderStateMixin {
  late AnimationController _anim;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (context, _) {
        final val = _anim.value;
        return Row(
          children: List.generate(5, (index) {
            // Dynamic bar height sine variance
            final phase = (index * 0.7) + (val * pi);
            final barHeight = 4.0 + (sin(phase).abs() * 12.0);

            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 2),
              width: 3,
              height: barHeight,
              decoration: BoxDecoration(
                color: AppColors.solarAmberStart,
                borderRadius: BorderRadius.circular(2),
                boxShadow: const [
                  BoxShadow(
                    color: AppColors.haloGlow,
                    blurRadius: 4,
                  ),
                ],
              ),
            );
          }),
        );
      },
    );
  }
}

