import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:file_picker/file_picker.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/services/wallpaper_service.dart';

class WallpaperScreen extends StatefulWidget {
  const WallpaperScreen({super.key});

  @override
  State<WallpaperScreen> createState() => _WallpaperScreenState();
}

class _WallpaperScreenState extends State<WallpaperScreen> {
  final _wallpaperSvc = WallpaperService.instance;
  String? _selectedPath;
  Uint8List? _selectedBytes;
  int _targetScreen = 2; // 0=Home, 1=Lock, 2=Both
  bool _isApplying = false;
  String? _statusMessage;

  // Preset wallpaper previews for showcase
  final List<Map<String, dynamic>> _presetWallpapers = [
    {
      'title': 'Solaris Horizon',
      'gradient': const [Color(0xFF0F0C08), Color(0xFF3B1F0A), Color(0xFFFFB300)],
    },
    {
      'title': 'Deep Dawn Obsidian',
      'gradient': const [Color(0xFF08090C), Color(0xFF161920), Color(0xFFF59E0B)],
    },
    {
      'title': 'Atomic Amber',
      'gradient': const [Color(0xFF1F1105), Color(0xFF78350F), Color(0xFFFCD34D)],
    },
  ];

  int _selectedPresetIndex = 0;

  Future<void> _pickImage() async {
    HapticFeedback.lightImpact();
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      withData: true,
    );
    if (result != null && result.files.isNotEmpty) {
      final file = result.files.single;
      setState(() {
        _selectedPath = file.path;
        _selectedBytes = file.bytes;
        _statusMessage = null;
      });
    }
  }

  Future<void> _applyWallpaper() async {
    HapticFeedback.mediumImpact();
    if (kIsWeb) {
      setState(() => _statusMessage = 'Pengaturan wallpaper tersedia di aplikasi Android.');
      return;
    }
    if (_selectedPath == null) {
      setState(() => _statusMessage = 'Pilih berkas gambar terlebih dahulu.');
      return;
    }
    setState(() => _isApplying = true);
    final msg = await _wallpaperSvc.setWallpaperFromFile(
      _selectedPath!,
      location: _targetScreen,
    );
    setState(() {
      _isApplying = false;
      _statusMessage = msg;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvasBase,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              _buildHeader(),

              const SizedBox(height: 24),

              // Wallpaper Phone Frame Mockup Showcase Carousel
              _buildDeviceMockupCarousel(),

              const SizedBox(height: 24),

              // Target Selector
              _buildTargetSelector(),

              const SizedBox(height: 20),

              // Status Message
              if (_statusMessage != null)
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.glassSurface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.solarAmberStart.withOpacity(0.4)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.info_outline_rounded, color: AppColors.solarAmberStart, size: 18),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _statusMessage!,
                          style: const TextStyle(color: AppColors.textPrimary, fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                ),

              if (_statusMessage != null) const SizedBox(height: 16),

              // Apply Wallpaper Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isApplying ? null : _applyWallpaper,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.solarAmberStart,
                    foregroundColor: AppColors.canvasBase,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: _isApplying
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation(AppColors.canvasBase),
                          ),
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: const [
                            Icon(Icons.wallpaper_rounded, size: 20),
                            SizedBox(width: 8),
                            Text(
                              'Terapkan Wallpaper Fajar',
                              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                            ),
                          ],
                        ),
                ),
              ),

              const SizedBox(height: 120), // Padding for floating nav bar
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text(
              'Ambience',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 26,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.5,
              ),
            ),
            SizedBox(height: 2),
            Text(
              'Showcase Wallpaper & Dial Horologis',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
              ),
            ),
          ],
        ),
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppColors.glassSurface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.specularBorderTop),
          ),
          child: const Icon(
            Icons.palette_outlined,
            color: AppColors.solarAmberStart,
            size: 22,
          ),
        ),
      ],
    );
  }

  Widget _buildDeviceMockupCarousel() {
    return Column(
      children: [
        // Realistic Phone Mockup Frame
        Center(
          child: GestureDetector(
            onTap: _pickImage,
            child: Container(
              width: 200,
              height: 380,
              decoration: BoxDecoration(
                color: const Color(0xFF0F1117),
                borderRadius: BorderRadius.circular(36),
                border: Border.all(color: const Color(0xFF2C3240), width: 6),
                boxShadow: const [
                  BoxShadow(
                    color: AppColors.haloGlow,
                    blurRadius: 36,
                    spreadRadius: -8,
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(30),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Wallpaper Content
                    Positioned.fill(
                      child: _selectedBytes != null
                          ? Image.memory(_selectedBytes!, fit: BoxFit.cover)
                          : Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: _presetWallpapers[_selectedPresetIndex]['gradient'] as List<Color>,
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                ),
                              ),
                            ),
                    ),

                    // Top Dynamic Island Notch Pill
                    Positioned(
                      top: 10,
                      child: Container(
                        width: 60,
                        height: 14,
                        decoration: BoxDecoration(
                          color: Colors.black,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),

                    // Horological Wakebeam Clock Simulation Overlay
                    Positioned(
                      top: 70,
                      child: Column(
                        children: [
                          const Icon(
                            Icons.wb_sunny_rounded,
                            color: AppColors.solarAmberStart,
                            size: 18,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '06:30',
                            style: AppTypography.clockDisplay.copyWith(
                              fontSize: 34,
                              fontWeight: FontWeight.w300,
                              color: AppColors.textPrimary,
                              shadows: const [
                                Shadow(color: Colors.black87, blurRadius: 10),
                              ],
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'WAKEBEAM CHRONOS',
                            style: TextStyle(
                              color: AppColors.solarAmberStart,
                              fontSize: 8,
                              letterSpacing: 2,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Tap to choose label at bottom
                    Positioned(
                      bottom: 24,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppColors.glassSurface,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.specularBorderTop),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: const [
                            Icon(Icons.add_photo_alternate_rounded, size: 12, color: AppColors.solarAmberStart),
                            SizedBox(width: 6),
                            Text(
                              'Ganti Berkas',
                              style: TextStyle(color: AppColors.textPrimary, fontSize: 11, fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),

        const SizedBox(height: 18),

        // Preset theme cards selector
        SizedBox(
          height: 44,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            shrinkWrap: true,
            itemCount: _presetWallpapers.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (context, idx) {
              final isSelected = _selectedPresetIndex == idx && _selectedBytes == null;
              final p = _presetWallpapers[idx];
              return GestureDetector(
                onTap: () {
                  HapticFeedback.selectionClick();
                  setState(() {
                    _selectedPresetIndex = idx;
                    _selectedBytes = null;
                    _selectedPath = null;
                  });
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.solarAmberStart.withOpacity(0.18) : AppColors.glassSurface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isSelected ? AppColors.solarAmberStart : AppColors.specularBorderBottom,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(colors: p['gradient'] as List<Color>),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        p['title'] as String,
                        style: TextStyle(
                          color: isSelected ? AppColors.solarAmberStart : AppColors.textSecondary,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildTargetSelector() {
    final options = [
      {'label': 'Home Screen', 'value': 0},
      {'label': 'Lock Screen', 'value': 1},
      {'label': 'Keduanya', 'value': 2},
    ];

    return Row(
      children: options.map((opt) {
        final isSelected = _targetScreen == opt['value'] as int;
        return Expanded(
          child: GestureDetector(
            onTap: () {
              HapticFeedback.selectionClick();
              setState(() => _targetScreen = opt['value'] as int);
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.symmetric(horizontal: 4),
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.solarAmberStart : AppColors.glassSurface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isSelected ? AppColors.solarAmberStart : AppColors.specularBorderBottom,
                ),
              ),
              child: Text(
                opt['label'] as String,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: isSelected ? AppColors.canvasBase : AppColors.textSecondary,
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

