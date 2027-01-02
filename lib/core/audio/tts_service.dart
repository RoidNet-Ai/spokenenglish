import 'package:flutter_tts/flutter_tts.dart';

/// The model voice: the device's own English speech engine.
///
/// Nothing is downloaded and nothing is synthesised by us; if the device has no
/// English voice the app says so instead of failing silently.
class TtsService {
  TtsService._();
  static final TtsService instance = TtsService._();

  final FlutterTts _tts = FlutterTts();
  bool _ready = false;
  bool _speaking = false;

  bool get speaking => _speaking;

  Future<void> init() async {
    try {
      await _tts.setLanguage('en-US');
      await _tts.setSpeechRate(0.42);
      await _tts.setPitch(1.0);
      await _tts.setVolume(1.0);
      await _tts.awaitSpeakCompletion(true);
      _tts.setCompletionHandler(() => _speaking = false);
      _tts.setCancelHandler(() => _speaking = false);
      _tts.setErrorHandler((_) => _speaking = false);
      _ready = true;
    } catch (_) {
      _ready = false;
    }
  }

  bool get ready => _ready;

  Future<bool> speak(String text) async {
    if (!_ready) await init();
    if (!_ready) return false;
    try {
      await _tts.stop();
      _speaking = true;
      await _tts.speak(text);
      return true;
    } catch (_) {
      _speaking = false;
      return false;
    }
  }

  Future<void> stop() async {
    try {
      await _tts.stop();
    } catch (_) {
      // Stopping a silent engine is not an error worth showing.
    }
    _speaking = false;
  }
}
