import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/language.dart';
import '../models/conversation.dart';
import '../services/speech_service.dart';
import '../services/ai_service.dart';
import '../services/tts_service.dart';
import '../widgets/voice_recorder.dart';
import '../widgets/conversation_bubble.dart';
import 'results_screen.dart';

class ConversationScreen extends StatefulWidget {
  final Language language;

  const ConversationScreen({
    super.key,
    required this.language,
  });

  @override
  State<ConversationScreen> createState() => _ConversationScreenState();
}

class _ConversationScreenState extends State<ConversationScreen> {
  late ConversationSession _session;
  final SpeechService _speechService = SpeechService();
  final AIService _aiService = AIService();
  final TTSService _ttsService = TTSService();
  
  bool _isInitialized = false;
  bool _isProcessing = false;
  
  @override
  void initState() {
    super.initState();
    _initializeSession();
    _initializeServices();
  }

  void _initializeSession() {
    _session = ConversationSession(
      id: const Uuid().v4(),
      languageCode: widget.language.code,
      messages: [],
      startTime: DateTime.now(),
    );
    
    // Add initial AI greeting
    _addAIMessage(_getInitialGreeting());
  }

  Future<void> _initializeServices() async {
    try {
      final speechInitialized = await _speechService.initialize();
      await _ttsService.initialize();
      
      // TODO: Configure AI service with your Google Cloud credentials
      // _aiService.configure(
      //   projectId: 'your-project-id',
      //   accessToken: 'your-access-token',
      // );
      
      setState(() {
        _isInitialized = speechInitialized;
      });

      if (_isInitialized) {
        // Speak the initial greeting
        await _ttsService.speak(
          text: _getInitialGreeting(),
          languageCode: widget.language.code,
        );
      }
    } catch (e) {
      print('Error initializing services: $e');
    }
  }

  String _getInitialGreeting() {
    switch (widget.language.code) {
      case 'en':
        return 'Hello! I\'m excited to practice English with you. How are you today?';
      case 'nl':
        return 'Hallo! Ik ben blij om Nederlands met je te oefenen. Hoe gaat het vandaag?';
      case 'es':
        return '¡Hola! Estoy emocionado de practicar español contigo. ¿Cómo estás hoy?';
      case 'fr':
        return 'Bonjour! Je suis ravi de pratiquer le français avec vous. Comment allez-vous aujourd\'hui?';
      case 'id':
        return 'Halo! Saya senang bisa berlatih bahasa Indonesia dengan Anda. Apa kabar hari ini?';
      default:
        return 'Hello! Let\'s practice together!';
    }
  }

  void _addUserMessage(String text) {
    final message = ConversationMessage(
      id: const Uuid().v4(),
      text: text,
      isUser: true,
      timestamp: DateTime.now(),
    );
    
    setState(() {
      _session.addMessage(message);
    });
  }

  void _addAIMessage(String text) {
    final message = ConversationMessage(
      id: const Uuid().v4(),
      text: text,
      isUser: false,
      timestamp: DateTime.now(),
    );
    
    setState(() {
      _session.addMessage(message);
    });
  }

  Future<void> _handleUserSpeech(String recognizedText) async {
    if (recognizedText.trim().isEmpty) return;

    _addUserMessage(recognizedText);
    
    setState(() {
      _isProcessing = true;
    });

    try {
      // Generate AI response
      final aiResponse = await _aiService.generateResponse(
        userMessage: recognizedText,
        languageCode: widget.language.code,
        conversationHistory: _session.messages,
      );

      if (aiResponse != null && aiResponse.isNotEmpty) {
        _addAIMessage(aiResponse);
        
        // Speak AI response
        await _ttsService.speak(
          text: aiResponse,
          languageCode: widget.language.code,
        );
      } else {
        // Fallback response
        final fallback = _getFallbackResponse();
        _addAIMessage(fallback);
        await _ttsService.speak(
          text: fallback,
          languageCode: widget.language.code,
        );
      }
    } catch (e) {
      print('Error processing user speech: $e');
      final errorResponse = _getErrorResponse();
      _addAIMessage(errorResponse);
      await _ttsService.speak(
        text: errorResponse,
        languageCode: widget.language.code,
      );
    } finally {
      setState(() {
        _isProcessing = false;
      });
    }
  }

  String _getFallbackResponse() {
    switch (widget.language.code) {
      case 'en':
        return 'That\'s interesting! Can you tell me more about that?';
      case 'nl':
        return 'Dat is interessant! Kun je me daar meer over vertellen?';
      case 'es':
        return '¡Eso es interesante! ¿Puedes contarme más sobre eso?';
      case 'fr':
        return 'C\'est intéressant! Pouvez-vous m\'en dire plus?';
      case 'id':
        return 'Itu menarik! Bisakah Anda ceritakan lebih banyak tentang itu?';
      default:
        return 'That\'s interesting!';
    }
  }

  String _getErrorResponse() {
    switch (widget.language.code) {
      case 'en':
        return 'Sorry, I didn\'t catch that. Could you try again?';
      case 'nl':
        return 'Sorry, ik verstond dat niet. Kun je het nog een keer proberen?';
      case 'es':
        return 'Lo siento, no entendí eso. ¿Podrías intentarlo de nuevo?';
      case 'fr':
        return 'Désolé, je n\'ai pas compris. Pourriez-vous essayer encore?';
      case 'id':
        return 'Maaf, saya tidak menangkap itu. Bisakah Anda coba lagi?';
      default:
        return 'Sorry, could you try again?';
    }
  }

  Future<void> _endConversation() async {
    _session.endSession();
    
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => ResultsScreen(
          session: _session,
          language: widget.language,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _speechService.dispose();
    _ttsService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.language.flag} ${widget.language.name}'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.stop),
            onPressed: _endConversation,
            tooltip: 'End Conversation',
          ),
        ],
      ),
      body: Column(
        children: [
          if (!_isInitialized)
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: LinearProgressIndicator(),
            ),
          
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16.0),
              itemCount: _session.messages.length,
              itemBuilder: (context, index) {
                final message = _session.messages[index];
                return ConversationBubble(
                  message: message,
                  language: widget.language,
                );
              },
            ),
          ),

          if (_isProcessing)
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(width: 16),
                  Text('Processing...'),
                ],
              ),
            ),

          VoiceRecorder(
            isEnabled: _isInitialized && !_isProcessing,
            languageCode: widget.language.code,
            onSpeechResult: _handleUserSpeech,
            speechService: _speechService,
          ),
        ],
      ),
    );
  }
}