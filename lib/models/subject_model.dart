class TopicModel {
  final String id;
  final String title;
  final String explanation;
  final List<String> importantConcepts;
  final List<String> practiceQuestions;
  final List<String> recommendedResources;
  final bool isCompleted;

  TopicModel({
    required this.id,
    required this.title,
    required this.explanation,
    required this.importantConcepts,
    required this.practiceQuestions,
    required this.recommendedResources,
    this.isCompleted = false,
  });

  factory TopicModel.fromMap(Map<String, dynamic> map, String id) {
    return TopicModel(
      id: id,
      title: map['title'] ?? '',
      explanation: map['explanation'] ?? '',
      importantConcepts: List<String>.from(map['importantConcepts'] ?? []),
      practiceQuestions: List<String>.from(map['practiceQuestions'] ?? []),
      recommendedResources: List<String>.from(map['recommendedResources'] ?? []),
      isCompleted: map['isCompleted'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'explanation': explanation,
      'importantConcepts': importantConcepts,
      'practiceQuestions': practiceQuestions,
      'recommendedResources': recommendedResources,
      'isCompleted': isCompleted,
    };
  }

  TopicModel copyWith({bool? isCompleted}) {
    return TopicModel(
      id: id,
      title: title,
      explanation: explanation,
      importantConcepts: importantConcepts,
      practiceQuestions: practiceQuestions,
      recommendedResources: recommendedResources,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}

class SubjectModel {
  final String id;
  final String branch;
  final int semester;
  final String code;
  final String name;
  final int credits;
  final List<TopicModel> topics;

  SubjectModel({
    required this.id,
    required this.branch,
    required this.semester,
    required this.code,
    required this.name,
    required this.credits,
    required this.topics,
  });

  factory SubjectModel.fromMap(Map<String, dynamic> map, String id) {
    return SubjectModel(
      id: id,
      branch: map['branch'] ?? '',
      semester: map['semester'] ?? 1,
      code: map['code'] ?? '',
      name: map['name'] ?? '',
      credits: map['credits'] ?? 4,
      topics: (map['topics'] as List<dynamic>?)
              ?.map((t) => TopicModel.fromMap(Map<String, dynamic>.from(t), t['id'] ?? ''))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'branch': branch,
      'semester': semester,
      'code': code,
      'name': name,
      'credits': credits,
      'topics': topics.map((t) => t.toMap()).toList(),
    };
  }
}
