import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../config.dart';
import '../services/weather.dart';
import '../theme.dart';

/// The yellow header with the stepped bottom edge from the screenshot.
/// Swipe up  -> voice note to Notion.
/// Long-press -> toggle focus mode.
class ClockCard extends StatelessWidget {
  final DateTime now;
  final Weather? weather;
  final String locale;
  final bool focus;
  final VoidCallback onSwipeUp;
  final VoidCallback onLongPress;

  const ClockCard({
    super.key,
    required this.now,
    required this.weather,
    required this.locale,
    required this.focus,
    required this.onSwipeUp,
    required this.onLongPress,
  });

  String _date() {
    try {
      return DateFormat('EEE d MMMM', locale).format(now);
    } catch (_) {
      return DateFormat('EEE d MMMM', 'en').format(now);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return GestureDetector(
      onLongPress: onLongPress,
      onVerticalDragEnd: (d) {
        if ((d.primaryVelocity ?? 0) < -300) onSwipeUp();
      },
      child: ClipPath(
        clipper: _SteppedClipper(),
        child: Container(
          height: 300,
          width: double.infinity,
          color: AppColors.yellow,
          padding: const EdgeInsets.fromLTRB(28, 48, 28, 26),
          child: Column(
            children: [
              Text(DateFormat('HH:mm').format(now), style: t.displayLarge),
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(_date(), style: t.titleMedium),
                  if (weather != null) ...[
                    const SizedBox(width: 10),
                    Icon(weather!.icon, size: 18, color: AppColors.ink),
                    const SizedBox(width: 4),
                    Text('${weather!.temp}°C', style: t.titleMedium),
                  ],
                ],
              ),
              const Spacer(),
              Align(
                alignment: Alignment.bottomLeft,
                child: Text(
                  focus ? 'FOCUS MODE' : AppConfig.signature,
                  style: t.titleMedium!.copyWith(fontSize: 13, fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Yellow fills the full width at the top; the right side stops higher,
/// the left side drops lower, joined by rounded corners.
class _SteppedClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size s) {
    const r = 34.0;
    final highBottom = s.height * 0.68; // right side bottom
    final stepX = s.width * 0.56; // where the step happens
    return Path()
      ..moveTo(0, 0)
      ..lineTo(s.width, 0)
      ..lineTo(s.width, highBottom - r)
      ..quadraticBezierTo(s.width, highBottom, s.width - r, highBottom)
      ..lineTo(stepX + r, highBottom)
      ..quadraticBezierTo(stepX, highBottom, stepX, highBottom + r)
      ..lineTo(stepX, s.height - r)
      ..quadraticBezierTo(stepX, s.height, stepX - r, s.height)
      ..lineTo(r, s.height)
      ..quadraticBezierTo(0, s.height, 0, s.height - r)
      ..close();
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
