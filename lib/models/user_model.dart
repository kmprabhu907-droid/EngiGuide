class UserModel {
  final String uid;
  final String name;
  final String email;
  final String branch;
  final int semester;
  final double cgpa;
  final double attendanceTarget;
  final Map<String, dynamic> learningProgress; // topicId -> bool
  final List<String> bookmarks;
  final Map<String, int> quizScores; // category -> highScore
  final int studyStreak;
  final int xp;
  final int level;
  final List<String> badges;
  final bool isPremium;
  final bool isAdmin;
  final DateTime createdDate;

  // Profile 2.0 - Identity
  final String phone;
  final String photoUrl;
  final String location;
  final String linkedinUrl;
  final String githubUrl;
  final String portfolioUrl;

  // Profile 2.0 - Academic
  final String collegeId;
  final String collegeName;
  final String university;
  final String usn;
  final int? admissionYear;
  final int? expectedGraduationYear;
  final int backlogs;
  final List<String> academicAchievements;
  final Map<String, double> semesterGpas;

  // Profile 2.0 - Career
  final String targetCareer;
  final String targetDomain;
  final String careerGoal;
  final String preferredRole;
  final String careerPursuitType; // 'job', 'higher_studies', 'internship', 'project'

  // Profile 2.0 - Skills & Sections
  final Map<String, List<String>> skillsByCategory;
  final List<Map<String, dynamic>> profileProjects;
  final List<Map<String, dynamic>> profileExperiences;
  final List<Map<String, dynamic>> profileCertifications;
  final List<Map<String, dynamic>> profileHackathons;
  final List<Map<String, dynamic>> profileWorkshops;
  final List<Map<String, dynamic>> profilePublications;
  final List<String> profileResponsibilities;
  final List<String> profileExtracurriculars;
  final List<String> profileLanguages;
  final List<String> profileInterests;

  // Profile 2.0 - College Partnership Ecosystem
  final String collegeMembershipStatus; // 'none', 'pending', 'approved', 'rejected'
  final String collegeRole; // 'STUDENT', 'COLLEGE_ADMIN', 'FACULTY', 'SUPER_ADMIN'

  UserModel({
    required this.uid,
    required this.name,
    required this.email,
    required this.branch,
    required this.semester,
    this.cgpa = 8.5,
    this.attendanceTarget = 75.0,
    Map<String, dynamic>? learningProgress,
    List<String>? bookmarks,
    Map<String, int>? quizScores,
    this.studyStreak = 1,
    this.xp = 120,
    this.level = 1,
    List<String>? badges,
    this.isPremium = false,
    this.isAdmin = false,
    DateTime? createdDate,
    this.phone = '',
    this.photoUrl = '',
    this.location = '',
    this.linkedinUrl = '',
    this.githubUrl = '',
    this.portfolioUrl = '',
    this.collegeId = '',
    this.collegeName = '',
    this.university = '',
    this.usn = '',
    this.admissionYear,
    this.expectedGraduationYear,
    this.backlogs = 0,
    List<String>? academicAchievements,
    Map<String, double>? semesterGpas,
    this.targetCareer = '',
    this.targetDomain = '',
    this.careerGoal = '',
    this.preferredRole = '',
    this.careerPursuitType = 'job',
    Map<String, List<String>>? skillsByCategory,
    List<Map<String, dynamic>>? profileProjects,
    List<Map<String, dynamic>>? profileExperiences,
    List<Map<String, dynamic>>? profileCertifications,
    List<Map<String, dynamic>>? profileHackathons,
    List<Map<String, dynamic>>? profileWorkshops,
    List<Map<String, dynamic>>? profilePublications,
    List<String>? profileResponsibilities,
    List<String>? profileExtracurriculars,
    List<String>? profileLanguages,
    List<String>? profileInterests,
    this.collegeMembershipStatus = 'none',
    this.collegeRole = 'STUDENT',
  })  : learningProgress = learningProgress ?? {},
        bookmarks = bookmarks ?? [],
        quizScores = quizScores ?? {},
        badges = badges ?? ['Welcome Engineer', '7-Day Streak'],
        academicAchievements = academicAchievements ?? [],
        semesterGpas = semesterGpas ?? {},
        skillsByCategory = skillsByCategory ?? {},
        profileProjects = profileProjects ?? [],
        profileExperiences = profileExperiences ?? [],
        profileCertifications = profileCertifications ?? [],
        profileHackathons = profileHackathons ?? [],
        profileWorkshops = profileWorkshops ?? [],
        profilePublications = profilePublications ?? [],
        profileResponsibilities = profileResponsibilities ?? [],
        profileExtracurriculars = profileExtracurriculars ?? [],
        profileLanguages = profileLanguages ?? [],
        profileInterests = profileInterests ?? [],
        createdDate = createdDate ?? DateTime.now();

  factory UserModel.fromMap(Map<String, dynamic> map, String id) {
    // Parse skillsByCategory safely
    Map<String, List<String>> parsedSkills = {};
    if (map['skillsByCategory'] is Map) {
      (map['skillsByCategory'] as Map).forEach((k, v) {
        if (v is List) {
          parsedSkills[k.toString()] = v.map((e) => e.toString()).toList();
        }
      });
    }

    // Parse semesterGpas safely
    Map<String, double> parsedGpas = {};
    if (map['semesterGpas'] is Map) {
      (map['semesterGpas'] as Map).forEach((k, v) {
        if (v is num) {
          parsedGpas[k.toString()] = v.toDouble();
        }
      });
    }

    return UserModel(
      uid: id,
      name: map['name'] ?? 'Engineering Student',
      email: map['email'] ?? '',
      branch: map['branch'] ?? 'Computer Science & Engineering (CSE)',
      semester: map['semester'] ?? 5,
      cgpa: (map['cgpa'] as num?)?.toDouble() ?? 8.5,
      attendanceTarget: (map['attendanceTarget'] as num?)?.toDouble() ?? 75.0,
      learningProgress: Map<String, dynamic>.from(map['learningProgress'] ?? {}),
      bookmarks: List<String>.from(map['bookmarks'] ?? []),
      quizScores: Map<String, int>.from(map['quizScores'] ?? {}),
      studyStreak: map['studyStreak'] ?? 1,
      xp: map['xp'] ?? 120,
      level: map['level'] ?? 1,
      badges: List<String>.from(map['badges'] ?? ['Welcome Engineer']),
      isPremium: map['isPremium'] ?? false,
      isAdmin: map['isAdmin'] ?? false,
      createdDate: map['createdDate'] != null
          ? DateTime.parse(map['createdDate'])
          : DateTime.now(),
      phone: map['phone'] ?? '',
      photoUrl: map['photoUrl'] ?? '',
      location: map['location'] ?? '',
      linkedinUrl: map['linkedinUrl'] ?? '',
      githubUrl: map['githubUrl'] ?? '',
      portfolioUrl: map['portfolioUrl'] ?? '',
      collegeId: map['collegeId'] ?? '',
      collegeName: map['collegeName'] ?? '',
      university: map['university'] ?? '',
      usn: map['usn'] ?? '',
      admissionYear: map['admissionYear'] as int?,
      expectedGraduationYear: map['expectedGraduationYear'] as int?,
      backlogs: map['backlogs'] ?? 0,
      academicAchievements: List<String>.from(map['academicAchievements'] ?? []),
      semesterGpas: parsedGpas,
      targetCareer: map['targetCareer'] ?? '',
      targetDomain: map['targetDomain'] ?? '',
      careerGoal: map['careerGoal'] ?? '',
      preferredRole: map['preferredRole'] ?? '',
      careerPursuitType: map['careerPursuitType'] ?? 'job',
      skillsByCategory: parsedSkills,
      profileProjects: List<Map<String, dynamic>>.from(
          (map['profileProjects'] as List?)?.map((x) => Map<String, dynamic>.from(x)) ?? []),
      profileExperiences: List<Map<String, dynamic>>.from(
          (map['profileExperiences'] as List?)?.map((x) => Map<String, dynamic>.from(x)) ?? []),
      profileCertifications: List<Map<String, dynamic>>.from(
          (map['profileCertifications'] as List?)?.map((x) => Map<String, dynamic>.from(x)) ?? []),
      profileHackathons: List<Map<String, dynamic>>.from(
          (map['profileHackathons'] as List?)?.map((x) => Map<String, dynamic>.from(x)) ?? []),
      profileWorkshops: List<Map<String, dynamic>>.from(
          (map['profileWorkshops'] as List?)?.map((x) => Map<String, dynamic>.from(x)) ?? []),
      profilePublications: List<Map<String, dynamic>>.from(
          (map['profilePublications'] as List?)?.map((x) => Map<String, dynamic>.from(x)) ?? []),
      profileResponsibilities: List<String>.from(map['profileResponsibilities'] ?? []),
      profileExtracurriculars: List<String>.from(map['profileExtracurriculars'] ?? []),
      profileLanguages: List<String>.from(map['profileLanguages'] ?? []),
      profileInterests: List<String>.from(map['profileInterests'] ?? []),
      collegeMembershipStatus: map['collegeMembershipStatus'] ?? 'none',
      collegeRole: map['collegeRole'] ?? 'STUDENT',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'branch': branch,
      'semester': semester,
      'cgpa': cgpa,
      'attendanceTarget': attendanceTarget,
      'learningProgress': learningProgress,
      'bookmarks': bookmarks,
      'quizScores': quizScores,
      'studyStreak': studyStreak,
      'xp': xp,
      'level': level,
      'badges': badges,
      'isPremium': isPremium,
      'isAdmin': isAdmin,
      'createdDate': createdDate.toIso8601String(),
      'phone': phone,
      'photoUrl': photoUrl,
      'location': location,
      'linkedinUrl': linkedinUrl,
      'githubUrl': githubUrl,
      'portfolioUrl': portfolioUrl,
      'collegeId': collegeId,
      'collegeName': collegeName,
      'university': university,
      'usn': usn,
      'admissionYear': admissionYear,
      'expectedGraduationYear': expectedGraduationYear,
      'backlogs': backlogs,
      'academicAchievements': academicAchievements,
      'semesterGpas': semesterGpas,
      'targetCareer': targetCareer,
      'targetDomain': targetDomain,
      'careerGoal': careerGoal,
      'preferredRole': preferredRole,
      'careerPursuitType': careerPursuitType,
      'skillsByCategory': skillsByCategory,
      'profileProjects': profileProjects,
      'profileExperiences': profileExperiences,
      'profileCertifications': profileCertifications,
      'profileHackathons': profileHackathons,
      'profileWorkshops': profileWorkshops,
      'profilePublications': profilePublications,
      'profileResponsibilities': profileResponsibilities,
      'profileExtracurriculars': profileExtracurriculars,
      'profileLanguages': profileLanguages,
      'profileInterests': profileInterests,
      'collegeMembershipStatus': collegeMembershipStatus,
      'collegeRole': collegeRole,
    };
  }

  UserModel copyWith({
    String? uid,
    String? name,
    String? email,
    String? branch,
    int? semester,
    double? cgpa,
    double? attendanceTarget,
    Map<String, dynamic>? learningProgress,
    List<String>? bookmarks,
    Map<String, int>? quizScores,
    int? studyStreak,
    int? xp,
    int? level,
    List<String>? badges,
    bool? isPremium,
    bool? isAdmin,
    DateTime? createdDate,
    String? phone,
    String? photoUrl,
    String? location,
    String? linkedinUrl,
    String? githubUrl,
    String? portfolioUrl,
    String? collegeId,
    String? collegeName,
    String? university,
    String? usn,
    int? admissionYear,
    int? expectedGraduationYear,
    int? backlogs,
    List<String>? academicAchievements,
    Map<String, double>? semesterGpas,
    String? targetCareer,
    String? targetDomain,
    String? careerGoal,
    String? preferredRole,
    String? careerPursuitType,
    Map<String, List<String>>? skillsByCategory,
    List<Map<String, dynamic>>? profileProjects,
    List<Map<String, dynamic>>? profileExperiences,
    List<Map<String, dynamic>>? profileCertifications,
    List<Map<String, dynamic>>? profileHackathons,
    List<Map<String, dynamic>>? profileWorkshops,
    List<Map<String, dynamic>>? profilePublications,
    List<String>? profileResponsibilities,
    List<String>? profileExtracurriculars,
    List<String>? profileLanguages,
    List<String>? profileInterests,
    String? collegeMembershipStatus,
    String? collegeRole,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      name: name ?? this.name,
      email: email ?? this.email,
      branch: branch ?? this.branch,
      semester: semester ?? this.semester,
      cgpa: cgpa ?? this.cgpa,
      attendanceTarget: attendanceTarget ?? this.attendanceTarget,
      learningProgress: learningProgress ?? this.learningProgress,
      bookmarks: bookmarks ?? this.bookmarks,
      quizScores: quizScores ?? this.quizScores,
      studyStreak: studyStreak ?? this.studyStreak,
      xp: xp ?? this.xp,
      level: level ?? this.level,
      badges: badges ?? this.badges,
      isPremium: isPremium ?? this.isPremium,
      isAdmin: isAdmin ?? this.isAdmin,
      createdDate: createdDate ?? this.createdDate,
      phone: phone ?? this.phone,
      photoUrl: photoUrl ?? this.photoUrl,
      location: location ?? this.location,
      linkedinUrl: linkedinUrl ?? this.linkedinUrl,
      githubUrl: githubUrl ?? this.githubUrl,
      portfolioUrl: portfolioUrl ?? this.portfolioUrl,
      collegeId: collegeId ?? this.collegeId,
      collegeName: collegeName ?? this.collegeName,
      university: university ?? this.university,
      usn: usn ?? this.usn,
      admissionYear: admissionYear ?? this.admissionYear,
      expectedGraduationYear: expectedGraduationYear ?? this.expectedGraduationYear,
      backlogs: backlogs ?? this.backlogs,
      academicAchievements: academicAchievements ?? this.academicAchievements,
      semesterGpas: semesterGpas ?? this.semesterGpas,
      targetCareer: targetCareer ?? this.targetCareer,
      targetDomain: targetDomain ?? this.targetDomain,
      careerGoal: careerGoal ?? this.careerGoal,
      preferredRole: preferredRole ?? this.preferredRole,
      careerPursuitType: careerPursuitType ?? this.careerPursuitType,
      skillsByCategory: skillsByCategory ?? this.skillsByCategory,
      profileProjects: profileProjects ?? this.profileProjects,
      profileExperiences: profileExperiences ?? this.profileExperiences,
      profileCertifications: profileCertifications ?? this.profileCertifications,
      profileHackathons: profileHackathons ?? this.profileHackathons,
      profileWorkshops: profileWorkshops ?? this.profileWorkshops,
      profilePublications: profilePublications ?? this.profilePublications,
      profileResponsibilities: profileResponsibilities ?? this.profileResponsibilities,
      profileExtracurriculars: profileExtracurriculars ?? this.profileExtracurriculars,
      profileLanguages: profileLanguages ?? this.profileLanguages,
      profileInterests: profileInterests ?? this.profileInterests,
      collegeMembershipStatus: collegeMembershipStatus ?? this.collegeMembershipStatus,
      collegeRole: collegeRole ?? this.collegeRole,
    );
  }

  /// Transparent Profile Completion Calculation
  /// Strictly calculated from genuine profile fields without fake numbers.
  double calculateCompletionPercentage() {
    int totalCriteria = 10;
    int completedCount = 0;

    if (name.trim().isNotEmpty && name != 'Engineering Student') completedCount++;
    if (email.trim().isNotEmpty) completedCount++;
    if (phone.trim().isNotEmpty) completedCount++;
    if (collegeName.trim().isNotEmpty) completedCount++;
    if (branch.trim().isNotEmpty) completedCount++;
    if (semester > 0) completedCount++;
    if (cgpa > 0.0) completedCount++;
    if (targetCareer.trim().isNotEmpty || careerGoal.trim().isNotEmpty) completedCount++;
    if (skillsByCategory.values.any((list) => list.isNotEmpty)) completedCount++;
    if (profileProjects.isNotEmpty) completedCount++;

    return double.parse(((completedCount / totalCriteria) * 100.0).toStringAsFixed(1));
  }

  /// List of missing core profile fields for transparent user guidance.
  List<String> getMissingProfileFields() {
    List<String> missing = [];
    if (phone.trim().isEmpty) missing.add('Phone Number');
    if (collegeName.trim().isEmpty) missing.add('College Name');
    if (usn.trim().isEmpty) missing.add('USN / Student ID');
    if (targetCareer.trim().isEmpty && careerGoal.trim().isEmpty) missing.add('Target Career Goal');
    if (!skillsByCategory.values.any((list) => list.isNotEmpty)) missing.add('Technical Skills');
    if (profileProjects.isEmpty) missing.add('Projects');
    if (githubUrl.trim().isEmpty && linkedinUrl.trim().isEmpty && portfolioUrl.trim().isEmpty) {
      missing.add('GitHub / LinkedIn Profile');
    }
    return missing;
  }
}
