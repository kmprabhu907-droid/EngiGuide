import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import 'ai_provider_interface.dart';
import 'ai_context_pipeline.dart';
import '../models/user_model.dart';

class GeminiAiProvider implements AiProvider {
  // SECURE GEMINI GATEWAY / BACKEND PROXY ENDPOINT
  static const String geminiEndpoint = 'https://api.engiguide.app/v1/ai/gemini';

  @override
  Future<String> queryAi({
    required String prompt,
    required String mode,
    required String userBranch,
    required int userSemester,
    List<Map<String, String>>? history,
  }) async {
    final systemPrompt = _buildGeminiSystemPrompt(mode, userBranch, userSemester);

    // Format multi-turn conversation history for Google Gemini contents array
    final List<Map<String, dynamic>> geminiContents = [];

    if (history != null && history.isNotEmpty) {
      final recentHistory = history.length > 10 ? history.sublist(history.length - 10) : history;
      for (final turn in recentHistory) {
        final role = turn['role'] == 'user' ? 'user' : 'model';
        final content = turn['content'] ?? '';
        if (content.isNotEmpty) {
          geminiContents.add({
            'role': role,
            'parts': [
              {'text': content}
            ]
          });
        }
      }
    }

    // Add current user prompt
    geminiContents.add({
      'role': 'user',
      'parts': [
        {'text': prompt}
      ]
    });

    try {
      final response = await http
          .post(
            Uri.parse(geminiEndpoint),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'systemInstruction': {
                'parts': [
                  {'text': systemPrompt}
                ]
              },
              'contents': geminiContents,
              'generationConfig': {
                'temperature': 0.7,
                'topK': 40,
                'topP': 0.95,
                'maxOutputTokens': 2048,
              }
            }),
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final candidates = data['candidates'] as List<dynamic>?;
        if (candidates != null && candidates.isNotEmpty) {
          final parts = candidates.first['content']?['parts'] as List<dynamic>?;
          if (parts != null && parts.isNotEmpty) {
            final text = parts.first['text'] as String?;
            if (text != null && text.trim().isNotEmpty) {
              return text.trim();
            }
          }
        }
        final reply = data['reply'] ?? data['answer'];
        if (reply != null && reply.toString().trim().isNotEmpty) {
          return reply.toString().trim();
        }
      }

      throw Exception('Gemini API returned status ${response.statusCode}');
    } catch (e) {
      debugPrint('GeminiAiProvider query error: $e');
      throw Exception('Unable to connect to Google Gemini AI Tutor. Please check your internet connection and try again.');
    }
  }

  String _buildGeminiSystemPrompt(String mode, String branch, int semester) {
    final mockUser = UserModel(
      uid: 'temp_user',
      name: 'Engineering Student',
      email: 'student@engiguide.com',
      branch: branch,
      semester: semester,
    );

    final contextHeader = AiContextPipeline.buildFullStudentContext(
      user: mockUser,
      mode: mode,
      prompt: '',
    );

    return 'You are EngiGuide AI, a world-class AI engineering tutor powered natively by Google Gemini 1.5 Flash.\n$contextHeader';
  }
}
