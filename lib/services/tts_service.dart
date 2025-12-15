import 'package:flutter_tts/flutter_tts.dart';

class TTSService {
  final FlutterTts _flutterTts = FlutterTts();
  bool _isInitialized = false;

  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      await _flutterTts.setSharedInstance(true);
      await _flutterTts.setIosAudioCategory(
        IosTextToSpeechAudioCategory.playback,
        [
          IosTextToSpeechAudioCategoryOptions.allowBluetooth,
          IosTextToSpeechAudioCategoryOptions.allowBluetoothA2DP,
          IosTextToSpeechAudioCategoryOptions.mixWithOthers,
        ],
      );

      // Set default speaking rate and volume
      await _flutterTts.setSpeechRate(0.5);
      await _flutterTts.setVolume(1.0);
      await _flutterTts.setPitch(1.0);

      _isInitialized = true;
    } catch (e) {
      print('Error initializing TTS: $e');
    }
  }

  Future<void> speak({
    required String text,
    required String languageCode,
  }) async {
    if (!_isInitialized) {
      await initialize();
    }

    try {
      await _flutterTts.setLanguage(_getLanguageLocale(languageCode));
      await _flutterTts.speak(text);
    } catch (e) {
      print('Error speaking text: $e');
    }
  }

  Future<void> stop() async {
    try {
      await _flutterTts.stop();
    } catch (e) {
      print('Error stopping TTS: $e');
    }
  }

  Future<bool> isLanguageAvailable(String languageCode) async {
    try {
      final languages = await _flutterTts.getLanguages;
      final locale = _getLanguageLocale(languageCode);
      return languages.contains(locale);
    } catch (e) {
      print('Error checking language availability: $e');
      return false;
    }
  }

  Future<List<dynamic>> getAvailableLanguages() async {
    try {
      return await _flutterTts.getLanguages;
    } catch (e) {
      print('Error getting available languages: $e');
      return [];
    }
  }

  Future<void> setSpeechRate(double rate) async {
    try {
      await _flutterTts.setSpeechRate(rate);
    } catch (e) {
      print('Error setting speech rate: $e');
    }
  }

  Future<void> setPitch(double pitch) async {
    try {
      await _flutterTts.setPitch(pitch);
    } catch (e) {
      print('Error setting pitch: $e');
    }
  }

  String _getLanguageLocale(String languageCode) {
    switch (languageCode) {
      case 'en':
        return 'en-US';
      case 'nl':
        return 'nl-NL';
      case 'es':
        return 'es-ES';
      case 'fr':
        return 'fr-FR';
      case 'id':
        return 'id-ID';
      default:
        return 'en-US';
    }
  }

  void dispose() {
    _flutterTts.stop();
  }
}