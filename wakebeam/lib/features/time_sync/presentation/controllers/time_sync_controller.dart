import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/services/hardware_bridge_service.dart';
import '../../../../core/services/ntp_service.dart';

class TimeSyncState {
  final DateTime currentTime;
  final int offsetMs;
  final bool isSyncing;
  final String syncStatus;

  const TimeSyncState({
    required this.currentTime,
    this.offsetMs = 0,
    this.isSyncing = false,
    this.syncStatus = 'Belum sinkron',
  });

  TimeSyncState copyWith({
    DateTime? currentTime,
    int? offsetMs,
    bool? isSyncing,
    String? syncStatus,
  }) {
    return TimeSyncState(
      currentTime: currentTime ?? this.currentTime,
      offsetMs: offsetMs ?? this.offsetMs,
      isSyncing: isSyncing ?? this.isSyncing,
      syncStatus: syncStatus ?? this.syncStatus,
    );
  }
}

final timeSyncProvider =
    StateNotifierProvider<TimeSyncNotifier, TimeSyncState>((ref) {
  return TimeSyncNotifier(ref.watch(hardwareBridgeProvider));
});

class TimeSyncNotifier extends StateNotifier<TimeSyncState> {
  Timer? _ticker;
  final _ntp = NtpService.instance;
  final HardwareBridgeService _bridge;

  TimeSyncNotifier(this._bridge)
      : super(TimeSyncState(currentTime: DateTime.now())) {
    _startTicker();
    syncNow();
  }

  void _startTicker() {
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      state = state.copyWith(
        currentTime: DateTime.now().add(Duration(milliseconds: state.offsetMs)),
      );
    });
  }

  Future<void> syncNow() async {
    state = state.copyWith(isSyncing: true, syncStatus: 'Menyinkronkan...');
    try {
      final offset = await _ntp.getOffset();
      final syncedTime = DateTime.now().add(Duration(milliseconds: offset));
      state = state.copyWith(
        offsetMs: offset,
        isSyncing: false,
        syncStatus:
            offset == 0 ? 'Sinkron' : 'Selisih: ${_formatOffset(offset)}',
        currentTime: syncedTime,
      );
      if (_bridge.isConnected) {
        try {
          await _bridge.syncHardwareClock(syncedTime);
        } catch (_) {
          // NTP and phone clock remain usable without BLE.
        }
      }
    } catch (_) {
      state = state.copyWith(isSyncing: false, syncStatus: 'Gagal sinkron');
    }
  }

  String _formatOffset(int ms) {
    final sign = ms > 0 ? '+' : '';
    return '$sign${(ms / 1000).toStringAsFixed(2)}s';
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }
}
