class AppConstants {
  static const String appName = 'EngiGuide';
  static const String appTagline = 'Your Complete Engineering Student Companion';

  // Engineering Branches
  static const List<String> branches = [
    'Computer Science & Engineering (CSE)',
    'Information Science & Engineering (ISE)',
    'Data Science (DS)',
    'Artificial Intelligence & Machine Learning (AI/ML)',
    'Electronics & Communication (ECE)',
    'Electrical & Electronics (EEE)',
    'Mechanical Engineering (MECH)',
    'Civil Engineering (CIVIL)',
    'Chemical Engineering',
    'Aerospace Engineering',
  ];

  static const List<String> branchShortNames = [
    'CSE',
    'ISE',
    'DS',
    'AI/ML',
    'ECE',
    'EEE',
    'MECH',
    'CIVIL',
    'CHEM',
    'AERO',
  ];

  // Semesters
  static const List<int> semesters = [1, 2, 3, 4, 5, 6, 7, 8];

  // Grade Options & Values
  static const Map<String, double> gradePoints = {
    'O / S (Outstanding 10.0)': 10.0,
    'A+ (Excellent 9.0)': 9.0,
    'A (Very Good 8.0)': 8.0,
    'B+ (Good 7.0)': 7.0,
    'B (Above Average 6.0)': 6.0,
    'C (Average 5.0)': 5.0,
    'P (Pass 4.0)': 4.0,
    'F (Fail 0.0)': 0.0,
  };

  // Quiz Categories
  static const List<String> quizCategories = [
    'DSA',
    'Python',
    'C',
    'C++',
    'Java',
    'DBMS',
    'Operating Systems',
    'Computer Networks',
    'Data Science',
    'AI/ML',
    'Aptitude',
    'Logical Reasoning',
  ];

  // AI Modes
  static const String aiModeStudy = 'STUDY MODE';
  static const String aiModeCoding = 'CODING MODE';
  static const String aiModeExam = 'EXAM MODE';
  static const String aiModeInterview = 'INTERVIEW MODE';
  static const String aiModeProject = 'PROJECT MODE';
  static const String aiModeCareer = 'CAREER MODE';
  static const String aiModeDebug = 'DEBUG MODE';

  static const List<String> aiModes = [
    aiModeStudy,
    aiModeCoding,
    aiModeExam,
    aiModeInterview,
    aiModeProject,
    aiModeCareer,
    aiModeDebug,
  ];

  // Project Categories
  static const List<String> projectCategories = [
    'Python',
    'Data Science',
    'AI / Machine Learning',
    'Flutter & Mobile',
    'Web Development',
    'IoT & Embedded',
    'C / C++',
  ];

  // Career Roadmaps
  static const List<String> careerRoadmaps = [
    'Software Developer',
    'Data Analyst',
    'Data Scientist',
    'AI/ML Engineer',
    'Flutter Developer',
    'Web Developer',
    'Cloud Engineer',
    'Cybersecurity Specialist',
    'DevOps Engineer',
  ];
}
