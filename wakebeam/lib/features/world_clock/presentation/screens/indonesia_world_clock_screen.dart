import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';

class _CityZone {
  const _CityZone({
    required this.city,
    required this.zoneCode,
    required this.zoneName,
    required this.utcOffsetHours,
    required this.latitude,
    required this.longitude,
    required this.fallbackTempC,
    required this.fallbackWeatherCode,
  });

  final String city;
  final String zoneCode;
  final String zoneName;
  final int utcOffsetHours;
  final double latitude;
  final double longitude;
  final double fallbackTempC;
  final int fallbackWeatherCode;
}

class _CityWeather {
  const _CityWeather({
    required this.temperatureC,
    required this.weatherCode,
  });

  final double temperatureC;
  final int weatherCode;
}

class IndonesiaWorldClockScreen extends StatefulWidget {
  const IndonesiaWorldClockScreen({super.key});

  @override
  State<IndonesiaWorldClockScreen> createState() =>
      _IndonesiaWorldClockScreenState();
}

class _IndonesiaWorldClockScreenState extends State<IndonesiaWorldClockScreen> {
  static const List<_CityZone> _zones = [
    _CityZone(
      city: 'Jakarta',
      zoneCode: 'WIB',
      zoneName: 'Waktu Indonesia Barat',
      utcOffsetHours: 7,
      latitude: -6.2088,
      longitude: 106.8456,
      fallbackTempC: 30.0,
      fallbackWeatherCode: 2,
    ),
    _CityZone(
      city: 'Makassar',
      zoneCode: 'WITA',
      zoneName: 'Waktu Indonesia Tengah',
      utcOffsetHours: 8,
      latitude: -5.1477,
      longitude: 119.4327,
      fallbackTempC: 29.0,
      fallbackWeatherCode: 1,
    ),
    _CityZone(
      city: 'Jayapura',
      zoneCode: 'WIT',
      zoneName: 'Waktu Indonesia Timur',
      utcOffsetHours: 9,
      latitude: -2.5916,
      longitude: 140.6690,
      fallbackTempC: 28.0,
      fallbackWeatherCode: 3,
    ),
  ];

  late Timer _clockTimer;
  DateTime _now = DateTime.now();
  final Map<String, _CityWeather> _weatherCache = {};

  @override
  void initState() {
    super.initState();
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() => _now = DateTime.now());
      }
    });
    _fetchAllWeather();
  }

  @override
  void dispose() {
    _clockTimer.cancel();
    super.dispose();
  }

  Future<void> _fetchAllWeather() async {
    for (final zone in _zones) {
      unawaited(_fetchCityWeather(zone));
    }
  }

  Future<void> _fetchCityWeather(_CityZone zone) async {
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 5);
    try {
      final uri = Uri.parse(
        'https://api.open-meteo.com/v1/forecast'
        '?latitude=${zone.latitude}&longitude=${zone.longitude}'
        '&current_weather=true',
      );
      final request = await client.getUrl(uri);
      final response = await request.close();
      if (response.statusCode == HttpStatus.ok) {
        final body = await response.transform(utf8.decoder).join();
        final data = jsonDecode(body) as Map<String, dynamic>;
        final current = data['current_weather'] as Map<String, dynamic>?;
        if (current != null && mounted) {
          final temp = (current['temperature'] as num?)?.toDouble();
          final code = (current['weathercode'] as num?)?.toInt();
          if (temp != null && code != null) {
            setState(() {
              _weatherCache[zone.city] = _CityWeather(
                temperatureC: temp,
                weatherCode: code,
              );
            });
          }
        }
      }
    } catch (_) {
      // Offline fallback is handled by _weatherFor(zone).
    } finally {
      client.close(force: true);
    }
  }

  _CityWeather _weatherFor(_CityZone zone) {
    return _weatherCache[zone.city] ??
        _CityWeather(
          temperatureC: zone.fallbackTempC,
          weatherCode: zone.fallbackWeatherCode,
        );
  }

  String _formatTime12h(DateTime dt, {bool includeSeconds = false}) {
    final hour12 = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final h = hour12.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    final s = dt.second.toString().padLeft(2, '0');
    final period = dt.hour >= 12 ? 'PM' : 'AM';
    return includeSeconds ? '$h:$m:$s $period' : '$h:$m $period';
  }

  String _localZoneLabel(DateTime localNow) {
    final offsetHours = localNow.timeZoneOffset.inHours;
    return switch (offsetHours) {
      7 => 'Waktu Indonesia Barat (WIB)',
      8 => 'Waktu Indonesia Tengah (WITA)',
      9 => 'Waktu Indonesia Timur (WIT)',
      _ => 'Zona Waktu Lokal (UTC${offsetHours >= 0 ? '+$offsetHours' : offsetHours})',
    };
  }

  String _offsetDescription(int targetOffsetHours) {
    final localOffsetHours = _now.timeZoneOffset.inHours;
    final diff = targetOffsetHours - localOffsetHours;
    if (diff == 0) return 'Zona waktu lokal';
    if (diff > 0) return '$diff jam lebih cepat';
    return '${diff.abs()} jam lebih lambat';
  }

  IconData _weatherIcon(int code) {
    if (code == 0) return Icons.wb_sunny_rounded;
    if (code <= 3) return Icons.wb_cloudy_rounded;
    if (code >= 45 && code <= 48) return Icons.foggy;
    if (code >= 51 && code <= 67) return Icons.grain_rounded;
    if (code >= 80 && code <= 82) return Icons.umbrella_rounded;
    if (code >= 95) return Icons.thunderstorm_rounded;
    return Icons.cloud_rounded;
  }

  Color _weatherIconColor(int code) {
    if (code == 0) return AppColors.solarAmberStart;
    if (code <= 3) return AppColors.textSecondary;
    if (code >= 95) return AppColors.warning;
    return AppColors.info;
  }

  @override
  Widget build(BuildContext context) {
    final utcNow = _now.toUtc();

    return Scaffold(
      backgroundColor: AppColors.canvasBase,
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          color: AppColors.solarAmberStart,
          backgroundColor: AppColors.glassSurfaceSolid,
          onRefresh: _fetchAllWeather,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 110),
            children: [
              // Header Jam Utama
              Container(
                padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
                decoration: BoxDecoration(
                  color: AppColors.glassSurfaceSolid,
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(color: AppColors.specularBorderTop),
                  boxShadow: const [
                    BoxShadow(
                      color: AppColors.haloGlow,
                      blurRadius: 32,
                      spreadRadius: -12,
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Text(
                      'JAM INDONESIA',
                      style: TextStyle(
                        color: AppColors.solarAmberStart.withValues(alpha: 0.9),
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 2.0,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _formatTime12h(_now, includeSeconds: true),
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 42,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _localZoneLabel(_now),
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              const Padding(
                padding: EdgeInsets.only(left: 4, bottom: 12),
                child: Text(
                  '3 Zona Waktu Indonesia',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              // 3 Kartu Zona Waktu Indonesia
              ..._zones.map((zone) {
                final cityTime = utcNow.add(Duration(hours: zone.utcOffsetHours));
                final weather = _weatherFor(zone);

                return Container(
                  margin: const EdgeInsets.only(bottom: 14),
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                  decoration: BoxDecoration(
                    color: AppColors.glassSurfaceSolid,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: AppColors.specularBorderTop),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  zone.city,
                                  style: const TextStyle(
                                    color: AppColors.textPrimary,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.glowAmberSoft,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    '${zone.zoneCode} • UTC+${zone.utcOffsetHours}',
                                    style: const TextStyle(
                                      color: AppColors.solarAmberStart,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _offsetDescription(zone.utcOffsetHours),
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              _formatTime12h(cityTime),
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 28,
                                fontWeight: FontWeight.w700,
                                fontFeatures: [FontFeature.tabularFigures()],
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.canvasBase.withValues(alpha: 0.6),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              _weatherIcon(weather.weatherCode),
                              color: _weatherIconColor(weather.weatherCode),
                              size: 26,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '${weather.temperatureC.round()}°C',
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}
