# 📱 Language Practice App

An AI-powered mobile application that helps users practice languages through natural conversations with real-time pronunciation feedback and grammar analysis.

## 🎯 Overview

**Tech Stack:**
- **Frontend:** Flutter (Android/iOS)
- **AI Services:**
    - Firebase Vertex AI SDK (Gemini for conversations & analysis)
    - Google Cloud Speech-to-Text API (REST)
    - Google Cloud Text-to-Speech API (REST)
- **State Management:** Provider
- **Storage:** Hive + SharedPreferences

**Supported Languages:**
- 🇳🇱 Dutch
- 🇬🇧 English
- 🇪🇸 Spanish
- 🇫🇷 French
- 🇮🇩 Indonesian

## 🏗️ Architecture

```
┌─────────────────────────────────────┐
│         Flutter App                 │
│  ┌──────────────────────────────┐  │
│  │   UI Layer                   │  │
│  └──────────────────────────────┘  │
│  ┌──────────────────────────────┐  │
│  │   Firebase Vertex AI SDK     │  │
│  │   (Gemini conversations)     │  │
│  └──────────────────────────────┘  │
│  ┌──────────────────────────────┐  │
│  │   Speech REST API Service    │  │
│  │   (STT + TTS via REST)       │  │
│  └──────────────────────────────┘  │
│  ┌──────────────────────────────┐  │
│  │   Audio Service              │  │
│  └──────────────────────────────┘  │
└─────────────────────────────────────┘
         ↓↑                    ↓↑
┌──────────────────┐  ┌──────────────────┐
│  Firebase        │  │  Google Cloud    │
│  Vertex AI       │  │  REST APIs       │
│  (Gemini)        │  │  - Speech-to-Text│
│                  │  │  - Text-to-Speech│
└──────────────────┘  └──────────────────┘
```

## 🚀 Features

### Core Functionality
1. **Language Selection** - Choose from 5 supported languages
2. **Voice Conversation** - Natural AI-powered conversations with speech recognition
3. **Real-time Feedback** - Pronunciation scoring for each response
4. **Session Analysis** - Comprehensive feedback on grammar, pronunciation, and vocabulary
5. **Progress Tracking** - Detailed scores and personalized recommendations

### User Flow
1. User selects target language
2. AI greets user with voice audio
3. User responds via microphone
4. AI transcribes, scores pronunciation, generates contextual response
5. Conversation continues naturally
6. User ends session when ready
7. AI provides detailed analysis and recommendations

## 📋 Setup Instructions

### Prerequisites
- Flutter SDK (3.0+)
- Google Cloud Platform account with credits
- Firebase project
- Android Studio / Xcode (for mobile development)

### Step 1: Clone & Install Dependencies

```bash
flutter create lingua_practice
cd lingua_practice
```

Update `pubspec.yaml`:

```yaml
name: lingua_practice
description: AI-powered language practice app

dependencies:
  flutter:
    sdk: flutter
  
  # Firebase
  firebase_core: ^2.24.2
  firebase_vertexai: ^0.2.2
  
  # HTTP & API
  http: ^1.2.0
  dio: ^5.4.0
  
  # Audio
  record: ^5.0.4
  audioplayers: ^5.2.1
  just_audio: ^0.9.36
  permission_handler: ^11.1.0
  path_provider: ^2.1.1
  
  # State Management
  provider: ^6.1.1
  
  # Storage
  shared_preferences: ^2.2.2
  hive: ^2.2.3
  hive_flutter: ^1.1.0
  
  # UI/UX
  flutter_animate: ^4.5.0
  shimmer: ^3.0.0
  lottie: ^3.0.0
  
  # Utilities
  flutter_dotenv: ^5.1.0
  intl: ^0.19.0

dev_dependencies:
  flutter_test:
    sdk: flutter
  hive_generator: ^2.0.1
  build_runner: ^2.4.7
  flutter_lints: ^3.0.0

flutter:
  uses-material-design: true
  assets:
    - .env
    - assets/animations/
```

Install dependencies:

```bash
flutter pub get
```

### Step 2: Firebase Setup

1. **Install FlutterFire CLI:**
```bash
dart pub global activate flutterfire_cli
```

2. **Login to Firebase:**
```bash
firebase login
```

3. **Create Firebase Project:**
    - Go to [console.firebase.google.com](https://console.firebase.google.com)
    - Create new project or use existing one

4. **Configure Flutter App:**
```bash
flutterfire configure
```

This creates `firebase_options.dart` automatically.

5. **Enable Vertex AI in Firebase:**
    - Go to Firebase Console → Build → Vertex AI
    - Click "Get Started"

### Step 3: Google Cloud Setup

1. **Go to [Google Cloud Console](https://console.cloud.google.com)**
2. **Select your Firebase project**
3. **Enable APIs:**
    - Cloud Speech-to-Text API
    - Cloud Text-to-Speech API
    - Vertex AI API (should already be enabled)

### Step 4: Create API Key

1. Go to **APIs & Services → Credentials**
2. Click **Create Credentials → API Key**
3. **Restrict the API key:**
    - Application restrictions: Add your Android/iOS bundle IDs
    - API restrictions: Select only:
        - Cloud Speech-to-Text API
        - Cloud Text-to-Speech API
4. Copy the API key

### Step 5: Environment Configuration

Create `.env` file in project root:

```env
SPEECH_API_KEY=your-api-key-here
```

**Important:** Add `.env` to `.gitignore`:

```gitignore
# Environment variables
.env
```

Create `lib/config/env.dart`:

```dart
class Environment {
  static const String speechApiKey = String.fromEnvironment(
    'SPEECH_API_KEY',
    defaultValue: '', // Leave empty for production
  );
}
```

## 📁 Project Structure

```
lingua_practice/
├── lib/
│   ├── main.dart
│   ├── config/
│   │   └── env.dart
│   ├── models/
│   │   ├── language.dart
│   │   ├── message.dart
│   │   ├── transcription_result.dart
│   │   └── session_feedback.dart
│   ├── screens/
│   │   ├── language_selection_screen.dart
│   │   ├── practice_screen.dart
│   │   └── feedback_screen.dart
│   ├── services/
│   │   ├── vertex_ai_service.dart      # Firebase Vertex AI
│   │   ├── speech_service.dart         # REST API for STT/TTS
│   │   ├── audio_service.dart          # Audio recording/playback
│   │   └── storage_service.dart        # Local data persistence
│   ├── widgets/
│   │   ├── message_bubble.dart
│   │   ├── recording_button.dart
│   │   └── score_card.dart
│   └── utils/
│       ├── audio_converter.dart
│       └── error_handler.dart
├── .env
├── .gitignore
└── pubspec.yaml
```

## 🔑 Key Services Implementation

### 1. Vertex AI Service (Conversations & Analysis)

**File:** `lib/services/vertex_ai_service.dart`

```dart
import 'package:firebase_vertexai/firebase_vertexai.dart';
import 'dart:convert';
import '../models/session_feedback.dart';

class VertexAIService {
  late final GenerativeModel _model;
  
  VertexAIService() {
    _model = FirebaseVertexAI.instance.generativeModel(
      model: 'gemini-1.5-flash',
      generationConfig: GenerationConfig(
        temperature: 0.7,
        maxOutputTokens: 200,
      ),
    );
  }
  
  // Generate greeting, responses, and feedback
  // See full implementation in codebase
}
```

### 2. Speech Service (STT & TTS via REST)

**File:** `lib/services/speech_service.dart`

```dart
import 'package:dio/dio.dart';
import 'dart:convert';
import '../config/env.dart';

class SpeechService {
  final Dio _dio = Dio();
  final String _apiKey = Environment.speechApiKey;
  
  Future<TranscriptionResult> transcribeAudio({
    required String audioBase64,
    required String languageCode,
  }) async {
    // Speech-to-Text implementation
  }
  
  Future<String> synthesizeSpeech({
    required String text,
    required String languageCode,
  }) async {
    // Text-to-Speech implementation
  }
}
```

### 3. Audio Service (Recording & Playback)

**File:** `lib/services/audio_service.dart`

```dart
import 'package:record/record.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:permission_handler/permission_handler.dart';

class AudioService {
  final AudioRecorder _recorder = AudioRecorder();
  final AudioPlayer _player = AudioPlayer();
  
  Future<bool> checkPermissions() async {
    final status = await Permission.microphone.request();
    return status.isGranted;
  }
  
  Future<void> startRecording() async {
    // Recording implementation with WAV format
  }
  
  Future<String?> stopRecording() async {
    // Stop and return file path
  }
  
  Future<void> playBase64Audio(String audioBase64) async {
    // Decode and play audio
  }
}
```

## 🎨 Screen Flows

### 1. Language Selection Screen
- Grid of supported languages
- Flag, native name, and English name
- Tap to start practice session

### 2. Practice Screen
- AI greeting auto-plays
- Microphone button for user response
- Real-time transcription display
- Pronunciation score shown
- AI response with playback option
- Conversation counter
- End session button (min 2 exchanges)

### 3. Feedback Screen
- Overall score (0-100)
- Detailed breakdown:
    - Pronunciation score
    - Grammar score
    - Vocabulary score
- Strengths and areas to improve
- Grammar mistakes with corrections
- Pronunciation tips
- Vocabulary suggestions
- Encouraging summary
- "Practice Again" button

## 🧪 Testing

### Manual Testing Checklist

- [ ] Test all 5 language selections
- [ ] Test microphone permission flow (grant/deny)
- [ ] Test recording (short/long audio)
- [ ] Test background noise handling
- [ ] Test different accents
- [ ] Test network failures (airplane mode)
- [ ] Test minimum exchange requirement (2+)
- [ ] Test feedback generation accuracy
- [ ] Test on Android device
- [ ] Test on iOS device

### Performance Testing

- [ ] Response time < 3 seconds
- [ ] Audio quality acceptable
- [ ] No memory leaks during long sessions
- [ ] Handles poor network gracefully

## 🚀 Build & Deploy

### Android Build

```bash
# Debug APK
flutter build apk --debug

# Release APK with API key
flutter build apk --release --dart-define=SPEECH_API_KEY=your-actual-key

# Release App Bundle (for Play Store)
flutter build appbundle --release --dart-define=SPEECH_API_KEY=your-actual-key
```

### iOS Build

```bash
# Debug
flutter build ios --debug

# Release
flutter build ios --release --dart-define=SPEECH_API_KEY=your-actual-key
```

### Security Best Practices

1. **API Key Protection:**
    - Use application restrictions (bundle ID)
    - Use API restrictions (only STT/TTS)
    - Monitor usage in GCP Console
    - Set daily quotas

2. **Never commit:**
    - `.env` file
    - API keys in code
    - Service account JSON files

## 💰 Cost Estimation

**Per practice session (5-10 exchanges):**

| Service | Usage | Cost |
|---------|-------|------|
| Speech-to-Text | 5 requests × 30s | ~$0.08 |
| Text-to-Speech | 10 requests × 50 chars | ~$0.16 |
| Vertex AI Gemini Flash | 15 requests | ~$0.01 |
| **Total per session** | | **~$0.25** |

**With $300 GCP credits:** ~1,200 practice sessions

### Cost Optimization Tips

1. Use Gemini 1.5 Flash instead of Pro (10x cheaper)
2. Implement caching for common TTS phrases
3. Optimize audio quality (16kHz for STT)
4. Set usage quotas in GCP
5. Monitor API usage daily

## 🔧 Troubleshooting

### Common Issues

**1. Microphone Permission Denied**
- Check `AndroidManifest.xml` and `Info.plist` permissions
- Request permissions at runtime

**2. Firebase Not Initialized**
- Ensure `Firebase.initializeApp()` is called in `main()`
- Check `firebase_options.dart` exists

**3. API Key Errors**
- Verify API key restrictions in GCP Console
- Check `.env` file is loaded correctly
- Ensure API key is passed via `--dart-define`

**4. Speech-to-Text Returns Empty**
- Check audio format (WAV, 16kHz, LINEAR16)
- Verify language code is correct
- Check audio file size (< 10MB recommended)

**5. Network Errors**
- Check internet connection
- Verify GCP APIs are enabled
- Check API quotas not exceeded

## 📚 Additional Resources

- [Flutter Documentation](https://docs.flutter.dev/)
- [Firebase Vertex AI Documentation](https://firebase.google.com/docs/vertex-ai)
- [Google Cloud Speech-to-Text](https://cloud.google.com/speech-to-text/docs)
- [Google Cloud Text-to-Speech](https://cloud.google.com/text-to-speech/docs)

## 🎯 Future Enhancements

1. **Topic Selection** - Travel, Business, Casual conversations
2. **Difficulty Levels** - Beginner, Intermediate, Advanced
3. **Scenario Practice** - Restaurant, Airport, Meeting
4. **Progress Tracking** - Historical scores and trends
5. **Leaderboard** - Compete with other learners
6. **Offline Mode** - Pre-downloaded content for practice
7. **Custom Vocabulary** - Import personal word lists
8. **Daily Goals** - Streak tracking and notifications
9. **Multi-language Support** - UI translated to user's language
10. **Social Features** - Share progress with friends

## 📝 Development Timeline

### Week 1: Setup & Core Services
- ✅ Day 1: Project setup, Firebase configuration
- ✅ Day 2-3: Core services (Vertex AI, Speech, Audio)
- ✅ Day 4: Models and utilities

### Week 2: UI Implementation
- ✅ Day 5: Language selection screen
- ✅ Day 6-7: Practice screen with recording
- ✅ Day 8: Feedback screen

### Week 3: Testing & Polish
- ✅ Day 9-10: Manual testing all flows
- ✅ Day 11: Performance optimization
- ✅ Day 12: Bug fixes and UI polish

### Week 4: Deployment
- ✅ Day 13: Android build and testing
- ✅ Day 14: iOS build and testing
- ✅ Day 15: Final deployment

## 👨‍💻 Contributing

This is a personal project for language learning practice. Feel free to fork and customize for your own needs!

## 📄 License

MIT License - Feel free to use this project for learning and personal use.

## 🙏 Acknowledgments

- Firebase Vertex AI for powering conversations
- Google Cloud Speech APIs for transcription and synthesis
- Flutter community for excellent packages

---

**Built with ❤️ using Flutter, Firebase, and Google Cloud AI**

For questions or issues, please refer to the documentation or create an issue in the repository.