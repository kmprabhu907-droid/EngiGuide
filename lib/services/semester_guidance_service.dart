class SemesterGuidanceItem {
  final int semester;
  final String title;
  final String subtitle;
  final List<String> focusAreas;
  final List<String> recommendedNextActions;
  final String milestoneGoal;

  const SemesterGuidanceItem({
    required this.semester,
    required this.title,
    required this.subtitle,
    required this.focusAreas,
    required this.recommendedNextActions,
    required this.milestoneGoal,
  });
}

class SemesterGuidanceService {
  static const Map<int, SemesterGuidanceItem> _guidanceMap = {
    1: SemesterGuidanceItem(
      semester: 1,
      title: 'Foundation & Engineering Exploration',
      subtitle: 'Build strong fundamentals in mathematics and introductory programming.',
      focusAreas: [
        'Engineering Mathematics & Physics',
        'Programming Fundamentals (C / Python)',
        'Engineering Graphics & Problem Solving',
        'Communication & Soft Skills',
        'Branch & Specialization Exploration',
      ],
      recommendedNextActions: [
        'Master variables, loops, and control flow in Python or C',
        'Explore your engineering department syllabus & labs',
        'Set up your development environment and code editor',
      ],
      milestoneGoal: 'Solidify basic coding concepts and maintain an 8.5+ CGPA baseline.',
    ),
    2: SemesterGuidanceItem(
      semester: 2,
      title: 'Programming Strengthening & Core Concepts',
      subtitle: 'Transition to structured programming, object-oriented concepts, and basic tooling.',
      focusAreas: [
        'Object-Oriented Programming (Java / C++)',
        'Data Representation & Logic Design',
        'Version Control (Git & GitHub Basics)',
        'Mini Programming Projects',
        'Academic Rigor & Core Subjects',
      ],
      recommendedNextActions: [
        'Create a GitHub profile and push your first repository',
        'Build a terminal-based CRUD project',
        'Strengthen Object-Oriented design principles (classes, inheritance, polymorphism)',
      ],
      milestoneGoal: 'Build confidence in structured programming and push 2+ repositories to GitHub.',
    ),
    3: SemesterGuidanceItem(
      semester: 3,
      title: 'Core Computing & Data Structures',
      subtitle: 'Deep dive into fundamental algorithms, data structures, and relational databases.',
      focusAreas: [
        'Data Structures & Algorithms (Arrays, Linked Lists, Stacks, Queues)',
        'Database Management Systems (SQL, Relational Modeling)',
        'Computer Architecture & Digital Systems',
        'Web or App Development Foundations',
        'Competitive Programming & Problem Solving',
      ],
      recommendedNextActions: [
        'Solve 30+ foundational problems on arrays, strings, and recursion',
        'Design a normalized relational database schema with SQL',
        'Choose your primary development domain (Web, Mobile, AI/Data, Cloud)',
      ],
      milestoneGoal: 'Achieve comfort with basic DSA and build a database-driven CRUD application.',
    ),
    4: SemesterGuidanceItem(
      semester: 4,
      title: 'Advanced DSA & Development Skills',
      subtitle: 'Master trees, graphs, dynamic programming, operating systems, and full-stack projects.',
      focusAreas: [
        'Advanced DSA (Trees, Graphs, DP, Heaps)',
        'Operating Systems & Networking Basics',
        'API Design & Backend Frameworks',
        'Full-Stack or Data Science Portfolio Project',
        'Summer Internship Search Preparation',
      ],
      recommendedNextActions: [
        'Implement tree traversals and graph search (BFS/DFS)',
        'Build a full-stack project with RESTful APIs and persistent database',
        'Prepare your preliminary engineering resume',
      ],
      milestoneGoal: 'Complete your first production-ready portfolio project and prepare for internship applications.',
    ),
    5: SemesterGuidanceItem(
      semester: 5,
      title: 'Specialization, Major Projects & Placement Readiness',
      subtitle: 'Focus on high-level system design, targeted career domain skills, and technical interview prep.',
      focusAreas: [
        'Specialized Track (Cloud, AI/ML, DevOps, or Distributed Systems)',
        'System Design & Architecture Basics',
        'Major Collaborative Project',
        'DSA Problem-Solving Speed & Consistency',
        'Summer Internship Applications & Hackathons',
      ],
      recommendedNextActions: [
        'Build an end-to-end full-stack or ML project with automated testing',
        'Practice timed DSA mock challenges and LeetCode Mediums',
        'Craft an ATS-friendly engineering resume in Resume Studio',
      ],
      milestoneGoal: 'Land a summer technical internship and complete an advanced portfolio project.',
    ),
    6: SemesterGuidanceItem(
      semester: 6,
      title: 'Interview Preparation & Placement Sprint',
      subtitle: 'Rigorous preparation for campus recruitment, technical interviews, and core engineering exams.',
      focusAreas: [
        'Core Subject Revision (OS, DBMS, Networks, OOP)',
        'Mock Technical & HR Interviews',
        'Competitive Programming & LeetCode Sprints',
        'Resume Tailoring & Project Defense Preparation',
        'GATE / Higher Studies Preparation (if applicable)',
      ],
      recommendedNextActions: [
        'Conduct 5+ mock peer interviews covering DSA and core CS subjects',
        'Polish GitHub repositories with professional READMEs and architecture diagrams',
        'Export tailored resumes for Software, Data, and Core roles in Resume Studio',
      ],
      milestoneGoal: 'Reach full technical interview readiness with 150+ solved problems and 2 strong projects.',
    ),
    7: SemesterGuidanceItem(
      semester: 7,
      title: 'Campus Placements & Final Year Capstone',
      subtitle: 'Active participation in campus recruitment drives, company tests, and capstone engineering project.',
      focusAreas: [
        'On-Campus & Off-Campus Recruitment Drives',
        'Company-Specific Online Assessment (OA) Practice',
        'Final Year Capstone Project (Phase 1)',
        'Higher Studies Applications (GRE/GATE/IELTS if targeted)',
        'Professional Networking & Job Offers',
      ],
      recommendedNextActions: [
        'Track all recruitment applications, test schedules, and interview rounds',
        'Define capstone project scope, architecture, and technology stack',
        'Keep Resume Studio drafts updated with latest internship and project outcomes',
      ],
      milestoneGoal: 'Secure a high-impact engineering placement or graduate school admission.',
    ),
    8: SemesterGuidanceItem(
      semester: 8,
      title: 'Capstone Completion & Industry Transition',
      subtitle: 'Finalize your engineering thesis, transition into industry, and set up your lifelong career trajectory.',
      focusAreas: [
        'Capstone Project Completion & Defense',
        'Research Publication & Documentation',
        'Full-Time Onboarding & Industry Readiness',
        'Continuous Professional Learning & Upskilling',
        'Alumni Network & Community Engagement',
      ],
      recommendedNextActions: [
        'Complete project documentation, testing, and final university defense',
        'Learn tools used by your hiring company (Docker, Kubernetes, AWS, CI/CD)',
        'Archive college achievements and celebrate your engineering graduation',
      ],
      milestoneGoal: 'Graduate with distinction, publish or deliver your capstone project, and transition smoothly into engineering practice.',
    ),
  };

  /// Returns the guidance item for the specified semester (1-8).
  /// If an invalid semester is provided, defaults gracefully to semester 1 or 8.
  static SemesterGuidanceItem getGuidanceForSemester(int semester) {
    final clampedSemester = semester.clamp(1, 8);
    return _guidanceMap[clampedSemester] ?? _guidanceMap[1]!;
  }
}
