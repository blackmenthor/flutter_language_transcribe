import 'dart:async';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:permission_handler/permission_handler.dart';

class SpeechService {
  final SpeechToText _speechToText = SpeechToText();
  bool _isListening = false;
  String _lastWords = '';

  bool get isListening => _isListening;
  String get lastWords => _lastWords;

  Future<bool> initialize() async {
    try {
      // Request microphone permission
      final permissionStatus = await Permission.microphone.request();
      if (permissionStatus != PermissionStatus.granted) {
        return false;
      }

      // Initialize speech to text
      final available = await _speechToText.initialize(
        onStatus: (status) {
          _isListening = status == 'listening';
        },
        onError: (error) {
          print('Speech recognition error: $error');
          _isListening = false;
        },
      );

      return available;
    } catch (e) {
      print('Error initializing speech service: $e');
      return false;
    }
  }

  Future<void> startListening({
    required String languageCode,
    required Function(String) onResult,
    int? timeoutSeconds,
  }) async {
    if (!_speechToText.isAvailable) return;

    try {
      await _speechToText.listen(
        onResult: (result) {
          _lastWords = result.recognizedWords;
          onResult(_lastWords);
        },
        listenFor: Duration(seconds: timeoutSeconds ?? 30),
        pauseFor: const Duration(seconds: 3),
        localeId: _getLocaleId(languageCode),
      );
    } catch (e) {
      print('Error starting speech recognition: $e');
    }
  }

  Future<void> stopListening() async {
    if (_speechToText.isListening) {
      await _speechToText.stop();
    }
    _isListening = false;
  }

  String _getLocaleId(String languageCode) {
    switch (languageCode) {
      case 'en':
        return 'en_US';
      case 'nl':
        return 'nl_NL';
      case 'es':
        return 'es_ES';
      case 'fr':
        return 'fr_FR';
      case 'id':
        return 'id_ID';
      default:
        return 'en_US';
    }
  }

  List<String> getAvailableLanguages() {
    return ['en_US', 'nl_NL', 'es_ES', 'fr_FR', 'id_ID'];
  }

  void dispose() {
    _speechToText.stop();
  }
}