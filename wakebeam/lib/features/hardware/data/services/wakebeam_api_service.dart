import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../../../../core/constants/api_constants.dart';
import '../models/hardware_status_model.dart';

class WakebeamApiException implements Exception {
  const WakebeamApiException(this.message);
  final String message;

  @override
  String toString() => message;
}

class WakebeamApiService {
  WakebeamApiService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  static String normalizeBaseUrl(String raw) {
    var trimmed = raw.trim();
    if (trimmed.isEmpty) return ApiConstants.defaultHardwareUrl;
    if (!trimmed.startsWith('http://') && !trimmed.startsWith('https://')) {
      trimmed = 'http://$trimmed';
    }
    while (trimmed.endsWith('/')) {
      trimmed = trimmed.substring(0, trimmed.length - 1);
    }
    return trimmed;
  }

  Uri _buildUri(String baseUrl, String path, [Map<String, String>? query]) {
    final normalized = normalizeBaseUrl(baseUrl);
    return Uri.parse('$normalized$path').replace(queryParameters: query);
  }

  Future<Map<String, dynamic>> _getJson(String baseUrl, String path) async {
    try {
      final response = await _client
          .get(_buildUri(baseUrl, path))
          .timeout(ApiConstants.hardwareTimeout);
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw WakebeamApiException(
          'Server mengembalikan status ${response.statusCode}',
        );
      }
      return jsonDecode(response.body) as Map<String, dynamic>;
    } on TimeoutException {
      throw const WakebeamApiException(
        'Koneksi timeout (4 detik). Jika mDNS terblokir, masukkan IP lokal perangkat secara manual.',
      );
    } catch (e) {
      if (e is WakebeamApiException) rethrow;
      throw WakebeamApiException('Gagal terhubung ke $baseUrl: $e');
    }
  }

  Future<Map<String, dynamic>> _postJson(
    String baseUrl,
    String path,
    Map<String, dynamic> body,
  ) async {
    try {
      final response = await _client
          .post(
            _buildUri(baseUrl, path),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(ApiConstants.hardwareTimeout);
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw WakebeamApiException(
          'Server mengembalikan status ${response.statusCode}',
        );
      }
      if (response.body.isEmpty) return {'status': 'ok'};
      return jsonDecode(response.body) as Map<String, dynamic>;
    } on TimeoutException {
      throw const WakebeamApiException(
        'Koneksi timeout (4 detik). Periksa jaringan Wi-Fi atau IP perangkat.',
      );
    } catch (e) {
      if (e is WakebeamApiException) rethrow;
      throw WakebeamApiException('Gagal mengirim perintah: $e');
    }
  }

  Future<HardwareStatus> getStatus(String baseUrl) async {
    final json = await _getJson(baseUrl, '/api/status');
    return HardwareStatus.fromJson(json);
  }

  Future<void> setTime(String baseUrl, DateTime dateTime) async {
    await _postJson(baseUrl, '/api/time', {
      'year': dateTime.year,
      'month': dateTime.month,
      'day': dateTime.day,
      'hour': dateTime.hour,
      'minute': dateTime.minute,
      'second': dateTime.second,
    });
  }

  Future<void> setAlarm(
    String baseUrl, {
    required int hour,
    required int minute,
    required bool enabled,
    required int rpm,
  }) async {
    final clampedRpm = ((rpm.clamp(30, 300) / 15).round() * 15).clamp(30, 300);
    await _postJson(baseUrl, '/api/alarm', {
      'hour': hour,
      'minute': minute,
      'enabled': enabled,
      'rpm': clampedRpm,
    });
  }

  Future<void> setBuzzer(
    String baseUrl, {
    required int toneId,
    bool preview = false,
  }) async {
    await _postJson(baseUrl, '/api/buzzer', {
      'tone_id': toneId.clamp(0, 3),
      'preview': preview,
    });
  }

  Future<void> setFace(String baseUrl, int faceId) async {
    await _postJson(baseUrl, '/api/face', {'face_id': faceId});
  }

  Future<void> sendControl(String baseUrl, String action) async {
    await _postJson(baseUrl, '/api/control', {'action': action});
  }

  Future<void> uploadWallpaper(
    String baseUrl, {
    required Uint8List binaryData,
    required int frames,
    required int delayMs,
  }) async {
    try {
      final uri = _buildUri(baseUrl, '/api/wallpaper/upload', {
        'frames': frames.toString(),
        'delay': delayMs.toString(),
      });
      final request = http.MultipartRequest('POST', uri)
        ..files.add(
          http.MultipartFile.fromBytes(
            'file',
            binaryData,
            filename: 'custom_wp.bin',
          ),
        );
      final streamed = await _client
          .send(request)
          .timeout(ApiConstants.hardwareTimeout);
      final response = await http.Response.fromStream(streamed);
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw WakebeamApiException(
          'Upload gagal dengan status ${response.statusCode}',
        );
      }
    } on TimeoutException {
      throw const WakebeamApiException(
        'Upload wallpaper timeout. Periksa koneksi Wi-Fi perangkat.',
      );
    } catch (e) {
      if (e is WakebeamApiException) rethrow;
      throw WakebeamApiException('Gagal mengunggah wallpaper: $e');
    }
  }
}
