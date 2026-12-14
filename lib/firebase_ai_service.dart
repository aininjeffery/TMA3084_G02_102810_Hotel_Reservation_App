import 'dart:async';

import 'package:firebase_ai/firebase_ai.dart';

import 'ai_service.dart';

/// Change this name if the app says the model was not found.
const String aiModelName = 'gemini-3.6-flash';

class FirebaseAiService implements AiService {
  final _model = FirebaseAI.googleAI().generativeModel(model: aiModelName);

  @override
  Future<String> ask(String prompt) async {
    try {
      final r = await _model
          .generateContent([Content.text(prompt)])
          .timeout(const Duration(seconds: 60));
      final text = r.text?.trim() ?? '';
      if (text.isEmpty) throw AiException('No answer.');
      return text;
    } on TimeoutException {
      throw AiException('Timed out.');
    } on QuotaExceeded {
      throw RateLimitException();
    } on FirebaseAIException catch (e) {
      throw AiException(e.message);
    }
  }
}
