import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/roadmap_model.dart';
import '../models/project_model.dart';
import '../models/career_model.dart';
import '../models/personalized_roadmap_model.dart';
import '../services/career_service.dart';
import '../services/firestore_service.dart';

class CareerProvider with ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();

  CareerModel? _activeCareerGoal;
  CareerModel? get activeCareerGoal => _activeCareerGoal;

  PersonalizedRoadmapModel? _activePersonalizedRoadmap;
  PersonalizedRoadmapModel? get activePersonalizedRoadmap => _activePersonalizedRoadmap;

  List<ProjectModel> _projects = [];
  String _selectedProjectCategory = 'All';

  final List<CareerRoadmapModel> _roadmaps = [
    CareerRoadmapModel(
      id: 'road_1',
      title: 'Software Developer (Full-Stack & Backend)',
      description: 'Master Data Structures, System Design, REST APIs, SQL, and Cloud Deployment.',
      iconName: 'code',
      salaryRange: '₹8 - 25 LPA',
      requiredSkills: ['Data Structures', 'System Design', 'Git', 'REST APIs', 'SQL'],
      milestones: [
        MilestoneItemModel(id: 'm1', title: 'Language Foundations & OOP', description: 'Master C++/Java/Python, Memory Management, and OOP concepts.', isCompleted: true),
        MilestoneItemModel(id: 'm2', title: 'Data Structures & Algorithms', description: 'Arrays, Trees, Graphs, Sorting, and Dynamic Programming.', isCompleted: true),
        MilestoneItemModel(id: 'm3', title: 'RESTful API & Database Design', description: 'Node.js/Spring Boot, PostgreSQL, MongoDB, and Redis caching.', isCompleted: false),
        MilestoneItemModel(id: 'm4', title: 'System Architecture & DevOps', description: 'Microservices, Docker, Kubernetes, AWS, and CI/CD pipelines.', isCompleted: false),
      ],
    ),
    CareerRoadmapModel(
      id: 'road_2',
      title: 'AI & Machine Learning Engineer',
      description: 'Build Machine Learning models, Neural Networks, Computer Vision & LLM systems.',
      iconName: 'psychology',
      salaryRange: '₹10 - 35 LPA',
      requiredSkills: ['Python', 'PyTorch', 'TensorFlow', 'Scikit-Learn', 'LLMs'],
      milestones: [
        MilestoneItemModel(id: 'm1', title: 'Linear Algebra & Python Stack', description: 'NumPy, Pandas, Matplotlib, Calculus, and Data Exploration.', isCompleted: true),
        MilestoneItemModel(id: 'm2', title: 'Supervised & Unsupervised ML', description: 'Regression, Classification, Decision Trees, Random Forests, XGBoost.', isCompleted: false),
        MilestoneItemModel(id: 'm3', title: 'Deep Learning & Transformers', description: 'CNNs, RNNs, PyTorch, BERT, GPT, and Prompt Engineering.', isCompleted: false),
        MilestoneItemModel(id: 'm4', title: 'MLOps & Model Deployment', description: 'FastAPI, Docker, MLflow, and TensorRT optimization.', isCompleted: false),
      ],
    ),
    CareerRoadmapModel(
      id: 'road_3',
      title: 'Data Analyst & Data Scientist',
      description: 'Analyze complex engineering datasets, statistical modeling & BI dashboards.',
      iconName: 'analytics',
      salaryRange: '₹7 - 20 LPA',
      requiredSkills: ['SQL', 'Pandas', 'PowerBI', 'Tableau', 'Statistics'],
      milestones: [
        MilestoneItemModel(id: 'm1', title: 'Advanced SQL & Data Querying', description: 'Complex joins, window functions, indexing, and query optimization.', isCompleted: true),
        MilestoneItemModel(id: 'm2', title: 'Data Wrangling & Visualization', description: 'Pandas, Seaborn, PowerBI dashboards, and ETL pipelines.', isCompleted: true),
        MilestoneItemModel(id: 'm3', title: 'Statistical Modeling & Hypothesis Testing', description: 'Probability, A/B Testing, Regression, and Time-series forecasting.', isCompleted: false),
      ],
    ),
    CareerRoadmapModel(
      id: 'road_4',
      title: 'Cloud & DevOps Engineer',
      description: 'Automate CI/CD pipelines, containerize applications & manage AWS/GCP infra.',
      iconName: 'cloud',
      salaryRange: '₹9 - 30 LPA',
      requiredSkills: ['Docker', 'Kubernetes', 'AWS', 'Linux', 'Terraform'],
      milestones: [
        MilestoneItemModel(id: 'm1', title: 'Linux Administration & Shell Scripting', description: 'Bash, Cron, Networking protocols, and Systemd services.', isCompleted: true),
        MilestoneItemModel(id: 'm2', title: 'Containerization & Infrastructure as Code', description: 'Docker multi-stage builds, Docker Compose, and Terraform.', isCompleted: false),
        MilestoneItemModel(id: 'm3', title: 'Cloud Orchestration & CI/CD Pipelines', description: 'AWS EKS, Kubernetes Helm charts, and GitHub Actions.', isCompleted: false),
      ],
    ),
    CareerRoadmapModel(
      id: 'road_5',
      title: 'Flutter Mobile App Engineer',
      description: 'Build high-performance native iOS and Android apps with Dart and Flutter.',
      iconName: 'smartphone',
      salaryRange: '₹8 - 22 LPA',
      requiredSkills: ['Dart', 'Flutter', 'State Management', 'Firebase', 'Clean Architecture'],
      milestones: [
        MilestoneItemModel(id: 'm1', title: 'Dart Fundamentals & Material 3 UI', description: 'Dart OOP, Layouts, Widgets, Animations, and Custom Themes.', isCompleted: true),
        MilestoneItemModel(id: 'm2', title: 'State Management & Architecture', description: 'Provider / BLoC, Clean Architecture, REST APIs, and Firebase Auth.', isCompleted: true),
        MilestoneItemModel(id: 'm3', title: 'Native Integrations & Publishing', description: 'Dart FFI, Google Play Store / App Store deployment, and AdMob.', isCompleted: false),
      ],
    ),
    CareerRoadmapModel(
      id: 'road_6',
      title: 'Cybersecurity & Ethical Hacking',
      description: 'Penetration testing, network security, cryptography & vulnerability assessment.',
      iconName: 'security',
      salaryRange: '₹8 - 24 LPA',
      requiredSkills: ['Networking', 'Linux', 'Ethical Hacking', 'Wireshark', 'Metasploit'],
      milestones: [
        MilestoneItemModel(id: 'm1', title: 'Computer Networks & Protocols', description: 'TCP/IP model, OSI layers, DNS, VPNs, and Packet Inspection.', isCompleted: true),
        MilestoneItemModel(id: 'm2', title: 'Vulnerability Assessment & Pentesting', description: 'Nmap, Wireshark, Metasploit, OWASP Top 10, and Burp Suite.', isCompleted: false),
        MilestoneItemModel(id: 'm3', title: 'Defensive Security & Cryptography', description: 'SIEM tools, PKI, AES Encryption, and Incident Response.', isCompleted: false),
      ],
    ),
  ];

  List<ProjectModel> get projects {
    if (_selectedProjectCategory == 'All') return _projects;
    return _projects.where((p) => p.category.contains(_selectedProjectCategory)).toList();
  }

  String get selectedProjectCategory => _selectedProjectCategory;
  List<CareerRoadmapModel> get roadmaps => _roadmaps;

  CareerProvider() {
    _projects = _firestoreService.getMockProjects();
    _loadActiveGoal();
    _loadActiveRoadmap();
  }

  Future<void> _loadActiveGoal() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final goalId = prefs.getString('active_career_goal_id');
      if (goalId != null && goalId.isNotEmpty) {
        _activeCareerGoal = CareerService.getCareerById(goalId);
        notifyListeners();
      }
    } catch (_) {}
  }

  Future<void> _loadActiveRoadmap() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final roadmapRaw = prefs.getString('active_personalized_roadmap_json');
      if (roadmapRaw != null && roadmapRaw.isNotEmpty) {
        final decoded = jsonDecode(roadmapRaw);
        _activePersonalizedRoadmap = PersonalizedRoadmapModel.fromMap(decoded);
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error loading cached roadmap: $e');
    }
  }

  Future<void> setActiveCareerGoal(CareerModel career) async {
    _activeCareerGoal = career;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('active_career_goal_id', career.id);
    } catch (_) {}
  }

  Future<void> setPersonalizedRoadmap(PersonalizedRoadmapModel roadmap, {String? uid}) async {
    _activePersonalizedRoadmap = roadmap;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('active_personalized_roadmap_json', jsonEncode(roadmap.toMap()));
    } catch (_) {}

    if (uid != null && uid.isNotEmpty) {
      try {
        await _firestoreService.saveUserRoadmap(uid, roadmap);
      } catch (e) {
        debugPrint('Firestore saveUserRoadmap error: $e');
      }
    }
  }

  Future<void> toggleRoadmapTopic(String phaseId, String skillId, String topicId, {String? uid}) async {
    if (_activePersonalizedRoadmap == null) return;

    final updatedPhases = _activePersonalizedRoadmap!.phases.map((phase) {
      if (phase.id != phaseId) return phase;

      final updatedSkills = phase.skills.map((skill) {
        if (skill.skillId != skillId) return skill;

        final updatedTopics = skill.topics.map((topic) {
          if (topic.id != topicId) return topic;
          return topic.copyWith(isCompleted: !topic.isCompleted);
        }).toList();

        final allTopicsDone = updatedTopics.every((t) => t.isCompleted);
        final anyTopicDone = updatedTopics.any((t) => t.isCompleted);

        RoadmapItemStatus newStatus = RoadmapItemStatus.notStarted;
        if (allTopicsDone) {
          newStatus = RoadmapItemStatus.completed;
        } else if (anyTopicDone) {
          newStatus = RoadmapItemStatus.inProgress;
        }

        return skill.copyWith(
          topics: updatedTopics,
          status: newStatus,
        );
      }).toList();

      return phase.copyWith(skills: updatedSkills);
    }).toList();

    final updatedRoadmap = _activePersonalizedRoadmap!.copyWith(
      phases: updatedPhases,
      updatedAt: DateTime.now(),
    );

    await setPersonalizedRoadmap(updatedRoadmap, uid: uid);
  }

  Future<void> toggleRoadmapSkillStatus(String phaseId, String skillId, {String? uid}) async {
    if (_activePersonalizedRoadmap == null) return;

    final updatedPhases = _activePersonalizedRoadmap!.phases.map((phase) {
      if (phase.id != phaseId) return phase;

      final updatedSkills = phase.skills.map((skill) {
        if (skill.skillId != skillId) return skill;

        final willBeCompleted = skill.status != RoadmapItemStatus.completed;
        final updatedTopics = skill.topics.map((t) => t.copyWith(isCompleted: willBeCompleted)).toList();

        return skill.copyWith(
          status: willBeCompleted ? RoadmapItemStatus.completed : RoadmapItemStatus.notStarted,
          topics: updatedTopics,
        );
      }).toList();

      return phase.copyWith(skills: updatedSkills);
    }).toList();

    final updatedRoadmap = _activePersonalizedRoadmap!.copyWith(
      phases: updatedPhases,
      updatedAt: DateTime.now(),
    );

    await setPersonalizedRoadmap(updatedRoadmap, uid: uid);
  }

  Future<void> toggleRoadmapMilestone(String phaseId, String milestoneId, {String? uid}) async {
    if (_activePersonalizedRoadmap == null) return;

    final updatedPhases = _activePersonalizedRoadmap!.phases.map((phase) {
      if (phase.id != phaseId) return phase;

      final updatedMilestones = phase.milestones.map((m) {
        if (m.id != milestoneId) return m;
        return m.copyWith(isCompleted: !m.isCompleted);
      }).toList();

      return phase.copyWith(milestones: updatedMilestones);
    }).toList();

    final updatedRoadmap = _activePersonalizedRoadmap!.copyWith(
      phases: updatedPhases,
      updatedAt: DateTime.now(),
    );

    await setPersonalizedRoadmap(updatedRoadmap, uid: uid);
  }

  Future<void> clearPersonalizedRoadmap({String? uid}) async {
    _activePersonalizedRoadmap = null;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('active_personalized_roadmap_json');
    } catch (_) {}
  }

  void setProjectCategory(String category) {
    _selectedProjectCategory = category;
    notifyListeners();
  }

  void toggleProjectBookmark(String projectId) {
    final index = _projects.indexWhere((p) => p.id == projectId);
    if (index != -1) {
      _projects[index] = _projects[index].copyWith(isBookmarked: !_projects[index].isBookmarked);
      notifyListeners();
    }
  }

  void toggleMilestoneCompletion(String roadmapId, String milestoneId) {
    final rIndex = _roadmaps.indexWhere((r) => r.id == roadmapId);
    if (rIndex != -1) {
      final roadmap = _roadmaps[rIndex];
      final mList = List<MilestoneItemModel>.from(roadmap.milestones);
      final mIndex = mList.indexWhere((m) => m.id == milestoneId);
      if (mIndex != -1) {
        mList[mIndex] = mList[mIndex].copyWith(isCompleted: !mList[mIndex].isCompleted);
        _roadmaps[rIndex] = CareerRoadmapModel(
          id: roadmap.id,
          title: roadmap.title,
          description: roadmap.description,
          iconName: roadmap.iconName,
          salaryRange: roadmap.salaryRange,
          requiredSkills: roadmap.requiredSkills,
          milestones: mList,
        );
        notifyListeners();
      }
    }
  }
}
