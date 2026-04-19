// ══════════════════════════════════════════════════════════════
// app_provider.dart — Global App State (Language + Preferences)
// ══════════════════════════════════════════════════════════════
//
// WHY ChangeNotifier?
//   It's the simplest Observable pattern in Flutter.
//   When something changes (e.g., language), call notifyListeners().
//   All Consumer widgets listening to this provider rebuild automatically.
//   Think of it like a pub-sub system but built into Flutter.
//
// WHY store language here instead of just shared_preferences?
//   SharedPreferences is async — you can't read it synchronously.
//   AppProvider acts as a sync memory cache of the persisted preference.
//   Pattern: "Cache in memory, persist to disk."

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppProvider extends ChangeNotifier {
  // Default language: Odia — because this app is primarily for Odisha farmers
  String _languageCode = 'or';

  // Getters
  String get languageCode => _languageCode;

  // ── Constructor: load saved language preference
  AppProvider() {
    _loadLanguagePreference();
  }

  /// Load the saved language from disk on startup
  Future<void> _loadLanguagePreference() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('language_code') ?? 'or';
    _languageCode = saved;
    notifyListeners(); // WHY? In case widgets loaded before this async call completed
  }

  /// Change the app language and persist it
  Future<void> setLanguage(String code) async {
    if (_languageCode == code) return; // No-op if same language

    _languageCode = code;
    notifyListeners(); // Rebuild all Consumer widgets immediately

    // WHY persist asynchronously AFTER notifyListeners?
    // We want the UI to update instantly (sync), and save to disk in background.
    // UX principle: never make users wait for disk I/O to see a UI change.
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('language_code', code);
  }

  /// Helper: get localized string using current language
  String str(Map<String, String> strings) {
    return strings[_languageCode] ?? strings['en'] ?? '';
  }
}
