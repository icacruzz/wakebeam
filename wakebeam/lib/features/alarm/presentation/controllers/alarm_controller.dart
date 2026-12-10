import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/services/hardware_bridge_service.dart';
import '../../../../core/services/native_alarm_service.dart';
import '../../../hardware/presentation/controllers/hardware_controller.dart';
import '../../data/models/alarm_model.dart';
import '../../data/repositories/alarm_repository.dart';

final alarmRepositoryProvider =
    Provider<AlarmRepository>((ref) => AlarmRepository());

final alarmsProvider =
    StateNotifierProvider<AlarmsNotifier, List<AlarmModel>>((ref) {
  final repo = ref.watch(alarmRepositoryProvider);
  final bridge = ref.watch(hardwareBridgeProvider);
  return AlarmsNotifier(repo, bridge, ref);
});

class AlarmsNotifier extends StateNotifier<List<AlarmModel>> {
  final AlarmRepository _repo;
  final HardwareBridgeService _bridge;
  final Ref _ref;

  AlarmsNotifier(this._repo, this._bridge, this._ref) : super([]) {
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

  DateTime _nextTriggerTime(AlarmModel alarm) {
    final now = DateTime.now();
    var scheduled = DateTime(now.year, now.month, now.day, alarm.hour, alarm.minute);
    if (!scheduled.isAfter(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    return scheduled;
  }

  Future<void> _syncNativeAlarm(AlarmModel alarm) async {
    if (alarm.isEnabled) {
      await NativeAlarmService.instance.scheduleAlarm(
        id: alarm.id,
        triggerAt: _nextTriggerTime(alarm),
        soundName: alarm.ringtonePath,
        title: alarm.label.isNotEmpty ? alarm.label : 'Wakebeam Alarm',
        body: 'Alarm ${alarm.hour.toString().padLeft(2, '0')}:${alarm.minute.toString().padLeft(2, '0')}',
      );
    } else {
      await NativeAlarmService.instance.cancelAlarm(alarm.id);
    }
  }

  Future<void> _syncWifiHardware(AlarmModel alarm) async {
    try {
      final hwState = _ref.read(hardwareControllerProvider);
      final api = _ref.read(wakebeamApiServiceProvider);
      final rpm = hwState.status?.beamRpm ?? 120;
      await api.setAlarm(
        hwState.baseUrl,
        hour: alarm.hour,
        minute: alarm.minute,
        enabled: alarm.isEnabled,
        rpm: rpm,
      );
    } catch (_) {
      // Local Hive & Android alarm remain source of truth when hardware is offline.
    }
  }

  Future<void> addAlarm(AlarmModel alarm) async {
    await _repo.save(alarm);
    state = _repo.getAll();
    await _syncNativeAlarm(alarm);
    await _syncHardware();
    await _syncWifiHardware(alarm);
  }

  Future<void> updateAlarm(AlarmModel alarm) async {
    await _repo.save(alarm);
    state = _repo.getAll();
    await _syncNativeAlarm(alarm);
    await _syncHardware();
    await _syncWifiHardware(alarm);
  }

  Future<void> deleteAlarm(int id) async {
    await _repo.delete(id);
    state = _repo.getAll();
    await NativeAlarmService.instance.cancelAlarm(id);
    await _syncHardware();
  }

  Future<void> toggleAlarm(int id) async {
    await _repo.toggle(id);
    state = _repo.getAll();
    final updated = state.where((a) => a.id == id).firstOrNull;
    if (updated != null) {
      await _syncNativeAlarm(updated);
      await _syncWifiHardware(updated);
    }
    await _syncHardware();
  }

  Future<void> stopActiveAlarm() async {
    await NativeAlarmService.instance.stopAlarm();
  }

  int get nextId => _repo.nextId();
}
