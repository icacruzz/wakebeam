import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class NativeAlarmService {
  NativeAlarmService._();
  static final NativeAlarmService instance = NativeAlarmService._();

  static const MethodChannel _channel =
      MethodChannel('com.example.wakebeam/alarm');

  Future<bool> scheduleAlarm({
    required int id,
    required DateTime triggerAt,
    required String soundName,
    String title = 'Wakebeam Alarm',
    String body = 'Waktunya bangun!',
  }) async {
    if (defaultTargetPlatform != TargetPlatform.android) return false;
    try {
      final result = await _channel.invokeMethod<bool>('scheduleAlarm', {
        'id': id,
        'triggerAtMillis': triggerAt.millisecondsSinceEpoch,
        'soundName': soundName,
        'title': title,
        'body': body,
      });
      return result ?? false;
    } on PlatformException {
      return false;
    }
  }

  Future<bool> stopAlarm() async {
    if (defaultTargetPlatform != TargetPlatform.android) return false;
    try {
      final result = await _channel.invokeMethod<bool>('stopAlarm');
      return result ?? false;
    } on PlatformException {
      return false;
    }
  }

  Future<bool> cancelAlarm(int id) async {
    if (defaultTargetPlatform != TargetPlatform.android) return false;
    try {
      final result = await _channel.invokeMethod<bool>('cancelAlarm', {
        'id': id,
      });
      return result ?? false;
    } on PlatformException {
      return false;
    }
  }

  Future<bool> isAlarmActive() async {
    if (defaultTargetPlatform != TargetPlatform.android) return false;
    try {
      final result = await _channel.invokeMethod<bool>('isAlarmActive');
      return result ?? false;
    } on PlatformException {
      return false;
    }
  }
}
