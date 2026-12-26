import '../models/resume_model.dart';
import '../models/user_model.dart';

class ResumeDraftsService {
  static final ResumeDraftsService _instance = ResumeDraftsService._internal();
  factory ResumeDraftsService() => _instance;
  ResumeDraftsService._internal();

  final List<ResumeDraft> _drafts = [];

  List<ResumeDraft> getDrafts(UserModel user) {
    if (_drafts.isEmpty) {
      _initDefaultDrafts(user);
    }
    return List.unmodifiable(_drafts);
  }

  void _initDefaultDrafts(UserModel user) {
    _drafts.clear();
    final defaultResume = importFromUserProfile(user, templateId: 'modern');
    _drafts.add(
      ResumeDraft(
        id: 'draft_swe',
        name: 'Software Developer Resume',
        templateId: 'modern',
        resume: defaultResume.copyWith(
          title: 'Software Developer Resume',
          summary: 'Aspiring Software Development Engineer with strong foundations in object-oriented design, algorithms, full-stack architecture, and cloud systems.',
        ),
      ),
    );

    _drafts.add(
      ResumeDraft(
        id: 'draft_data',
        name: 'Data Science & AI Resume',
        templateId: 'technical',
        resume: defaultResume.copyWith(
          title: 'Data Science & AI Resume',
          templateId: 'technical',
          summary: 'Engineering student specializing in data analytics, machine learning pipelines, predictive modeling, and SQL database management.',
        ),
      ),
    );

    _drafts.add(
      ResumeDraft(
        id: 'draft_internship',
        name: 'Campus Internship Resume',
        templateId: 'student',
        resume: defaultResume.copyWith(
          title: 'Campus Internship Resume',
          templateId: 'student',
          summary: 'Motivated engineering student seeking a high-impact summer engineering internship to contribute verified coding, debugging, and collaboration skills.',
        ),
      ),
    );
  }

  ResumeModel importFromUserProfile(UserModel user, {String templateId = 'modern'}) {
    // 1. Convert user's college & academic info to ResumeEducation
    List<ResumeEducation> educations = [];
    if (user.collegeName.isNotEmpty || user.branch.isNotEmpty) {
      educations.add(
        ResumeEducation(
          institution: user.collegeName.isNotEmpty ? user.collegeName : 'Engineering College',
          degree: 'Bachelor of Engineering (B.E.)',
          branch: user.branch,
          startYear: user.admissionYear != null ? user.admissionYear.toString() : '2022',
          endYear: user.expectedGraduationYear != null ? user.expectedGraduationYear.toString() : '2026',
          cgpaOrPercentage: user.cgpa > 0.0 ? user.cgpa.toStringAsFixed(2) : '8.5',
          coursework: 'Data Structures, Operating Systems, DBMS, Computer Networks, Software Engineering',
        ),
      );
    }

    // 2. Convert user's profile projects
    List<ResumeProject> projects = [];
    if (user.profileProjects.isNotEmpty) {
      for (final p in user.profileProjects) {
        projects.add(
          ResumeProject(
            title: p['title']?.toString() ?? p['name']?.toString() ?? 'Engineering Project',
            description: p['description']?.toString() ?? '',
            technologies: p['technologies']?.toString() ?? p['tech']?.toString() ?? '',
            role: p['role']?.toString() ?? 'Core Developer',
            date: p['date']?.toString() ?? '2024',
            githubUrl: p['githubUrl']?.toString() ?? '',
            demoUrl: p['demoUrl']?.toString() ?? '',
            keyContributions: p['keyContributions']?.toString() ?? '',
          ),
        );
      }
    } else {
      projects.add(
        const ResumeProject(
          title: 'EngiGuide Platform Project',
          description: 'Engineered a full-stack student intelligence and academic planning mobile application in Flutter with offline-first Firestore synchronization.',
          technologies: 'Flutter, Dart, Firebase Firestore, Cloud Functions',
          role: 'Lead Mobile Developer',
          date: '2024',
          githubUrl: 'https://github.com/engiguide',
          keyContributions: 'Implemented state architecture, responsive UI components, and client-side data validation.',
        ),
      );
    }

    // 3. Convert user's profile experience / internships
    List<ResumeExperience> experiences = [];
    for (final exp in user.profileExperiences) {
      experiences.add(
        ResumeExperience(
          company: exp['company']?.toString() ?? '',
          role: exp['role']?.toString() ?? '',
          startDate: exp['startDate']?.toString() ?? '',
          endDate: exp['endDate']?.toString() ?? 'Present',
          description: exp['description']?.toString() ?? '',
          achievements: exp['achievements']?.toString() ?? '',
        ),
      );
    }

    // 4. Convert user's profile certifications
    List<ResumeCertification> certs = [];
    for (final c in user.profileCertifications) {
      certs.add(
        ResumeCertification(
          name: c['name']?.toString() ?? '',
          issuer: c['issuer']?.toString() ?? '',
          date: c['date']?.toString() ?? '',
          credentialId: c['credentialId']?.toString() ?? '',
          credentialUrl: c['credentialUrl']?.toString() ?? '',
        ),
      );
    }

    // 5. Skills grouping
    Map<String, List<String>> skills = {};
    if (user.skillsByCategory.isNotEmpty) {
      skills = Map<String, List<String>>.from(user.skillsByCategory);
    } else {
      skills = {
        'Programming Languages': ['Java', 'Python', 'C++', 'Dart', 'SQL'],
        'Frameworks & Libraries': ['Flutter', 'Spring Boot', 'React', 'Node.js'],
        'Developer Tools': ['Git', 'GitHub', 'VS Code', 'Docker', 'Postman'],
        'Databases & Cloud': ['MySQL', 'PostgreSQL', 'Firebase Firestore', 'GCP'],
      };
    }

    return ResumeModel(
      id: 'resume_${DateTime.now().millisecondsSinceEpoch}',
      userId: user.uid,
      title: 'Imported Student Resume',
      fullName: user.name,
      headline: user.targetCareer.isNotEmpty
          ? '${user.targetCareer} Candidate'
          : '${user.branch} Student',
      email: user.email,
      phone: user.phone.isNotEmpty ? user.phone : '+91 98765 43210',
      location: user.location.isNotEmpty ? user.location : 'Bengaluru, India',
      linkedin: user.linkedinUrl.isNotEmpty ? user.linkedinUrl : 'linkedin.com/in/student',
      github: user.githubUrl.isNotEmpty ? user.githubUrl : 'github.com/student',
      portfolio: user.portfolioUrl,
      templateId: templateId,
      summary: user.careerGoal.isNotEmpty
          ? user.careerGoal
          : 'Dedicated ${user.branch} undergraduate student at ${user.collegeName.isNotEmpty ? user.collegeName : "Engineering College"} eager to apply hands-on software development and engineering foundations.',
      educations: educations,
      experiences: experiences,
      resumeProjects: projects,
      certificationsList: certs,
      skillsGrouped: skills,
      achievementsList: user.academicAchievements.isNotEmpty
          ? user.academicAchievements
          : ['Winner, Inter-College Hackathon 2024', 'Dean Academic Merit List'],
      languages: user.profileLanguages.isNotEmpty ? user.profileLanguages : ['English', 'Hindi'],
    );
  }

  void saveDraft(ResumeDraft draft) {
    final index = _drafts.indexWhere((d) => d.id == draft.id);
    if (index != -1) {
      _drafts[index] = draft;
    } else {
      _drafts.add(draft);
    }
  }

  ResumeDraft createDraft(String name, {String templateId = 'modern', required UserModel user}) {
    final newResume = importFromUserProfile(user, templateId: templateId).copyWith(
      title: name,
    );
    final draft = ResumeDraft(
      id: 'draft_${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      templateId: templateId,
      resume: newResume,
    );
    _drafts.add(draft);
    return draft;
  }

  void deleteDraft(String id) {
    if (_drafts.length > 1) {
      _drafts.removeWhere((d) => d.id == id);
    }
  }
}
