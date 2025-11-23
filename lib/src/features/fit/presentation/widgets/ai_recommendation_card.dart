import 'package:flutter/material.dart';
import 'package:health_fit_tracker/src/core/services/ai_recommendation_service.dart';

class AIRecommendationCard extends StatefulWidget {
  final String metricType;
  final double currentValue;
  final String unit;

  const AIRecommendationCard({
    super.key,
    required this.metricType,
    required this.currentValue,
    required this.unit,
  });

  @override
  AIRecommendationCardState createState() => AIRecommendationCardState();
}

class AIRecommendationCardState extends State<AIRecommendationCard> {
  final AIRecommendationService _aiService = AIRecommendationService();
  bool _isListening = false;
  String _recognizedText = '';
  String _recommendation = '';
  bool _isSpeaking = false;

  @override
  void initState() {
    super.initState();
    _initializeSpeech();
    _generateRecommendation();
  }

  Future<void> _initializeSpeech() async {
    bool available = await _aiService.initializeSpeech();
    if (!available) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Speech recognition not available')),
        );
      }
    }
  }

  void _generateRecommendation() {
    setState(() {
      _recommendation = _aiService.getHealthRecommendation(
        widget.metricType,
        widget.currentValue,
      );
    });
  }

  Future<void> _speakRecommendation() async {
    setState(() => _isSpeaking = true);
    await _aiService.speak(_recommendation);
    if (mounted) {
      setState(() => _isSpeaking = false);
    }
  }

  void _startListening() {
    setState(() => _isListening = true);
    _aiService.startListening((text) {
      setState(() => _recognizedText = text);
      // Process voice commands here
      if (text.toLowerCase().contains('recommendation')) {
        _speakRecommendation();
      }
    });
  }

  void _stopListening() {
    _aiService.stopListening();
    setState(() => _isListening = false);
  }

  @override
  void dispose() {
    _aiService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(16.0),
      elevation: 4.0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.0),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'AI Health Assistant',
              style: TextStyle(
                fontSize: 18.0,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12.0),
            Text(
              _recommendation.isNotEmpty
                  ? _recommendation
                  : 'Analyzing your ${widget.metricType} data...',
              style: const TextStyle(fontSize: 16.0),
            ),
            const SizedBox(height: 16.0),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                IconButton(
                  icon: Icon(
                    _isSpeaking ? Icons.volume_up : Icons.volume_up_outlined,
                    color: Theme.of(context).primaryColor,
                  ),
                  onPressed: _isSpeaking ? null : _speakRecommendation,
                  tooltip: 'Hear the recommendation',
                ),
                IconButton(
                  icon: Icon(
                    _isListening ? Icons.mic : Icons.mic_none,
                    color: _isListening ? Colors.red : Colors.grey,
                  ),
                  onPressed: _isListening ? _stopListening : _startListening,
                  tooltip: 'Voice command',
                ),
              ],
            ),
            if (_isListening) ...[
              const SizedBox(height: 8.0),
              const Text(
                'Listening... Say "recommendation" to hear advice',
                style: TextStyle(fontStyle: FontStyle.italic, fontSize: 12.0),
                textAlign: TextAlign.center,
              ),
            ],
            if (_recognizedText.isNotEmpty) ...[
              const SizedBox(height: 8.0),
              Text(
                'You said: $_recognizedText',
                style: const TextStyle(fontStyle: FontStyle.italic, fontSize: 12.0),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
