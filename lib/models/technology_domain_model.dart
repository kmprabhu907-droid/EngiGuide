class TechnologyDomainModel {
  final String id;
  final String name;
  final String description;
  final String whyItMatters;
  final List<String> relatedBranches;
  final List<String> relatedCareerIds;
  final List<String> keySkillIds;
  final List<String> programmingLanguages;
  final List<String> tools;
  final List<String> industryApplications;
  final List<String> learningPath;
  final bool isPopular;
  final bool isEmerging;
  final List<String> relatedDomains;

  TechnologyDomainModel({
    required this.id,
    required this.name,
    required this.description,
    required this.whyItMatters,
    this.relatedBranches = const [],
    this.relatedCareerIds = const [],
    this.keySkillIds = const [],
    this.programmingLanguages = const [],
    this.tools = const [],
    this.industryApplications = const [],
    this.learningPath = const [],
    this.isPopular = false,
    this.isEmerging = false,
    this.relatedDomains = const [],
  });

  factory TechnologyDomainModel.fromMap(Map<String, dynamic> map) {
    return TechnologyDomainModel(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      whyItMatters: map['whyItMatters'] ?? '',
      relatedBranches: List<String>.from(map['relatedBranches'] ?? []),
      relatedCareerIds: List<String>.from(map['relatedCareerIds'] ?? []),
      keySkillIds: List<String>.from(map['keySkillIds'] ?? []),
      programmingLanguages: List<String>.from(map['programmingLanguages'] ?? []),
      tools: List<String>.from(map['tools'] ?? []),
      industryApplications: List<String>.from(map['industryApplications'] ?? []),
      learningPath: List<String>.from(map['learningPath'] ?? []),
      isPopular: map['isPopular'] ?? false,
      isEmerging: map['isEmerging'] ?? false,
      relatedDomains: List<String>.from(map['relatedDomains'] ?? []),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'whyItMatters': whyItMatters,
      'relatedBranches': relatedBranches,
      'relatedCareerIds': relatedCareerIds,
      'keySkillIds': keySkillIds,
      'programmingLanguages': programmingLanguages,
      'tools': tools,
      'industryApplications': industryApplications,
      'learningPath': learningPath,
      'isPopular': isPopular,
      'isEmerging': isEmerging,
      'relatedDomains': relatedDomains,
    };
  }
}
