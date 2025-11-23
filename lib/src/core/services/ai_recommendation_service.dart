import 'dart:developer' as developer;

import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

class AIRecommendationService {
  final FlutterTts _tts = FlutterTts();
  final stt.SpeechToText _speech = stt.SpeechToText();
  bool _isSpeechAvailable = false;
  bool _isListening = false;

  // Get health recommendations based on the metric type and value
  String getHealthRecommendation(String metricType, double value) {
    switch (metricType) {
      case 'heart_rate':
        if (value < 60) return 'Your heart rate is lower than average. Consider consulting a doctor if you feel dizzy or fatigued.';
        if (value > 100) return 'Your heart rate is elevated. Try deep breathing exercises to help lower it.';
        return 'Your heart rate is in a healthy range. Keep up the good work!';
      
      case 'steps':
        if (value < 5000) return 'You\'re below the recommended daily step count. Try taking a short walk to increase your activity level.';
        if (value < 10000) return 'You\'re making good progress with your steps. Just a bit more to reach the daily goal!';
        return 'Excellent job! You\'ve met or exceeded the recommended daily step count.';
      
      case 'blood_pressure':
        if (value > 140) return 'Your blood pressure is higher than normal. Consider reducing salt intake and managing stress.';
        if (value < 90) return 'Your blood pressure is on the lower side. Stay hydrated and stand up slowly.';
        return 'Your blood pressure is within the normal range. Keep maintaining a healthy lifestyle!';
      
      case 'weight':
        return 'Maintaining a healthy weight is important. Consider consulting a nutritionist for personalized advice.';
      
      default:
        return 'Your health metrics are being monitored. Keep up with your regular check-ups.';
    }
  }

  // Speak out the recommendation
  Future<void> speak(String text) async {
    await _tts.setLanguage('en-US');
    await _tts.setPitch(1.0);
    await _tts.setSpeechRate(0.5);
    await _tts.speak(text);
  }

  // Initialize speech recognition
  Future<bool> initializeSpeech() async {
    try {
      _isSpeechAvailable = await _speech.initialize(
        onError: (error) => developer.log('Speech recognition error', error: error),
        onStatus: (status) => developer.log('Speech recognition status: $status'),
      );
      return _isSpeechAvailable;
    } catch (e, stackTrace) {
      developer.log(
        'Error initializing speech',
        error: e,
        stackTrace: stackTrace,
        level: 900, // Error level
      );
      _isSpeechAvailable = false;
      return false;
    }
  }

  // Start listening for voice commands
  void startListening(Function(String) onResult) {
    if (!_isSpeechAvailable) {
      developer.log('Speech recognition is not available', level: 800); // Warning level
      return;
    }
    
    if (!_isListening) {
      _speech.listen(
        onResult: (result) {
          onResult(result.recognizedWords);
        },
        listenFor: const Duration(seconds: 5),
        pauseFor: const Duration(seconds: 5),
        listenOptions: stt.SpeechListenOptions(
          partialResults: true,
        ),
      );
      _isListening = true;
    }
  }

  // Stop listening
  void stopListening() {
    if (_isListening) {
      _speech.stop();
      _isListening = false;
    }
  }

  // Check if speech recognition is available
  Future<bool> isSpeechAvailable() async {
    if (!_isSpeechAvailable) {
      _isSpeechAvailable = await _speech.initialize();
    }
    return _isSpeechAvailable && await _speech.hasPermission;
  }

  // Dispose resources
  void dispose() {
    _tts.stop();
    _speech.cancel();
  }
}
