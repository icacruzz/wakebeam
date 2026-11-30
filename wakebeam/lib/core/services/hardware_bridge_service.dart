import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart' as riverpod;
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:permission_handler/permission_handler.dart';

abstract class HardwareBridgeService {
  Future<List<WakebeamDevice>> scanDevices();
  Future<bool> connect(String deviceId);
  Future<void> disconnect();
  bool get isConnected;
  Future<void> triggerAlarmLight(
      {required DateTime alarmTime,
      required int brightnessLevel,
      required int warmthLevel});
  Future<void> stopAlarmLight();
  Future<void> syncHardwareClock(DateTime ntpTime);
}

class WakebeamDevice {
  final String id;
  final String name;
  final int rssi;

  const WakebeamDevice(
      {required this.id, required this.name, required this.rssi});
}

class BleHardwareBridgeService implements HardwareBridgeService {
  static const _deviceName = 'WakeBeam-Clock';
  static const _serviceId = '4fafc201-1fb5-459e-8fcc-c5c9c331914b';
  static const _rxId = 'beb5483e-36e1-4688-b7f5-ea07361b26a8';

  BluetoothDevice? _device;
  BluetoothCharacteristic? _rx;
  bool _connected = false;

  @override
  bool get isConnected => _connected;

  Future<bool> _requestPermissions() async {
    final permissions = <Permission>[
      Permission.bluetoothScan,
      Permission.bluetoothConnect,
      if (await Permission.locationWhenInUse.isDenied)
        Permission.locationWhenInUse,
    ];
    final results = await permissions.request();
    return results.values
        .every((status) => status.isGranted || status.isLimited);
  }

  @override
  Future<List<WakebeamDevice>> scanDevices() async {
    if (!await _requestPermissions()) {
      throw StateError('Izin Bluetooth ditolak.');
    }
    final found = <String, WakebeamDevice>{};
    final subscription = FlutterBluePlus.onScanResults.listen((results) {
      for (final result in results) {
        final name = result.device.platformName.isNotEmpty
            ? result.device.platformName
            : result.advertisementData.advName;
        if (name == _deviceName) {
          found[result.device.remoteId.str] = WakebeamDevice(
            id: result.device.remoteId.str,
            name: name,
            rssi: result.rssi,
          );
        }
      }
    });
    try {
      await FlutterBluePlus.startScan(
        withServices: [Guid(_serviceId)],
        timeout: const Duration(seconds: 8),
      );
      await FlutterBluePlus.isScanning.where((scanning) => !scanning).first;
      return found.values.toList();
    } finally {
      await subscription.cancel();
      if (FlutterBluePlus.isScanningNow) await FlutterBluePlus.stopScan();
    }
  }

  @override
  Future<bool> connect(String deviceId) async {
    if (!await _requestPermissions()) {
      throw StateError('Izin Bluetooth ditolak.');
    }
    final device = BluetoothDevice.fromId(deviceId);
    try {
      await device.connect(
        license: License.nonprofit,
        timeout: const Duration(seconds: 15),
      );
    } on FlutterBluePlusException catch (e) {
      if (e.code != 6) rethrow;
    }
    final services = await device.discoverServices();
    final service =
        services.where((s) => s.serviceUuid == Guid(_serviceId)).firstOrNull;
    final characteristic = service?.characteristics
        .where((c) => c.characteristicUuid == Guid(_rxId))
        .firstOrNull;
    if (characteristic == null) {
      await device.disconnect();
      return false;
    }
    _device = device;
    _rx = characteristic;
    _connected = true;
    device.connectionState.listen((state) {
      if (state == BluetoothConnectionState.disconnected && _device == device) {
        _connected = false;
        _rx = null;
        _device = null;
      }
    });
    return true;
  }

  Future<void> _send(Map<String, Object> command) async {
    final rx = _rx;
    if (!_connected || rx == null) {
      throw StateError('Perangkat WakeBeam belum terhubung.');
    }
    await rx.write(utf8.encode(jsonEncode(command)),
        withoutResponse: rx.properties.writeWithoutResponse);
  }

  @override
  Future<void> syncHardwareClock(DateTime ntpTime) => _send({
        'cmd': 'SYNC_TIME',
        'h': ntpTime.hour,
        'm': ntpTime.minute,
        's': ntpTime.second,
      });

  Future<void> syncAlarms(
      List<({int hour, int minute, bool enabled})> alarms) async {
    for (var id = 0; id < 5; id++) {
      final alarm = id < alarms.length ? alarms[id] : null;
      await _send({
        'cmd': 'SET_ALARM',
        'id': id,
        'h': alarm?.hour ?? 0,
        'm': alarm?.minute ?? 0,
        'on': alarm?.enabled == true ? 1 : 0,
      });
    }
  }

  @override
  Future<void> disconnect() async {
    final device = _device;
    _device = null;
    _rx = null;
    _connected = false;
    if (device != null) await device.disconnect();
  }

  // RTOS currently exposes no alarm-light trigger or stop command.
  @override
  Future<void> triggerAlarmLight(
      {required DateTime alarmTime,
      required int brightnessLevel,
      required int warmthLevel}) async {}

  @override
  Future<void> stopAlarmLight() async {}
}

final hardwareBridge = BleHardwareBridgeService();
final hardwareBridgeProvider =
    riverpod.Provider<HardwareBridgeService>((ref) => hardwareBridge);
