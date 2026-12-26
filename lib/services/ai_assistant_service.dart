import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'ai_provider_interface.dart';
import 'gemini_ai_provider.dart';

class AiChatMessage {
  final String id;
  final String sender; // 'user' or 'ai'
  final String message;
  final DateTime timestamp;
  final String mode;
  final bool isError;

  AiChatMessage({
    String? id,
    required this.sender,
    required this.message,
    required this.timestamp,
    required this.mode,
    this.isError = false,
  }) : id = id ?? DateTime.now().millisecondsSinceEpoch.toString();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'sender': sender,
      'message': message,
      'timestamp': timestamp.toIso8601String(),
      'mode': mode,
      'isError': isError,
    };
  }

  factory AiChatMessage.fromMap(Map<String, dynamic> map) {
    return AiChatMessage(
      id: map['id'],
      sender: map['sender'] ?? 'ai',
      message: map['message'] ?? '',
      timestamp: map['timestamp'] != null ? DateTime.parse(map['timestamp']) : DateTime.now(),
      mode: map['mode'] ?? 'Study Mode',
      isError: map['isError'] ?? false,
    );
  }
}

class AiChatSession {
  final String id;
  String title;
  final DateTime timestamp;
  final String mode;
  List<AiChatMessage> messages;

  AiChatSession({
    String? id,
    required this.title,
    required this.timestamp,
    required this.mode,
    required this.messages,
  }) : id = id ?? DateTime.now().millisecondsSinceEpoch.toString();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'timestamp': timestamp.toIso8601String(),
      'mode': mode,
      'messages': messages.map((m) => m.toMap()).toList(),
    };
  }

  factory AiChatSession.fromMap(Map<String, dynamic> map) {
    return AiChatSession(
      id: map['id'],
      title: map['title'] ?? 'Engineering Conversation',
      timestamp: map['timestamp'] != null ? DateTime.parse(map['timestamp']) : DateTime.now(),
      mode: map['mode'] ?? 'Study Mode',
      messages: (map['messages'] as List<dynamic>?)
              ?.map((m) => AiChatMessage.fromMap(m as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }
}
class AiAssistantService {
  final AiProvider _geminiProvider = GeminiAiProvider();

  DateTime? _lastRequestTime;
  static const String _sessionsStorageKey = 'engiguide_ai_chat_sessions_v2';

  Future<String> queryAiAssistant({
    required String prompt,
    required String mode,
    required String userBranch,
    required int userSemester,
    List<Map<String, String>>? history,
  }) async {
    final cleanPrompt = prompt.trim();
    if (cleanPrompt.isEmpty) {
      throw Exception('Please enter a prompt.');
    }
    if (cleanPrompt.length > 1000) {
      throw Exception('Query exceeds maximum limit of 1000 characters.');
    }

    final now = DateTime.now();
    if (_lastRequestTime != null && now.difference(_lastRequestTime!).inMilliseconds < 1000) {
      throw Exception('Please wait a moment before sending another query.');
    }
    _lastRequestTime = now;

    // DIRECT RUNTIME PATH: Query Google Gemini AI Tutor directly
    return await _geminiProvider.queryAi(
      prompt: cleanPrompt,
      mode: mode,
      userBranch: userBranch,
      userSemester: userSemester,
      history: history,
    );
  }

  // --- MULTI-SESSION CONVERSATION STORAGE ---
  Future<void> saveSessions(List<AiChatSession> sessions) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final listJson = sessions.map((s) => jsonEncode(s.toMap())).toList();
      await prefs.setStringList(_sessionsStorageKey, listJson);
    } catch (e) {
      debugPrint('AiAssistantService saveSessions error: $e');
    }
  }

  Future<List<AiChatSession>> loadSessions() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final listJson = prefs.getStringList(_sessionsStorageKey);
      if (listJson != null && listJson.isNotEmpty) {
        return listJson.map((str) => AiChatSession.fromMap(jsonDecode(str))).toList();
      }
    } catch (e) {
      debugPrint('AiAssistantService loadSessions error: $e');
    }
    return [];
  }
}
