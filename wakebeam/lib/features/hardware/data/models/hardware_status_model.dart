class HardwareAlarmStatus {
  const HardwareAlarmStatus({
    required this.hour,
    required this.minute,
    required this.enabled,
    required this.ringing,
  });

  final int hour;
  final int minute;
  final bool enabled;
  final bool ringing;

  factory HardwareAlarmStatus.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return const HardwareAlarmStatus(
        hour: 6,
        minute: 30,
        enabled: false,
        ringing: false,
      );
    }
    return HardwareAlarmStatus(
      hour: (json['hour'] as num?)?.toInt() ?? 6,
      minute: (json['minute'] as num?)?.toInt() ?? 30,
      enabled: json['enabled'] as bool? ?? false,
      ringing: json['ringing'] as bool? ?? false,
    );
  }
}

class HardwareStatus {
  const HardwareStatus({
    required this.device,
    required this.ip,
    required this.wifiRssi,
    required this.date,
    required this.time,
    required this.alarm,
    required this.beamRpm,
    required this.buzzerTone,
    required this.faceId,
    required this.builtinFaces,
    required this.hasCustomWp,
  });

  final String device;
  final String ip;
  final int wifiRssi;
  final String date;
  final String time;
  final HardwareAlarmStatus alarm;
  final int beamRpm;
  final int buzzerTone;
  final int faceId;
  final int builtinFaces;
  final bool hasCustomWp;

  factory HardwareStatus.fromJson(Map<String, dynamic> json) {
    return HardwareStatus(
      device: json['device'] as String? ?? 'WakeBeam',
      ip: json['ip'] as String? ?? '-',
      wifiRssi: (json['wifi_rssi'] as num?)?.toInt() ?? 0,
      date: json['date'] as String? ?? '--.--.--',
      time: json['time'] as String? ?? '--:--:--',
      alarm: HardwareAlarmStatus.fromJson(
        json['alarm'] as Map<String, dynamic>?,
      ),
      beamRpm: (json['beam_rpm'] as num?)?.toInt() ?? 120,
      buzzerTone: (json['buzzer_tone'] as num?)?.toInt() ?? 0,
      faceId: (json['face_id'] as num?)?.toInt() ?? 0,
      builtinFaces: (json['builtin_faces'] as num?)?.toInt() ?? 6,
      hasCustomWp: json['has_custom_wp'] as bool? ?? false,
    );
  }
}
