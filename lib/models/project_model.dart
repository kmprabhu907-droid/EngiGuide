class ProjectMilestoneModel {
  final String id;
  final String title;
  final String description;
  final String status; // 'notStarted', 'inProgress', 'completed'
  final List<String> tasks;

  ProjectMilestoneModel({
    required this.id,
    required this.title,
    required this.description,
    this.status = 'notStarted',
    this.tasks = const [],
  });

  bool get isCompleted => status == 'completed';
  bool get isInProgress => status == 'inProgress';

  ProjectMilestoneModel copyWith({
    String? id,
    String? title,
    String? description,
    String? status,
    List<String>? tasks,
  }) {
    return ProjectMilestoneModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      status: status ?? this.status,
      tasks: tasks ?? this.tasks,
    );
  }

  factory ProjectMilestoneModel.fromMap(Map<String, dynamic> map) {
    return ProjectMilestoneModel(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      status: map['status'] ?? 'notStarted',
      tasks: List<String>.from(map['tasks'] ?? []),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'status': status,
      'tasks': tasks,
    };
  }
}

class PortfolioProjectModel {
  final String id;
  final String projectId;
  final String title;
  final String description;
  final List<String> technologies;
  final List<String> skills;
  final String githubUrl;
  final String? demoUrl;
  final String completedAt;
  final Map<String, bool> qualityChecklist;

  PortfolioProjectModel({
    required this.id,
    this.projectId = '',
    required this.title,
    required this.description,
    this.technologies = const [],
    this.skills = const [],
    required this.githubUrl,
    this.demoUrl,
    required this.completedAt,
    this.qualityChecklist = const {},
  });

  factory PortfolioProjectModel.fromMap(Map<String, dynamic> map) {
    return PortfolioProjectModel(
      id: map['id'] ?? '',
      projectId: map['projectId'] ?? '',
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      technologies: List<String>.from(map['technologies'] ?? []),
      skills: List<String>.from(map['skills'] ?? []),
      githubUrl: map['githubUrl'] ?? '',
      demoUrl: map['demoUrl'],
      completedAt: map['completedAt'] ?? '',
      qualityChecklist: Map<String, bool>.from(map['qualityChecklist'] ?? {}),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'projectId': projectId,
      'title': title,
      'description': description,
      'technologies': technologies,
      'skills': skills,
      'githubUrl': githubUrl,
      'demoUrl': demoUrl,
      'completedAt': completedAt,
      'qualityChecklist': qualityChecklist,
    };
  }
}

class ProjectModel {
  final String id;
  final String title;
  final String shortDescription;
  final String fullDescription;
  final String category; // One of the 22 categories
  final String difficulty; // Beginner, Intermediate, Advanced, Expert
  final String estimatedTime; // e.g. '15-20 hours'
  final List<String> requiredSkills;
  final List<String> recommendedSkills;
  final List<String> relatedBranches;
  final List<String> relatedCareers;
  final List<String> relatedDomains;
  final List<String> prerequisites;
  final List<String> technologies;
  final List<String> learningObjectives;
  final List<String> features;
  final List<ProjectMilestoneModel> milestones;
  final List<String> deliverables;
  final String expectedOutput;
  final List<String> resources;
  final String? githubTemplate;
  final String? documentation;
  final String status; // Not Started, In Progress, Completed
  final List<String> sourceReferences;
  final bool isBookmarked;

  ProjectModel({
    required this.id,
    required this.title,
    String? shortDescription,
    String? fullDescription,
    String? description,
    required this.category,
    required this.difficulty,
    this.estimatedTime = '15-25 Hours',
    List<String>? requiredSkills,
    List<String>? skillsLearned,
    this.recommendedSkills = const [],
    this.relatedBranches = const ['CSE', 'ISE', 'ECE'],
    this.relatedCareers = const ['Software Developer'],
    this.relatedDomains = const ['Software Engineering'],
    this.prerequisites = const ['Basic Programming Syntax'],
    required this.technologies,
    List<String>? learningObjectives,
    List<String>? objectives,
    required this.features,
    List<ProjectMilestoneModel>? milestones,
    List<String>? implementationSteps,
    this.deliverables = const ['Clean GitHub Repository with README and Architecture Diagram'],
    this.expectedOutput = 'A fully functional project meeting all feature specifications with test cases and documentation.',
    this.resources = const [],
    this.githubTemplate,
    this.documentation,
    this.status = 'Not Started',
    this.sourceReferences = const [],
    this.isBookmarked = false,
  })  : shortDescription = shortDescription ?? (description ?? ''),
        fullDescription = fullDescription ?? (description ?? shortDescription ?? ''),
        requiredSkills = requiredSkills ?? skillsLearned ?? technologies,
        learningObjectives = learningObjectives ?? objectives ?? ['Master core concepts and implement working prototype.'],
        milestones = milestones ??
            (implementationSteps != null
                ? implementationSteps.asMap().entries.map((e) {
                    return ProjectMilestoneModel(
                      id: 'step_${e.key + 1}',
                      title: e.value,
                      description: 'Implement: ${e.value}',
                      status: 'notStarted',
                    );
                  }).toList()
                : [
                    ProjectMilestoneModel(id: 'm1', title: 'Problem Analysis & Architecture Design', description: 'Define requirements and design module architecture.'),
                    ProjectMilestoneModel(id: 'm2', title: 'Core Implementation', description: 'Implement primary application logic and data pipelines.'),
                    ProjectMilestoneModel(id: 'm3', title: 'Testing, Documentation & GitHub Publication', description: 'Verify test cases, write comprehensive README, and commit to GitHub.'),
                  ]);

  // Backward compatibility getters
  String get description => fullDescription.isNotEmpty ? fullDescription : shortDescription;
  List<String> get objectives => learningObjectives;
  List<String> get skillsLearned => requiredSkills;
  List<String> get implementationSteps => milestones.map((m) => m.title).toList();

  int get completedMilestonesCount => milestones.where((m) => m.isCompleted).length;
  int get totalMilestonesCount => milestones.length;
  double get progressPercentage => totalMilestonesCount > 0 ? completedMilestonesCount / totalMilestonesCount : 0.0;

  ProjectModel copyWith({
    String? id,
    String? title,
    String? shortDescription,
    String? fullDescription,
    String? category,
    String? difficulty,
    String? estimatedTime,
    List<String>? requiredSkills,
    List<String>? recommendedSkills,
    List<String>? relatedBranches,
    List<String>? relatedCareers,
    List<String>? relatedDomains,
    List<String>? prerequisites,
    List<String>? technologies,
    List<String>? learningObjectives,
    List<String>? features,
    List<ProjectMilestoneModel>? milestones,
    List<String>? deliverables,
    String? expectedOutput,
    List<String>? resources,
    String? githubTemplate,
    String? documentation,
    String? status,
    List<String>? sourceReferences,
    bool? isBookmarked,
  }) {
    return ProjectModel(
      id: id ?? this.id,
      title: title ?? this.title,
      shortDescription: shortDescription ?? this.shortDescription,
      fullDescription: fullDescription ?? this.fullDescription,
      category: category ?? this.category,
      difficulty: difficulty ?? this.difficulty,
      estimatedTime: estimatedTime ?? this.estimatedTime,
      requiredSkills: requiredSkills ?? this.requiredSkills,
      recommendedSkills: recommendedSkills ?? this.recommendedSkills,
      relatedBranches: relatedBranches ?? this.relatedBranches,
      relatedCareers: relatedCareers ?? this.relatedCareers,
      relatedDomains: relatedDomains ?? this.relatedDomains,
      prerequisites: prerequisites ?? this.prerequisites,
      technologies: technologies ?? this.technologies,
      learningObjectives: learningObjectives ?? this.learningObjectives,
      features: features ?? this.features,
      milestones: milestones ?? this.milestones,
      deliverables: deliverables ?? this.deliverables,
      expectedOutput: expectedOutput ?? this.expectedOutput,
      resources: resources ?? this.resources,
      githubTemplate: githubTemplate ?? this.githubTemplate,
      documentation: documentation ?? this.documentation,
      status: status ?? this.status,
      sourceReferences: sourceReferences ?? this.sourceReferences,
      isBookmarked: isBookmarked ?? this.isBookmarked,
    );
  }

  factory ProjectModel.fromMap(Map<String, dynamic> map, [String? docId]) {
    final id = docId ?? map['id'] ?? '';
    return ProjectModel(
      id: id,
      title: map['title'] ?? '',
      shortDescription: map['shortDescription'],
      fullDescription: map['fullDescription'],
      description: map['description'],
      category: map['category'] ?? 'Programming',
      difficulty: map['difficulty'] ?? 'Beginner',
      estimatedTime: map['estimatedTime'] ?? '20 Hours',
      requiredSkills: List<String>.from(map['requiredSkills'] ?? map['skillsLearned'] ?? []),
      recommendedSkills: List<String>.from(map['recommendedSkills'] ?? []),
      relatedBranches: List<String>.from(map['relatedBranches'] ?? []),
      relatedCareers: List<String>.from(map['relatedCareers'] ?? []),
      relatedDomains: List<String>.from(map['relatedDomains'] ?? []),
      prerequisites: List<String>.from(map['prerequisites'] ?? []),
      technologies: List<String>.from(map['technologies'] ?? []),
      learningObjectives: List<String>.from(map['learningObjectives'] ?? map['objectives'] ?? []),
      features: List<String>.from(map['features'] ?? []),
      milestones: (map['milestones'] as List<dynamic>?)
              ?.map((m) => ProjectMilestoneModel.fromMap(m))
              .toList() ??
          (map['implementationSteps'] as List<dynamic>?)
              ?.asMap()
              .entries
              .map((e) => ProjectMilestoneModel(
                    id: 'step_${e.key + 1}',
                    title: e.value.toString(),
                    description: 'Implement ${e.value}',
                  ))
              .toList() ??
          [],
      deliverables: List<String>.from(map['deliverables'] ?? []),
      expectedOutput: map['expectedOutput'] ?? '',
      resources: List<String>.from(map['resources'] ?? []),
      githubTemplate: map['githubTemplate'],
      documentation: map['documentation'],
      status: map['status'] ?? 'Not Started',
      sourceReferences: List<String>.from(map['sourceReferences'] ?? []),
      isBookmarked: map['isBookmarked'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'shortDescription': shortDescription,
      'fullDescription': fullDescription,
      'description': description,
      'category': category,
      'difficulty': difficulty,
      'estimatedTime': estimatedTime,
      'requiredSkills': requiredSkills,
      'skillsLearned': requiredSkills,
      'recommendedSkills': recommendedSkills,
      'relatedBranches': relatedBranches,
      'relatedCareers': relatedCareers,
      'relatedDomains': relatedDomains,
      'prerequisites': prerequisites,
      'technologies': technologies,
      'learningObjectives': learningObjectives,
      'objectives': learningObjectives,
      'features': features,
      'milestones': milestones.map((m) => m.toMap()).toList(),
      'implementationSteps': implementationSteps,
      'deliverables': deliverables,
      'expectedOutput': expectedOutput,
      'resources': resources,
      'githubTemplate': githubTemplate,
      'documentation': documentation,
      'status': status,
      'sourceReferences': sourceReferences,
      'isBookmarked': isBookmarked,
    };
  }
}
