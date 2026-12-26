enum RoadmapItemStatus { notStarted, inProgress, completed }

enum RoadmapPriority { high, medium, optional }

class RoadmapTopicItemModel {
  final String id;
  final String title;
  final bool isCompleted;

  RoadmapTopicItemModel({
    required this.id,
    required this.title,
    this.isCompleted = false,
  });

  RoadmapTopicItemModel copyWith({bool? isCompleted}) {
    return RoadmapTopicItemModel(
      id: id,
      title: title,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  factory RoadmapTopicItemModel.fromMap(Map<String, dynamic> map) {
    return RoadmapTopicItemModel(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      isCompleted: map['isCompleted'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'isCompleted': isCompleted,
    };
  }
}

class RoadmapMilestoneItemModel {
  final String id;
  final String title;
  final String description;
  final bool isCompleted;

  RoadmapMilestoneItemModel({
    required this.id,
    required this.title,
    required this.description,
    this.isCompleted = false,
  });

  RoadmapMilestoneItemModel copyWith({bool? isCompleted}) {
    return RoadmapMilestoneItemModel(
      id: id,
      title: title,
      description: description,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  factory RoadmapMilestoneItemModel.fromMap(Map<String, dynamic> map) {
    return RoadmapMilestoneItemModel(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      isCompleted: map['isCompleted'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'isCompleted': isCompleted,
    };
  }
}

class RoadmapSkillItemModel {
  final String skillId;
  final String skillName;
  final RoadmapItemStatus status;
  final RoadmapPriority priority;
  final int estimatedHours;
  final List<String> prerequisites;
  final List<RoadmapTopicItemModel> topics;

  RoadmapSkillItemModel({
    required this.skillId,
    required this.skillName,
    this.status = RoadmapItemStatus.notStarted,
    this.priority = RoadmapPriority.high,
    this.estimatedHours = 20,
    this.prerequisites = const [],
    this.topics = const [],
  });

  bool get isCompleted => status == RoadmapItemStatus.completed;

  double get topicProgress {
    if (topics.isEmpty) return isCompleted ? 1.0 : 0.0;
    final done = topics.where((t) => t.isCompleted).length;
    return done / topics.length;
  }

  RoadmapSkillItemModel copyWith({
    RoadmapItemStatus? status,
    RoadmapPriority? priority,
    List<RoadmapTopicItemModel>? topics,
  }) {
    return RoadmapSkillItemModel(
      skillId: skillId,
      skillName: skillName,
      status: status ?? this.status,
      priority: priority ?? this.priority,
      estimatedHours: estimatedHours,
      prerequisites: prerequisites,
      topics: topics ?? this.topics,
    );
  }

  factory RoadmapSkillItemModel.fromMap(Map<String, dynamic> map) {
    return RoadmapSkillItemModel(
      skillId: map['skillId'] ?? '',
      skillName: map['skillName'] ?? '',
      status: _parseStatus(map['status']),
      priority: _parsePriority(map['priority']),
      estimatedHours: map['estimatedHours'] ?? 20,
      prerequisites: List<String>.from(map['prerequisites'] ?? []),
      topics: (map['topics'] as List<dynamic>?)
              ?.map((t) => RoadmapTopicItemModel.fromMap(t))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'skillId': skillId,
      'skillName': skillName,
      'status': status.name,
      'priority': priority.name,
      'estimatedHours': estimatedHours,
      'prerequisites': prerequisites,
      'topics': topics.map((t) => t.toMap()).toList(),
    };
  }

  static RoadmapItemStatus _parseStatus(dynamic val) {
    if (val == 'completed') return RoadmapItemStatus.completed;
    if (val == 'inProgress') return RoadmapItemStatus.inProgress;
    return RoadmapItemStatus.notStarted;
  }

  static RoadmapPriority _parsePriority(dynamic val) {
    if (val == 'medium') return RoadmapPriority.medium;
    if (val == 'optional') return RoadmapPriority.optional;
    return RoadmapPriority.high;
  }
}

class RoadmapPhaseModel {
  final String id;
  final int levelNumber; // 1 to 6
  final String title;
  final String description;
  final String estimatedDuration;
  final List<RoadmapSkillItemModel> skills;
  final List<String> projects;
  final List<RoadmapMilestoneItemModel> milestones;

  RoadmapPhaseModel({
    required this.id,
    required this.levelNumber,
    required this.title,
    required this.description,
    this.estimatedDuration = '2 Weeks',
    this.skills = const [],
    this.projects = const [],
    this.milestones = const [],
  });

  bool get isCompleted {
    final allSkillsDone = skills.isEmpty || skills.every((s) => s.isCompleted);
    final allMilestonesDone = milestones.isEmpty || milestones.every((m) => m.isCompleted);
    return allSkillsDone && allMilestonesDone;
  }

  double get progressPercentage {
    int totalTasks = 0;
    int completedTasks = 0;

    for (final s in skills) {
      if (s.topics.isNotEmpty) {
        totalTasks += s.topics.length;
        completedTasks += s.topics.where((t) => t.isCompleted).length;
      } else {
        totalTasks++;
        if (s.isCompleted) completedTasks++;
      }
    }

    totalTasks += milestones.length;
    completedTasks += milestones.where((m) => m.isCompleted).length;

    if (totalTasks == 0) return 0.0;
    return (completedTasks / totalTasks).clamp(0.0, 1.0);
  }

  RoadmapPhaseModel copyWith({
    List<RoadmapSkillItemModel>? skills,
    List<RoadmapMilestoneItemModel>? milestones,
  }) {
    return RoadmapPhaseModel(
      id: id,
      levelNumber: levelNumber,
      title: title,
      description: description,
      estimatedDuration: estimatedDuration,
      skills: skills ?? this.skills,
      projects: projects,
      milestones: milestones ?? this.milestones,
    );
  }

  factory RoadmapPhaseModel.fromMap(Map<String, dynamic> map) {
    return RoadmapPhaseModel(
      id: map['id'] ?? '',
      levelNumber: map['levelNumber'] ?? 1,
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      estimatedDuration: map['estimatedDuration'] ?? '2 Weeks',
      skills: (map['skills'] as List<dynamic>?)
              ?.map((s) => RoadmapSkillItemModel.fromMap(s))
              .toList() ??
          [],
      projects: List<String>.from(map['projects'] ?? []),
      milestones: (map['milestones'] as List<dynamic>?)
              ?.map((m) => RoadmapMilestoneItemModel.fromMap(m))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'levelNumber': levelNumber,
      'title': title,
      'description': description,
      'estimatedDuration': estimatedDuration,
      'skills': skills.map((s) => s.toMap()).toList(),
      'projects': projects,
      'milestones': milestones.map((m) => m.toMap()).toList(),
    };
  }
}

class PersonalizedRoadmapModel {
  final String roadmapId;
  final String userId;
  final String branchId;
  final String careerId;
  final String domainId;
  final String goalType;
  final String currentLevel;
  final String studyTime;
  final List<String> knownSkills;
  final List<RoadmapPhaseModel> phases;
  final DateTime createdAt;
  final DateTime updatedAt;

  PersonalizedRoadmapModel({
    required this.roadmapId,
    required this.userId,
    required this.branchId,
    required this.careerId,
    required this.domainId,
    required this.goalType,
    required this.currentLevel,
    required this.studyTime,
    this.knownSkills = const [],
    required this.phases,
    required this.createdAt,
    required this.updatedAt,
  });

  int get totalTasksCount {
    int count = 0;
    for (final p in phases) {
      for (final s in p.skills) {
        if (s.topics.isNotEmpty) {
          count += s.topics.length;
        } else {
          count++;
        }
      }
      count += p.milestones.length;
    }
    return count;
  }

  int get completedTasksCount {
    int count = 0;
    for (final p in phases) {
      for (final s in p.skills) {
        if (s.topics.isNotEmpty) {
          count += s.topics.where((t) => t.isCompleted).length;
        } else if (s.isCompleted) {
          count++;
        }
      }
      count += p.milestones.where((m) => m.isCompleted).length;
    }
    return count;
  }

  double get overallProgress {
    final total = totalTasksCount;
    if (total == 0) return 0.0;
    return (completedTasksCount / total).clamp(0.0, 1.0);
  }

  int get estimatedTotalHours {
    int hours = 0;
    for (final p in phases) {
      for (final s in p.skills) {
        if (!s.isCompleted) {
          hours += s.estimatedHours;
        }
      }
    }
    return hours > 0 ? hours : 20;
  }

  int get estimatedTotalDays {
    double dailyHours = 2.0;
    if (studyTime.contains('30 min')) dailyHours = 0.5;
    if (studyTime.contains('1 hour')) dailyHours = 1.0;
    if (studyTime.contains('2 hour')) dailyHours = 2.0;
    if (studyTime.contains('3 hour')) dailyHours = 3.0;
    if (studyTime.contains('4+ hour')) dailyHours = 4.0;

    return (estimatedTotalHours / dailyHours).ceil();
  }

  PersonalizedRoadmapModel copyWith({
    List<RoadmapPhaseModel>? phases,
    DateTime? updatedAt,
  }) {
    return PersonalizedRoadmapModel(
      roadmapId: roadmapId,
      userId: userId,
      branchId: branchId,
      careerId: careerId,
      domainId: domainId,
      goalType: goalType,
      currentLevel: currentLevel,
      studyTime: studyTime,
      knownSkills: knownSkills,
      phases: phases ?? this.phases,
      createdAt: createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }

  factory PersonalizedRoadmapModel.fromMap(Map<String, dynamic> map) {
    return PersonalizedRoadmapModel(
      roadmapId: map['roadmapId'] ?? '',
      userId: map['userId'] ?? '',
      branchId: map['branchId'] ?? '',
      careerId: map['careerId'] ?? '',
      domainId: map['domainId'] ?? '',
      goalType: map['goalType'] ?? 'Job',
      currentLevel: map['currentLevel'] ?? 'Beginner',
      studyTime: map['studyTime'] ?? '2 hours/day',
      knownSkills: List<String>.from(map['knownSkills'] ?? []),
      phases: (map['phases'] as List<dynamic>?)
              ?.map((p) => RoadmapPhaseModel.fromMap(p))
              .toList() ??
          [],
      createdAt: map['createdAt'] != null
          ? DateTime.tryParse(map['createdAt']) ?? DateTime.now()
          : DateTime.now(),
      updatedAt: map['updatedAt'] != null
          ? DateTime.tryParse(map['updatedAt']) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'roadmapId': roadmapId,
      'userId': userId,
      'branchId': branchId,
      'careerId': careerId,
      'domainId': domainId,
      'goalType': goalType,
      'currentLevel': currentLevel,
      'studyTime': studyTime,
      'knownSkills': knownSkills,
      'phases': phases.map((p) => p.toMap()).toList(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }
}
