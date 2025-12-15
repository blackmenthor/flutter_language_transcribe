import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/conversation.dart';
import '../models/pronunciation_analysis.dart';

class AIService {
  static const String _baseUrl = 'https://us-central1-aiplatform.googleapis.com';
  String? _projectId;
  String? _accessToken;

  void configure({required String projectId, required String accessToken}) {
    _projectId = projectId;
    _accessToken = accessToken;
  }

  Future<String?> generateResponse({
    required String userMessage,
    required String languageCode,
    required List<ConversationMessage> conversationHistory,
  }) async {
    if (_projectId == null || _accessToken == null) {
      throw Exception('AI Service not configured');
    }

    try {
      final url = '$_baseUrl/v1/projects/$_projectId/locations/us-central1/publishers/google/models/gemini-pro:generateContent';
      
      final conversationContext = _buildConversationContext(
        conversationHistory,
        languageCode,
      );

      final prompt = _buildConversationPrompt(
        userMessage,
        languageCode,
        conversationContext,
      );

      final response = await http.post(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer $_accessToken',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'contents': [
            {
              'parts': [
                {'text': prompt}
              ]
            }
          ],
          'generationConfig': {
            'temperature': 0.7,
            'maxOutputTokens': 200,
          }
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['candidates']?[0]?['content']?['parts']?[0]?['text'];
      } else {
        print('Error generating response: ${response.statusCode} ${response.body}');
        return null;
      }
    } catch (e) {
      print('Error in AI service: $e');
      return null;
    }
  }

  Future<PronunciationAnalysis?> analyzePronunciation({
    required List<ConversationMessage> userMessages,
    required String languageCode,
  }) async {
    if (_projectId == null || _accessToken == null) {
      throw Exception('AI Service not configured');
    }

    try {
      final url = '$_baseUrl/v1/projects/$_projectId/locations/us-central1/publishers/google/models/gemini-pro:generateContent';
      
      final userTexts = userMessages
          .where((msg) => msg.isUser)
          .map((msg) => msg.text)
          .join(' ');

      final analysisPrompt = _buildAnalysisPrompt(userTexts, languageCode);

      final response = await http.post(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer $_accessToken',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'contents': [
            {
              'parts': [
                {'text': analysisPrompt}
              ]
            }
          ],
          'generationConfig': {
            'temperature': 0.3,
            'maxOutputTokens': 500,
          }
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final analysisText = data['candidates']?[0]?['content']?['parts']?[0]?['text'];
        return _parseAnalysisResponse(analysisText);
      } else {
        print('Error analyzing pronunciation: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      print('Error in pronunciation analysis: $e');
      return null;
    }
  }

  String _buildConversationContext(
    List<ConversationMessage> history,
    String languageCode,
  ) {
    if (history.isEmpty) return '';
    
    final recentMessages = history.take(6).map((msg) {
      final speaker = msg.isUser ? 'User' : 'AI';
      return '$speaker: ${msg.text}';
    }).join('\n');

    return 'Previous conversation:\n$recentMessages\n\n';
  }

  String _buildConversationPrompt(
    String userMessage,
    String languageCode,
    String context,
  ) {
    final languageName = _getLanguageName(languageCode);
    
    return '''You are a friendly $languageName conversation partner helping someone practice the language. 

$context

User just said: "$userMessage"

Please respond naturally in $languageName as if you're having a real conversation. Keep your response:
- Natural and conversational
- Appropriate for language learning
- 1-2 sentences maximum
- Encouraging and supportive

Respond only in $languageName:''';
  }

  String _buildAnalysisPrompt(String userTexts, String languageCode) {
    final languageName = _getLanguageName(languageCode);
    
    return '''Analyze this $languageName conversation text from a language learner:
"$userTexts"

Provide analysis in this exact JSON format:
{
  "overallScore": [0-100],
  "fluencyScore": [0.0-10.0],
  "accuracyScore": [0.0-10.0], 
  "grammarScore": [0.0-10.0],
  "strengths": ["strength1", "strength2"],
  "improvements": ["improvement1", "improvement2"],
  "recommendations": ["recommendation1", "recommendation2"]
}

Focus on:
- Grammar correctness
- Vocabulary usage
- Natural flow
- Common mistakes
- Specific actionable advice

Respond only with the JSON:''';
  }

  PronunciationAnalysis? _parseAnalysisResponse(String? response) {
    if (response == null) return null;
    
    try {
      // Extract JSON from response
      final jsonStart = response.indexOf('{');
      final jsonEnd = response.lastIndexOf('}') + 1;
      
      if (jsonStart >= 0 && jsonEnd > jsonStart) {
        final jsonStr = response.substring(jsonStart, jsonEnd);
        final data = jsonDecode(jsonStr);
        return PronunciationAnalysis.fromJson(data);
      }
    } catch (e) {
      print('Error parsing analysis response: $e');
    }
    
    return null;
  }

  String _getLanguageName(String languageCode) {
    switch (languageCode) {
      case 'en':
        return 'English';
      case 'nl':
        return 'Dutch';
      case 'es':
        return 'Spanish';
      case 'fr':
        return 'French';
      case 'id':
        return 'Indonesian';
      default:
        return 'English';
    }
  }
}