class Language {
  final String code;
  final String name;
  final String flag;
  final String samplePhrase;

  const Language({
    required this.code,
    required this.name,
    required this.flag,
    required this.samplePhrase,
  });

  static const List<Language> supportedLanguages = [
    Language(
      code: 'en',
      name: 'English',
      flag: '🇺🇸',
      samplePhrase: 'Hello, how are you?',
    ),
    Language(
      code: 'nl',
      name: 'Dutch',
      flag: '🇳🇱',
      samplePhrase: 'Hallo, hoe gaat het?',
    ),
    Language(
      code: 'es',
      name: 'Spanish',
      flag: '🇪🇸',
      samplePhrase: '¡Hola! ¿Cómo estás?',
    ),
    Language(
      code: 'fr',
      name: 'French',
      flag: '🇫🇷',
      samplePhrase: 'Bonjour, comment allez-vous?',
    ),
    Language(
      code: 'id',
      name: 'Indonesian',
      flag: '🇮🇩',
      samplePhrase: 'Halo, apa kabar?',
    ),
  ];
}