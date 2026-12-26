class DsaTopicModel {
  final String id;
  final String title;
  final String concept;
  final String algorithm;
  final String timeComplexity;
  final String spaceComplexity;
  final String difficulty; // Easy, Medium, Hard
  final Map<String, String> codeSnippets; // 'Python', 'C', 'C++', 'Java' -> code
  final List<String> practiceQuestions;
  final bool isCompleted;

  DsaTopicModel({
    required this.id,
    required this.title,
    required this.concept,
    required this.algorithm,
    required this.timeComplexity,
    required this.spaceComplexity,
    required this.difficulty,
    required this.codeSnippets,
    required this.practiceQuestions,
    this.isCompleted = false,
  });

  DsaTopicModel copyWith({bool? isCompleted}) {
    return DsaTopicModel(
      id: id,
      title: title,
      concept: concept,
      algorithm: algorithm,
      timeComplexity: timeComplexity,
      spaceComplexity: spaceComplexity,
      difficulty: difficulty,
      codeSnippets: codeSnippets,
      practiceQuestions: practiceQuestions,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}
