// ══════════════════════════════════════════════════════════════
// tts_service.dart — Voice Readout Service
// ══════════════════════════════════════════════════════════════
//
// WHY TTS (Text-to-Speech) in a farming app?
//   India literacy rate: ~77% nationally. Rural Odisha: ~60-65%.
//   For a farmer who struggles to read, hearing "ଆପଣଙ୍କ ଫସଲରେ ଧାନ ଝଳସ
//   ରୋଗ ଅଛି" (Your crop has Rice Blast disease) in their mother tongue
//   is the difference between understanding and confusion.
//
//   "Design for the most constrained user, and you'll serve everyone."
//   — Inclusive design principle
//
// WHY A QUEUE?
//   If the farmer taps "Listen" 3 times quickly, we don't want 3
//   overlapping voices speaking simultaneously.
//   The queue ensures: stop current → wait → start new.
//   This is the "debounce" pattern applied to audio.
//
// TTS LANGUAGE CODES:
//   English: 'en-IN' (Indian English — familiar accent to rural India)
//   Hindi:   'hi-IN' (Hindi, India)
//   Odia:    'or-IN' (Odia language code — limited TTS support)
//
// IMPORTANT CAVEAT ON ODIA TTS:
//   As of 2024, most Android TTS engines have LIMITED Odia support.
//   Google's TTS added Odia in 2023 but pronunciation quality varies.
//   We try Odia first, and can fallback to Hindi if needed.
//   This is a known limitation we disclose in the README.

import 'package:flutter_tts/flutter_tts.dart';

class TtsService {
  final FlutterTts _tts = FlutterTts();
  bool _isSpeaking = false;
  String _currentLanguageCode = 'or'; // Default: Odia

  // ── Language to TTS locale mapping
  // WHY separate from app language codes?
  // App uses ISO 639-3 (or, hi, en).
  // TTS uses BCP-47 locale tags (or-IN, hi-IN, en-IN).
  // Different standards, we bridge them here.
  static const Map<String, String> _ttsLocales = {
    'en': 'en-IN',  // Indian English
    'hi': 'hi-IN',  // Hindi (India)
    'or': 'or-IN',  // Odia (India) — check device support
  };

  // Fallback chain: if Odia not available, try Hindi, then Indian English
  static const Map<String, String> _fallbackLocales = {
    'or': 'hi-IN',
    'hi': 'en-IN',
    'en': 'en-US',
  };

  bool get isSpeaking => _isSpeaking;

  /// Initialize TTS engine with preferences
  Future<void> initialize(String languageCode) async {
    _currentLanguageCode = languageCode;

    // Speech rate: 0.5 is the default (1.0 = 2x speed)
    // WHY 0.45? Slightly slower than default.
    // Non-native language speakers, elderly farmers, noisy environments —
    // all benefit from slightly slower speech for better comprehension.
    await _tts.setSpeechRate(0.45);

    // Volume: 1.0 = max (farmers are outdoors in noisy environments)
    await _tts.setVolume(1.0);

    // Pitch: 1.0 = normal. No change — unnatural pitch reduces trust.
    await _tts.setPitch(1.0);

    // Set language
    await _setLanguage(languageCode);

    // Callback handlers
    _tts.setStartHandler(() {
      _isSpeaking = true;
    });

    _tts.setCompletionHandler(() {
      _isSpeaking = false;
    });

    _tts.setErrorHandler((message) {
      _isSpeaking = false;
    });
  }

  /// Set TTS language (tries primary locale, falls back if unavailable)
  Future<void> _setLanguage(String langCode) async {
    final locale = _ttsLocales[langCode] ?? 'en-IN';

    // Try to check if language is available
    final available = await _tts.isLanguageAvailable(locale);
    if (available == true) {
      await _tts.setLanguage(locale);
    } else {
      // Try fallback
      final fallback = _fallbackLocales[langCode] ?? 'en-IN';
      await _tts.setLanguage(fallback);
    }
  }

  /// Speak a text string
  /// [text] — what to say
  /// [languageCode] — which language ('en', 'hi', 'or')
  Future<void> speak(String text, {String? languageCode}) async {
    // Stop current speech first (prevents overlap)
    await stop();

    // Update language if specified
    if (languageCode != null && languageCode != _currentLanguageCode) {
      _currentLanguageCode = languageCode;
      await _setLanguage(languageCode);
    }

    // Speak
    await _tts.speak(text);
  }

  /// Speak a complete diagnosis summary
  ///
  /// WHY a dedicated method instead of just speak()?
  /// The diagnosis readout has a specific structure:
  /// 1. Disease name (pause)
  /// 2. Severity (pause)
  /// 3. What to do (most important part — spoken slowly)
  /// Building this structure here keeps the UI code clean.
  Future<void> speakDiagnosis({
    required String diseaseName,
    required String severity,
    required String treatment,
    required String languageCode,
  }) async {
    await stop();
    await _setLanguage(languageCode);

    // Build the full diagnosis text
    // WHY commas and periods for natural pausing?
    // TTS engines interpret punctuation as pause cues.
    // A well-structured TTS text reads naturally, not like a robot list.
    final Map<String, String> introTexts = {
      'en': 'Your crop has $diseaseName. Severity: $severity. Treatment: $treatment',
      'hi': 'आपकी फसल में $diseaseName है। गंभीरता: $severity। इलाज: $treatment',
      'or': 'ଆପଣଙ୍କ ଫସଲରେ $diseaseName ଅଛି। ଗୁରୁତ୍ୱ: $severity। ଚିକିତ୍ସା: $treatment',
    };

    final text = introTexts[languageCode] ?? introTexts['en']!;
    await _tts.speak(text);
  }

  /// Stop ongoing speech
  Future<void> stop() async {
    if (_isSpeaking) {
      await _tts.stop();
      _isSpeaking = false;
    }
  }

  /// Update language (called when user changes language in settings)
  Future<void> updateLanguage(String languageCode) async {
    await stop();
    _currentLanguageCode = languageCode;
    await _setLanguage(languageCode);
  }

  void dispose() {
    _tts.stop();
  }
}
