import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';

class HardwareConnectScreen extends StatelessWidget {
  const HardwareConnectScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvasBase,
      body: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 110),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Hardware Wakebeam',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Hubungkan perangkat Wakebeam Anda melalui jaringan Wi-Fi.',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 14,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.all(28),
                decoration: BoxDecoration(
                  color: AppColors.glassSurfaceSolid,
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(color: AppColors.specularBorderTop),
                  boxShadow: const [
                    BoxShadow(
                      color: AppColors.haloGlow,
                      blurRadius: 32,
                      spreadRadius: -14,
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.glowAmberSoft,
                        border: Border.all(
                          color: AppColors.solarAmberStart.withValues(alpha: 0.4),
                        ),
                      ),
                      child: const Icon(
                        Icons.wifi_rounded,
                        size: 44,
                        color: AppColors.solarAmberStart,
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Belum Terhubung',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Pastikan perangkat Wakebeam dan ponsel berada pada jaringan Wi-Fi yang sama.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 28),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Koneksi Wi-Fi ke hardware akan segera tersedia.',
                              ),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.solarAmberStart,
                          foregroundColor: AppColors.canvasBase,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          elevation: 0,
                        ),
                        icon: const Icon(Icons.link_rounded),
                        label: const Text(
                          'Hubungkan Hardware (Wi-Fi)',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}
