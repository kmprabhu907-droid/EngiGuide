import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/skill_service.dart';

class SkillProvider with ChangeNotifier {
  // Map of skillId -> Set of completed topic names
  final Map<String, Set<String>> _completedTopics = {};

  // Map of skillId -> Set of completed lesson IDs
  final Map<String, Set<String>> _completedLessons = {};

  bool _isInitialized = false;

  SkillProvider() {
    _loadProgress();
  }

  bool isTopicCompleted(String skillId, String topic) {
    return _completedTopics[skillId]?.contains(topic) ?? false;
  }

  bool isLessonCompleted(String skillId, String lessonId) {
    return _completedLessons[skillId]?.contains(lessonId) ?? false;
  }

  int getCompletedTopicsCount(String skillId) {
    return _completedTopics[skillId]?.length ?? 0;
  }

  double getSkillProgress(String skillId) {
    final skill = SkillService.getSkillById(skillId);
    if (skill == null) return 0.0;

    final totalTopics = skill.allTopics.length;
    if (totalTopics == 0) return 0.0;

    final completedCount = getCompletedTopicsCount(skillId);
    return (completedCount / totalTopics).clamp(0.0, 1.0);
  }

  int getSkillProgressPercentage(String skillId) {
    return (getSkillProgress(skillId) * 100).round();
  }

  String getSkillStatus(String skillId) {
    final progress = getSkillProgress(skillId);
    if (progress == 0.0) return 'Not Started';
    if (progress >= 1.0) return 'Completed';
    return 'In Progress';
  }

  Color getStatusColor(String status) {
    switch (status) {
      case 'Completed':
        return Colors.green;
      case 'In Progress':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  Future<void> toggleTopicCompletion(String skillId, String topic) async {
    _completedTopics.putIfAbsent(skillId, () => <String>{});

    if (_completedTopics[skillId]!.contains(topic)) {
      _completedTopics[skillId]!.remove(topic);
    } else {
      _completedTopics[skillId]!.add(topic);
    }

    notifyListeners();
    await _saveProgress();
  }

  Future<void> completeLesson(String skillId, String lessonId) async {
    _completedLessons.putIfAbsent(skillId, () => <String>{});
    _completedLessons[skillId]!.add(lessonId);
    notifyListeners();
    await _saveProgress();
  }

  Future<void> resetSkillProgress(String skillId) async {
    _completedTopics.remove(skillId);
    _completedLessons.remove(skillId);
    notifyListeners();
    await _saveProgress();
  }

  Future<void> _loadProgress() async {
    if (_isInitialized) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      final topicsJson = prefs.getString('skill_completed_topics');
      if (topicsJson != null) {
        final Map<String, dynamic> decoded = jsonDecode(topicsJson);
        decoded.forEach((key, val) {
          _completedTopics[key] = Set<String>.from(val as List);
        });
      }

      final lessonsJson = prefs.getString('skill_completed_lessons');
      if (lessonsJson != null) {
        final Map<String, dynamic> decoded = jsonDecode(lessonsJson);
        decoded.forEach((key, val) {
          _completedLessons[key] = Set<String>.from(val as List);
        });
      }
    } catch (_) {}
    _isInitialized = true;
    notifyListeners();
  }

  Future<void> _saveProgress() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final topicsMap = _completedTopics.map((k, v) => MapEntry(k, v.toList()));
      await prefs.setString('skill_completed_topics', jsonEncode(topicsMap));

      final lessonsMap = _completedLessons.map((k, v) => MapEntry(k, v.toList()));
      await prefs.setString('skill_completed_lessons', jsonEncode(lessonsMap));
    } catch (_) {}
  }
}
