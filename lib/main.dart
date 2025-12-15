import 'package:flutter/material.dart';
import 'screens/language_selection_screen.dart';

void main() {
  runApp(const LanguageTranscribeApp());
}

class LanguageTranscribeApp extends StatelessWidget {
  const LanguageTranscribeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Language Transcribe',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          elevation: 0,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            elevation: 2,
            padding: const EdgeInsets.symmetric(vertical: 12),
          ),
        ),
      ),
      debugShowCheckedModeBanner: false,
      home: const LanguageSelectionScreen(),
    );
  }
}
