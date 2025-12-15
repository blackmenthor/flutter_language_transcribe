import 'package:flutter/material.dart';
import '../services/speech_service.dart';

class VoiceRecorder extends StatefulWidget {
  final bool isEnabled;
  final String languageCode;
  final Function(String) onSpeechResult;
  final SpeechService speechService;

  const VoiceRecorder({
    super.key,
    required this.isEnabled,
    required this.languageCode,
    required this.onSpeechResult,
    required this.speechService,
  });

  @override
  State<VoiceRecorder> createState() => _VoiceRecorderState();
}

class _VoiceRecorderState extends State<VoiceRecorder>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  String _currentText = '';
  bool _isListening = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 1.2,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _toggleListening() async {
    if (!widget.isEnabled) return;

    if (_isListening) {
      await _stopListening();
    } else {
      await _startListening();
    }
  }

  Future<void> _startListening() async {
    setState(() {
      _isListening = true;
      _currentText = '';
    });

    _animationController.repeat(reverse: true);

    await widget.speechService.startListening(
      languageCode: widget.languageCode,
      onResult: (result) {
        setState(() {
          _currentText = result;
        });
      },
      timeoutSeconds: 30,
    );
  }

  Future<void> _stopListening() async {
    await widget.speechService.stopListening();
    _animationController.stop();
    _animationController.reset();

    setState(() {
      _isListening = false;
    });

    if (_currentText.trim().isNotEmpty) {
      widget.onSpeechResult(_currentText.trim());
    }

    setState(() {
      _currentText = '';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_isListening && _currentText.isNotEmpty) ...[
            Container(
              padding: const EdgeInsets.all(12),
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                _currentText,
                style: const TextStyle(fontSize: 16),
                textAlign: TextAlign.center,
              ),
            ),
          ],
          
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (_isListening) ...[
                TextButton(
                  onPressed: _stopListening,
                  child: const Text('Cancel'),
                ),
                const SizedBox(width: 20),
              ],
              
              GestureDetector(
                onTap: _toggleListening,
                child: AnimatedBuilder(
                  animation: _scaleAnimation,
                  builder: (context, child) {
                    return Transform.scale(
                      scale: _isListening ? _scaleAnimation.value : 1.0,
                      child: Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          color: _isListening
                              ? Colors.red
                              : widget.isEnabled
                                  ? Theme.of(context).primaryColor
                                  : Colors.grey,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: (_isListening
                                      ? Colors.red
                                      : Theme.of(context).primaryColor)
                                  .withOpacity(0.3),
                              blurRadius: 10,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        child: Icon(
                          _isListening ? Icons.stop : Icons.mic,
                          color: Colors.white,
                          size: 36,
                        ),
                      ),
                    );
                  },
                ),
              ),

              if (_isListening) ...[
                const SizedBox(width: 20),
                TextButton(
                  onPressed: _stopListening,
                  child: const Text('Done'),
                ),
              ],
            ],
          ),

          const SizedBox(height: 12),
          
          Text(
            _isListening
                ? 'Listening... Tap to stop'
                : widget.isEnabled
                    ? 'Tap to speak'
                    : 'Initializing...',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey.shade600,
            ),
          ),

          if (_isListening) ...[
            const SizedBox(height: 8),
            LinearProgressIndicator(
              backgroundColor: Colors.grey.shade300,
              valueColor: AlwaysStoppedAnimation<Color>(
                Theme.of(context).primaryColor,
              ),
            ),
          ],
        ],
      ),
    );
  }
}