import 'package:flutter/services.dart';

import '../config.dart';
import 'bridge.dart';

/// Talks to MainActivity.kt over a method channel.
class AndroidBridge implements PhoneBridge {
  static const _ch = MethodChannel('minimal_phone/bridge');

  Future<void> _call(String method, [Map<String, dynamic>? args]) async {
    try {
      await _ch.invokeMethod(method, args);
    } on PlatformException {
      // Ignore: the native side already falls back (e.g. to the Play Store).
    }
  }

  @override
  Future<void> openNotes() => _call('launchApp', {'package': AppConfig.notionPackage});

  @override
  Future<void> openGemini({bool voice = false}) => voice
      ? _call('assistant', {'package': AppConfig.geminiPackage})
      : _call('launchApp', {'package': AppConfig.geminiPackage});

  @override
  Future<void> openDialer() => _call('dialer');

  @override
  Future<void> voiceNoteToNotion() => _call('voiceNote', {'package': AppConfig.notionPackage});

  @override
  Future<void> wifiAction() => _call('settings', {'panel': 'wifi'});

  @override
  Future<void> bluetoothAction() => _call('settings', {'panel': 'bluetooth'});

  @override
  Future<void> simAction() => _call('settings', {'panel': 'sim'});

  @override
  Future<void> googleAccountAction() => _call('settings', {'panel': 'accounts'});

  @override
  Future<DeviceStatus> status() async {
    try {
      final m = await _ch.invokeMethod<Map<dynamic, dynamic>>('status');
      return m == null ? const DeviceStatus() : DeviceStatus.fromMap(m);
    } on PlatformException {
      return const DeviceStatus();
    }
  }
}
