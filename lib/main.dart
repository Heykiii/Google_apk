import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

import 'config.dart';
import 'platform/bridge.dart';
import 'services/weather.dart';
import 'theme.dart';
import 'widgets/clock_card.dart';
import 'widgets/dock.dart';
import 'widgets/skill_tile.dart';
import 'widgets/status_row.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark, // dark icons on the yellow card
    systemNavigationBarColor: AppColors.black,
  ));
  runApp(const MinimalPhoneApp());
}

class MinimalPhoneApp extends StatelessWidget {
  const MinimalPhoneApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Minimal',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        home: const HomeScreen(),
      );
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  final PhoneBridge bridge = PhoneBridge.create();
  late final String locale;

  DateTime now = DateTime.now();
  DeviceStatus status = const DeviceStatus();
  Weather? weather;
  bool focus = false;

  Timer? _clock, _status, _weather;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    locale = Intl.canonicalizedLocale(Platform.localeName.split('.').first);

    _clock = Timer.periodic(const Duration(seconds: 1), (_) {
      final t = DateTime.now();
      if (t.minute != now.minute) setState(() => now = t);
    });
    _status = Timer.periodic(AppConfig.statusRefresh, (_) => _refreshStatus());
    _weather = Timer.periodic(const Duration(minutes: 30), (_) => _refreshWeather());
    _refreshStatus();
    _refreshWeather();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Coming back from Notion / Gemini / Settings: update right away.
    if (state == AppLifecycleState.resumed) {
      setState(() => now = DateTime.now());
      _refreshStatus();
    }
  }

  Future<void> _refreshStatus() async {
    final s = await bridge.status();
    if (mounted) setState(() => status = s);
  }

  Future<void> _refreshWeather() async {
    final w = await fetchWeather();
    if (mounted && w != null) setState(() => weather = w);
  }

  Future<void> _then(Future<void> action) async {
    HapticFeedback.lightImpact();
    await action;
    _refreshStatus();
  }

  void _toggleFocus() {
    HapticFeedback.mediumImpact();
    setState(() => focus = !focus);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _clock?.cancel();
    _status?.cancel();
    _weather?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // A launcher must never "go back" to anything.
    return PopScope(
      canPop: false,
      child: Scaffold(
        body: Column(
          children: [
            ClockCard(
              now: now,
              weather: weather,
              locale: locale,
              focus: focus,
              onSwipeUp: () => _then(bridge.voiceNoteToNotion()),
              onLongPress: _toggleFocus,
            ),
            Expanded(
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
                  child: Column(
                    children: [
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 250),
                        child: focus
                            ? const SizedBox.shrink()
                            : Row(
                                children: [
                                  Expanded(
                                    child: SkillTile(
                                      icon: Icons.edit_note_rounded,
                                      title: 'Notes',
                                      subtitle: 'Notion',
                                      onTap: () => _then(bridge.openNotes()),
                                      onLongPress: () => _then(bridge.voiceNoteToNotion()),
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: SkillTile(
                                      icon: Icons.auto_awesome_rounded,
                                      title: 'Gemini',
                                      subtitle: 'hold to talk',
                                      onTap: () => _then(bridge.openGemini()),
                                      onLongPress: () => _then(bridge.openGemini(voice: true)),
                                    ),
                                  ),
                                ],
                              ),
                      ),
                      const Spacer(),
                      StatusRow(
                        status: status,
                        onWifi: () => _then(bridge.wifiAction()),
                        onBluetooth: () => _then(bridge.bluetoothAction()),
                        onSim: () => _then(bridge.simAction()),
                      ),
                      const SizedBox(height: 16),
                      Dock(
                        focus: focus,
                        onFocus: _toggleFocus,
                        onCall: () => _then(bridge.openDialer()),
                        onAccount: () => _then(bridge.googleAccountAction()),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
