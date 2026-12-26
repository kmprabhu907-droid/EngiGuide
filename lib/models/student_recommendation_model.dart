class StudentRecommendation {
  final String id;
  final String title;
  final String description;
  final String category; // 'learning', 'prerequisite', 'roadmap', 'weak_skill', 'project', 'practice', 'career'
  final int priority; // 1 (highest) to 7 (lowest)
  final String reason;
  final String actionType; // 'continue_learning', 'open_skill', 'open_roadmap', 'open_project', 'practice_quiz', 'choose_career'
  final String destination;
  final String? relatedSkill;
  final String? relatedCareer;
  final double progress; // 0.0 to 1.0
  final List<String> prerequisites;
  final String estimatedEffort;
  final String actionLabel;

  const StudentRecommendation({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.priority,
    required this.reason,
    required this.actionType,
    required this.destination,
    this.relatedSkill,
    this.relatedCareer,
    this.progress = 0.0,
    this.prerequisites = const [],
    this.estimatedEffort = '30-45 mins',
    this.actionLabel = 'Continue',
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'category': category,
      'priority': priority,
      'reason': reason,
      'actionType': actionType,
      'destination': destination,
      'relatedSkill': relatedSkill,
      'relatedCareer': relatedCareer,
      'progress': progress,
      'prerequisites': prerequisites,
      'estimatedEffort': estimatedEffort,
      'actionLabel': actionLabel,
    };
  }

  factory StudentRecommendation.fromMap(Map<String, dynamic> map) {
    return StudentRecommendation(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      category: map['category'] ?? 'learning',
      priority: map['priority'] ?? 5,
      reason: map['reason'] ?? '',
      actionType: map['actionType'] ?? 'continue_learning',
      destination: map['destination'] ?? '',
      relatedSkill: map['relatedSkill'],
      relatedCareer: map['relatedCareer'],
      progress: (map['progress'] as num?)?.toDouble() ?? 0.0,
      prerequisites: List<String>.from(map['prerequisites'] ?? []),
      estimatedEffort: map['estimatedEffort'] ?? '30-45 mins',
      actionLabel: map['actionLabel'] ?? 'Continue',
    );
  }
}

class StudentIntelligenceScore {
  final String targetCareer;
  final double careerProgressPercentage; // 0.0 to 100.0
  final int completedSkillsCount;
  final int totalSkillsCount;
  final int completedRoadmapSteps;
  final int totalRoadmapSteps;
  final int completedProjectsCount;
  final int targetProjectsCount;
  final String calculationExplanation;
  final bool hasSufficientData;

  const StudentIntelligenceScore({
    this.targetCareer = '',
    this.careerProgressPercentage = 0.0,
    this.completedSkillsCount = 0,
    this.totalSkillsCount = 0,
    this.completedRoadmapSteps = 0,
    this.totalRoadmapSteps = 0,
    this.completedProjectsCount = 0,
    this.targetProjectsCount = 0,
    this.calculationExplanation = 'Insufficient progress records to compute readiness score.',
    this.hasSufficientData = false,
  });

  int get overallScore => careerProgressPercentage.round();
  String get formulaBreakdown => calculationExplanation;

  Map<String, dynamic> toMap() {
    return {
      'targetCareer': targetCareer,
      'careerProgressPercentage': careerProgressPercentage,
      'completedSkillsCount': completedSkillsCount,
      'totalSkillsCount': totalSkillsCount,
      'completedRoadmapSteps': completedRoadmapSteps,
      'totalRoadmapSteps': totalRoadmapSteps,
      'completedProjectsCount': completedProjectsCount,
      'targetProjectsCount': targetProjectsCount,
      'calculationExplanation': calculationExplanation,
      'hasSufficientData': hasSufficientData,
    };
  }

  factory StudentIntelligenceScore.fromMap(Map<String, dynamic> map) {
    return StudentIntelligenceScore(
      targetCareer: map['targetCareer'] ?? '',
      careerProgressPercentage: (map['careerProgressPercentage'] as num?)?.toDouble() ?? 0.0,
      completedSkillsCount: map['completedSkillsCount'] ?? 0,
      totalSkillsCount: map['totalSkillsCount'] ?? 0,
      completedRoadmapSteps: map['completedRoadmapSteps'] ?? 0,
      totalRoadmapSteps: map['totalRoadmapSteps'] ?? 0,
      completedProjectsCount: map['completedProjectsCount'] ?? 0,
      targetProjectsCount: map['targetProjectsCount'] ?? 0,
      calculationExplanation: map['calculationExplanation'] ?? '',
      hasSufficientData: map['hasSufficientData'] ?? false,
    );
  }
}

class StudentSkillGap {
  final String skillName;
  final String skillId;
  final bool isMissing;
  final bool isCompleted;
  final int priority;
  final String reason;

  const StudentSkillGap({
    required this.skillName,
    required this.skillId,
    required this.isMissing,
    required this.isCompleted,
    this.priority = 1,
    required this.reason,
  });

  Map<String, dynamic> toMap() {
    return {
      'skillName': skillName,
      'skillId': skillId,
      'isMissing': isMissing,
      'isCompleted': isCompleted,
      'priority': priority,
      'reason': reason,
    };
  }

  factory StudentSkillGap.fromMap(Map<String, dynamic> map) {
    return StudentSkillGap(
      skillName: map['skillName'] ?? '',
      skillId: map['skillId'] ?? '',
      isMissing: map['isMissing'] ?? false,
      isCompleted: map['isCompleted'] ?? false,
      priority: map['priority'] ?? 1,
      reason: map['reason'] ?? '',
    );
  }
}

class StudentIntelligenceOutput {
  final StudentRecommendation? nextBestAction;
  final List<StudentRecommendation> topRecommendations;
  final StudentIntelligenceScore score;
  final List<StudentSkillGap> skillGaps;
  final bool isEmptyState;
  final String? emptyStateMessage;

  const StudentIntelligenceOutput({
    this.nextBestAction,
    this.topRecommendations = const [],
    this.score = const StudentIntelligenceScore(),
    this.skillGaps = const [],
    this.isEmptyState = false,
    this.emptyStateMessage,
  });

  List<StudentSkillGap> get missingSkills => skillGaps.where((g) => g.isMissing).toList();
  List<StudentSkillGap> get strongSkills => skillGaps.where((g) => g.isCompleted).toList();
  List<StudentRecommendation> get recommendations => [
        if (nextBestAction != null) nextBestAction!,
        ...topRecommendations,
      ];

  Map<String, dynamic> toMap() {
    return {
      'nextBestAction': nextBestAction?.toMap(),
      'topRecommendations': topRecommendations.map((r) => r.toMap()).toList(),
      'score': score.toMap(),
      'skillGaps': skillGaps.map((g) => g.toMap()).toList(),
      'isEmptyState': isEmptyState,
      'emptyStateMessage': emptyStateMessage,
    };
  }

  factory StudentIntelligenceOutput.fromMap(Map<String, dynamic> map) {
    return StudentIntelligenceOutput(
      nextBestAction: map['nextBestAction'] != null
          ? StudentRecommendation.fromMap(Map<String, dynamic>.from(map['nextBestAction']))
          : null,
      topRecommendations: (map['topRecommendations'] as List<dynamic>?)
              ?.map((r) => StudentRecommendation.fromMap(Map<String, dynamic>.from(r)))
              .toList() ??
          const [],
      score: map['score'] != null
          ? StudentIntelligenceScore.fromMap(Map<String, dynamic>.from(map['score']))
          : const StudentIntelligenceScore(),
      skillGaps: (map['skillGaps'] as List<dynamic>?)
              ?.map((g) => StudentSkillGap.fromMap(Map<String, dynamic>.from(g)))
              .toList() ??
          const [],
      isEmptyState: map['isEmptyState'] ?? false,
      emptyStateMessage: map['emptyStateMessage'],
    );
  }
}
