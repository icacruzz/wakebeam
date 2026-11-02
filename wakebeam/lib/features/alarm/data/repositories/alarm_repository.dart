import 'package:hive_flutter/hive_flutter.dart';

import '../models/alarm_model.dart';
import '../../../../core/constants/storage_keys.dart';

class AlarmRepository {
  static Box<AlarmModel>? _box;

  static Future<void> init() async {
    _box = await Hive.openBox<AlarmModel>(StorageKeys.alarmsBox);
  }

  static Box<AlarmModel> get box {
    if (_box == null || !_box!.isOpen) throw Exception('AlarmRepository not initialized');
    return _box!;
  }

  /// Get all alarms sorted by time.
  List<AlarmModel> getAll() {
    final alarms = box.values.toList();
    alarms.sort((a, b) {
      final aMin = a.hour * 60 + a.minute;
      final bMin = b.hour * 60 + b.minute;
      return aMin.compareTo(bMin);
    });
    return alarms;
  }

  /// Save or update an alarm.
  Future<void> save(AlarmModel alarm) async {
    await box.put(alarm.id.toString(), alarm);
  }

  /// Delete an alarm by id.
  Future<void> delete(int id) async {
    await box.delete(id.toString());
  }

  /// Toggle alarm enabled state.
  Future<AlarmModel> toggle(int id) async {
    final alarm = box.get(id.toString());
    if (alarm == null) throw Exception('Alarm not found');
    final updated = alarm.copyWith(isEnabled: !alarm.isEnabled);
    await box.put(id.toString(), updated);
    return updated;
  }

  /// Generate next unique ID.
  int nextId() {
    if (box.isEmpty) return 1;
    return box.values.map((a) => a.id).reduce((a, b) => a > b ? a : b) + 1;
  }
}
