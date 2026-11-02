import 'package:hive/hive.dart';

part 'alarm_model.g.dart';

@HiveType(typeId: 0)
class AlarmModel extends HiveObject {
  @HiveField(0)
  int id;

  @HiveField(1)
  String label;

  @HiveField(2)
  int hour;

  @HiveField(3)
  int minute;

  @HiveField(4)
  bool isEnabled;

  @HiveField(5)
  List<bool> repeatDays; // [Mon, Tue, Wed, Thu, Fri, Sat, Sun]

  @HiveField(6)
  String ringtonePath; // path to audio file or asset name

  @HiveField(7)
  String ringtoneLabel;

  @HiveField(8)
  DateTime createdAt;

  AlarmModel({
    required this.id,
    this.label = 'Alarm',
    required this.hour,
    required this.minute,
    this.isEnabled = true,
    List<bool>? repeatDays,
    this.ringtonePath = '',
    this.ringtoneLabel = 'Default',
    DateTime? createdAt,
  })  : repeatDays = repeatDays ?? List.filled(7, false),
        createdAt = createdAt ?? DateTime.now();

  String get formattedTime {
    final h = hour.toString().padLeft(2, '0');
    final m = minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  String get repeatLabel {
    final days = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
    final active = <String>[];
    for (int i = 0; i < 7; i++) {
      if (repeatDays[i]) active.add(days[i]);
    }
    if (active.isEmpty) return 'Sekali';
    if (active.length == 7) return 'Setiap Hari';
    if (active.length == 5 && !repeatDays[5] && !repeatDays[6]) return 'Hari Kerja';
    if (active.length == 2 && repeatDays[5] && repeatDays[6]) return 'Akhir Pekan';
    return active.join(', ');
  }

  AlarmModel copyWith({
    String? label,
    int? hour,
    int? minute,
    bool? isEnabled,
    List<bool>? repeatDays,
    String? ringtonePath,
    String? ringtoneLabel,
  }) {
    return AlarmModel(
      id: id,
      label: label ?? this.label,
      hour: hour ?? this.hour,
      minute: minute ?? this.minute,
      isEnabled: isEnabled ?? this.isEnabled,
      repeatDays: repeatDays ?? List.from(this.repeatDays),
      ringtonePath: ringtonePath ?? this.ringtonePath,
      ringtoneLabel: ringtoneLabel ?? this.ringtoneLabel,
      createdAt: createdAt,
    );
  }
}
