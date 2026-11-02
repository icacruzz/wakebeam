import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../core/services/wallpaper_service.dart';
import '../../../../shared/widgets/custom_button.dart';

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

  Future<void> _pickImage() async {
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
    if (kIsWeb) {
      setState(() => _statusMessage = 'Pengaturan wallpaper tersedia di aplikasi Android.');
      return;
    }
    if (_selectedPath == null) return;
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
      backgroundColor: AppColors.backgroundDark,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 8),

              // Header
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.glowAmberSoft,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.glowAmber),
                    ),
                    child: const Icon(Icons.wallpaper_rounded, color: AppColors.primary, size: 22),
                  ),
                  const SizedBox(width: 14),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Wallpaper',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      Text(
                        'Kustomisasi layar kuncimu',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppColors.textSecondary,
                            ),
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 32),

              // Preview
              Expanded(
                child: GestureDetector(
                  onTap: _pickImage,
                  child: Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceDark,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: _selectedPath != null ? AppColors.primary : AppColors.border,
                      ),
                    ),
                    child: _selectedBytes != null
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(24),
                            child: Image.memory(
                              _selectedBytes!,
                              fit: BoxFit.cover,
                            ),
                          )
                        : Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(20),
                                decoration: BoxDecoration(
                                  color: AppColors.glowAmberSoft,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.add_photo_alternate_rounded,
                                    color: AppColors.primary, size: 40),
                              ),
                              const SizedBox(height: 16),
                              const Text('Ketuk untuk memilih gambar',
                                  style: TextStyle(color: AppColors.textPrimary, fontSize: 15, fontWeight: FontWeight.w500)),
                              const SizedBox(height: 4),
                              const Text('JPG, PNG, WEBP dari Galeri',
                                  style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                            ],
                          ),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Target selector
              _buildTargetSelector(),

              const SizedBox(height: 20),

              // Status message
              if (_statusMessage != null)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceDark,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.info_outline_rounded, color: AppColors.primary, size: 16),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(_statusMessage!,
                            style: const TextStyle(color: AppColors.textPrimary, fontSize: 13)),
                      ),
                    ],
                  ),
                ),

              if (_statusMessage != null) const SizedBox(height: 16),

              // Apply Button
              CustomButton(
                label: 'Terapkan Wallpaper',
                onPressed: _selectedBytes != null || _selectedPath != null
                    ? _applyWallpaper
                    : null,
                isLoading: _isApplying,
                width: double.infinity,
                icon: Icons.check_rounded,
              ),

              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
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
            onTap: () => setState(() => _targetScreen = opt['value'] as int),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.symmetric(horizontal: 4),
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primary : AppColors.surfaceDark,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                    color: isSelected ? AppColors.primary : AppColors.border),
              ),
              child: Text(
                opt['label'] as String,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: isSelected ? AppColors.backgroundDark : AppColors.textSecondary,
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
