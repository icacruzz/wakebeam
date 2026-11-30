import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/services/hardware_bridge_service.dart';
import '../../data/models/alarm_model.dart';
import '../../data/repositories/alarm_repository.dart';

final alarmRepositoryProvider =
    Provider<AlarmRepository>((ref) => AlarmRepository());

final alarmsProvider =
    StateNotifierProvider<AlarmsNotifier, List<AlarmModel>>((ref) {
  final repo = ref.watch(alarmRepositoryProvider);
  final bridge = ref.watch(hardwareBridgeProvider);
  return AlarmsNotifier(repo, bridge);
});

class AlarmsNotifier extends StateNotifier<List<AlarmModel>> {
  final AlarmRepository _repo;
  final HardwareBridgeService _bridge;

  AlarmsNotifier(this._repo, this._bridge) : super([]) {
    load();
  }

  void load() {
    state = _repo.getAll();
  }

  Future<void> _syncHardware() async {
    if (_bridge case final BleHardwareBridgeService bridge
        when bridge.isConnected) {
      final enabled = state.where((alarm) => alarm.isEnabled).take(5).toList();
      try {
        await bridge.syncAlarms(enabled
            .map((a) => (hour: a.hour, minute: a.minute, enabled: true))
            .toList());
      } catch (_) {
        // Local Hive remains source of truth when hardware is unavailable.
      }
    }
  }

  Future<void> addAlarm(AlarmModel alarm) async {
    await _repo.save(alarm);
    state = _repo.getAll();
    await _syncHardware();
  }

  Future<void> updateAlarm(AlarmModel alarm) async {
    await _repo.save(alarm);
    state = _repo.getAll();
    await _syncHardware();
  }

  Future<void> deleteAlarm(int id) async {
    await _repo.delete(id);
    state = _repo.getAll();
    await _syncHardware();
  }

  Future<void> toggleAlarm(int id) async {
    await _repo.toggle(id);
    state = _repo.getAll();
    await _syncHardware();
  }

  int get nextId => _repo.nextId();
}
