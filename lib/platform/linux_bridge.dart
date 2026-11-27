import 'dart:io';

import '../config.dart';
import 'bridge.dart';

/// Linux phone implementation (postmarketOS, Droidian, Mobian...).
/// Uses standard tools: NetworkManager (nmcli), BlueZ (bluetoothctl),
/// ModemManager (mmcli) and GNOME Calls.
class LinuxBridge implements PhoneBridge {
  Future<ProcessResult?> _run(String cmd, List<String> args) async {
    try {
      return await Process.run(cmd, args);
    } catch (_) {
      return null; // tool not installed
    }
  }

  Future<bool> _spawn(String cmd, List<String> args) async {
    try {
      await Process.start(cmd, args, mode: ProcessStartMode.detached);
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Open a website as a full-screen "app" with the first browser found.
  Future<void> _webApp(String url) async {
    if (await _spawn('chromium', ['--app=$url', '--start-fullscreen'])) return;
    if (await _spawn('epiphany', ['--application-mode', url])) return;
    if (await _spawn('firefox', ['--kiosk', url])) return;
    await _spawn('xdg-open', [url]);
  }

  @override
  Future<void> openNotes() => _webApp(AppConfig.notionWebUrl);

  @override
  Future<void> openGemini({bool voice = false}) => _webApp(AppConfig.geminiWebUrl);

  @override
  Future<void> openDialer() async {
    await _spawn('gnome-calls', []);
  }

  @override
  Future<void> voiceNoteToNotion() => openNotes(); // no system speech-to-text on Linux yet

  @override
  Future<void> wifiAction() async {
    final s = await status();
    await _run('nmcli', ['radio', 'wifi', s.wifiOn ? 'off' : 'on']);
  }

  @override
  Future<void> bluetoothAction() async {
    final s = await status();
    await _run('bluetoothctl', ['power', s.bluetoothOn ? 'off' : 'on']);
  }

  @override
  Future<void> simAction() async {
    await _spawn('gnome-control-center', ['wwan']);
  }

  @override
  Future<void> googleAccountAction() async {
    await _spawn('gnome-control-center', ['online-accounts']);
  }

  @override
  Future<DeviceStatus> status() async {
    // Battery from sysfs
    var battery = -1;
    var charging = false;
    try {
      for (final dir in Directory('/sys/class/power_supply').listSync()) {
        final type = File('${dir.path}/type');
        if (type.existsSync() && type.readAsStringSync().trim() == 'Battery') {
          battery = int.tryParse(File('${dir.path}/capacity').readAsStringSync().trim()) ?? -1;
          charging = File('${dir.path}/status').readAsStringSync().trim() == 'Charging';
          break;
        }
      }
    } catch (_) {}

    final wifi = await _run('nmcli', ['radio', 'wifi']);
    final bt = await _run('bluetoothctl', ['show']);
    final modem = await _run('mmcli', ['-m', 'any', '--output-keyvalue']);

    var carrier = '';
    var signal = 0;
    if (modem != null && modem.exitCode == 0) {
      for (final line in (modem.stdout as String).split('\n')) {
        final parts = line.split(':');
        if (parts.length < 2) continue;
        final key = parts.first.trim();
        final value = parts.sublist(1).join(':').trim();
        if (key == 'modem.3gpp.operator-name' && value != '--') carrier = value;
        if (key == 'modem.generic.signal-quality.value') {
          signal = (((int.tryParse(value) ?? 0) / 25).ceil()).clamp(0, 4);
        }
      }
    }

    return DeviceStatus(
      battery: battery,
      charging: charging,
      wifiOn: wifi != null && (wifi.stdout as String).trim() == 'enabled',
      bluetoothOn: bt != null && (bt.stdout as String).contains('Powered: yes'),
      carrier: carrier,
      signal: signal,
    );
  }
}
