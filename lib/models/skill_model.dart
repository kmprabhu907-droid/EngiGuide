enum SkillLevel { beginner, intermediate, advanced }

class SkillProjectModel {
  final String title;
  final String difficulty; // 'Beginner', 'Intermediate', 'Advanced'
  final List<String> skillsRequired;
  final String description;
  final String expectedOutput;
  final List<String> technologies;
  final String estimatedTime;

  SkillProjectModel({
    required this.title,
    required this.difficulty,
    this.skillsRequired = const [],
    required this.description,
    required this.expectedOutput,
    this.technologies = const [],
    required this.estimatedTime,
  });

  factory SkillProjectModel.fromMap(Map<String, dynamic> map) {
    return SkillProjectModel(
      title: map['title'] ?? '',
      difficulty: map['difficulty'] ?? 'Beginner',
      skillsRequired: List<String>.from(map['skillsRequired'] ?? []),
      description: map['description'] ?? '',
      expectedOutput: map['expectedOutput'] ?? '',
      technologies: List<String>.from(map['technologies'] ?? []),
      estimatedTime: map['estimatedTime'] ?? '1-2 Days',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'difficulty': difficulty,
      'skillsRequired': skillsRequired,
      'description': description,
      'expectedOutput': expectedOutput,
      'technologies': technologies,
      'estimatedTime': estimatedTime,
    };
  }
}

class SkillResourceModel {
  final String title;
  final String provider;
  final String url;
  final String type; // 'Documentation', 'Course', 'Practice', 'Article', 'YouTube'
  final String description;
  final String difficulty;

  SkillResourceModel({
    required this.title,
    required this.provider,
    required this.url,
    required this.type,
    required this.description,
    this.difficulty = 'All Levels',
  });

  factory SkillResourceModel.fromMap(Map<String, dynamic> map) {
    return SkillResourceModel(
      title: map['title'] ?? '',
      provider: map['provider'] ?? '',
      url: map['url'] ?? '',
      type: map['type'] ?? 'Documentation',
      description: map['description'] ?? '',
      difficulty: map['difficulty'] ?? 'All Levels',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'provider': provider,
      'url': url,
      'type': type,
      'description': description,
      'difficulty': difficulty,
    };
  }
}

class CourseLessonModel {
  final String id;
  final String title;
  final String summary;
  final String content;
  final List<String> keyTakeaways;

  CourseLessonModel({
    required this.id,
    required this.title,
    required this.summary,
    required this.content,
    this.keyTakeaways = const [],
  });

  factory CourseLessonModel.fromMap(Map<String, dynamic> map) {
    return CourseLessonModel(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      summary: map['summary'] ?? '',
      content: map['content'] ?? '',
      keyTakeaways: List<String>.from(map['keyTakeaways'] ?? []),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'summary': summary,
      'content': content,
      'keyTakeaways': keyTakeaways,
    };
  }
}

class CourseModuleModel {
  final String id;
  final String title;
  final String description;
  final List<CourseLessonModel> lessons;
  final String? quizQuestion;
  final List<String> quizOptions;
  final int correctAnswerIndex;
  final String? projectPrompt;

  CourseModuleModel({
    required this.id,
    required this.title,
    required this.description,
    required this.lessons,
    this.quizQuestion,
    this.quizOptions = const [],
    this.correctAnswerIndex = 0,
    this.projectPrompt,
  });

  factory CourseModuleModel.fromMap(Map<String, dynamic> map) {
    return CourseModuleModel(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      lessons: (map['lessons'] as List<dynamic>?)
              ?.map((l) => CourseLessonModel.fromMap(l))
              .toList() ??
          [],
      quizQuestion: map['quizQuestion'],
      quizOptions: List<String>.from(map['quizOptions'] ?? []),
      correctAnswerIndex: map['correctAnswerIndex'] ?? 0,
      projectPrompt: map['projectPrompt'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'lessons': lessons.map((l) => l.toMap()).toList(),
      'quizQuestion': quizQuestion,
      'quizOptions': quizOptions,
      'correctAnswerIndex': correctAnswerIndex,
      'projectPrompt': projectPrompt,
    };
  }
}

class SkillDependencyPathModel {
  final String id;
  final String title;
  final String domain;
  final String description;
  final List<String> skillIds; // Ordered sequence of skill IDs
  final String targetCareer;

  SkillDependencyPathModel({
    required this.id,
    required this.title,
    required this.domain,
    required this.description,
    required this.skillIds,
    required this.targetCareer,
  });
}

class SkillModel {
  final String id;
  final String name;
  final String category; // 14 categories
  final String description;
  final String difficulty; // 'Beginner', 'Intermediate', 'Advanced'
  final String estimatedLearningTime; // e.g. '35 Hours', '6 Weeks'
  final List<String> prerequisites;
  final List<String> relatedSkills;
  final List<String> careerPaths;
  final List<String> relatedBranches;
  final List<String> tools;
  final String whyLearn;
  final List<String> whereUsed;
  final List<String> beginnerTopics;
  final List<String> intermediateTopics;
  final List<String> advancedTopics;
  final List<SkillProjectModel> projects;
  final List<SkillResourceModel> resources;
  final List<String> practicePlatforms;
  final List<CourseModuleModel> courseModules;

  // Backward compatibility fields
  final SkillLevel level;
  final int estimatedHours;
  final List<String> recommendedCourses;
  final List<String> recommendedVideos;
  final List<String> practiceQuestions;

  SkillModel({
    required this.id,
    required this.name,
    required this.category,
    required this.description,
    this.difficulty = 'Beginner',
    this.estimatedLearningTime = '30 Hours',
    this.prerequisites = const [],
    this.relatedSkills = const [],
    this.careerPaths = const [],
    this.relatedBranches = const [],
    this.tools = const [],
    this.whyLearn = '',
    this.whereUsed = const [],
    this.beginnerTopics = const [],
    this.intermediateTopics = const [],
    this.advancedTopics = const [],
    this.projects = const [],
    this.resources = const [],
    this.practicePlatforms = const ['LeetCode', 'HackerRank'],
    this.courseModules = const [],
    SkillLevel? level,
    int? estimatedHours,
    this.recommendedCourses = const [],
    this.recommendedVideos = const [],
    this.practiceQuestions = const [],
  })  : level = level ?? _parseDifficultyToLevel(difficulty),
        estimatedHours = estimatedHours ?? _parseHours(estimatedLearningTime);

  String get title => name;

  static SkillLevel _parseDifficultyToLevel(String diff) {
    switch (diff.toLowerCase()) {
      case 'advanced':
        return SkillLevel.advanced;
      case 'intermediate':
        return SkillLevel.intermediate;
      default:
        return SkillLevel.beginner;
    }
  }

  static int _parseHours(String time) {
    final match = RegExp(r'(\d+)').firstMatch(time);
    if (match != null) {
      return int.tryParse(match.group(1)!) ?? 30;
    }
    return 30;
  }

  String get levelName => difficulty.toUpperCase();

  List<String> get allTopics => [
        ...beginnerTopics,
        ...intermediateTopics,
        ...advancedTopics,
      ];

  factory SkillModel.fromMap(Map<String, dynamic> map) {
    return SkillModel(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      category: map['category'] ?? 'Programming Languages',
      description: map['description'] ?? '',
      difficulty: map['difficulty'] ?? 'Beginner',
      estimatedLearningTime: map['estimatedLearningTime'] ?? '30 Hours',
      prerequisites: List<String>.from(map['prerequisites'] ?? []),
      relatedSkills: List<String>.from(map['relatedSkills'] ?? []),
      careerPaths: List<String>.from(map['careerPaths'] ?? []),
      relatedBranches: List<String>.from(map['relatedBranches'] ?? []),
      tools: List<String>.from(map['tools'] ?? []),
      whyLearn: map['whyLearn'] ?? '',
      whereUsed: List<String>.from(map['whereUsed'] ?? []),
      beginnerTopics: List<String>.from(map['beginnerTopics'] ?? []),
      intermediateTopics: List<String>.from(map['intermediateTopics'] ?? []),
      advancedTopics: List<String>.from(map['advancedTopics'] ?? []),
      projects: (map['projects'] as List<dynamic>?)
              ?.map((p) => SkillProjectModel.fromMap(p))
              .toList() ??
          [],
      resources: (map['resources'] as List<dynamic>?)
              ?.map((r) => SkillResourceModel.fromMap(r))
              .toList() ??
          [],
      practicePlatforms: List<String>.from(map['practicePlatforms'] ?? ['LeetCode', 'HackerRank']),
      courseModules: (map['courseModules'] as List<dynamic>?)
              ?.map((m) => CourseModuleModel.fromMap(m))
              .toList() ??
          [],
      recommendedCourses: List<String>.from(map['recommendedCourses'] ?? []),
      recommendedVideos: List<String>.from(map['recommendedVideos'] ?? []),
      practiceQuestions: List<String>.from(map['practiceQuestions'] ?? []),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'description': description,
      'difficulty': difficulty,
      'estimatedLearningTime': estimatedLearningTime,
      'prerequisites': prerequisites,
      'relatedSkills': relatedSkills,
      'careerPaths': careerPaths,
      'relatedBranches': relatedBranches,
      'tools': tools,
      'whyLearn': whyLearn,
      'whereUsed': whereUsed,
      'beginnerTopics': beginnerTopics,
      'intermediateTopics': intermediateTopics,
      'advancedTopics': advancedTopics,
      'projects': projects.map((p) => p.toMap()).toList(),
      'resources': resources.map((r) => r.toMap()).toList(),
      'practicePlatforms': practicePlatforms,
      'courseModules': courseModules.map((m) => m.toMap()).toList(),
      'recommendedCourses': recommendedCourses,
      'recommendedVideos': recommendedVideos,
      'practiceQuestions': practiceQuestions,
    };
  }
}
