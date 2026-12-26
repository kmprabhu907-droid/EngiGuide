import '../models/learning_resource_model.dart';

class ResourceService {
  static final List<LearningResourceModel> _resources = [
    // ==========================================
    // PYTHON RESOURCES
    // ==========================================
    LearningResourceModel(
      id: 'res-py-doc-01',
      title: 'Python Official Documentation & Tutorial',
      description: 'The authoritative official guide covering Python syntax, data structures, and standard library modules.',
      provider: 'Python.org',
      url: 'https://docs.python.org/3/tutorial/',
      type: ResourceType.documentation,
      category: 'Programming Languages',
      skillId: 'python',
      topicId: 'basics',
      difficulty: 'Beginner',
      duration: 'Self-paced',
      tier: ResourceTier.startHere,
      isVerified: true,
      status: ResourceStatus.active,
    ),
    LearningResourceModel(
      id: 'res-py-yt-01',
      title: 'Python for Beginners — Full Course',
      description: 'Comprehensive 6-hour video covering variables, loops, functions, OOP, and practical beginner projects.',
      provider: 'FreeCodeCamp YouTube',
      url: 'https://www.youtube.com/watch?v=_uQrJ0TkZlc',
      type: ResourceType.youtube,
      category: 'Programming Languages',
      skillId: 'python',
      topicId: 'fundamentals',
      difficulty: 'Beginner',
      duration: '6 Hours',
      tier: ResourceTier.beginner,
      isVerified: true,
      status: ResourceStatus.active,
    ),
    LearningResourceModel(
      id: 'res-py-practice-01',
      title: 'LeetCode Python 50 Challenge Set',
      description: 'Solve real algorithmic and coding interview questions specifically filtered for Python solutions.',
      provider: 'LeetCode',
      url: 'https://leetcode.com/problemset/all/',
      type: ResourceType.practice,
      category: 'Programming Languages',
      skillId: 'python',
      topicId: 'practice',
      difficulty: 'Intermediate',
      duration: 'Daily Practice',
      tier: ResourceTier.intermediate,
      isVerified: true,
      status: ResourceStatus.active,
    ),
    LearningResourceModel(
      id: 'res-py-github-01',
      title: 'Awesome Python Curated Frameworks & Tools',
      description: 'Exhaustive curated list of production-grade Python libraries, tools, frameworks, and engineering utilities.',
      provider: 'GitHub',
      url: 'https://github.com/vinta/awesome-python',
      type: ResourceType.github,
      category: 'Programming Languages',
      skillId: 'python',
      topicId: 'ecosystem',
      difficulty: 'Advanced',
      duration: 'Reference Guide',
      tier: ResourceTier.advanced,
      isVerified: true,
      status: ResourceStatus.active,
    ),

    // ==========================================
    // C++ & DATA STRUCTURES RESOURCES
    // ==========================================
    LearningResourceModel(
      id: 'res-cpp-doc-01',
      title: 'C++ Reference & Standard Library (STL)',
      description: 'The definitive online encyclopedia of C++ keywords, STL containers, algorithms, and concurrency primitives.',
      provider: 'CppReference.com',
      url: 'https://en.cppreference.com/w/',
      type: ResourceType.documentation,
      category: 'Programming Languages',
      skillId: 'cpp',
      topicId: 'stl',
      difficulty: 'Intermediate',
      duration: 'Reference',
      tier: ResourceTier.startHere,
      isVerified: true,
      status: ResourceStatus.active,
    ),
    LearningResourceModel(
      id: 'res-cpp-yt-01',
      title: 'C++ Programming Course — Beginner to Advanced',
      description: 'In-depth tutorial covering pointers, memory allocation, templates, and high-performance algorithms.',
      provider: 'FreeCodeCamp YouTube',
      url: 'https://www.youtube.com/watch?v=vLnPwxZdW4Y',
      type: ResourceType.youtube,
      category: 'Programming Languages',
      skillId: 'cpp',
      topicId: 'core',
      difficulty: 'Beginner',
      duration: '4 Hours',
      tier: ResourceTier.beginner,
      isVerified: true,
      status: ResourceStatus.active,
    ),
    LearningResourceModel(
      id: 'res-dsa-course-01',
      title: 'Introduction to Algorithms (6.006)',
      description: 'Full semester of MIT undergraduate computer science lectures on algorithms, graphs, and dynamic programming.',
      provider: 'MIT OpenCourseWare',
      url: 'https://ocw.mit.edu/courses/6-006-introduction-to-algorithms-fall-2011/',
      type: ResourceType.course,
      category: 'Computer Science',
      skillId: 'dsa',
      topicId: 'algorithms',
      difficulty: 'Intermediate',
      duration: '40 Hours',
      tier: ResourceTier.intermediate,
      isVerified: true,
      status: ResourceStatus.active,
    ),
    LearningResourceModel(
      id: 'res-dsa-yt-01',
      title: 'Algorithms and Data Structures Tutorial',
      description: 'Visual walkthrough of stacks, queues, linked lists, binary search trees, and Dijkstra\'s algorithm.',
      provider: 'FreeCodeCamp YouTube',
      url: 'https://www.youtube.com/watch?v=8hly31xKli0',
      type: ResourceType.youtube,
      category: 'Computer Science',
      skillId: 'dsa',
      topicId: 'data-structures',
      difficulty: 'Beginner',
      duration: '5 Hours',
      tier: ResourceTier.startHere,
      isVerified: true,
      status: ResourceStatus.active,
    ),

    // ==========================================
    // WEB DEVELOPMENT RESOURCES
    // ==========================================
    LearningResourceModel(
      id: 'res-react-doc-01',
      title: 'React Official Documentation & Interactive Guide',
      description: 'Official interactive documentation teaching modern React with hooks, server components, and component architecture.',
      provider: 'React.dev',
      url: 'https://react.dev',
      type: ResourceType.documentation,
      category: 'Web Development',
      skillId: 'react',
      topicId: 'components',
      difficulty: 'Beginner',
      duration: 'Self-paced',
      tier: ResourceTier.startHere,
      isVerified: true,
      status: ResourceStatus.active,
    ),
    LearningResourceModel(
      id: 'res-react-yt-01',
      title: 'React 18 Full Course for Beginners',
      description: 'Build modern interactive single-page web applications from scratch with state, props, and custom hooks.',
      provider: 'FreeCodeCamp YouTube',
      url: 'https://www.youtube.com/watch?v=bMknfKXIFA8',
      type: ResourceType.youtube,
      category: 'Web Development',
      skillId: 'react',
      topicId: 'react-fundamentals',
      difficulty: 'Beginner',
      duration: '12 Hours',
      tier: ResourceTier.beginner,
      isVerified: true,
      status: ResourceStatus.active,
    ),
    LearningResourceModel(
      id: 'res-node-doc-01',
      title: 'Node.js Official Documentation & API Guides',
      description: 'Complete API reference for asynchronous event-driven JavaScript server development, file I/O, and HTTP servers.',
      provider: 'Nodejs.org',
      url: 'https://nodejs.org/docs/latest/api/',
      type: ResourceType.documentation,
      category: 'Web Development',
      skillId: 'nodejs',
      topicId: 'runtime',
      difficulty: 'Intermediate',
      duration: 'Reference',
      tier: ResourceTier.intermediate,
      isVerified: true,
      status: ResourceStatus.active,
    ),

    // ==========================================
    // MOBILE DEVELOPMENT (FLUTTER / DART)
    // ==========================================
    LearningResourceModel(
      id: 'res-flutter-doc-01',
      title: 'Flutter Official Documentation & Codelabs',
      description: 'Comprehensive guides for creating high-performance, cross-platform Android, iOS, and Web apps with Flutter.',
      provider: 'Docs.flutter.dev',
      url: 'https://docs.flutter.dev',
      type: ResourceType.documentation,
      category: 'Mobile Development',
      skillId: 'flutter',
      topicId: 'widgets',
      difficulty: 'Beginner',
      duration: 'Self-paced',
      tier: ResourceTier.startHere,
      isVerified: true,
      status: ResourceStatus.active,
    ),
    LearningResourceModel(
      id: 'res-flutter-yt-01',
      title: 'Flutter Crash Course for Beginners',
      description: 'Hands-on video guide to building modern mobile user interfaces, state management, and API integrations.',
      provider: 'FreeCodeCamp YouTube',
      url: 'https://www.youtube.com/watch?v=VPvVD8t02U8',
      type: ResourceType.youtube,
      category: 'Mobile Development',
      skillId: 'flutter',
      topicId: 'app-dev',
      difficulty: 'Beginner',
      duration: '3 Hours',
      tier: ResourceTier.beginner,
      isVerified: true,
      status: ResourceStatus.active,
    ),

    // ==========================================
    // DATA & DATABASES
    // ==========================================
    LearningResourceModel(
      id: 'res-sql-doc-01',
      title: 'PostgreSQL Relational Database Documentation',
      description: 'Official manual for the world\'s most advanced open-source relational database, covering SQL, indexes, and transactions.',
      provider: 'PostgreSQL.org',
      url: 'https://www.postgresql.org/docs/',
      type: ResourceType.documentation,
      category: 'Data & Databases',
      skillId: 'sql',
      topicId: 'rdbms',
      difficulty: 'Beginner',
      duration: 'Reference',
      tier: ResourceTier.startHere,
      isVerified: true,
      status: ResourceStatus.active,
    ),
    LearningResourceModel(
      id: 'res-sql-yt-01',
      title: 'SQL Database Course for Beginners',
      description: 'Master SQL database queries, JOINs, group functions, schema design, and indexes.',
      provider: 'FreeCodeCamp YouTube',
      url: 'https://www.youtube.com/watch?v=HXV3zeQKqGY',
      type: ResourceType.youtube,
      category: 'Data & Databases',
      skillId: 'sql',
      topicId: 'queries',
      difficulty: 'Beginner',
      duration: '4 Hours',
      tier: ResourceTier.beginner,
      isVerified: true,
      status: ResourceStatus.active,
    ),
    LearningResourceModel(
      id: 'res-sql-practice-01',
      title: 'SQLZoo Interactive Query Exercises',
      description: 'Interactive browser-based sandbox to practice SQL SELECT statements, aggregate queries, and table JOINs.',
      provider: 'SQLZoo',
      url: 'https://sqlzoo.net',
      type: ResourceType.practice,
      category: 'Data & Databases',
      skillId: 'sql',
      topicId: 'interactive-sql',
      difficulty: 'Beginner',
      duration: 'Self-paced',
      tier: ResourceTier.intermediate,
      isVerified: true,
      status: ResourceStatus.active,
    ),

    // ==========================================
    // MACHINE LEARNING & AI
    // ==========================================
    LearningResourceModel(
      id: 'res-ml-doc-01',
      title: 'Scikit-Learn Machine Learning in Python',
      description: 'Official API documentation with examples for classification, regression, clustering, and model evaluation.',
      provider: 'Scikit-learn.org',
      url: 'https://scikit-learn.org/stable/',
      type: ResourceType.documentation,
      category: 'Machine Learning',
      skillId: 'machine_learning',
      topicId: 'supervised',
      difficulty: 'Intermediate',
      duration: 'Reference',
      tier: ResourceTier.startHere,
      isVerified: true,
      status: ResourceStatus.active,
    ),
    LearningResourceModel(
      id: 'res-ml-course-01',
      title: 'Machine Learning Specialization by Andrew Ng',
      description: 'World-renowned foundational course covering regression, neural networks, decision trees, and best practices in AI.',
      provider: 'DeepLearning.AI / Coursera',
      url: 'https://www.coursera.org/specializations/machine-learning-introduction',
      type: ResourceType.course,
      category: 'Machine Learning',
      skillId: 'machine_learning',
      topicId: 'foundations',
      difficulty: 'Intermediate',
      duration: '60 Hours',
      tier: ResourceTier.intermediate,
      isVerified: true,
      status: ResourceStatus.active,
    ),
    LearningResourceModel(
      id: 'res-kaggle-practice-01',
      title: 'Kaggle Competitions & Datasets Sandbox',
      description: 'Participate in data science competitions, explore open real-world datasets, and build collaborative ML notebooks.',
      provider: 'Kaggle',
      url: 'https://www.kaggle.com',
      type: ResourceType.practice,
      category: 'Machine Learning',
      skillId: 'machine_learning',
      topicId: 'competitions',
      difficulty: 'Advanced',
      duration: 'Ongoing',
      tier: ResourceTier.advanced,
      isVerified: true,
      status: ResourceStatus.active,
    ),

    // ==========================================
    // DEVOPS, CLOUD & TOOLS
    // ==========================================
    LearningResourceModel(
      id: 'res-docker-doc-01',
      title: 'Docker Official Documentation & Guides',
      description: 'Learn how to build Dockerfiles, manage images, coordinate containers with Docker Compose, and configure networks.',
      provider: 'Docs.docker.com',
      url: 'https://docs.docker.com',
      type: ResourceType.documentation,
      category: 'DevOps',
      skillId: 'docker',
      topicId: 'containers',
      difficulty: 'Beginner',
      duration: 'Self-paced',
      tier: ResourceTier.startHere,
      isVerified: true,
      status: ResourceStatus.active,
    ),
    LearningResourceModel(
      id: 'res-docker-yt-01',
      title: 'Docker Tutorial for Beginners',
      description: 'Visual step-by-step introduction to containers, images, volumes, and multi-container Docker Compose apps.',
      provider: 'FreeCodeCamp YouTube',
      url: 'https://www.youtube.com/watch?v=3c-iBn73dDE',
      type: ResourceType.youtube,
      category: 'DevOps',
      skillId: 'docker',
      topicId: 'containers-practical',
      difficulty: 'Beginner',
      duration: '2 Hours',
      tier: ResourceTier.beginner,
      isVerified: true,
      status: ResourceStatus.active,
    ),
    LearningResourceModel(
      id: 'res-git-doc-01',
      title: 'Pro Git Book & Reference Manual',
      description: 'The authoritative open-source textbook detailing Git internals, branch workflows, rebasing, and GitHub integration.',
      provider: 'Git-scm.com',
      url: 'https://git-scm.com/doc',
      type: ResourceType.documentation,
      category: 'Developer Tools',
      skillId: 'git',
      topicId: 'version-control',
      difficulty: 'Beginner',
      duration: 'Self-paced',
      tier: ResourceTier.startHere,
      isVerified: true,
      status: ResourceStatus.active,
    ),

    // ==========================================
    // CORE ENGINEERING (CAD & VLSI)
    // ==========================================
    LearningResourceModel(
      id: 'res-cad-official-01',
      title: 'SolidWorks Official 3D CAD Overview & Hub',
      description: 'Official manufacturer portal providing tutorials, system requirements, and mechanical modeling whitepapers.',
      provider: 'SolidWorks Official',
      url: 'https://www.solidworks.com',
      type: ResourceType.officialWebsite,
      category: 'Engineering Software',
      skillId: 'solidworks',
      topicId: 'cad-modeling',
      difficulty: 'Beginner',
      duration: 'Self-paced',
      tier: ResourceTier.startHere,
      isVerified: true,
      status: ResourceStatus.active,
    ),
    LearningResourceModel(
      id: 'res-vlsi-nptel-01',
      title: 'Digital VLSI Design & Verilog Course',
      description: 'Comprehensive academic lectures on digital circuit design, CMOS gates, synthesis, and FPGA implementation.',
      provider: 'NPTEL India',
      url: 'https://www.youtube.com/watch?v=5aK2F1g0Y4o',
      type: ResourceType.youtube,
      category: 'Engineering Software',
      skillId: 'embedded_c',
      topicId: 'vlsi',
      difficulty: 'Advanced',
      duration: '8 Hours',
      tier: ResourceTier.advanced,
      isVerified: true,
      status: ResourceStatus.active,
    ),

    // ==========================================
    // UNCONFIGURED / PLACEHOLDER AUDITED CASE
    // ==========================================
    LearningResourceModel(
      id: 'res-unconfigured-sample',
      title: 'Advanced Quantum Computing Workshop',
      description: 'Upcoming university lecture series currently being curated and scheduled for verification.',
      provider: 'University Consortium',
      url: null, // intentionally null
      type: ResourceType.course,
      category: 'Specialized',
      skillId: 'quantum',
      topicId: 'quantum-circuits',
      difficulty: 'Advanced',
      duration: 'To be announced',
      tier: ResourceTier.advanced,
      isVerified: false,
      status: ResourceStatus.unconfigured,
    ),
  ];

  // --- QUERY METHODS ---

  static List<LearningResourceModel> getAllResources() => List.unmodifiable(_resources);

  static List<LearningResourceModel> getActiveResources() {
    return _resources.where((r) => r.status == ResourceStatus.active).toList();
  }

  static LearningResourceModel? getResourceById(String id) {
    try {
      return _resources.firstWhere((r) => r.id == id);
    } catch (_) {
      return null;
    }
  }

  static List<LearningResourceModel> getResourcesBySkill(String skillId) {
    final clean = skillId.toLowerCase().trim();
    return _resources.where((r) => r.skillId.toLowerCase() == clean).toList();
  }

  static List<LearningResourceModel> getResourcesForSkill(String skillId) => getResourcesBySkill(skillId);

  /// Groups resources into START HERE -> BEGINNER -> INTERMEDIATE -> ADVANCED
  static Map<ResourceTier, List<LearningResourceModel>> getResourcesBySkillGrouped(String skillId) {
    final list = getResourcesBySkill(skillId);
    final map = <ResourceTier, List<LearningResourceModel>>{
      ResourceTier.startHere: [],
      ResourceTier.beginner: [],
      ResourceTier.intermediate: [],
      ResourceTier.advanced: [],
    };

    for (final res in list) {
      map[res.tier]?.add(res);
    }
    return map;
  }

  static List<String> getCategories() {
    final set = <String>{'All'};
    for (final r in _resources) {
      if (r.category.isNotEmpty) set.add(r.category);
    }
    return set.toList();
  }

  static List<String> getResourceTypes() {
    return [
      'All',
      'YouTube Video',
      'Official Documentation',
      'Full Course',
      'Practice Platform',
      'GitHub Repository',
      'Official Website',
      'In-Depth Article',
    ];
  }

  static List<LearningResourceModel> searchResources(String query) {
    if (query.trim().isEmpty) return getAllResources();
    final q = query.toLowerCase().trim();

    return _resources.where((r) {
      return r.title.toLowerCase().contains(q) ||
          r.provider.toLowerCase().contains(q) ||
          r.description.toLowerCase().contains(q) ||
          r.skillId.toLowerCase().contains(q) ||
          r.topicId.toLowerCase().contains(q) ||
          r.category.toLowerCase().contains(q);
    }).toList();
  }

  static List<LearningResourceModel> filterResources({
    String? query,
    String? category,
    String? typeLabel,
    String? difficulty,
    String? skillId,
  }) {
    var list = getAllResources();

    if (query != null && query.trim().isNotEmpty) {
      final q = query.toLowerCase().trim();
      list = list.where((r) {
        return r.title.toLowerCase().contains(q) ||
            r.provider.toLowerCase().contains(q) ||
            r.description.toLowerCase().contains(q) ||
            r.skillId.toLowerCase().contains(q) ||
            r.topicId.toLowerCase().contains(q) ||
            r.category.toLowerCase().contains(q);
      }).toList();
    }

    if (category != null && category != 'All' && category.isNotEmpty) {
      list = list.where((r) => r.category.toLowerCase() == category.toLowerCase()).toList();
    }

    if (skillId != null && skillId.isNotEmpty && skillId != 'all') {
      list = list.where((r) => r.skillId.toLowerCase() == skillId.toLowerCase()).toList();
    }

    if (difficulty != null && difficulty != 'All' && difficulty.isNotEmpty) {
      list = list.where((r) => r.difficulty.toLowerCase() == difficulty.toLowerCase()).toList();
    }

    if (typeLabel != null && typeLabel != 'All' && typeLabel.isNotEmpty) {
      list = list.where((r) => r.typeLabel.toLowerCase() == typeLabel.toLowerCase()).toList();
    }

    return list;
  }
}
