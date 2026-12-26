class BranchModel {
  final String id;
  final String name;
  final String shortName;
  final String category;
  final String description;
  final List<String> whatYouStudy;
  final List<String> coreSubjects;
  final List<String> importantSkills;
  final List<String> programmingLanguages;
  final List<String> softwareTools;
  final List<String> careerDomains;
  final List<String> careerPaths; // Exhaustive multiple career trajectories
  final List<String> jobRoles;
  final List<String> industries; // Industry sectors where graduates work
  final List<String> higherStudyOptions;
  final List<String> governmentPublicSector; // PSU & government opportunities (GATE, ISRO, BARC, DRDO, etc.)
  final List<String> industryApplications;
  final String difficultyLevel; // 'Beginner', 'Intermediate', 'Advanced'
  final String futureScope;
  final String salaryRange;
  final List<String> topRecruiters;
  final List<String> recommendedProjects;
  final List<String> recommendedCertifications;
  final List<String> beginnerSkills;
  final List<String> intermediateSkills;
  final List<String> advancedSkills;
  final List<String> recommendedLearningResources;
  final List<String> relatedBranches;
  final List<String> popularEntranceExams;
  final List<String> roadmapSkills;
  final String mathRequirement; // 'Moderate', 'High', 'Very High'
  final String codingRequirement; // 'None to Basic', 'Moderate', 'High', 'Intensive'
  final String iconName;
  final bool isPopular;
  final bool isEmerging;

  // Backward compatibility fields
  final String recommendedRoadmapId;
  final List<String> recommendedCourses;
  final List<String> recommendedVideos;

  BranchModel({
    required this.id,
    required this.name,
    required this.shortName,
    required this.category,
    required this.description,
    required this.whatYouStudy,
    required this.coreSubjects,
    required this.importantSkills,
    required this.programmingLanguages,
    required this.softwareTools,
    required this.careerDomains,
    List<String> careerPaths = const [],
    required this.jobRoles,
    this.industries = const [],
    required this.higherStudyOptions,
    this.governmentPublicSector = const ['GATE Exam', 'PSU Recruitment (IOCL, NTPC, ONGC, BHEL, ISRO, DRDO)', 'State PSC Engineering Services', 'Indian Engineering Services (IES)'],
    required this.industryApplications,
    required this.difficultyLevel,
    required this.futureScope,
    required this.salaryRange,
    required this.topRecruiters,
    required this.recommendedProjects,
    required this.recommendedCertifications,
    this.beginnerSkills = const [],
    this.intermediateSkills = const [],
    this.advancedSkills = const [],
    this.recommendedLearningResources = const [],
    required this.relatedBranches,
    this.popularEntranceExams = const ['JEE Main', 'JEE Advanced', 'GATE', 'State CETs', 'BITSAT'],
    this.roadmapSkills = const [],
    this.mathRequirement = 'High',
    this.codingRequirement = 'Moderate',
    this.iconName = 'school',
    this.isPopular = false,
    this.isEmerging = false,
    this.recommendedRoadmapId = '',
    this.recommendedCourses = const [],
    this.recommendedVideos = const [],
  }) : careerPaths = careerPaths.isNotEmpty ? careerPaths : jobRoles;

  // Backward-compatibility getters
  String get code => shortName;
  List<String> get whatStudentsLearn => whatYouStudy;
  List<String> get requiredProgrammingSkills => programmingLanguages;
  List<String> get relatedBranchCodes => relatedBranches;

  factory BranchModel.fromMap(Map<String, dynamic> map) {
    return BranchModel(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      shortName: map['shortName'] ?? map['code'] ?? '',
      category: map['category'] ?? 'Core Engineering',
      description: map['description'] ?? '',
      whatYouStudy: List<String>.from(map['whatYouStudy'] ?? map['whatStudentsLearn'] ?? []),
      coreSubjects: List<String>.from(map['coreSubjects'] ?? []),
      importantSkills: List<String>.from(map['importantSkills'] ?? []),
      programmingLanguages: List<String>.from(map['programmingLanguages'] ?? map['requiredProgrammingSkills'] ?? []),
      softwareTools: List<String>.from(map['softwareTools'] ?? []),
      careerDomains: List<String>.from(map['careerDomains'] ?? map['careerOpportunities'] ?? []),
      careerPaths: List<String>.from(map['careerPaths'] ?? []),
      jobRoles: List<String>.from(map['jobRoles'] ?? []),
      industries: List<String>.from(map['industries'] ?? []),
      higherStudyOptions: List<String>.from(map['higherStudyOptions'] ?? []),
      governmentPublicSector: List<String>.from(map['governmentPublicSector'] ?? []),
      industryApplications: List<String>.from(map['industryApplications'] ?? []),
      difficultyLevel: map['difficultyLevel'] ?? 'Intermediate',
      futureScope: map['futureScope'] ?? 'High market demand with continuous industrial application.',
      salaryRange: map['salaryRange'] ?? 'Entry: Competitive; Experienced: High Growth',
      topRecruiters: List<String>.from(map['topRecruiters'] ?? []),
      recommendedProjects: List<String>.from(map['recommendedProjects'] ?? []),
      recommendedCertifications: List<String>.from(map['recommendedCertifications'] ?? []),
      beginnerSkills: List<String>.from(map['beginnerSkills'] ?? []),
      intermediateSkills: List<String>.from(map['intermediateSkills'] ?? []),
      advancedSkills: List<String>.from(map['advancedSkills'] ?? []),
      recommendedLearningResources: List<String>.from(map['recommendedLearningResources'] ?? []),
      relatedBranches: List<String>.from(map['relatedBranches'] ?? map['relatedBranchCodes'] ?? []),
      popularEntranceExams: List<String>.from(map['popularEntranceExams'] ?? ['JEE Main', 'GATE']),
      roadmapSkills: List<String>.from(map['roadmapSkills'] ?? []),
      mathRequirement: map['mathRequirement'] ?? 'High',
      codingRequirement: map['codingRequirement'] ?? 'Moderate',
      iconName: map['iconName'] ?? 'school',
      isPopular: map['isPopular'] ?? false,
      isEmerging: map['isEmerging'] ?? false,
      recommendedRoadmapId: map['recommendedRoadmapId'] ?? '',
      recommendedCourses: List<String>.from(map['recommendedCourses'] ?? []),
      recommendedVideos: List<String>.from(map['recommendedVideos'] ?? []),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'shortName': shortName,
      'code': shortName,
      'category': category,
      'description': description,
      'whatYouStudy': whatYouStudy,
      'whatStudentsLearn': whatYouStudy,
      'coreSubjects': coreSubjects,
      'importantSkills': importantSkills,
      'programmingLanguages': programmingLanguages,
      'requiredProgrammingSkills': programmingLanguages,
      'softwareTools': softwareTools,
      'careerDomains': careerDomains,
      'careerPaths': careerPaths,
      'jobRoles': jobRoles,
      'industries': industries,
      'higherStudyOptions': higherStudyOptions,
      'governmentPublicSector': governmentPublicSector,
      'industryApplications': industryApplications,
      'difficultyLevel': difficultyLevel,
      'futureScope': futureScope,
      'salaryRange': salaryRange,
      'topRecruiters': topRecruiters,
      'recommendedProjects': recommendedProjects,
      'recommendedCertifications': recommendedCertifications,
      'beginnerSkills': beginnerSkills,
      'intermediateSkills': intermediateSkills,
      'advancedSkills': advancedSkills,
      'recommendedLearningResources': recommendedLearningResources,
      'relatedBranches': relatedBranches,
      'relatedBranchCodes': relatedBranches,
      'popularEntranceExams': popularEntranceExams,
      'roadmapSkills': roadmapSkills,
      'mathRequirement': mathRequirement,
      'codingRequirement': codingRequirement,
      'iconName': iconName,
      'isPopular': isPopular,
      'isEmerging': isEmerging,
      'recommendedRoadmapId': recommendedRoadmapId,
      'recommendedCourses': recommendedCourses,
      'recommendedVideos': recommendedVideos,
    };
  }
}
