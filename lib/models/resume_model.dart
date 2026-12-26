class ResumeEducation {
  final String institution;
  final String degree;
  final String branch;
  final String startYear;
  final String endYear;
  final String cgpaOrPercentage;
  final String coursework;

  const ResumeEducation({
    required this.institution,
    required this.degree,
    this.branch = '',
    this.startYear = '',
    this.endYear = '',
    this.cgpaOrPercentage = '',
    this.coursework = '',
  });

  factory ResumeEducation.fromMap(Map<String, dynamic> map) {
    return ResumeEducation(
      institution: map['institution'] ?? map['collegeName'] ?? '',
      degree: map['degree'] ?? '',
      branch: map['branch'] ?? '',
      startYear: map['startYear'] ?? '',
      endYear: map['endYear'] ?? '',
      cgpaOrPercentage: map['cgpaOrPercentage'] ?? map['cgpa'] ?? '',
      coursework: map['coursework'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'institution': institution,
      'degree': degree,
      'branch': branch,
      'startYear': startYear,
      'endYear': endYear,
      'cgpaOrPercentage': cgpaOrPercentage,
      'coursework': coursework,
    };
  }

  ResumeEducation copyWith({
    String? institution,
    String? degree,
    String? branch,
    String? startYear,
    String? endYear,
    String? cgpaOrPercentage,
    String? coursework,
  }) {
    return ResumeEducation(
      institution: institution ?? this.institution,
      degree: degree ?? this.degree,
      branch: branch ?? this.branch,
      startYear: startYear ?? this.startYear,
      endYear: endYear ?? this.endYear,
      cgpaOrPercentage: cgpaOrPercentage ?? this.cgpaOrPercentage,
      coursework: coursework ?? this.coursework,
    );
  }
}

class ResumeExperience {
  final String company;
  final String role;
  final String startDate;
  final String endDate;
  final String description;
  final String achievements;

  const ResumeExperience({
    required this.company,
    required this.role,
    this.startDate = '',
    this.endDate = '',
    this.description = '',
    this.achievements = '',
  });

  factory ResumeExperience.fromMap(Map<String, dynamic> map) {
    return ResumeExperience(
      company: map['company'] ?? map['organization'] ?? '',
      role: map['role'] ?? '',
      startDate: map['startDate'] ?? '',
      endDate: map['endDate'] ?? '',
      description: map['description'] ?? '',
      achievements: map['achievements'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'company': company,
      'role': role,
      'startDate': startDate,
      'endDate': endDate,
      'description': description,
      'achievements': achievements,
    };
  }

  ResumeExperience copyWith({
    String? company,
    String? role,
    String? startDate,
    String? endDate,
    String? description,
    String? achievements,
  }) {
    return ResumeExperience(
      company: company ?? this.company,
      role: role ?? this.role,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      description: description ?? this.description,
      achievements: achievements ?? this.achievements,
    );
  }
}

class ResumeProject {
  final String title;
  final String description;
  final String technologies;
  final String role;
  final String date;
  final String githubUrl;
  final String demoUrl;
  final String keyContributions;

  const ResumeProject({
    required this.title,
    this.description = '',
    this.technologies = '',
    this.role = '',
    this.date = '',
    this.githubUrl = '',
    this.demoUrl = '',
    this.keyContributions = '',
  });

  factory ResumeProject.fromMap(Map<String, dynamic> map) {
    return ResumeProject(
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      technologies: map['technologies'] ?? map['tech'] ?? '',
      role: map['role'] ?? '',
      date: map['date'] ?? '',
      githubUrl: map['githubUrl'] ?? '',
      demoUrl: map['demoUrl'] ?? '',
      keyContributions: map['keyContributions'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'technologies': technologies,
      'role': role,
      'date': date,
      'githubUrl': githubUrl,
      'demoUrl': demoUrl,
      'keyContributions': keyContributions,
    };
  }

  ResumeProject copyWith({
    String? title,
    String? description,
    String? technologies,
    String? role,
    String? date,
    String? githubUrl,
    String? demoUrl,
    String? keyContributions,
  }) {
    return ResumeProject(
      title: title ?? this.title,
      description: description ?? this.description,
      technologies: technologies ?? this.technologies,
      role: role ?? this.role,
      date: date ?? this.date,
      githubUrl: githubUrl ?? this.githubUrl,
      demoUrl: demoUrl ?? this.demoUrl,
      keyContributions: keyContributions ?? this.keyContributions,
    );
  }
}

class ResumeCertification {
  final String name;
  final String issuer;
  final String date;
  final String credentialId;
  final String credentialUrl;

  const ResumeCertification({
    required this.name,
    this.issuer = '',
    this.date = '',
    this.credentialId = '',
    this.credentialUrl = '',
  });

  factory ResumeCertification.fromMap(Map<String, dynamic> map) {
    return ResumeCertification(
      name: map['name'] ?? '',
      issuer: map['issuer'] ?? '',
      date: map['date'] ?? '',
      credentialId: map['credentialId'] ?? '',
      credentialUrl: map['credentialUrl'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'issuer': issuer,
      'date': date,
      'credentialId': credentialId,
      'credentialUrl': credentialUrl,
    };
  }

  ResumeCertification copyWith({
    String? name,
    String? issuer,
    String? date,
    String? credentialId,
    String? credentialUrl,
  }) {
    return ResumeCertification(
      name: name ?? this.name,
      issuer: issuer ?? this.issuer,
      date: date ?? this.date,
      credentialId: credentialId ?? this.credentialId,
      credentialUrl: credentialUrl ?? this.credentialUrl,
    );
  }
}

class ResumeDraft {
  final String id;
  final String name; // e.g. "Software Developer", "Data Science", "Internship"
  final String templateId; // 'classic', 'modern', 'minimal', 'technical', 'student', 'ats_friendly'
  final ResumeModel resume;
  final DateTime updatedAt;

  ResumeDraft({
    required this.id,
    required this.name,
    this.templateId = 'modern',
    required this.resume,
    DateTime? updatedAt,
  }) : updatedAt = updatedAt ?? DateTime.now();

  factory ResumeDraft.fromMap(Map<String, dynamic> map) {
    return ResumeDraft(
      id: map['id'] ?? '',
      name: map['name'] ?? 'Default Draft',
      templateId: map['templateId'] ?? 'modern',
      resume: ResumeModel.fromMap(Map<String, dynamic>.from(map['resume'] ?? {})),
      updatedAt: map['updatedAt'] != null ? DateTime.parse(map['updatedAt']) : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'templateId': templateId,
      'resume': resume.toMap(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }
}

class ResumeModel {
  final String id;
  final String userId;
  final String title;
  final String targetCareerId;
  final String targetOpportunityId;
  final String summary;
  final List<String> selectedSkillIds;
  final List<String> selectedProjectIds;
  final List<String> selectedCertificateIds;
  final List<String> selectedAchievementIds;
  final Map<String, String> contactLinks;
  final String templateId; // 'classic', 'modern', 'minimal', 'technical', 'student', 'ats_friendly'
  final String updatedAt;

  // Personal Information
  final String fullName;
  final String headline;
  final String email;
  final String phone;
  final String location;
  final String linkedin;
  final String github;
  final String portfolio;

  // Structured Repeatable Collections
  final List<ResumeEducation> educations;
  final List<ResumeExperience> experiences;
  final List<ResumeProject> resumeProjects;
  final List<ResumeCertification> certificationsList;
  final Map<String, List<String>> skillsGrouped;
  final List<String> achievementsList;
  final List<String> hackathons;
  final List<String> publications;
  final List<String> responsibilities;
  final List<String> languages;
  final List<String> interests;
  final List<String> references;

  // Legacy fields preserved for 100% backward compatibility
  final String collegeName;
  final String degree;
  final String branch;
  final String startYear;
  final String endYear;
  final String cgpa;
  final List<String> technicalSkills;
  final List<String> softSkills;
  final List<dynamic> internships;
  final List<dynamic> projects;
  final List<dynamic> certifications;
  final List<dynamic> achievements;

  ResumeModel({
    this.id = '',
    this.userId = '',
    this.title = 'Main Engineering Resume',
    this.targetCareerId = '',
    this.targetOpportunityId = '',
    this.summary = 'Motivated engineering student applying verified technical skills and hands-on projects toward target engineering goals.',
    this.selectedSkillIds = const [],
    this.selectedProjectIds = const [],
    this.selectedCertificateIds = const [],
    this.selectedAchievementIds = const [],
    this.contactLinks = const {},
    this.templateId = 'modern',
    String? updatedAt,
    this.fullName = '',
    this.headline = '',
    this.email = '',
    this.phone = '',
    this.location = '',
    this.linkedin = '',
    this.github = '',
    this.portfolio = '',
    List<ResumeEducation>? educations,
    List<ResumeExperience>? experiences,
    List<ResumeProject>? resumeProjects,
    List<ResumeCertification>? certificationsList,
    Map<String, List<String>>? skillsGrouped,
    List<String>? achievementsList,
    List<String>? hackathons,
    List<String>? publications,
    List<String>? responsibilities,
    List<String>? languages,
    List<String>? interests,
    List<String>? references,
    // Legacy support
    String? collegeName,
    String? degree,
    String? branch,
    String? startYear,
    String? endYear,
    String? cgpa,
    List<String>? technicalSkills,
    List<String>? softSkills,
    List<dynamic>? internships,
    List<dynamic>? projects,
    List<dynamic>? certifications,
    List<dynamic>? achievements,
  })  : updatedAt = updatedAt ?? DateTime.now().toIso8601String().substring(0, 10),
        educations = educations ??
            (collegeName != null && collegeName.isNotEmpty
                ? [
                    ResumeEducation(
                      institution: collegeName,
                      degree: degree ?? '',
                      branch: branch ?? '',
                      startYear: startYear ?? '',
                      endYear: endYear ?? '',
                      cgpaOrPercentage: cgpa ?? '',
                    )
                  ]
                : const []),
        experiences = experiences ??
            (internships != null
                ? internships
                    .map((item) => item is Map<String, dynamic>
                        ? ResumeExperience.fromMap(item)
                        : ResumeExperience(company: item.toString(), role: 'Intern'))
                    .toList()
                : const []),
        resumeProjects = resumeProjects ??
            (projects != null
                ? projects
                    .map((item) => item is Map<String, dynamic>
                        ? ResumeProject.fromMap(item)
                        : ResumeProject(title: item.toString()))
                    .toList()
                : const []),
        certificationsList = certificationsList ??
            (certifications != null
                ? certifications
                    .map((item) => item is Map<String, dynamic>
                        ? ResumeCertification.fromMap(item)
                        : ResumeCertification(name: item.toString()))
                    .toList()
                : const []),
        skillsGrouped = skillsGrouped ??
            (technicalSkills != null && technicalSkills.isNotEmpty
                ? {'Technical Skills': technicalSkills}
                : const {}),
        achievementsList = achievementsList ??
            (achievements != null ? achievements.map((e) => e.toString()).toList() : const []),
        hackathons = hackathons ?? const [],
        publications = publications ?? const [],
        responsibilities = responsibilities ?? const [],
        languages = languages ?? const [],
        interests = interests ?? const [],
        references = references ?? const [],
        collegeName = collegeName ?? (educations != null && educations.isNotEmpty ? educations.first.institution : ''),
        degree = degree ?? (educations != null && educations.isNotEmpty ? educations.first.degree : ''),
        branch = branch ?? (educations != null && educations.isNotEmpty ? educations.first.branch : ''),
        startYear = startYear ?? (educations != null && educations.isNotEmpty ? educations.first.startYear : ''),
        endYear = endYear ?? (educations != null && educations.isNotEmpty ? educations.first.endYear : ''),
        cgpa = cgpa ?? (educations != null && educations.isNotEmpty ? educations.first.cgpaOrPercentage : ''),
        technicalSkills = technicalSkills ??
            (skillsGrouped != null ? skillsGrouped.values.expand((e) => e).toList() : const []),
        softSkills = softSkills ?? const [],
        internships = internships ??
            (experiences != null ? experiences.map((e) => e.toMap()).toList() : const []),
        projects = projects ??
            (resumeProjects != null ? resumeProjects.map((p) => p.toMap()).toList() : const []),
        certifications = certifications ??
            (certificationsList != null ? certificationsList.map((c) => c.toMap()).toList() : const []),
        achievements = achievements ??
            (achievementsList ?? const []);

  factory ResumeModel.fromMap(Map<String, dynamic> map) {
    final rawEducations = map['educations'] as List?;
    final educations = rawEducations?.map((e) => ResumeEducation.fromMap(Map<String, dynamic>.from(e))).toList();

    final rawExperiences = map['experiences'] as List?;
    final experiences = rawExperiences?.map((e) => ResumeExperience.fromMap(Map<String, dynamic>.from(e))).toList();

    final rawResumeProjects = map['resumeProjects'] as List?;
    final resumeProjects = rawResumeProjects?.map((e) => ResumeProject.fromMap(Map<String, dynamic>.from(e))).toList();

    final rawCertificationsList = map['certificationsList'] as List?;
    final certificationsList = rawCertificationsList?.map((e) => ResumeCertification.fromMap(Map<String, dynamic>.from(e))).toList();

    Map<String, List<String>> skillsGrouped = {};
    if (map['skillsGrouped'] is Map) {
      (map['skillsGrouped'] as Map).forEach((k, v) {
        if (v is List) {
          skillsGrouped[k.toString()] = v.map((e) => e.toString()).toList();
        }
      });
    }

    return ResumeModel(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      title: map['title'] ?? 'Main Engineering Resume',
      targetCareerId: map['targetCareerId'] ?? '',
      targetOpportunityId: map['targetOpportunityId'] ?? '',
      summary: map['summary'] ?? '',
      selectedSkillIds: List<String>.from(map['selectedSkillIds'] ?? []),
      selectedProjectIds: List<String>.from(map['selectedProjectIds'] ?? []),
      selectedCertificateIds: List<String>.from(map['selectedCertificateIds'] ?? []),
      selectedAchievementIds: List<String>.from(map['selectedAchievementIds'] ?? []),
      contactLinks: Map<String, String>.from(map['contactLinks'] ?? {}),
      templateId: map['templateId'] ?? 'modern',
      updatedAt: map['updatedAt'],
      fullName: map['fullName'] ?? '',
      headline: map['headline'] ?? '',
      email: map['email'] ?? '',
      phone: map['phone'] ?? '',
      location: map['location'] ?? '',
      linkedin: map['linkedin'] ?? '',
      github: map['github'] ?? '',
      portfolio: map['portfolio'] ?? '',
      educations: educations,
      experiences: experiences,
      resumeProjects: resumeProjects,
      certificationsList: certificationsList,
      skillsGrouped: skillsGrouped.isNotEmpty ? skillsGrouped : null,
      achievementsList: List<String>.from(map['achievementsList'] ?? []),
      hackathons: List<String>.from(map['hackathons'] ?? []),
      publications: List<String>.from(map['publications'] ?? []),
      responsibilities: List<String>.from(map['responsibilities'] ?? []),
      languages: List<String>.from(map['languages'] ?? []),
      interests: List<String>.from(map['interests'] ?? []),
      references: List<String>.from(map['references'] ?? []),
      collegeName: map['collegeName'] ?? '',
      degree: map['degree'] ?? '',
      branch: map['branch'] ?? '',
      startYear: map['startYear'] ?? '',
      endYear: map['endYear'] ?? '',
      cgpa: map['cgpa'] ?? '',
      technicalSkills: List<String>.from(map['technicalSkills'] ?? []),
      softSkills: List<String>.from(map['softSkills'] ?? []),
      internships: map['internships'] ?? [],
      projects: map['projects'] ?? [],
      certifications: map['certifications'] ?? [],
      achievements: map['achievements'] ?? [],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'title': title,
      'targetCareerId': targetCareerId,
      'targetOpportunityId': targetOpportunityId,
      'summary': summary,
      'selectedSkillIds': selectedSkillIds,
      'selectedProjectIds': selectedProjectIds,
      'selectedCertificateIds': selectedCertificateIds,
      'selectedAchievementIds': selectedAchievementIds,
      'contactLinks': contactLinks,
      'templateId': templateId,
      'updatedAt': updatedAt,
      'fullName': fullName,
      'headline': headline,
      'email': email,
      'phone': phone,
      'location': location,
      'linkedin': linkedin,
      'github': github,
      'portfolio': portfolio,
      'educations': educations.map((e) => e.toMap()).toList(),
      'experiences': experiences.map((e) => e.toMap()).toList(),
      'resumeProjects': resumeProjects.map((p) => p.toMap()).toList(),
      'certificationsList': certificationsList.map((c) => c.toMap()).toList(),
      'skillsGrouped': skillsGrouped,
      'achievementsList': achievementsList,
      'hackathons': hackathons,
      'publications': publications,
      'responsibilities': responsibilities,
      'languages': languages,
      'interests': interests,
      'references': references,
      'collegeName': collegeName,
      'degree': degree,
      'branch': branch,
      'startYear': startYear,
      'endYear': endYear,
      'cgpa': cgpa,
      'technicalSkills': technicalSkills,
      'softSkills': softSkills,
      'internships': internships,
      'projects': projects,
      'certifications': certifications,
      'achievements': achievements,
    };
  }

  ResumeModel copyWith({
    String? id,
    String? userId,
    String? title,
    String? targetCareerId,
    String? targetOpportunityId,
    String? summary,
    List<String>? selectedSkillIds,
    List<String>? selectedProjectIds,
    List<String>? selectedCertificateIds,
    List<String>? selectedAchievementIds,
    Map<String, String>? contactLinks,
    String? templateId,
    String? updatedAt,
    String? fullName,
    String? headline,
    String? email,
    String? phone,
    String? location,
    String? linkedin,
    String? github,
    String? portfolio,
    List<ResumeEducation>? educations,
    List<ResumeExperience>? experiences,
    List<ResumeProject>? resumeProjects,
    List<ResumeCertification>? certificationsList,
    Map<String, List<String>>? skillsGrouped,
    List<String>? achievementsList,
    List<String>? hackathons,
    List<String>? publications,
    List<String>? responsibilities,
    List<String>? languages,
    List<String>? interests,
    List<String>? references,
    String? collegeName,
    String? degree,
    String? branch,
    String? startYear,
    String? endYear,
    String? cgpa,
    List<String>? technicalSkills,
    List<String>? softSkills,
    List<dynamic>? internships,
    List<dynamic>? projects,
    List<dynamic>? certifications,
    List<dynamic>? achievements,
  }) {
    return ResumeModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      targetCareerId: targetCareerId ?? this.targetCareerId,
      targetOpportunityId: targetOpportunityId ?? this.targetOpportunityId,
      summary: summary ?? this.summary,
      selectedSkillIds: selectedSkillIds ?? this.selectedSkillIds,
      selectedProjectIds: selectedProjectIds ?? this.selectedProjectIds,
      selectedCertificateIds: selectedCertificateIds ?? this.selectedCertificateIds,
      selectedAchievementIds: selectedAchievementIds ?? this.selectedAchievementIds,
      contactLinks: contactLinks ?? this.contactLinks,
      templateId: templateId ?? this.templateId,
      updatedAt: updatedAt ?? this.updatedAt,
      fullName: fullName ?? this.fullName,
      headline: headline ?? this.headline,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      location: location ?? this.location,
      linkedin: linkedin ?? this.linkedin,
      github: github ?? this.github,
      portfolio: portfolio ?? this.portfolio,
      educations: educations ?? this.educations,
      experiences: experiences ?? this.experiences,
      resumeProjects: resumeProjects ?? this.resumeProjects,
      certificationsList: certificationsList ?? this.certificationsList,
      skillsGrouped: skillsGrouped ?? this.skillsGrouped,
      achievementsList: achievementsList ?? this.achievementsList,
      hackathons: hackathons ?? this.hackathons,
      publications: publications ?? this.publications,
      responsibilities: responsibilities ?? this.responsibilities,
      languages: languages ?? this.languages,
      interests: interests ?? this.interests,
      references: references ?? this.references,
      collegeName: collegeName ?? this.collegeName,
      degree: degree ?? this.degree,
      branch: branch ?? this.branch,
      startYear: startYear ?? this.startYear,
      endYear: endYear ?? this.endYear,
      cgpa: cgpa ?? this.cgpa,
      technicalSkills: technicalSkills ?? this.technicalSkills,
      softSkills: softSkills ?? this.softSkills,
      internships: internships ?? this.internships,
      projects: projects ?? this.projects,
      certifications: certifications ?? this.certifications,
      achievements: achievements ?? this.achievements,
    );
  }
}
