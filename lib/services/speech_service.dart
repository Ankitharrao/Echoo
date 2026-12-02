import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Anything that can say a sentence out loud. Pages depend on this instead of
/// [SpeechService] directly so tests can pass in a fake.
abstract class Speaker {
  Future<void> speak(String text);
}

class SpeechLanguage {
  const SpeechLanguage(this.code, this.name);

  final String code;
  final String name;
}

const supportedLanguages = [
  SpeechLanguage('en-IN', 'English (India)'),
  SpeechLanguage('en-US', 'English (US)'),
  SpeechLanguage('en-GB', 'English (UK)'),
  SpeechLanguage('hi-IN', 'Hindi'),
  SpeechLanguage('kn-IN', 'Kannada'),
];

class SpeechSettings {
  const SpeechSettings({
    this.language = 'en-IN',
    this.rate = 0.5,
    this.pitch = 1.0,
  });

  static const defaults = SpeechSettings();

  final String language;
  final double rate;
  final double pitch;

  SpeechSettings copyWith({String? language, double? rate, double? pitch}) {
    return SpeechSettings(
      language: language ?? this.language,
      rate: rate ?? this.rate,
      pitch: pitch ?? this.pitch,
    );
  }
}

/// The app's single text-to-speech engine.
///
/// Settings are loaded and applied once, not on every tap. Each call to
/// [speak] stops whatever is still being said and gives a short vibration so
/// the child knows the tap worked.
class SpeechService implements Speaker {
  SpeechService._();

  static final SpeechService instance = SpeechService._();

  static const _languageKey = 'speech_language';
  static const _rateKey = 'speech_rate';
  static const _pitchKey = 'speech_pitch';

  final FlutterTts _tts = FlutterTts();
  SpeechSettings _settings = SpeechSettings.defaults;
  Future<void>? _ready;

  SpeechSettings get settings => _settings;

  /// Loads saved settings and applies them. Safe to call more than once.
  Future<void> init() => _ready ??= _loadAndApply();

  Future<void> _loadAndApply() async {
    final prefs = await SharedPreferences.getInstance();
    final savedLanguage = prefs.getString(_languageKey);
    _settings = SpeechSettings(
      language: supportedLanguages.any((l) => l.code == savedLanguage)
          ? savedLanguage!
          : SpeechSettings.defaults.language,
      rate: prefs.getDouble(_rateKey) ?? SpeechSettings.defaults.rate,
      pitch: prefs.getDouble(_pitchKey) ?? SpeechSettings.defaults.pitch,
    );
    await _apply();
  }

  Future<void> _apply() async {
    await _tts.setLanguage(_settings.language);
    await _tts.setSpeechRate(_settings.rate);
    await _tts.setPitch(_settings.pitch);
  }

  Future<void> updateSettings(SpeechSettings settings) async {
    await init();
    _settings = settings;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_languageKey, settings.language);
    await prefs.setDouble(_rateKey, settings.rate);
    await prefs.setDouble(_pitchKey, settings.pitch);
    await _apply();
  }

  /// Whether the device has a voice installed for [code]. Returns `true` if
  /// the platform can't tell us.
  Future<bool> isLanguageAvailable(String code) async {
    try {
      final result = await _tts.isLanguageAvailable(code);
      return result != false;
    } catch (_) {
      return true;
    }
  }

  @override
  Future<void> speak(String text) async {
    HapticFeedback.mediumImpact();
    await init();
    await _tts.stop();
    await _tts.speak(text);
  }
}
