import 'package:flutter/material.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';

class AppPreferences {
  static const _boxName = 'app_preferences';
  static const _darkModeKey = 'dark_mode_v2';
  static const _watchModeKey = 'watch_mode';
  static const _termsAcceptanceKey = 'accepted_terms_version';
  static const termsVersion = '2026-12-06-v1';
  static final ValueNotifier<ThemeMode> themeMode = ValueNotifier(
    ThemeMode.dark,
  );
  static final ValueNotifier<bool> watchMode = ValueNotifier(false);

  static bool get hasAcceptedCurrentTerms =>
      Hive.box(_boxName).get(_termsAcceptanceKey) == termsVersion;

  static Future<void> acceptCurrentTerms() =>
      Hive.box(_boxName).put(_termsAcceptanceKey, termsVersion);

  static Future<void> initialize() async {
    final box = await Hive.openBox(_boxName);
    // The previous key was initialized with the old light appearance. Start
    // the cockpit redesign in dark mode without reusing that stale value.
    themeMode.value = box.get(_darkModeKey, defaultValue: true) == true
        ? ThemeMode.dark
        : ThemeMode.light;
    watchMode.value = box.get(_watchModeKey, defaultValue: false) == true;
  }

  static Future<void> setDarkMode(bool enabled) async {
    themeMode.value = enabled ? ThemeMode.dark : ThemeMode.light;
    await Hive.box(_boxName).put(_darkModeKey, enabled);
  }

  static Future<void> setWatchMode(bool enabled) async {
    watchMode.value = enabled;
    await Hive.box(_boxName).put(_watchModeKey, enabled);
  }
}
