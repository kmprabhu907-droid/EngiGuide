class QuizQuestion {
  final String id;
  final String category;
  final String difficulty; // Easy, Medium, Hard
  final String questionText;
  final List<String> options;
  final int correctIndex;
  final String explanation;

  QuizQuestion({
    required this.id,
    required this.category,
    required this.difficulty,
    required this.questionText,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });

  factory QuizQuestion.fromMap(Map<String, dynamic> map, String id) {
    return QuizQuestion(
      id: id,
      category: map['category'] ?? 'General',
      difficulty: map['difficulty'] ?? 'Medium',
      questionText: map['questionText'] ?? '',
      options: List<String>.from(map['options'] ?? []),
      correctIndex: map['correctIndex'] ?? 0,
      explanation: map['explanation'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'category': category,
      'difficulty': difficulty,
      'questionText': questionText,
      'options': options,
      'correctIndex': correctIndex,
      'explanation': explanation,
    };
  }
}

class QuizResultModel {
  final String category;
  final int totalQuestions;
  final int correctAnswers;
  final int scorePercentage;
  final int xpEarned;
  final DateTime date;

  QuizResultModel({
    required this.category,
    required this.totalQuestions,
    required this.correctAnswers,
    required this.scorePercentage,
    required this.xpEarned,
    required this.date,
  });
}
