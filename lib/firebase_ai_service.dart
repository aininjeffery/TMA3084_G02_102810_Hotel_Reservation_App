import 'dart:async';

import 'package:firebase_ai/firebase_ai.dart';
import 'package:flutter/foundation.dart';

import 'ai_service.dart';

/// Change this name if the app says the model was not found.
const String aiModelName = 'gemini-3.5-flash-lite';

class FirebaseAiService implements AiService {
  final _model = FirebaseAI.googleAI().generativeModel(model: aiModelName);

  @override
  Future<String> ask(String prompt) async {
    const attempts = 3;
    for (var i = 1; i <= attempts; i++) {
      try {
        final r = await _model
            .generateContent([Content.text(prompt)])
            .timeout(const Duration(seconds: 45));
        final text = r.text?.trim() ?? '';
        if (text.isEmpty) throw AiException('No answer.');
        return text;
      } on AiException {
        rethrow;
      } on TimeoutException {
        debugPrint('AI attempt $i timed out');
        if (i == attempts) throw AiException('Timed out. Check the internet.');
      } on QuotaExceeded {
        throw RateLimitException();
      } on FirebaseAIException catch (e) {
        debugPrint('AI attempt $i FirebaseAIException: ${e.message}');
        final busy = e.message.toLowerCase().contains('overloaded');
        if (!busy || i == attempts) throw AiException(e.message);
      } catch (e) {
        debugPrint('AI attempt $i failed: ${e.runtimeType}: $e');
        throw AiException('${e.runtimeType}: $e');
      }
      await Future<void>.delayed(Duration(seconds: 2 * i));
    }
    throw AiException('No answer.');
  }
}
