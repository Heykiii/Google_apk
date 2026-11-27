/// Everything you might want to change lives here.
class AppConfig {
  /// Small label in the yellow card (like "by Steve War" in the screenshot).
  static const String signature = 'minimal · by you';

  /// Weather location (default: Yerevan). Weather comes from open-meteo.com, no API key needed.
  static const double latitude = 40.1811;
  static const double longitude = 44.5136;

  /// Android package names of the two apps the tiles open.
  static const String notionPackage = 'notion.id';
  static const String geminiPackage = 'com.google.android.apps.bard';

  /// Linux equivalents (web apps) used on postmarketOS / Droidian.
  static const String notionWebUrl = 'https://www.notion.so';
  static const String geminiWebUrl = 'https://gemini.google.com';

  /// How often battery / WiFi / Bluetooth / SIM status is refreshed.
  static const Duration statusRefresh = Duration(seconds: 15);
}
