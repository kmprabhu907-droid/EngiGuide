import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import 'ai_provider_interface.dart';

class ServerApiAiProvider implements AiProvider {
  // SECURE ARCHITECTURE: Configured AI Proxy Endpoint / LLM REST Gateway
  static const String backendUrl = 'https://api.engiguide.app/v1/ai/chat';

  @override
  Future<String> queryAi({
    required String prompt,
    required String mode,
    required String userBranch,
    required int userSemester,
    List<Map<String, String>>? history,
  }) async {
    final systemPrompt = _buildSystemPrompt(mode, userBranch, userSemester);

    final List<Map<String, String>> formattedHistory = [];
    if (history != null && history.isNotEmpty) {
      // Keep up to 10 most recent conversation turns for context memory
      final recentHistory = history.length > 10 ? history.sublist(history.length - 10) : history;
      for (final h in recentHistory) {
        final role = h['role'] == 'user' ? 'user' : 'assistant';
        final content = h['content'] ?? '';
        if (content.isNotEmpty) {
          formattedHistory.add({'role': role, 'content': content});
        }
      }
    }

    try {
      final response = await http
          .post(
            Uri.parse(backendUrl),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'systemInstruction': systemPrompt,
              'prompt': prompt,
              'mode': mode,
              'branch': userBranch,
              'semester': userSemester,
              'messages': formattedHistory,
            }),
          )
          .timeout(const Duration(seconds: 12));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final reply = data['reply'] ?? data['answer'] ?? data['content'];
        if (reply != null && reply.toString().trim().isNotEmpty) {
          return reply.toString().trim();
        }
      }

      throw Exception('Unable to connect to AI server (Status ${response.statusCode}). Please try again.');
    } catch (e) {
      debugPrint('ServerApiAiProvider query error: $e');
      throw Exception('Unable to connect to AI. Please check your connection and try again.');
    }
  }

  String _buildSystemPrompt(String mode, String branch, int semester) {
    final base = 'You are EngiGuide AI, a helpful, intelligent, and accurate AI assistant for engineering students ($branch branch). Respond naturally, directly, and contextually to user prompts. Adapt your tone and formatting to the user question.';

    switch (mode) {
      case 'Study Mode':
        return '$base MODE: STUDY. Teach concepts step-by-step with clear explanations, practical examples, and intuitive breakdowns.';
      case 'Coding Mode':
        return '$base MODE: CODING. Provide clean, well-commented code, algorithmic breakdowns, syntax explanations, and time/space complexity (O) analysis.';
      case 'Exam Mode':
        return '$base MODE: EXAM. Structure responses according to requested marks (2, 5, 10, 20 marks) with headings, key points, diagrams descriptions, and concise summaries.';
      case 'Interview Mode':
        return '$base MODE: INTERVIEW. Act as a senior technical interviewer. Evaluate answers, ask follow-up technical questions, and score responses out of 100 with actionable feedback.';
      case 'General Mode':
      default:
        return base;
    }
  }
}
