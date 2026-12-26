import 'package:flutter/material.dart';
import '../models/subject_model.dart';
import '../services/firestore_service.dart';

class LearningProvider with ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();

  List<SubjectModel> _subjects = [];
  String _selectedBranch = 'Computer Science & Engineering (CSE)';
  int _selectedSemester = 5;
  bool _isLoading = false;

  List<SubjectModel> get subjects => _subjects;
  String get selectedBranch => _selectedBranch;
  int get selectedSemester => _selectedSemester;
  bool get isLoading => _isLoading;

  LearningProvider() {
    loadSubjects(_selectedBranch, _selectedSemester);
  }

  void loadSubjects(String branch, int semester) {
    _isLoading = true;
    _selectedBranch = branch;
    _selectedSemester = semester;
    notifyListeners();

    _subjects = _firestoreService.getMockSubjects(branch, semester);
    _isLoading = false;
    notifyListeners();
  }

  void toggleTopicCompletion(String subjectId, String topicId, [String? uid]) {
    final subIndex = _subjects.indexWhere((s) => s.id == subjectId);
    if (subIndex != -1) {
      final subject = _subjects[subIndex];
      final topIndex = subject.topics.indexWhere((t) => t.id == topicId);
      if (topIndex != -1) {
        final topic = subject.topics[topIndex];
        final updatedTopic = topic.copyWith(isCompleted: !topic.isCompleted);
        subject.topics[topIndex] = updatedTopic;
        notifyListeners();

        if (uid != null) {
          final completedIds = <String>[];
          for (var s in _subjects) {
            for (var t in s.topics) {
              if (t.isCompleted) completedIds.add(t.id);
            }
          }
          _firestoreService.saveUserProgress(uid, {'completedTopicIds': completedIds});
        }
      }
    }
  }

  Future<void> fetchUserProgress(String uid) async {
    final data = await _firestoreService.getUserProgress(uid);
    if (data != null && data.containsKey('completedTopicIds')) {
      final completedIds = List<String>.from(data['completedTopicIds'] ?? []);
      for (var s in _subjects) {
        for (int i = 0; i < s.topics.length; i++) {
          if (completedIds.contains(s.topics[i].id)) {
            s.topics[i] = s.topics[i].copyWith(isCompleted: true);
          }
        }
      }
      notifyListeners();
    }
  }

  double get overallProgress {
    if (_subjects.isEmpty) return 0.0;
    int totalTopics = 0;
    int completedTopics = 0;
    for (var s in _subjects) {
      totalTopics += s.topics.length;
      completedTopics += s.topics.where((t) => t.isCompleted).length;
    }
    if (totalTopics == 0) return 0.0;
    return completedTopics / totalTopics;
  }
}
