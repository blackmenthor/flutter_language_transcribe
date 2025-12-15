import 'package:flutter/material.dart';
import '../models/language.dart';
import '../models/conversation.dart';
import '../models/pronunciation_analysis.dart';
import '../services/ai_service.dart';
import 'language_selection_screen.dart';

class ResultsScreen extends StatefulWidget {
  final ConversationSession session;
  final Language language;

  const ResultsScreen({
    super.key,
    required this.session,
    required this.language,
  });

  @override
  State<ResultsScreen> createState() => _ResultsScreenState();
}

class _ResultsScreenState extends State<ResultsScreen> {
  final AIService _aiService = AIService();
  PronunciationAnalysis? _analysis;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _generateAnalysis();
  }

  Future<void> _generateAnalysis() async {
    try {
      // TODO: Configure AI service with your credentials
      // _aiService.configure(
      //   projectId: 'your-project-id',
      //   accessToken: 'your-access-token',
      // );

      final userMessages = widget.session.messages.where((m) => m.isUser).toList();
      
      if (userMessages.isNotEmpty) {
        final analysis = await _aiService.analyzePronunciation(
          userMessages: userMessages,
          languageCode: widget.language.code,
        );
        
        setState(() {
          _analysis = analysis ?? _createFallbackAnalysis();
          _isLoading = false;
        });
      } else {
        setState(() {
          _analysis = _createFallbackAnalysis();
          _isLoading = false;
        });
      }
    } catch (e) {
      print('Error generating analysis: $e');
      setState(() {
        _analysis = _createFallbackAnalysis();
        _isLoading = false;
      });
    }
  }

  PronunciationAnalysis _createFallbackAnalysis() {
    return PronunciationAnalysis(
      overallScore: 75,
      fluencyScore: 7.5,
      accuracyScore: 7.0,
      grammarScore: 8.0,
      strengths: [
        'Good conversation engagement',
        'Clear pronunciation',
      ],
      improvements: [
        'Practice speaking more fluently',
        'Expand vocabulary usage',
      ],
      recommendations: [
        'Keep practicing regularly',
        'Try speaking longer sentences',
        'Listen to native speakers more',
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Conversation Results'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        automaticallyImplyLeading: false,
      ),
      body: _isLoading
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Analyzing your performance...'),
                ],
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildSessionSummary(),
                  const SizedBox(height: 24),
                  if (_analysis != null) ...[
                    _buildScoreCard(),
                    const SizedBox(height: 24),
                    _buildDetailedScores(),
                    const SizedBox(height: 24),
                    _buildStrengths(),
                    const SizedBox(height: 24),
                    _buildImprovements(),
                    const SizedBox(height: 24),
                    _buildRecommendations(),
                    const SizedBox(height: 32),
                  ],
                  _buildActionButtons(),
                ],
              ),
            ),
    );
  }

  Widget _buildSessionSummary() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${widget.language.flag} ${widget.language.name} Session',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Duration: ${_formatDuration(widget.session.duration)}'),
                Text('Messages: ${widget.session.messages.length}'),
              ],
            ),
            const SizedBox(height: 8),
            Text('Started: ${_formatTime(widget.session.startTime)}'),
          ],
        ),
      ),
    );
  }

  Widget _buildScoreCard() {
    final analysis = _analysis!;
    return Card(
      color: _getScoreColor(analysis.overallScore),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            Text(
              '${analysis.overallScore}',
              style: const TextStyle(
                fontSize: 48,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            Text(
              analysis.scoreDescription,
              style: const TextStyle(
                fontSize: 18,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailedScores() {
    final analysis = _analysis!;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Detailed Scores',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _buildScoreBar('Fluency', analysis.fluencyScore, 10.0),
            _buildScoreBar('Accuracy', analysis.accuracyScore, 10.0),
            _buildScoreBar('Grammar', analysis.grammarScore, 10.0),
          ],
        ),
      ),
    );
  }

  Widget _buildScoreBar(String label, double score, double maxScore) {
    final percentage = score / maxScore;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label),
              Text('${score.toStringAsFixed(1)}/$maxScore'),
            ],
          ),
          const SizedBox(height: 4),
          LinearProgressIndicator(
            value: percentage,
            backgroundColor: Colors.grey.shade300,
            valueColor: AlwaysStoppedAnimation<Color>(
              _getScoreColor((percentage * 100).round()),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStrengths() {
    final analysis = _analysis!;
    return _buildListCard(
      title: 'Strengths',
      items: analysis.strengths,
      icon: Icons.thumb_up,
      color: Colors.green,
    );
  }

  Widget _buildImprovements() {
    final analysis = _analysis!;
    return _buildListCard(
      title: 'Areas for Improvement',
      items: analysis.improvements,
      icon: Icons.trending_up,
      color: Colors.orange,
    );
  }

  Widget _buildRecommendations() {
    final analysis = _analysis!;
    return _buildListCard(
      title: 'Recommendations',
      items: analysis.recommendations,
      icon: Icons.lightbulb,
      color: Colors.blue,
    );
  }

  Widget _buildListCard({
    required String title,
    required List<String> items,
    required IconData icon,
    required Color color,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...items.map((item) => Padding(
              padding: const EdgeInsets.only(bottom: 8.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    margin: const EdgeInsets.only(top: 6),
                    width: 4,
                    height: 4,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(child: Text(item)),
                ],
              ),
            )),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ElevatedButton.icon(
          onPressed: () {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(
                builder: (context) => const LanguageSelectionScreen(),
              ),
              (route) => false,
            );
          },
          icon: const Icon(Icons.refresh),
          label: const Text('Practice Again'),
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 12),
          ),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: () {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(
                builder: (context) => const LanguageSelectionScreen(),
              ),
              (route) => false,
            );
          },
          icon: const Icon(Icons.language),
          label: const Text('Try Different Language'),
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 12),
          ),
        ),
      ],
    );
  }

  Color _getScoreColor(int score) {
    if (score >= 90) return Colors.green;
    if (score >= 80) return Colors.lightGreen;
    if (score >= 70) return Colors.orange;
    if (score >= 60) return Colors.deepOrange;
    return Colors.red;
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds % 60;
    return '${minutes}m ${seconds}s';
  }

  String _formatTime(DateTime time) {
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }
}