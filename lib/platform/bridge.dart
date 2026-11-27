import 'dart:io';

import 'android_bridge.dart';
import 'linux_bridge.dart';

/// Snapshot of the phone's hardware state shown in the status pills.
class DeviceStatus {
  final int battery; // 0-100, -1 = unknown
  final bool charging;
  final bool wifiOn;
  final bool bluetoothOn;
  final String carrier; // empty = no SIM / no service
  final int signal; // 0-4 bars

  const DeviceStatus({
    this.battery = -1,
    this.charging = false,
    this.wifiOn = false,
    this.bluetoothOn = false,
    this.carrier = '',
    this.signal = 0,
  });

  factory DeviceStatus.fromMap(Map<dynamic, dynamic> m) => DeviceStatus(
        battery: (m['battery'] as int?) ?? -1,
        charging: (m['charging'] as bool?) ?? false,
        wifiOn: (m['wifiOn'] as bool?) ?? false,
        bluetoothOn: (m['bluetoothOn'] as bool?) ?? false,
        carrier: (m['carrier'] as String?) ?? '',
        signal: (m['signal'] as int?) ?? 0,
      );
}

/// The only place the UI talks to the OS. Swap the implementation per platform,
/// and the same home screen runs on LineageOS today and Linux later.
abstract class PhoneBridge {
  /// Skill 1: notes (Notion).
  Future<void> openNotes();

  /// Skill 2: Gemini. [voice] = start talking immediately.
  Future<void> openGemini({bool voice = false});

  /// Skill 3: calls.
  Future<void> openDialer();

  /// Speak a note, then hand the text to Notion.
  Future<void> voiceNoteToNotion();

  /// Android: opens the quick panel (apps can't toggle radios since Android 10).
  /// Linux: toggles the radio directly.
  Future<void> wifiAction();
  Future<void> bluetoothAction();
  Future<void> simAction();
  Future<void> googleAccountAction();

  Future<DeviceStatus> status();

  static PhoneBridge create() => Platform.isAndroid ? AndroidBridge() : LinuxBridge();
}
