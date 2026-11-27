import 'package:flutter/material.dart';

import '../platform/bridge.dart';
import '../theme.dart';

/// Battery · WiFi · Bluetooth · SIM pills.
class StatusRow extends StatelessWidget {
  final DeviceStatus status;
  final VoidCallback onWifi;
  final VoidCallback onBluetooth;
  final VoidCallback onSim;

  const StatusRow({
    super.key,
    required this.status,
    required this.onWifi,
    required this.onBluetooth,
    required this.onSim,
  });

  IconData _signalIcon(int bars) {
    switch (bars) {
      case 0:
        return Icons.signal_cellular_0_bar;
      case 1:
      case 2:
        return Icons.signal_cellular_alt_1_bar;
      case 3:
        return Icons.signal_cellular_alt_2_bar;
      default:
        return Icons.signal_cellular_alt;
    }
  }

  @override
  Widget build(BuildContext context) {
    final battery = status.battery < 0 ? '--' : '${status.battery}%';
    final hasSim = status.carrier.isNotEmpty;
    return Row(
      children: [
        _Pill(
          icon: status.charging ? Icons.bolt_rounded : null,
          label: battery,
          active: true,
          bold: true,
        ),
        const SizedBox(width: 8),
        _Pill(icon: Icons.wifi_rounded, active: status.wifiOn, onTap: onWifi),
        const SizedBox(width: 8),
        _Pill(icon: Icons.bluetooth_rounded, active: status.bluetoothOn, onTap: onBluetooth),
        const SizedBox(width: 8),
        Expanded(
          child: _Pill(
            icon: hasSim ? _signalIcon(status.signal) : Icons.signal_cellular_off_rounded,
            label: hasSim ? status.carrier : 'No SIM',
            active: hasSim,
            onTap: onSim,
          ),
        ),
      ],
    );
  }
}

class _Pill extends StatelessWidget {
  final IconData? icon;
  final String? label;
  final bool active;
  final bool bold;
  final VoidCallback? onTap;

  const _Pill({this.icon, this.label, required this.active, this.bold = false, this.onTap});

  @override
  Widget build(BuildContext context) {
    final color = active ? AppColors.yellow : AppColors.muted;
    return Material(
      color: AppColors.pill,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Container(
          height: 44,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) Icon(icon, size: 20, color: color),
              if (icon != null && label != null) const SizedBox(width: 6),
              if (label != null)
                Flexible(
                  child: Text(
                    label!,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: bold ? AppColors.text : color,
                      fontSize: bold ? 17 : 14,
                      fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
