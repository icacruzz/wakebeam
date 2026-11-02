import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/alarm_model.dart';
import '../../data/repositories/alarm_repository.dart';

final alarmRepositoryProvider = Provider<AlarmRepository>((ref) => AlarmRepository());

final alarmsProvider = StateNotifierProvider<AlarmsNotifier, List<AlarmModel>>((ref) {
  final repo = ref.watch(alarmRepositoryProvider);
  return AlarmsNotifier(repo);
});

class AlarmsNotifier extends StateNotifier<List<AlarmModel>> {
  final AlarmRepository _repo;

  AlarmsNotifier(this._repo) : super([]) {
    load();
  }

  void load() {
    state = _repo.getAll();
  }

  Future<void> addAlarm(AlarmModel alarm) async {
    await _repo.save(alarm);
    state = _repo.getAll();
  }

  Future<void> updateAlarm(AlarmModel alarm) async {
    await _repo.save(alarm);
    state = _repo.getAll();
  }

  Future<void> deleteAlarm(int id) async {
    await _repo.delete(id);
    state = _repo.getAll();
  }

  Future<void> toggleAlarm(int id) async {
    await _repo.toggle(id);
    state = _repo.getAll();
  }

  int get nextId => _repo.nextId();
}
