import 'package:flutter/material.dart';
import '../models/dsa_topic_model.dart';
import '../services/firestore_service.dart';

class DsaProvider with ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();

  List<DsaTopicModel> _topics = [];
  String _selectedLanguage = 'Python'; // 'Python', 'C', 'C++', 'Java'
  String _selectedDifficulty = 'All'; // 'All', 'Easy', 'Medium', 'Hard'
  String _searchQuery = '';

  List<DsaTopicModel> get allTopics => List.unmodifiable(_topics);

  List<DsaTopicModel> get topics {
    Iterable<DsaTopicModel> result = _topics;
    if (_selectedDifficulty != 'All') {
      result = result.where(
        (t) => t.difficulty.toLowerCase() == _selectedDifficulty.toLowerCase(),
      );
    }
    if (_searchQuery.trim().isNotEmpty) {
      final q = _searchQuery.trim().toLowerCase();
      result = result.where(
        (t) =>
            t.title.toLowerCase().contains(q) ||
            t.concept.toLowerCase().contains(q) ||
            t.algorithm.toLowerCase().contains(q),
      );
    }
    return result.toList();
  }

  String get selectedLanguage => _selectedLanguage;
  String get selectedDifficulty => _selectedDifficulty;
  String get searchQuery => _searchQuery;
  int get completedCount => _topics.where((t) => t.isCompleted).length;
  int get totalCount => _topics.length;

  int countByDifficulty(String difficulty) => _topics
      .where((t) => t.difficulty.toLowerCase() == difficulty.toLowerCase())
      .length;

  int completedByDifficulty(String difficulty) => _topics
      .where((t) =>
          t.isCompleted &&
          t.difficulty.toLowerCase() == difficulty.toLowerCase())
      .length;

  DsaProvider() {
    _topics = _firestoreService.getDsaTopics();
  }

  void setSelectedLanguage(String lang) {
    _selectedLanguage = lang;
    notifyListeners();
  }

  void setSelectedDifficulty(String diff) {
    _selectedDifficulty = diff;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void toggleDsaTopicCompletion(String topicId) {
    final index = _topics.indexWhere((t) => t.id == topicId);
    if (index != -1) {
      _topics[index] = _topics[index].copyWith(isCompleted: !_topics[index].isCompleted);
      notifyListeners();
    }
  }

  double get dsaProgressPercentage {
    if (_topics.isEmpty) return 0.0;
    final done = _topics.where((t) => t.isCompleted).length;
    return done / _topics.length;
  }
}
