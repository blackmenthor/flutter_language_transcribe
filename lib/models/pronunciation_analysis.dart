class PronunciationAnalysis {
  final int overallScore;
  final double fluencyScore;
  final double accuracyScore;
  final double grammarScore;
  final List<String> strengths;
  final List<String> improvements;
  final List<String> recommendations;

  PronunciationAnalysis({
    required this.overallScore,
    required this.fluencyScore,
    required this.accuracyScore,
    required this.grammarScore,
    required this.strengths,
    required this.improvements,
    required this.recommendations,
  });

  Map<String, dynamic> toJson() {
    return {
      'overallScore': overallScore,
      'fluencyScore': fluencyScore,
      'accuracyScore': accuracyScore,
      'grammarScore': grammarScore,
      'strengths': strengths,
      'improvements': improvements,
      'recommendations': recommendations,
    };
  }

  static PronunciationAnalysis fromJson(Map<String, dynamic> json) {
    return PronunciationAnalysis(
      overallScore: json['overallScore'],
      fluencyScore: json['fluencyScore'],
      accuracyScore: json['accuracyScore'],
      grammarScore: json['grammarScore'],
      strengths: List<String>.from(json['strengths']),
      improvements: List<String>.from(json['improvements']),
      recommendations: List<String>.from(json['recommendations']),
    );
  }

  String get scoreDescription {
    if (overallScore >= 90) return 'Excellent';
    if (overallScore >= 80) return 'Very Good';
    if (overallScore >= 70) return 'Good';
    if (overallScore >= 60) return 'Fair';
    return 'Needs Improvement';
  }
}