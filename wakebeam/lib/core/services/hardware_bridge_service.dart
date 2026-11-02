/// HardwareBridgeService
/// ─────────────────────────────────────────────────────────────
/// Staging interface provided for the Hardware Team to connect
/// the Wakebeam LED smart wake-up light module to this app.
///
/// The Hardware Team should implement the abstract methods below
/// using BLE / MQTT / Local Socket as agreed upon.
/// ─────────────────────────────────────────────────────────────
abstract class HardwareBridgeService {
  /// Scan for nearby Wakebeam hardware devices.
  Future<List<WakebeamDevice>> scanDevices();

  /// Connect to a specific device by its identifier.
  Future<bool> connect(String deviceId);

  /// Disconnect from the currently connected device.
  Future<void> disconnect();

  /// Returns true if a device is currently connected.
  bool get isConnected;

  /// Trigger the alarm light sequence on the hardware.
  /// Called by [NotificationService] when an alarm fires.
  Future<void> triggerAlarmLight({
    required DateTime alarmTime,
    required int brightnessLevel, // 0–100
    required int warmthLevel, // 0–100 (warm white to cool white)
  });

  /// Turn off the alarm light.
  Future<void> stopAlarmLight();

  /// Set the hardware clock for standalone operation.
  Future<void> syncHardwareClock(DateTime ntpTime);
}

/// Represents a discovered Wakebeam hardware device.
class WakebeamDevice {
  final String id;
  final String name;
  final int rssi;

  const WakebeamDevice({
    required this.id,
    required this.name,
    required this.rssi,
  });
}

/// ─────────────────────────────────────────────────────────────
/// STUB IMPLEMENTATION (No-op placeholder)
/// Replace this class with the real BLE/MQTT implementation.
/// ─────────────────────────────────────────────────────────────
class HardwareBridgeStub implements HardwareBridgeService {
  @override
  Future<List<WakebeamDevice>> scanDevices() async => [];

  @override
  Future<bool> connect(String deviceId) async => false;

  @override
  Future<void> disconnect() async {}

  @override
  bool get isConnected => false;

  @override
  Future<void> triggerAlarmLight({
    required DateTime alarmTime,
    required int brightnessLevel,
    required int warmthLevel,
  }) async {
    // TODO: Hardware team implements this
  }

  @override
  Future<void> stopAlarmLight() async {
    // TODO: Hardware team implements this
  }

  @override
  Future<void> syncHardwareClock(DateTime ntpTime) async {
    // TODO: Hardware team implements this
  }
}
