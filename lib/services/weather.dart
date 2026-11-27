import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';

import '../config.dart';

class Weather {
  final int temp;
  final String label;
  final IconData icon;
  const Weather(this.temp, this.label, this.icon);
}

/// Free open-meteo.com API, no key. Returns null when offline.
Future<Weather?> fetchWeather() async {
  final uri = Uri.parse('https://api.open-meteo.com/v1/forecast'
      '?latitude=${AppConfig.latitude}&longitude=${AppConfig.longitude}'
      '&current=temperature_2m,weather_code,is_day');
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 8);
  try {
    final req = await client.getUrl(uri);
    final res = await req.close();
    if (res.statusCode != 200) return null;
    final body = jsonDecode(await res.transform(utf8.decoder).join()) as Map<String, dynamic>;
    final cur = body['current'] as Map<String, dynamic>;
    final code = (cur['weather_code'] as num).toInt();
    final day = (cur['is_day'] as num).toInt() == 1;
    return Weather((cur['temperature_2m'] as num).round(), _label(code), _icon(code, day));
  } catch (_) {
    return null;
  } finally {
    client.close();
  }
}

String _label(int c) {
  if (c == 0) return 'Clear';
  if (c <= 3) return 'Cloudy';
  if (c <= 48) return 'Fog';
  if (c <= 67) return 'Rain';
  if (c <= 77) return 'Snow';
  if (c <= 82) return 'Showers';
  return 'Storm';
}

IconData _icon(int c, bool day) {
  if (c == 0) return day ? Icons.wb_sunny_rounded : Icons.nightlight_round;
  if (c <= 3) return Icons.cloud_rounded;
  if (c <= 48) return Icons.foggy;
  if (c <= 67 || (c >= 80 && c <= 82)) return Icons.water_drop_rounded;
  if (c <= 77) return Icons.ac_unit_rounded;
  return Icons.thunderstorm_rounded;
}
