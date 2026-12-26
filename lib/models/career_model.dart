class CareerModel {
  final String id;
  final String name;
  final String category; // 9 major groups
  final String description;
  final List<String> whatTheyDo;
  final List<String> relatedBranches;
  final List<String> relatedDomains;
  final List<String> requiredSkills;
  final List<String> recommendedSkills;
  final List<String> programmingLanguages;
  final List<String> tools;
  final List<String> beginnerSkills;
  final List<String> intermediateSkills;
  final List<String> advancedSkills;
  final List<String> recommendedCourses;
  final List<String> recommendedProjects;
  final List<String> interviewTopics;
  final List<String> portfolioRequirements;
  final List<String> higherStudyOptions;
  final List<String> relatedCareers;
  final List<String> careerPrerequisites;
  final String mathStatisticsRequirements;
  final Map<String, int> skillPriorityMatrix; // 1 to 5 priority score
  final String salaryRange;

  CareerModel({
    required this.id,
    required this.name,
    required this.category,
    required this.description,
    this.whatTheyDo = const [],
    this.relatedBranches = const [],
    this.relatedDomains = const [],
    this.requiredSkills = const [],
    this.recommendedSkills = const [],
    this.programmingLanguages = const [],
    this.tools = const [],
    this.beginnerSkills = const [],
    this.intermediateSkills = const [],
    this.advancedSkills = const [],
    this.recommendedCourses = const [],
    this.recommendedProjects = const [],
    this.interviewTopics = const [],
    this.portfolioRequirements = const [],
    this.higherStudyOptions = const [],
    this.relatedCareers = const [],
    this.careerPrerequisites = const [],
    this.mathStatisticsRequirements = 'Standard engineering mathematics and problem solving foundations.',
    this.skillPriorityMatrix = const {},
    this.salaryRange = 'Competitive industry standard',
  });

  factory CareerModel.fromMap(Map<String, dynamic> map) {
    return CareerModel(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      category: map['category'] ?? 'Software & Development',
      description: map['description'] ?? '',
      whatTheyDo: List<String>.from(map['whatTheyDo'] ?? []),
      relatedBranches: List<String>.from(map['relatedBranches'] ?? []),
      relatedDomains: List<String>.from(map['relatedDomains'] ?? []),
      requiredSkills: List<String>.from(map['requiredSkills'] ?? []),
      recommendedSkills: List<String>.from(map['recommendedSkills'] ?? []),
      programmingLanguages: List<String>.from(map['programmingLanguages'] ?? []),
      tools: List<String>.from(map['tools'] ?? []),
      beginnerSkills: List<String>.from(map['beginnerSkills'] ?? []),
      intermediateSkills: List<String>.from(map['intermediateSkills'] ?? []),
      advancedSkills: List<String>.from(map['advancedSkills'] ?? []),
      recommendedCourses: List<String>.from(map['recommendedCourses'] ?? []),
      recommendedProjects: List<String>.from(map['recommendedProjects'] ?? []),
      interviewTopics: List<String>.from(map['interviewTopics'] ?? []),
      portfolioRequirements: List<String>.from(map['portfolioRequirements'] ?? []),
      higherStudyOptions: List<String>.from(map['higherStudyOptions'] ?? []),
      relatedCareers: List<String>.from(map['relatedCareers'] ?? []),
      careerPrerequisites: List<String>.from(map['careerPrerequisites'] ?? []),
      mathStatisticsRequirements: map['mathStatisticsRequirements'] ?? 'Standard engineering mathematics.',
      skillPriorityMatrix: Map<String, int>.from(map['skillPriorityMatrix'] ?? {}),
      salaryRange: map['salaryRange'] ?? 'Competitive industry standard',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'description': description,
      'whatTheyDo': whatTheyDo,
      'relatedBranches': relatedBranches,
      'relatedDomains': relatedDomains,
      'requiredSkills': requiredSkills,
      'recommendedSkills': recommendedSkills,
      'programmingLanguages': programmingLanguages,
      'tools': tools,
      'beginnerSkills': beginnerSkills,
      'intermediateSkills': intermediateSkills,
      'advancedSkills': advancedSkills,
      'recommendedCourses': recommendedCourses,
      'recommendedProjects': recommendedProjects,
      'interviewTopics': interviewTopics,
      'portfolioRequirements': portfolioRequirements,
      'higherStudyOptions': higherStudyOptions,
      'relatedCareers': relatedCareers,
      'careerPrerequisites': careerPrerequisites,
      'mathStatisticsRequirements': mathStatisticsRequirements,
      'skillPriorityMatrix': skillPriorityMatrix,
      'salaryRange': salaryRange,
    };
  }
}
