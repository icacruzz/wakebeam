import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/api_constants.dart';
import '../../data/models/hardware_status_model.dart';
import '../../data/services/wakebeam_api_service.dart';

class HardwareState {
  const HardwareState({
    this.baseUrl = ApiConstants.defaultHardwareUrl,
    this.isLoading = false,
    this.isConnected = false,
    this.status,
    this.errorMessage,
  });

  final String baseUrl;
  final bool isLoading;
  final bool isConnected;
  final HardwareStatus? status;
  final String? errorMessage;

  HardwareState copyWith({
    String? baseUrl,
    bool? isLoading,
    bool? isConnected,
    HardwareStatus? status,
    String? errorMessage,
    bool clearError = false,
  }) {
    return HardwareState(
      baseUrl: baseUrl ?? this.baseUrl,
      isLoading: isLoading ?? this.isLoading,
      isConnected: isConnected ?? this.isConnected,
      status: status ?? this.status,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

final wakebeamApiServiceProvider = Provider<WakebeamApiService>(
  (ref) => WakebeamApiService(),
);

final hardwareControllerProvider =
    StateNotifierProvider<HardwareController, HardwareState>((ref) {
  final api = ref.watch(wakebeamApiServiceProvider);
  return HardwareController(api);
});

class HardwareController extends StateNotifier<HardwareState> {
  HardwareController(this._api) : super(const HardwareState());

  final WakebeamApiService _api;

  void setBaseUrl(String url) {
    state = state.copyWith(
      baseUrl: WakebeamApiService.normalizeBaseUrl(url),
      clearError: true,
    );
  }

  Future<bool> fetchStatus({String? overrideUrl}) async {
    final targetUrl = overrideUrl != null
        ? WakebeamApiService.normalizeBaseUrl(overrideUrl)
        : state.baseUrl;

    state = state.copyWith(
      baseUrl: targetUrl,
      isLoading: true,
      clearError: true,
    );

    try {
      final status = await _api.getStatus(targetUrl);
      state = state.copyWith(
        isLoading: false,
        isConnected: true,
        status: status,
        clearError: true,
      );
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        isConnected: false,
        errorMessage: e.toString(),
      );
      return false;
    }
  }

  Future<bool> syncPhoneTime() async {
    return _runAction(() => _api.setTime(state.baseUrl, DateTime.now()));
  }

  Future<bool> setManualTime(DateTime dateTime) async {
    return _runAction(() => _api.setTime(state.baseUrl, dateTime));
  }

  Future<bool> updateAlarm({
    required int hour,
    required int minute,
    required bool enabled,
    required int rpm,
  }) async {
    return _runAction(
      () => _api.setAlarm(
        state.baseUrl,
        hour: hour,
        minute: minute,
        enabled: enabled,
        rpm: rpm,
      ),
    );
  }

  Future<bool> setBuzzerTone({
    required int toneId,
    bool preview = false,
  }) async {
    return _runAction(
      () => _api.setBuzzer(state.baseUrl, toneId: toneId, preview: preview),
    );
  }

  Future<bool> setFace(int faceId) async {
    return _runAction(() => _api.setFace(state.baseUrl, faceId));
  }

  Future<bool> testBeam() async {
    return _runAction(() => _api.sendControl(state.baseUrl, 'TEST_BEAM'));
  }

  Future<bool> stopBeam() async {
    return _runAction(() => _api.sendControl(state.baseUrl, 'STOP'));
  }

  Future<bool> uploadWallpaper({
    required Uint8List binaryData,
    required int frames,
    required int delayMs,
  }) async {
    return _runAction(
      () => _api.uploadWallpaper(
        state.baseUrl,
        binaryData: binaryData,
        frames: frames,
        delayMs: delayMs,
      ),
    );
  }

  Future<bool> _runAction(Future<void> Function() action) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      await action();
      final status = await _api.getStatus(state.baseUrl);
      state = state.copyWith(
        isLoading: false,
        isConnected: true,
        status: status,
        clearError: true,
      );
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString(),
      );
      return false;
    }
  }
}
