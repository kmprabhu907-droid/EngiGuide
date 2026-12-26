import 'dart:async';
import 'package:flutter/material.dart';
import '../models/quiz_model.dart';
import '../services/firestore_service.dart';

class QuizProvider with ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();

  List<QuizQuestion> _questions = [];
  int _currentQuestionIndex = 0;
  int? _selectedAnswerIndex;
  int _score = 0;
  bool _isQuizActive = false;
  bool _isQuizFinished = false;
  String _selectedCategory = 'DSA';

  // Timer
  int _secondsRemaining = 30;
  Timer? _timer;

  // History
  final List<QuizResultModel> _attemptHistory = [];

  List<QuizQuestion> get questions => _questions;
  int get currentQuestionIndex => _currentQuestionIndex;
  int? get selectedAnswerIndex => _selectedAnswerIndex;
  int get score => _score;
  bool get isQuizActive => _isQuizActive;
  bool get isQuizFinished => _isQuizFinished;
  String get selectedCategory => _selectedCategory;
  int get secondsRemaining => _secondsRemaining;
  List<QuizResultModel> get attemptHistory => _attemptHistory;
  List<QuizResultModel> get history => _attemptHistory;

  List<String> getWeakTopicNames() {
    final Map<String, List<int>> topicScores = {};

    for (final attempt in _attemptHistory) {
      final cat = attempt.category;
      topicScores.putIfAbsent(cat, () => []).add(attempt.scorePercentage);
    }

    final List<String> weakTopics = [];
    topicScores.forEach((category, scores) {
      if (scores.isNotEmpty) {
        final avg = scores.reduce((a, b) => a + b) / scores.length;
        if (avg < 55) {
          weakTopics.add(category);
        }
      }
    });

    return weakTopics;
  }

  QuizQuestion? get currentQuestion {
    if (_questions.isEmpty || _currentQuestionIndex >= _questions.length) return null;
    return _questions[_currentQuestionIndex];
  }

  void startQuiz(String category) {
    _selectedCategory = category;
    _questions = _firestoreService.getMockQuizQuestions(category);
    _currentQuestionIndex = 0;
    _selectedAnswerIndex = null;
    _score = 0;
    _isQuizActive = true;
    _isQuizFinished = false;
    _resetTimer();
    notifyListeners();
  }

  void selectAnswer(int index) {
    if (_selectedAnswerIndex != null) return; // Lock after selection
    _selectedAnswerIndex = index;
    _timer?.cancel();

    if (currentQuestion != null && index == currentQuestion!.correctIndex) {
      _score += 1;
    }
    notifyListeners();
  }

  Future<void> fetchQuizHistory(String uid) async {
    final history = await _firestoreService.getQuizHistory(uid);
    if (history.isNotEmpty) {
      _attemptHistory.clear();
      for (final item in history) {
        _attemptHistory.add(
          QuizResultModel(
            category: item['category'] ?? 'DSA',
            totalQuestions: item['totalQuestions'] ?? 0,
            correctAnswers: item['correctAnswers'] ?? 0,
            scorePercentage: item['scorePercentage'] ?? 0,
            xpEarned: item['xpEarned'] ?? 0,
            date: item['date'] != null ? DateTime.tryParse(item['date']) ?? DateTime.now() : DateTime.now(),
          ),
        );
      }
      notifyListeners();
    }
  }

  void nextQuestion([String? uid]) {
    if (_currentQuestionIndex < _questions.length - 1) {
      _currentQuestionIndex += 1;
      _selectedAnswerIndex = null;
      _resetTimer();
    } else {
      _finishQuiz(uid);
    }
    notifyListeners();
  }

  void _resetTimer() {
    _timer?.cancel();
    _secondsRemaining = 30;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsRemaining > 0) {
        _secondsRemaining -= 1;
        notifyListeners();
      } else {
        timer.cancel();
        if (_selectedAnswerIndex == null) {
          nextQuestion();
        }
      }
    });
  }

  void _finishQuiz([String? uid]) {
    if (_isQuizFinished) return;
    _timer?.cancel();
    _isQuizActive = false;
    _isQuizFinished = true;

    final percent = (_questions.isEmpty) ? 0 : ((_score / _questions.length) * 100).round();
    final xpEarned = _score * 20;

    final result = QuizResultModel(
      category: _selectedCategory,
      totalQuestions: _questions.length,
      correctAnswers: _score,
      scorePercentage: percent,
      xpEarned: xpEarned,
      date: DateTime.now(),
    );

    _attemptHistory.insert(0, result);

    if (uid != null) {
      _firestoreService.saveQuizAttempt(uid, {
        'category': _selectedCategory,
        'totalQuestions': _questions.length,
        'correctAnswers': _score,
        'scorePercentage': percent,
        'xpEarned': xpEarned,
        'date': result.date.toIso8601String(),
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
