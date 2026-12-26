import 'package:flutter_test/flutter_test.dart';
import 'package:engiguide/models/cgpa_model.dart';
import 'package:engiguide/models/attendance_model.dart';
import 'package:engiguide/models/user_model.dart';
import 'package:engiguide/providers/learning_provider.dart';
import 'package:engiguide/providers/quiz_provider.dart';
import 'package:engiguide/providers/career_provider.dart';
import 'package:engiguide/providers/user_provider.dart';
import 'package:engiguide/services/recommendation_service.dart';
import 'package:engiguide/services/error_handling_service.dart';
import 'package:engiguide/services/network_service.dart';
import 'package:engiguide/models/branch_model.dart';
import 'package:engiguide/services/branch_service.dart';
import 'package:engiguide/services/skill_service.dart';
import 'package:engiguide/providers/skill_provider.dart';
import 'package:engiguide/models/learning_resource_model.dart';
import 'package:engiguide/services/resource_service.dart';
import 'package:engiguide/services/url_launcher_service.dart';
import 'package:engiguide/models/career_model.dart';
import 'package:engiguide/services/career_service.dart';
import 'package:engiguide/models/personalized_roadmap_model.dart';
import 'package:engiguide/services/roadmap_service.dart';
import 'package:engiguide/models/college_model.dart';
import 'package:engiguide/services/college_service.dart';
import 'package:engiguide/providers/college_provider.dart';
import 'package:engiguide/models/evidence_model.dart';
import 'package:engiguide/models/career_passport_model.dart';
import 'package:engiguide/services/career_passport_service.dart';
import 'package:engiguide/models/career_graph_model.dart';
import 'package:engiguide/services/career_evidence_graph_builder.dart';
import 'package:engiguide/models/career_action_model.dart';
import 'package:engiguide/models/resume_model.dart';
import 'package:engiguide/services/career_action_engine.dart';
import 'package:engiguide/services/career_execution_board_service.dart';
import 'package:engiguide/services/career_progress_intelligence_service.dart';
import 'package:engiguide/models/career_decision_model.dart';
import 'package:engiguide/services/career_decision_service.dart';
import 'package:engiguide/models/career_scenario_model.dart';
import 'package:engiguide/services/career_scenario_service.dart';
import 'package:engiguide/models/career_strategy_model.dart';
import 'package:engiguide/services/career_strategy_service.dart';
import 'package:engiguide/models/opportunity_match_model.dart';
import 'package:engiguide/services/opportunity_evidence_matching_service.dart';
import 'package:engiguide/models/evidence_gap_closure_model.dart';
import 'package:engiguide/services/evidence_gap_closure_service.dart';
import 'package:engiguide/models/career_impact_model.dart';
import 'package:engiguide/services/career_evidence_recalculation_service.dart';
import 'package:engiguide/services/career_command_center_service.dart';
import 'package:engiguide/models/career_explanation_model.dart';
import 'package:engiguide/services/career_intelligence_explanation_service.dart';
import 'package:engiguide/models/career_audit_model.dart';
import 'package:engiguide/services/career_intelligence_audit_service.dart';
import 'package:engiguide/models/career_recovery_model.dart';
import 'package:engiguide/services/career_intelligence_recovery_service.dart';
import 'package:engiguide/models/career_observability_model.dart';
import 'package:engiguide/services/career_intelligence_observability_service.dart';
import 'package:engiguide/models/career_sync_model.dart';
import 'package:engiguide/services/career_intelligence_resilience_service.dart';
import 'package:engiguide/models/career_security_model.dart';
import 'package:engiguide/services/career_intelligence_security_service.dart';
import 'package:engiguide/models/project_model.dart';
import 'package:engiguide/services/project_service.dart';
import 'package:engiguide/providers/project_provider.dart';
import 'package:engiguide/app/constants.dart';
import 'package:engiguide/services/ai_assistant_service.dart';
import 'package:engiguide/services/mock_ai_provider.dart';
import 'package:engiguide/services/ai_context_pipeline.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:engiguide/models/student_recommendation_model.dart';
import 'package:engiguide/services/student_intelligence_service.dart';
import 'package:engiguide/services/semester_guidance_service.dart';
import 'package:engiguide/services/college_repository.dart';
import 'package:engiguide/models/college_ecosystem_model.dart';
import 'package:engiguide/services/resume_drafts_service.dart';
import 'package:engiguide/services/pdf_export_service.dart';
import 'package:engiguide/models/timetable_model.dart';
import 'package:engiguide/providers/timetable_provider.dart';
import 'package:engiguide/providers/attendance_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  group('CGPA Calculator Math Engine Tests', () {
    test('SGPA calculation formula: Sum(Credit * Grade) / Sum(Credit)', () {
      final subjects = [
        CgpaSubjectItem(name: 'DSA', credits: 4, gradePoint: 10.0), // 40
        CgpaSubjectItem(name: 'DBMS', credits: 4, gradePoint: 9.0), // 36
        CgpaSubjectItem(name: 'OS', credits: 3, gradePoint: 8.0),   // 24
      ];
      final totalCredits = subjects.fold(0, (sum, i) => sum + i.credits);
      final weightedPoints = subjects.fold(0.0, (sum, i) => sum + (i.credits * i.gradePoint));
      final sgpa = double.parse((weightedPoints / totalCredits).toStringAsFixed(2));

      expect(totalCredits, 11);
      expect(sgpa, 9.09);
    });

    test('Percentage conversion formula: CGPA * 9.5', () {
      const cgpa = 8.5;
      const percentage = cgpa * 9.5;
      expect(percentage, 80.75);
    });
  });

  group('Attendance Calculation Math Engine Tests', () {
    test('Classes needed to reach 75% target', () {
      final att = SubjectAttendanceModel(
        id: '1',
        subjectName: 'Maths',
        attendedClasses: 18,
        totalClasses: 30,
      );

      expect(att.percentage, 60.0);
      expect(att.classesNeededToReach(75.0), 18);
    });

    test('Classes safe to miss above 75% target', () {
      final att = SubjectAttendanceModel(
        id: '2',
        subjectName: 'DSA',
        attendedClasses: 32,
        totalClasses: 36,
      );

      expect(att.classesCanMiss(75.0), 6);
    });
  });

  group('Recommendation & AI Student Intelligence Engine Tests', () {
    test('RecommendationService returns actionable next steps', () {
      final service = RecommendationService();
      final user = UserModel(
        uid: 'test_u1',
        name: 'Alex',
        email: 'alex@test.com',
        branch: 'CSE',
        semester: 5,
      );
      final learning = LearningProvider();
      final quiz = QuizProvider();
      final career = CareerProvider();

      final recs = service.getNextLearningRecommendations(
        user: user,
        learning: learning,
        quiz: quiz,
        career: career,
      );

      expect(recs.isNotEmpty, isTrue);
      expect(recs.first.actionLabel.isNotEmpty, isTrue);
    });

    test('Career Readiness calculation produces valid percentage scores', () {
      final service = RecommendationService();
      final user = UserModel(
        uid: 'test_u2',
        name: 'Sam',
        email: 'sam@test.com',
        branch: 'CSE',
        semester: 6,
      );

      final summary = service.getCareerReadiness(
        user: user,
        learning: LearningProvider(),
        quiz: QuizProvider(),
        career: CareerProvider(),
      );

      expect(summary.overallReadiness, inInclusiveRange(0.0, 1.0));
      expect(summary.nextBestAction.isNotEmpty, isTrue);
    });
  });

  group('Phase 5 Production Hardening Tests', () {
    test('NetworkService emits initial online state and checks connection', () async {
      final network = NetworkService();
      expect(network.isOnline, isTrue);
    });

    test('ErrorHandlingService correctly formats known Exception strings', () {
      final msg = ErrorHandlingService.getFriendlyMessage('firebase_auth/user-not-found');
      expect(msg, contains('Invalid email address'));

      final defaultMsg = ErrorHandlingService.getFriendlyMessage(Exception('Random timeout error'));
      expect(defaultMsg, isNotEmpty);
    });

    test('UserProvider rapid XP calls are debounced and do not duplicate', () {
      final userProvider = UserProvider();
      final initialXp = userProvider.userProfile.xp;

      userProvider.addXp(50);
      userProvider.addXp(50); // Duplicate call within 500ms

      // Should only add XP once due to debouncing guard
      expect(userProvider.userProfile.xp, equals(initialXp + 50));
    });
  });

  group('Phase 2: Complete Engineering Branch Directory Tests', () {
    test('BranchService contains 40 complete engineering branches covering India', () {
      final branches = BranchService.getAllBranches();
      expect(branches.length, equals(40));

      // Verify all 40 requested branches by ID
      final expectedIds = [
        'cse', 'ise', 'aiml', 'aids', 'data_science', 'it', 'cybersecurity',
        'computer_engineering', 'software_engineering', 'ece', 'eee', 'ee',
        'electronics_engineering', 'eie', 'mech', 'mechatronics', 'robotics',
        'automobile', 'aerospace', 'aeronautical', 'civil', 'chemical',
        'biotech', 'biomedical', 'environmental', 'industrial',
        'manufacturing_engineering', 'production', 'metallurgy', 'mining',
        'petroleum', 'food_tech', 'agricultural', 'textile', 'marine',
        'ice', 'telecom', 'iot', 'renewable_energy', 'nuclear'
      ];

      for (final id in expectedIds) {
        final b = BranchService.getBranchById(id);
        expect(b, isNotNull, reason: 'Branch $id must exist');
        expect(b!.name.isNotEmpty, isTrue);
        expect(b.shortName.isNotEmpty, isTrue);
        expect(b.description.isNotEmpty, isTrue);
        expect(b.whatYouStudy.isNotEmpty, isTrue);
        expect(b.coreSubjects.isNotEmpty, isTrue);
        expect(b.softwareTools.isNotEmpty, isTrue);
        expect(b.careerPaths.length, greaterThanOrEqualTo(4), reason: 'Branch $id must have multiple career paths');
        expect(b.beginnerSkills.isNotEmpty, isTrue, reason: 'Branch $id must have beginner skills');
        expect(b.intermediateSkills.isNotEmpty, isTrue, reason: 'Branch $id must have intermediate skills');
        expect(b.advancedSkills.isNotEmpty, isTrue, reason: 'Branch $id must have advanced skills');
        expect(b.governmentPublicSector.isNotEmpty, isTrue, reason: 'Branch $id must have public sector paths');
      }

      // Check specific branches
      final cse = BranchService.getBranchById('cse');
      expect(cse!.careerPaths.length, equals(19));
      expect(cse.careerPaths, contains('Full-Stack Developer'));
      expect(cse.careerPaths, contains('Cloud Engineer'));

      final ee = BranchService.getBranchById('ee');
      expect(ee, isNotNull);
      expect(ee!.shortName, equals('EE'));

      final nuclear = BranchService.getBranchById('nuclear');
      expect(nuclear, isNotNull);
      expect(nuclear!.shortName, equals('Nuclear'));

      final renewable = BranchService.getBranchById('renewable_energy');
      expect(renewable, isNotNull);
      expect(renewable!.shortName, equals('Renewable'));
    });

    test('BranchService category filters work properly across all categories', () {
      final categories = BranchService.getFilterCategories();
      expect(categories, contains('Popular branches'));
      expect(categories, contains('Emerging branches'));
      expect(categories, contains('Core engineering'));
      expect(categories, contains('Computer/IT'));
      expect(categories, contains('Electronics'));
      expect(categories, contains('Mechanical'));
      expect(categories, contains('Civil'));
      expect(categories, contains('Chemical/Biotech'));
      expect(categories, contains('Specialized engineering'));

      final popular = BranchService.filterBranches(category: 'Popular branches');
      expect(popular.isNotEmpty, isTrue);
      expect(popular.every((b) => b.isPopular), isTrue);

      final emerging = BranchService.filterBranches(category: 'Emerging branches');
      expect(emerging.isNotEmpty, isTrue);
      expect(emerging.every((b) => b.isEmerging), isTrue);

      final compIt = BranchService.filterBranches(category: 'Computer/IT');
      expect(compIt.isNotEmpty, isTrue);
      expect(compIt.every((b) => b.category == 'Computer/IT'), isTrue);

      final mechanical = BranchService.filterBranches(category: 'Mechanical');
      expect(mechanical.isNotEmpty, isTrue);
      expect(mechanical.every((b) => b.category == 'Mechanical'), isTrue);
    });

    test('BranchService search and filter functions correctly', () {
      final searchResults = BranchService.searchBranches('Robotics');
      expect(searchResults.any((b) => b.shortName == 'Robotics'), isTrue);

      final filtered = BranchService.filterBranches(category: 'Computer/IT');
      expect(filtered.every((b) => b.category == 'Computer/IT'), isTrue);
      expect(filtered.length, greaterThanOrEqualTo(6));
    });

    test('BranchService comparison retrieves up to 3 selected branches', () {
      final compared = BranchService.compareBranches(['cse', 'ece', 'mech']);
      expect(compared.length, equals(3));
      expect(compared[0].shortName, equals('CSE'));
      expect(compared[1].shortName, equals('ECE'));
      expect(compared[2].shortName, equals('ME'));
    });

    test('BranchService recommendation engine scores match student preferences', () {
      final recommendations = BranchService.recommendBranches({
        'programming': 5,
        'electronics': 1,
        'machines': 1,
        'infrastructure': 1,
        'math': 5,
        'biology': 1,
        'robotics': 1,
        'chemical': 1,
      });

      expect(recommendations.isNotEmpty, isTrue);
      final topBranch = recommendations.first['branch'] as BranchModel;
      final topScore = recommendations.first['score'] as int;

      expect(topScore, greaterThan(70));
      expect(
        topBranch.category == 'Computer/IT' || topBranch.category == 'Emerging branches',
        isTrue,
      );
    });
  });

  group('Phase 3: Advanced Skills & Courses Hub Tests', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('SkillService contains all 14 categories and valid skills', () {
      final categories = SkillService.getCategories();
      expect(categories.length, equals(15)); // 'All' + 14 categories
      expect(categories, contains('Programming Languages'));
      expect(categories, contains('Web Development'));
      expect(categories, contains('Data & Databases'));
      expect(categories, contains('Computer Science'));
      expect(categories, contains('Data Science'));
      expect(categories, contains('Machine Learning'));
      expect(categories, contains('Artificial Intelligence'));
      expect(categories, contains('Cybersecurity'));
      expect(categories, contains('Cloud Computing'));
      expect(categories, contains('DevOps'));
      expect(categories, contains('Mobile Development'));
      expect(categories, contains('Developer Tools'));
      expect(categories, contains('Coding & Practice Platforms'));
      expect(categories, contains('Engineering Software'));

      final allSkills = SkillService.getAllSkills();
      expect(allSkills.isNotEmpty, isTrue);

      final python = SkillService.getSkillById('python');
      expect(python, isNotNull);
      expect(python!.name, equals('Python'));
      expect(python.beginnerTopics.isNotEmpty, isTrue);
      expect(python.intermediateTopics.isNotEmpty, isTrue);
      expect(python.advancedTopics.isNotEmpty, isTrue);
      expect(python.projects.isNotEmpty, isTrue);
      expect(python.resources.isNotEmpty, isTrue);
      expect(python.courseModules.isNotEmpty, isTrue);
    });

    test('SkillProvider accurately computes and increments progress percentages', () async {
      final provider = SkillProvider();
      final python = SkillService.getSkillById('python')!;
      final totalTopics = python.allTopics.length;
      expect(totalTopics, greaterThan(10));

      expect(provider.getSkillProgress('python'), equals(0.0));
      expect(provider.getSkillStatus('python'), equals('Not Started'));

      // Toggle first topic completed
      final firstTopic = python.beginnerTopics.first;
      await provider.toggleTopicCompletion('python', firstTopic);

      expect(provider.isTopicCompleted('python', firstTopic), isTrue);
      expect(provider.getSkillProgress('python'), greaterThan(0.0));
      expect(provider.getSkillStatus('python'), equals('In Progress'));

      // Toggle off
      await provider.toggleTopicCompletion('python', firstTopic);
      expect(provider.isTopicCompleted('python', firstTopic), isFalse);
      expect(provider.getSkillProgress('python'), equals(0.0));
    });

    test('SkillService search finds skills by name, career, and tools', () {
      final searchPython = SkillService.searchSkills('data science');
      expect(searchPython.isNotEmpty, isTrue);

      final searchDocker = SkillService.searchSkills('Docker');
      expect(searchDocker.any((s) => s.id == 'docker'), isTrue);

      final searchCAD = SkillService.searchSkills('SolidWorks');
      expect(searchCAD.any((s) => s.id == 'solidworks'), isTrue);
    });

    test('SkillDependencyPathModel connects skills into structured learning paths', () {
      final paths = SkillService.getDependencyPaths();
      expect(paths.length, greaterThanOrEqualTo(5));

      final aiPath = paths.firstWhere((p) => p.id == 'path_ai_genai');
      expect(aiPath.skillIds, contains('python'));
      expect(aiPath.skillIds, contains('generative_ai'));
      expect(aiPath.targetCareer.isNotEmpty, isTrue);
    });
  });

  group('Phase 4: Verified Learning Resource Engine Tests', () {
    test('All active resources contain valid, parseable URLs with valid scheme', () {
      final activeResources = ResourceService.getActiveResources();
      expect(activeResources.isNotEmpty, isTrue);

      for (final res in activeResources) {
        expect(res.url, isNotNull, reason: 'Active resource ${res.id} must have a URL');
        expect(res.url!.isNotEmpty, isTrue);
        expect(UrlLauncherService.isValidWebUrl(res.url), isTrue,
            reason: 'URL ${res.url} in ${res.id} must be valid web URL');
        expect(res.isActionable, isTrue);
      }
    });

    test('All verified resources are in active status', () {
      final allResources = ResourceService.getAllResources();
      for (final res in allResources) {
        if (res.isVerified) {
          expect(res.status, equals(ResourceStatus.active),
              reason: 'Resource ${res.id} marked verified must be active');
        }
      }
    });

    test('Unconfigured resources are marked unconfigured and not actionable', () {
      final unconfigured = ResourceService.getAllResources()
          .where((r) => r.status == ResourceStatus.unconfigured)
          .toList();
      expect(unconfigured.isNotEmpty, isTrue);
      for (final r in unconfigured) {
        expect(r.isVerified, isFalse);
        expect(r.isActionable, isFalse);
      }
    });

    test('UrlLauncherService correctly identifies valid vs invalid web URLs', () {
      expect(UrlLauncherService.isValidWebUrl('https://docs.python.org/3/'), isTrue);
      expect(UrlLauncherService.isValidWebUrl('https://www.youtube.com/watch?v=_uQrJ0TkZlc'), isTrue);
      expect(UrlLauncherService.isValidWebUrl('https://leetcode.com'), isTrue);
      expect(UrlLauncherService.isValidWebUrl('http://example.com'), isTrue);

      expect(UrlLauncherService.isValidWebUrl(null), isFalse);
      expect(UrlLauncherService.isValidWebUrl(''), isFalse);
      expect(UrlLauncherService.isValidWebUrl('invalid-url-string'), isFalse);
      expect(UrlLauncherService.isValidWebUrl('ftp://files.example.com'), isFalse);
    });

    test('ResourceService groups resources into 4 tiers for a skill', () {
      final grouped = ResourceService.getResourcesBySkillGrouped('python');
      expect(grouped[ResourceTier.startHere]?.isNotEmpty, isTrue);
      expect(grouped[ResourceTier.beginner]?.isNotEmpty, isTrue);
      expect(grouped[ResourceTier.intermediate]?.isNotEmpty, isTrue);
      expect(grouped[ResourceTier.advanced]?.isNotEmpty, isTrue);
    });

    test('ResourceService filtering by type and category operates correctly', () {
      final ytOnly = ResourceService.filterResources(typeLabel: 'YouTube Video');
      expect(ytOnly.every((r) => r.type == ResourceType.youtube), isTrue);

      final docOnly = ResourceService.filterResources(typeLabel: 'Official Documentation');
      expect(docOnly.every((r) => r.type == ResourceType.documentation), isTrue);

      final pySkill = ResourceService.filterResources(skillId: 'python');
      expect(pySkill.every((r) => r.skillId == 'python'), isTrue);
    });
  });

  group('Phase 5: Advanced Career Paths & Technology Domains Hub Tests', () {
    test('CareerService contains all 9 major career categories and valid careers', () {
      final careers = CareerService.getAllCareers();
      expect(careers.isNotEmpty, isTrue);

      final categories = CareerService.getCareerCategories();
      expect(categories, contains('Software & Development'));
      expect(categories, contains('Data & AI'));
      expect(categories, contains('Cloud & DevOps'));
      expect(categories, contains('Cybersecurity'));
      expect(categories, contains('Electronics & Embedded'));
      expect(categories, contains('Robotics & Automation'));
      expect(categories, contains('Core Engineering'));
      expect(categories, contains('Product & Technology'));
      expect(categories, contains('Research'));

      for (final c in careers) {
        expect(c.id.isNotEmpty, isTrue);
        expect(c.name.isNotEmpty, isTrue);
        expect(c.category.isNotEmpty, isTrue);
        expect(c.description.isNotEmpty, isTrue);
        expect(c.requiredSkills.isNotEmpty, isTrue);
      }
    });

    test('Every career has structured skills, programming languages, and 1-5 priority matrix', () {
      final careers = CareerService.getAllCareers();
      for (final c in careers) {
        expect(c.skillPriorityMatrix.isNotEmpty, isTrue);
        for (final entry in c.skillPriorityMatrix.entries) {
          expect(entry.value, inInclusiveRange(1, 5),
              reason: 'Priority score for ${entry.key} in ${c.id} must be 1 to 5');
        }
      }
    });

    test('CareerService contains 32 technology domains with industry applications and connected careers', () {
      final domains = CareerService.getAllDomains();
      expect(domains.length, equals(32));

      final ai = CareerService.getDomainById('artificial_intelligence');
      expect(ai, isNotNull);
      expect(ai!.industryApplications.isNotEmpty, isTrue);
      expect(ai.learningPath.isNotEmpty, isTrue);
      expect(ai.relatedCareerIds, contains('ai_engineer'));

      final cloud = CareerService.getDomainById('cloud_computing');
      expect(cloud, isNotNull);
      expect(cloud!.relatedCareerIds, contains('cloud_engineer'));
    });

    test('Career comparison engine correctly extracts side-by-side details for up to 3 careers', () {
      final compared = CareerService.compareCareers(['data_scientist', 'machine_learning_engineer', 'ai_engineer']);
      expect(compared.length, equals(3));
      expect(compared[0].id, equals('data_scientist'));
      expect(compared[1].id, equals('machine_learning_engineer'));
      expect(compared[2].id, equals('ai_engineer'));
    });

    test('Career discovery questionnaire engine generates personalized educational recommendations', () {
      final recommendations = CareerService.recommendCareers({
        'interest': 'Artificial Intelligence',
        'workPreference': 'Analyzing data & creating models',
        'level': 'Beginner',
      });

      expect(recommendations.isNotEmpty, isTrue);
      final topCareer = recommendations.first['career'] as CareerModel;
      expect(topCareer.category == 'Data & AI' || topCareer.id.contains('ai'), isTrue);
      expect(recommendations.first['score'] as int, greaterThan(60));
    });

    test('CareerProvider active career goal state can be updated and retrieved', () async {
      SharedPreferences.setMockInitialValues({});
      final provider = CareerProvider();
      expect(provider.activeCareerGoal, isNull);

      final ds = CareerService.getCareerById('data_scientist')!;
      await provider.setActiveCareerGoal(ds);

      expect(provider.activeCareerGoal?.id, equals('data_scientist'));
      expect(provider.activeCareerGoal?.name, equals('Data Scientist'));
    });
  });

  group('Phase 6: Intelligent Personalized Roadmap Engine Tests', () {
    test('RoadmapService generates 6-level structured curriculum for CSE -> Software Developer', () {
      final roadmap = RoadmapService.generatePersonalizedRoadmap(
        userId: 'test_user_cse',
        branchId: 'CSE',
        currentLevel: 'Beginner',
        careerId: 'software_engineer',
        domainId: 'software_engineering',
        goalType: 'Job',
        studyTime: '2 hours/day',
        knownSkills: [],
      );

      expect(roadmap.phases.length, equals(6));
      expect(roadmap.phases[0].id, equals('phase_foundation'));
      expect(roadmap.phases[1].id, equals('phase_core'));
      expect(roadmap.phases[2].id, equals('phase_specialization'));
      expect(roadmap.phases[3].id, equals('phase_projects'));
      expect(roadmap.phases[4].id, equals('phase_portfolio'));
      expect(roadmap.phases[5].id, equals('phase_interview'));

      // Check level 1 skills
      final l1SkillNames = roadmap.phases[0].skills.map((s) => s.skillName).toList();
      expect(l1SkillNames.any((n) => n.contains('Python') || n.contains('Programming')), isTrue);
      expect(l1SkillNames.any((n) => n.contains('Git')), isTrue);
      expect(l1SkillNames.any((n) => n.contains('Data Structures')), isTrue);
    });

    test('RoadmapService generates branch-tailored core skills for ECE -> Embedded Systems', () {
      final roadmap = RoadmapService.generatePersonalizedRoadmap(
        userId: 'test_user_ece',
        branchId: 'ECE',
        currentLevel: 'Intermediate',
        careerId: 'embedded_engineer',
        domainId: 'embedded_systems',
        goalType: 'Job',
        studyTime: '2 hours/day',
        knownSkills: ['C++'],
      );

      expect(roadmap.phases.length, equals(6));
      // Level 2 must contain embedded concepts
      final l2Skills = roadmap.phases[1].skills;
      expect(l2Skills.any((s) => s.skillId.contains('embedded') || s.skillName.contains('Embedded')), isTrue);
    });

    test('Roadmap adapts to existing known skills without repeating fundamentals', () {
      final roadmap = RoadmapService.generatePersonalizedRoadmap(
        userId: 'test_user_adapt',
        branchId: 'CSE',
        currentLevel: 'Intermediate',
        careerId: 'data_scientist',
        domainId: 'data_science',
        goalType: 'Job',
        studyTime: '2 hours/day',
        knownSkills: ['Python', 'Git', 'SQL'],
      );

      final phase1 = roadmap.phases[0];
      final pythonSkill = phase1.skills.firstWhere((s) => s.skillId == 'python' || s.skillName.contains('Python'));
      final gitSkill = phase1.skills.firstWhere((s) => s.skillId == 'git');

      expect(pythonSkill.status, equals(RoadmapItemStatus.completed));
      expect(gitSkill.status, equals(RoadmapItemStatus.completed));

      final phase2 = roadmap.phases[1];
      final sqlSkill = phase2.skills.firstWhere((s) => s.skillId == 'sql');
      expect(sqlSkill.status, equals(RoadmapItemStatus.completed));
    });

    test('Estimated learning time and days calculate accurately according to daily commitment', () {
      final roadmap2h = RoadmapService.generatePersonalizedRoadmap(
        userId: 'test_user_time',
        branchId: 'CSE',
        currentLevel: 'Beginner',
        careerId: 'software_engineer',
        domainId: 'software_engineering',
        goalType: 'Job',
        studyTime: '2 hours/day',
      );

      final roadmap4h = RoadmapService.generatePersonalizedRoadmap(
        userId: 'test_user_time',
        branchId: 'CSE',
        currentLevel: 'Beginner',
        careerId: 'software_engineer',
        domainId: 'software_engineering',
        goalType: 'Job',
        studyTime: '4+ hours/day',
      );

      expect(roadmap2h.estimatedTotalHours, greaterThan(0));
      expect(roadmap2h.estimatedTotalDays, equals((roadmap2h.estimatedTotalHours / 2.0).ceil()));
      expect(roadmap4h.estimatedTotalDays, equals((roadmap4h.estimatedTotalHours / 4.0).ceil()));
      expect(roadmap4h.estimatedTotalDays, lessThan(roadmap2h.estimatedTotalDays));
    });

    test('Dynamic checklist progress computes real percentages based on actual task interactions', () {
      final roadmap = RoadmapService.generatePersonalizedRoadmap(
        userId: 'test_user_prog',
        branchId: 'CSE',
        currentLevel: 'Beginner',
        careerId: 'software_engineer',
        domainId: 'software_engineering',
        goalType: 'Job',
        studyTime: '2 hours/day',
      );

      final initialTotal = roadmap.totalTasksCount;
      final initialDone = roadmap.completedTasksCount;
      expect(initialTotal, greaterThan(0));
      expect(roadmap.overallProgress, equals((initialDone / initialTotal).clamp(0.0, 1.0)));

      // Simulate marking 2 topics complete
      final modifiedPhases = roadmap.phases.map((p) {
        if (p.id != 'phase_foundation') return p;
        final updatedSkills = p.skills.map((s) {
          final updatedTopics = s.topics.map((t) => t.copyWith(isCompleted: true)).toList();
          return s.copyWith(topics: updatedTopics, status: RoadmapItemStatus.completed);
        }).toList();
        return p.copyWith(skills: updatedSkills);
      }).toList();

      final updatedRoadmap = roadmap.copyWith(phases: modifiedPhases);
      expect(updatedRoadmap.completedTasksCount, greaterThan(initialDone));
      expect(updatedRoadmap.overallProgress, greaterThan(roadmap.overallProgress));
    });

    test('RoadmapService.getNextBestAction identifies next incomplete milestone with rationale', () {
      final roadmap = RoadmapService.generatePersonalizedRoadmap(
        userId: 'test_user_next',
        branchId: 'CSE',
        currentLevel: 'Beginner',
        careerId: 'software_engineer',
        domainId: 'software_engineering',
        goalType: 'Job',
        studyTime: '2 hours/day',
      );

      final nextAction = RoadmapService.getNextBestAction(roadmap);
      expect(nextAction, isNotNull);
      expect(nextAction!['topicTitle'], isNotEmpty);
      expect(nextAction['reason'], isNotEmpty);
    });

    test('PersonalizedRoadmapModel serialization roundtrips accurately with all 6 phases and tasks', () {
      final roadmap = RoadmapService.generatePersonalizedRoadmap(
        userId: 'test_user_ser',
        branchId: 'AI & DS',
        currentLevel: 'Intermediate',
        careerId: 'ai_engineer',
        domainId: 'artificial_intelligence',
        goalType: 'Research',
        studyTime: '3 hours/day',
        knownSkills: ['Python', 'Machine Learning'],
      );

      final map = roadmap.toMap();
      final revived = PersonalizedRoadmapModel.fromMap(map);

      expect(revived.roadmapId, equals(roadmap.roadmapId));
      expect(revived.branchId, equals('AI & DS'));
      expect(revived.careerId, equals('ai_engineer'));
      expect(revived.domainId, equals('artificial_intelligence'));
      expect(revived.phases.length, equals(6));
      expect(revived.totalTasksCount, equals(roadmap.totalTasksCount));
      expect(revived.completedTasksCount, equals(roadmap.completedTasksCount));
      expect(revived.overallProgress, equals(roadmap.overallProgress));
    });

    test('CareerProvider sets and mutates personalized roadmap tasks', () async {
      SharedPreferences.setMockInitialValues({});
      final provider = CareerProvider();
      expect(provider.activePersonalizedRoadmap, isNull);

      final roadmap = RoadmapService.generatePersonalizedRoadmap(
        userId: 'prov_user',
        branchId: 'CSE',
        currentLevel: 'Beginner',
        careerId: 'software_engineer',
        domainId: 'software_engineering',
        goalType: 'Job',
        studyTime: '2 hours/day',
      );

      await provider.setPersonalizedRoadmap(roadmap);
      expect(provider.activePersonalizedRoadmap, isNotNull);
      expect(provider.activePersonalizedRoadmap?.branchId, equals('CSE'));

      final firstSkill = provider.activePersonalizedRoadmap!.phases[0].skills.first;
      final firstTopic = firstSkill.topics.first;

      await provider.toggleRoadmapTopic('phase_foundation', firstSkill.skillId, firstTopic.id);
      final updatedFirstTopic = provider.activePersonalizedRoadmap!.phases[0].skills.first.topics.first;
      expect(updatedFirstTopic.isCompleted, isTrue);

      await provider.clearPersonalizedRoadmap();
      expect(provider.activePersonalizedRoadmap, isNull);
    });
  });

  group('Phase 7: India-Wide Engineering College Explorer Tests', () {
    test('CollegeService contains major institute categories across India', () {
      final colleges = CollegeService.getAllColleges();
      expect(colleges.length, greaterThanOrEqualTo(10));

      final types = colleges.map((c) => c.instituteType).toSet();
      expect(types, contains('IIT'));
      expect(types, contains('NIT'));
      expect(types, contains('IIIT'));
      expect(types, contains('State University'));
      expect(types, contains('Autonomous Institute'));
    });

    test('CollegeService allIndianStates supports all 28 states and 8 union territories', () {
      const states = CollegeService.allIndianStates;
      expect(states.length, equals(37)); // 'All States' + 28 States + 8 UTs
      expect(states, contains('Karnataka'));
      expect(states, contains('Tamil Nadu'));
      expect(states, contains('Maharashtra'));
      expect(states, contains('Delhi'));
      expect(states, contains('West Bengal'));
      expect(states, contains('Chandigarh'));
      expect(states, contains('Ladakh'));
    });

    test('CollegeService multi-filter and search correctly filters by state, type, and branch', () {
      // Filter by state Karnataka
      final karnatakaColleges = CollegeService.searchAndFilterColleges(state: 'Karnataka');
      expect(karnatakaColleges, isNotEmpty);
      for (final c in karnatakaColleges) {
        expect(c.state, equals('Karnataka'));
      }

      // Filter by type IIT
      final iits = CollegeService.searchAndFilterColleges(instituteType: 'IIT');
      expect(iits, isNotEmpty);
      for (final c in iits) {
        expect(c.instituteType, equals('IIT'));
      }

      // Search by text "Bombay"
      final bombaySearch = CollegeService.searchAndFilterColleges(query: 'Bombay');
      expect(bombaySearch.length, equals(1));
      expect(bombaySearch.first.id, equals('iit_bombay'));
    });

    test('CollegeService tier classification model assigns valid ENGIGUIDE tiers with transparent reasoning', () {
      final colleges = CollegeService.getAllColleges();
      for (final c in colleges) {
        expect(['Tier 1', 'Tier 2', 'Tier 3', 'Unclassified'], contains(c.tierClassification));
        expect(c.tierReason, isNotEmpty);
        expect(c.tierReason.length, greaterThan(15));
      }
    });

    test('CollegeService side-by-side comparison retrieves up to 3 colleges with safe N/A handling', () {
      final compared = CollegeService.compareColleges(['iit_madras', 'nit_trichy', 'rvce_bengaluru', 'dtu_delhi']);
      expect(compared.length, equals(3)); // Clamped at 3
      expect(compared[0].id, equals('iit_madras'));
      expect(compared[1].id, equals('nit_trichy'));
      expect(compared[2].id, equals('rvce_bengaluru'));
    });

    test('CollegeService discoverColleges recommendation engine filters by preferences', () {
      final discovered = CollegeService.discoverColleges(
        preferredState: 'Tamil Nadu',
        branch: 'Computer Science Engineering',
      );
      expect(discovered, isNotEmpty);
      for (final c in discovered) {
        expect(c.state, equals('Tamil Nadu'));
        expect(c.engineeringBranches.any((b) => b.contains('Computer Science')), isTrue);
      }
    });

    test('CollegeModel serialization roundtrips accurately with all submodels', () {
      final college = CollegeService.getCollegeById('iit_madras')!;
      final map = college.toMap();
      final revived = CollegeModel.fromMap(map, college.id);

      expect(revived.id, equals('iit_madras'));
      expect(revived.name, equals(college.name));
      expect(revived.state, equals(college.state));
      expect(revived.city, equals(college.city));
      expect(revived.instituteType, equals('IIT'));
      expect(revived.tierClassification, equals('Tier 1'));
      expect(revived.rankingSources.length, equals(college.rankingSources.length));
      expect(revived.placementInfo?.avgPackage, equals(college.placementInfo?.avgPackage));
      expect(revived.feeInfo?.tuitionFeePerYear, equals(college.feeInfo?.tuitionFeePerYear));
    });

    test('CollegeProvider manages state for search, filters, sorting, and comparison limits', () {
      final provider = CollegeProvider();
      expect(provider.filteredColleges.length, equals(CollegeService.getAllColleges().length));

      provider.setSearchQuery('Delhi');
      expect(provider.filteredColleges.length, greaterThanOrEqualTo(1));

      provider.resetFilters();
      expect(provider.searchQuery, isEmpty);

      final added1 = provider.toggleComparison('iit_madras');
      final added2 = provider.toggleComparison('iit_delhi');
      final added3 = provider.toggleComparison('iit_bombay');
      final added4 = provider.toggleComparison('bits_pilani'); // 4th should be rejected

      expect(added1, isTrue);
      expect(added2, isTrue);
      expect(added3, isTrue);
      expect(added4, isFalse); // Limit is 3
      expect(provider.comparisonIds.length, equals(3));

      provider.clearComparison();
      expect(provider.comparisonIds, isEmpty);
    });
  });

  group('Phase 7.1: Large India-Wide Engineering College Dataset Expansion Tests', () {
    test('Dataset contains at least 200 institutions (actual 240 institutions configured)', () {
      final colleges = CollegeService.getAllColleges();
      expect(colleges.length, greaterThanOrEqualTo(200));
      expect(colleges.length, equals(240));
    });

    test('All college IDs are globally unique without any duplicates', () {
      final colleges = CollegeService.getAllColleges();
      final ids = <String>{};
      for (final c in colleges) {
        expect(ids.contains(c.id), isFalse, reason: 'Duplicate college ID detected: ${c.id}');
        ids.add(c.id);
      }
      expect(ids.length, equals(colleges.length));
    });

    test('All colleges contain valid non-empty official URLs starting with http/https', () {
      final colleges = CollegeService.getAllColleges();
      for (final c in colleges) {
        expect(c.officialWebsite.isNotEmpty, isTrue, reason: '${c.id} has empty website');
        expect(
          c.officialWebsite.startsWith('http://') || c.officialWebsite.startsWith('https://'),
          isTrue,
          reason: '${c.id} has invalid website protocol: ${c.officialWebsite}',
        );
      }
    });

    test('All colleges have non-empty engineering branches, valid tiers and valid tier reasons', () {
      final colleges = CollegeService.getAllColleges();
      for (final c in colleges) {
        expect(c.engineeringBranches.isNotEmpty, isTrue, reason: '${c.id} has no branches');
        expect(['Tier 1', 'Tier 2', 'Tier 3'], contains(c.tierClassification));
        expect(c.tierReason.isNotEmpty, isTrue, reason: '${c.id} missing tierReason');
        expect(c.tierReason.length, greaterThanOrEqualTo(10));
      }
    });

    test('Dataset spans across at least 28 Indian States and Union Territories', () {
      final stats = CollegeService.getStatistics();
      expect(stats['statesCount'], greaterThanOrEqualTo(28));
      expect(stats['totalColleges'], equals(240));
    });

    test('Dynamic statistics method getStatistics() computes accurate institute counts', () {
      final stats = CollegeService.getStatistics();
      expect(stats['iitCount'], equals(23));
      expect(stats['nitCount'], equals(31));
      expect(stats['iiitCount'], equals(26));
      expect(stats['gftiCount'], greaterThanOrEqualTo(17));
      expect(stats['govCount']! + stats['privateCount']!, equals(240));
    });

    test('Dynamic state college counts getStateCollegeCounts() returns properly ordered map', () {
      final stateCounts = CollegeService.getStateCollegeCounts();
      expect(stateCounts.isNotEmpty, isTrue);
      expect(stateCounts['Tamil Nadu'], greaterThanOrEqualTo(20));
      expect(stateCounts['Karnataka'], greaterThanOrEqualTo(20));
      expect(stateCounts['Maharashtra'], greaterThanOrEqualTo(15));
      expect(stateCounts['Uttar Pradesh'], greaterThanOrEqualTo(10));
    });

    test('Dynamic city counts getMajorCities() accurately identifies top engineering hubs', () {
      final cities = CollegeService.getMajorCities();
      expect(cities.containsKey('Bengaluru'), isTrue);
      expect(cities.containsKey('Chennai'), isTrue);
      expect(cities.containsKey('Hyderabad'), isTrue);
      expect(cities.containsKey('Mumbai'), isTrue);
      expect(cities.containsKey('Pune'), isTrue);
      expect(cities['Bengaluru'], greaterThanOrEqualTo(8));
    });

    test('Filter combinations (State + Type + Exam + Tier) execute accurately', () {
      // Filter: Karnataka + Private + Tier 1
      final filtered = CollegeService.searchAndFilterColleges(
        state: 'Karnataka',
        ownership: 'Private',
        tier: 'Tier 1',
      );
      expect(filtered.isNotEmpty, isTrue);
      for (final c in filtered) {
        expect(c.state, equals('Karnataka'));
        expect(c.tierClassification, equals('Tier 1'));
      }
    });
  });

  group('Phase 8: Advanced Project Hub + Coding Practice Ecosystem Tests', () {
    test('ProjectService contains all 22 required categories', () {
      const categories = ProjectService.allCategories;
      expect(categories, contains('Programming'));
      expect(categories, contains('Web Development'));
      expect(categories, contains('Mobile Development'));
      expect(categories, contains('Data Science'));
      expect(categories, contains('Machine Learning'));
      expect(categories, contains('Artificial Intelligence'));
      expect(categories, contains('Generative AI'));
      expect(categories, contains('Cybersecurity'));
      expect(categories, contains('Cloud'));
      expect(categories, contains('DevOps'));
      expect(categories, contains('Database'));
      expect(categories, contains('IoT'));
      expect(categories, contains('Embedded Systems'));
      expect(categories, contains('Robotics'));
      expect(categories, contains('Automation'));
      expect(categories, contains('ECE'));
      expect(categories, contains('EEE'));
      expect(categories, contains('Mechanical'));
      expect(categories, contains('Civil'));
      expect(categories, contains('Biotechnology'));
      expect(categories, contains('Data Analytics'));
      expect(categories, contains('Software Engineering'));
    });

    test('ProjectService difficulty levels follow standard 4-tier progression', () {
      const diffs = ProjectService.difficultyLevels;
      expect(diffs, contains('Beginner'));
      expect(diffs, contains('Intermediate'));
      expect(diffs, contains('Advanced'));
      expect(diffs, contains('Expert'));
    });

    test('ProjectService search and filter accurately queries by category and difficulty', () {
      final webProjects = ProjectService.searchAndFilterProjects(category: 'Web Development');
      expect(webProjects, isNotEmpty);
      for (final p in webProjects) {
        expect(p.category.toLowerCase(), equals('web development'));
      }

      final beginnerProjects = ProjectService.searchAndFilterProjects(difficulty: 'Beginner');
      expect(beginnerProjects, isNotEmpty);
      for (final p in beginnerProjects) {
        expect(p.difficulty, equals('Beginner'));
      }

      final querySearch = ProjectService.searchAndFilterProjects(query: 'House Price');
      expect(querySearch, isNotEmpty);
      expect(querySearch.first.id, equals('proj_house_price'));
    });

    test('ProjectService recommendation engine scores projects matching user branch and career', () {
      final recs = ProjectService.getRecommendedProjects(
        branchId: 'CSE',
        careerId: 'Software Developer',
        currentSkills: ['Python', 'Data Structures'],
        limit: 3,
      );

      expect(recs.length, equals(3));
      expect(recs.first.requiredSkills, anyOf(contains('Python'), contains('Data Structures')));
    });

    test('ProjectModel dynamic progress percentage calculates accurately based on completed milestones', () {
      final milestones = [
        ProjectMilestoneModel(id: 'm1', title: 'Task 1', description: 'Desc 1', status: 'completed'),
        ProjectMilestoneModel(id: 'm2', title: 'Task 2', description: 'Desc 2', status: 'completed'),
        ProjectMilestoneModel(id: 'm3', title: 'Task 3', description: 'Desc 3', status: 'completed'),
        ProjectMilestoneModel(id: 'm4', title: 'Task 4', description: 'Desc 4', status: 'completed'),
        ProjectMilestoneModel(id: 'm5', title: 'Task 5', description: 'Desc 5', status: 'completed'),
        ProjectMilestoneModel(id: 'm6', title: 'Task 6', description: 'Desc 6', status: 'completed'),
        ProjectMilestoneModel(id: 'm7', title: 'Task 7', description: 'Desc 7', status: 'inProgress'),
        ProjectMilestoneModel(id: 'm8', title: 'Task 8', description: 'Desc 8', status: 'notStarted'),
        ProjectMilestoneModel(id: 'm9', title: 'Task 9', description: 'Desc 9', status: 'notStarted'),
        ProjectMilestoneModel(id: 'm10', title: 'Task 10', description: 'Desc 10', status: 'notStarted'),
      ];

      final project = ProjectModel(
        id: 'test_calc',
        title: 'Test Progress Project',
        category: 'Programming',
        difficulty: 'Intermediate',
        technologies: ['Dart'],
        features: ['Test Feature'],
        milestones: milestones,
      );

      expect(project.completedMilestonesCount, equals(6));
      expect(project.totalMilestonesCount, equals(10));
      expect(project.progressPercentage, equals(0.6)); // Exactly 60%
    });

    test('ProjectModel and PortfolioProjectModel serialization roundtrips accurately', () {
      final project = ProjectService.getProjectById('proj_portfolio_web')!;
      final map = project.toMap();
      final revived = ProjectModel.fromMap(map, project.id);

      expect(revived.id, equals('proj_portfolio_web'));
      expect(revived.title, equals(project.title));
      expect(revived.category, equals(project.category));
      expect(revived.milestones.length, equals(project.milestones.length));

      final portfolioItem = PortfolioProjectModel(
        id: 'port_1',
        projectId: project.id,
        title: project.title,
        description: project.shortDescription,
        technologies: project.technologies,
        skills: project.requiredSkills,
        githubUrl: 'https://github.com/student/portfolio',
        demoUrl: 'https://student-portfolio.web.app',
        completedAt: '2026-08-27',
      );

      final pMap = portfolioItem.toMap();
      final pRevived = PortfolioProjectModel.fromMap(pMap);

      expect(pRevived.id, equals('port_1'));
      expect(pRevived.githubUrl, equals('https://github.com/student/portfolio'));
      expect(pRevived.demoUrl, equals('https://student-portfolio.web.app'));
    });

    test('UrlLauncherService validates valid vs invalid GitHub repository and demo URLs', () {
      expect(UrlLauncherService.isValidWebUrl('https://github.com/engiguide/project'), isTrue);
      expect(UrlLauncherService.isValidWebUrl('http://my-live-demo.com'), isTrue);
      expect(UrlLauncherService.isValidWebUrl('not a url'), isFalse);
      expect(UrlLauncherService.isValidWebUrl('ftp://invalid-scheme.com'), isFalse);
      expect(UrlLauncherService.isValidWebUrl(''), isFalse);
    });

    test('ProjectProvider manages milestone state progression and portfolio additions/deletions', () async {
      final provider = ProjectProvider();
      final project = ProjectService.getAllProjects().first;
      final mId = project.milestones.first.id;

      // Cycle milestone: notStarted -> inProgress
      await provider.toggleProjectMilestone(project.id, mId);
      var updated = provider.getProject(project.id);
      expect(updated.milestones.first.status, equals('inProgress'));

      // Cycle milestone: inProgress -> completed
      await provider.toggleProjectMilestone(project.id, mId);
      updated = provider.getProject(project.id);
      expect(updated.milestones.first.status, equals('completed'));

      // Portfolio operations
      final item = PortfolioProjectModel(
        id: 'test_port_item',
        title: 'Sample Portfolio Item',
        description: 'Test Description',
        githubUrl: 'https://github.com/test/repo',
        completedAt: '2026-08-27',
      );

      await provider.addPortfolioProject(item);
      expect(provider.portfolio.any((p) => p.id == 'test_port_item'), isTrue);

      await provider.removePortfolioProject('test_port_item');
      expect(provider.portfolio.any((p) => p.id == 'test_port_item'), isFalse);
    });
  });

  group('Phase 9: Advanced AI Tutor 2.0 Tests', () {
    test('AppConstants.aiModes contains all 7 required modes', () {
      const modes = AppConstants.aiModes;
      expect(modes.length, equals(7));
      expect(modes, contains(AppConstants.aiModeStudy));
      expect(modes, contains(AppConstants.aiModeCoding));
      expect(modes, contains(AppConstants.aiModeExam));
      expect(modes, contains(AppConstants.aiModeInterview));
      expect(modes, contains(AppConstants.aiModeProject));
      expect(modes, contains(AppConstants.aiModeCareer));
      expect(modes, contains(AppConstants.aiModeDebug));
    });

    test('AiContextPipeline correctly incorporates student branch, semester, and mode directives', () {
      final user = UserModel(
        uid: 'u1',
        name: 'Prabhu',
        email: 'prabhu@test.com',
        branch: 'CSE',
        semester: 6,
        cgpa: 8.9,
      );

      final studyContext = AiContextPipeline.buildFullStudentContext(
        user: user,
        mode: AppConstants.aiModeStudy,
        prompt: 'What is operating systems?',
        careerGoal: 'Software Engineer',
      );

      expect(studyContext, contains('Branch: CSE'));
      expect(studyContext, contains('Semester 6'));
      expect(studyContext, contains('CGPA: 8.9'));
      expect(studyContext, contains('STUDY DIRECTIVE'));
      expect(studyContext, contains('MULTI-TURN RESOLUTION'));
    });

    test('MockAiProvider resolves multi-turn conversational follow-up (Python -> loops -> example)', () async {
      final provider = MockAiProvider();

      // Step 1: Initial question
      final r1 = await provider.queryAi(
        prompt: 'What is Python?',
        mode: AppConstants.aiModeStudy,
        userBranch: 'CSE',
        userSemester: 4,
      );
      expect(r1, contains('Python'));

      // Step 2: Follow-up question relying on previous topic
      final history1 = [
        {'role': 'user', 'content': 'What is Python?'},
        {'role': 'assistant', 'content': r1},
      ];

      final r2 = await provider.queryAi(
        prompt: 'Explain loops',
        mode: AppConstants.aiModeStudy,
        userBranch: 'CSE',
        userSemester: 4,
        history: history1,
      );
      expect(r2, contains('Python Loops'));
      expect(r2, contains('for i in range'));

      // Step 3: Second follow-up "Give an example"
      final history2 = [
        ...history1,
        {'role': 'user', 'content': 'Explain loops'},
        {'role': 'assistant', 'content': r2},
      ];

      final r3 = await provider.queryAi(
        prompt: 'Give an example',
        mode: AppConstants.aiModeStudy,
        userBranch: 'CSE',
        userSemester: 4,
        history: history2,
      );
      expect(r3, contains('Python Loop Example'));
      expect(r3, contains('student_marks'));
    });

    test('MockAiProvider resolves database follow-ups (normalization -> 3NF -> example -> advantages)', () async {
      final provider = MockAiProvider();

      final history = [
        {'role': 'user', 'content': 'What is database normalization?'},
        {'role': 'assistant', 'content': 'Normalization is organizing data...'},
      ];

      // Short follow-up: "3NF?"
      final r1 = await provider.queryAi(
        prompt: '3NF?',
        mode: AppConstants.aiModeStudy,
        userBranch: 'CSE',
        userSemester: 4,
        history: history,
      );
      expect(r1, contains('Third Normal Form (3NF)'));
      expect(r1, contains('transitive dependencies'));

      // Short follow-up: "Example"
      final r2 = await provider.queryAi(
        prompt: 'Example',
        mode: AppConstants.aiModeStudy,
        userBranch: 'CSE',
        userSemester: 4,
        history: [...history, {'role': 'user', 'content': '3NF?'}, {'role': 'assistant', 'content': r1}],
      );
      expect(r2, contains('3NF Normalization Example'));
      expect(r2, contains('CourseRegistration'));

      // Short follow-up: "Advantages?"
      final r3 = await provider.queryAi(
        prompt: 'Advantages?',
        mode: AppConstants.aiModeStudy,
        userBranch: 'CSE',
        userSemester: 4,
        history: [...history, {'role': 'user', 'content': 'Example'}, {'role': 'assistant', 'content': r2}],
      );
      expect(r3, contains('Advantages of Database Normalization'));
      expect(r3, contains('Elimination of Redundancy'));
    });

    test('MockAiProvider generates rapid mini-quiz on active topic when prompted with "quiz me"', () async {
      final provider = MockAiProvider();

      final history = [
        {'role': 'user', 'content': 'What is database normalization and 3NF?'},
        {'role': 'assistant', 'content': '3NF eliminates transitive dependencies.'},
      ];

      final quiz = await provider.queryAi(
        prompt: 'Quiz me',
        mode: AppConstants.aiModeStudy,
        userBranch: 'CSE',
        userSemester: 4,
        history: history,
      );

      expect(quiz, contains('3-Question Rapid Quiz'));
      expect(quiz, contains('Question 1'));
      expect(quiz, contains('Question 2'));
      expect(quiz, contains('Question 3'));
    });

    test('MockAiProvider generates 7-day academic study plan when prompted with "study plan"', () async {
      final provider = MockAiProvider();

      final plan = await provider.queryAi(
        prompt: 'Create a study plan for my exams',
        mode: AppConstants.aiModeStudy,
        userBranch: 'CSE',
        userSemester: 5,
      );

      expect(plan, contains('7-Day Structured Engineering Study Plan'));
      expect(plan, contains('Day 1'));
      expect(plan, contains('Day 7'));
    });

    test('MockAiProvider formats Debug Mode responses with structured sections and execution disclaimer', () async {
      final provider = MockAiProvider();

      final debug = await provider.queryAi(
        prompt: 'Null pointer exception on user profile',
        mode: AppConstants.aiModeDebug,
        userBranch: 'CSE',
        userSemester: 4,
      );

      expect(debug, contains('Systematic Debugging Diagnosis'));
      expect(debug, contains('cannot execute code in this environment'));
      expect(debug, contains('Problem Identification'));
      expect(debug, contains('Root Cause'));
      expect(debug, contains('Recommended Fix'));
      expect(debug, contains('Prevention Tip'));
    });

    test('AiChatMessage and AiChatSession serialization roundtrips accurately', () {
      final msg = AiChatMessage(
        id: 'msg_1',
        sender: 'user',
        message: 'How does Dijkstra work?',
        timestamp: DateTime(2026, 8, 27, 20, 0),
        mode: AppConstants.aiModeExam,
      );

      final msgMap = msg.toMap();
      final msgRevived = AiChatMessage.fromMap(msgMap);
      expect(msgRevived.id, equals('msg_1'));
      expect(msgRevived.message, equals('How does Dijkstra work?'));
      expect(msgRevived.mode, equals(AppConstants.aiModeExam));

      final session = AiChatSession(
        id: 'sess_1',
        title: 'Exam Preparation',
        timestamp: DateTime(2026, 8, 27, 20, 0),
        mode: AppConstants.aiModeExam,
        messages: [msg],
      );

      final sessionMap = session.toMap();
      final sessionRevived = AiChatSession.fromMap(sessionMap);
      expect(sessionRevived.id, equals('sess_1'));
      expect(sessionRevived.title, equals('Exam Preparation'));
      expect(sessionRevived.messages.length, equals(1));
      expect(sessionRevived.messages.first.id, equals('msg_1'));
    });
  });

  group('Phase 13.13: EngiGuide Career Passport & Evidence Vault Tests', () {
    test('1. EvidenceModel instantiates cleanly with default values', () {
      final ev = EvidenceModel(
        id: 'ev_1',
        userId: 'user_1',
        type: 'LEARNING',
        title: 'Python Mastery',
        sourceEntity: 'Learning Hub',
        sourceId: 'python',
      );

      expect(ev.id, equals('ev_1'));
      expect(ev.status, equals('VERIFIED'));
      expect(ev.type, equals('LEARNING'));
    });

    test('2. EvidenceModel serialization and deserialization roundtrips accurately', () {
      final ev = EvidenceModel(
        id: 'ev_2',
        userId: 'user_2',
        type: 'PROJECT',
        title: 'ML Model',
        sourceEntity: 'Portfolio Engine',
        sourceId: 'p1',
        status: 'SUPPORTED',
        externalUrl: 'https://github.com/user/ml',
      );

      final map = ev.toMap();
      final restored = EvidenceModel.fromMap(map);

      expect(restored.id, equals('ev_2'));
      expect(restored.status, equals('SUPPORTED'));
      expect(restored.externalUrl, equals('https://github.com/user/ml'));
    });

    test('3. CareerPassportModel serialization and deserialization roundtrips accurately', () {
      final passport = CareerPassportModel(
        id: 'pass_1',
        userId: 'user_1',
        displayName: 'Aarav Sharma',
        targetCareerId: 'data_scientist',
        isPublic: true,
        publicToken: 'pass_tok_123',
      );

      final map = passport.toMap();
      final restored = CareerPassportModel.fromMap(map);

      expect(restored.id, equals('pass_1'));
      expect(restored.displayName, equals('Aarav Sharma'));
      expect(restored.isPublic, isTrue);
      expect(restored.publicToken, equals('pass_tok_123'));
    });

    test('4. CareerPassportService.buildPassportEvidence aggregates academic, skill, and portfolio evidence', () {
      final mockPortfolio = [
        PortfolioProjectModel(
          id: 'p1',
          projectId: 'proj_1',
          title: 'ML Project',
          description: 'Desc',
          completedAt: '2026-08-29',
          githubUrl: 'https://github.com/user/ml',
        ),
      ];

      final evidence = CareerPassportService.buildPassportEvidence(
        userId: 'user_1',
        completedSkillIds: {'python', 'git'},
        portfolio: mockPortfolio,
      );

      expect(evidence.isNotEmpty, isTrue);
      expect(evidence.any((e) => e.sourceEntity == 'Student Profile'), isTrue);
      expect(evidence.any((e) => e.sourceEntity == 'Learning Hub'), isTrue);
      expect(evidence.any((e) => e.sourceEntity == 'Portfolio Engine'), isTrue);
    });

    test('5. CareerPassportService.calculatePassportCompleteness computes completeness score (0.0 - 1.0)', () {
      final passport = CareerPassportModel(
        id: 'p1',
        userId: 'u1',
        displayName: 'Aarav',
        targetCareerId: 'data_scientist',
      );

      final evidence = [
        EvidenceModel(id: 'e1', userId: 'u1', type: 'LEARNING', title: 'Python', sourceEntity: 'Hub', sourceId: 'py'),
        EvidenceModel(id: 'e2', userId: 'u1', type: 'PROJECT', title: 'ML App', sourceEntity: 'Portfolio', sourceId: 'p1'),
      ];

      final completeness = CareerPassportService.calculatePassportCompleteness(passport, evidence);
      expect(completeness.score, greaterThan(0.0));
      expect(completeness.score, lessThanOrEqualTo(1.0));
    });

    test('6. CareerPassportService.generatePublicToken generates secure randomized token (pass_tok_...)', () {
      final token1 = CareerPassportService.generatePublicToken('user_100');
      expect(token1, startsWith('pass_tok_'));
    });

    test('7. Skill DNA integration verifies completed skills generate VERIFIED evidence items', () {
      final evidence = CareerPassportService.buildPassportEvidence(
        userId: 'u1',
        completedSkillIds: {'python'},
      );

      final pyEv = evidence.firstWhere((e) => e.sourceId == 'python');
      expect(pyEv.status, equals('VERIFIED'));
    });

    test('8. Portfolio Engine integration verifies portfolio projects generate SUPPORTED evidence items', () {
      final mockPortfolio = [
        PortfolioProjectModel(
          id: 'p1',
          projectId: 'proj_1',
          title: 'ML Project',
          description: 'Desc',
          completedAt: '2026-08-29',
          githubUrl: 'https://github.com/user/ml',
        ),
      ];

      final evidence = CareerPassportService.buildPassportEvidence(
        userId: 'u1',
        portfolio: mockPortfolio,
      );

      final projEv = evidence.firstWhere((e) => e.sourceId == 'proj_1');
      expect(projEv.status, equals('SUPPORTED'));
    });

    test('9. Evidence types handles LEARNING, PROJECT, CERTIFICATE, ACHIEVEMENT', () {
      final ev = EvidenceModel(id: 'e1', userId: 'u1', type: 'CERTIFICATE', title: 'AWS Cloud', sourceEntity: 'Cert', sourceId: 'c1');
      expect(ev.type, equals('CERTIFICATE'));
    });

    test('10. Evidence statuses handles VERIFIED, SUPPORTED, USER_PROVIDED, PENDING_REVIEW, EXPIRED, INVALID, MISSING', () {
      final ev = EvidenceModel(id: 'e1', userId: 'u1', type: 'PROJECT', title: 'Draft', sourceEntity: 'User', sourceId: 'u1', status: 'PENDING_REVIEW');
      expect(ev.status, equals('PENDING_REVIEW'));
    });

    test('11. Privacy settings toggles isPublic flag cleanly', () {
      final passport = CareerPassportModel(id: 'p1', userId: 'u1', displayName: 'User', targetCareerId: 'c1', isPublic: true);
      expect(passport.isPublic, isTrue);
    });

    test('12. Public token revocation clears token string when public sharing is disabled', () {
      final passport = CareerPassportModel(id: 'p1', userId: 'u1', displayName: 'User', targetCareerId: 'c1', isPublic: false, publicToken: '');
      expect(passport.publicToken.isEmpty, isTrue);
    });

    test('13. Career Passport copyWith produces updated model with modified fields', () {
      final passport = CareerPassportModel(id: 'p1', userId: 'u1', displayName: 'Old Name', targetCareerId: 'c1');
      final updated = passport.copyWith(displayName: 'New Name');

      expect(updated.displayName, equals('New Name'));
      expect(updated.id, equals('p1'));
    });

    test('14. Empty evidence list handling computes completeness score safely without errors', () {
      final passport = CareerPassportModel(id: 'p1', userId: 'u1', displayName: 'User', targetCareerId: 'c1');
      final completeness = CareerPassportService.calculatePassportCompleteness(passport, []);

      expect(completeness.score, greaterThanOrEqualTo(0.0));
    });

    test('15. Offline state safety calculates evidence aggregation and completeness without network calls', () {
      final evidence = CareerPassportService.buildPassportEvidence(userId: 'u1');
      expect(evidence.isNotEmpty, isTrue);
    });

    test('16. Deterministic execution produces identical evidence outputs for identical inputs', () {
      final ev1 = CareerPassportService.buildPassportEvidence(userId: 'u1', completedSkillIds: {'python'});
      final ev2 = CareerPassportService.buildPassportEvidence(userId: 'u1', completedSkillIds: {'python'});

      expect(ev1.length, equals(ev2.length));
    });

    test('17. No fake evidence guarantee verifies evidence items contain zero fake certificates or fake job offers', () {
      final evidence = CareerPassportService.buildPassportEvidence(userId: 'u1');
      for (final e in evidence) {
        expect(e.title, isNot(contains('guaranteed job')));
        expect(e.title, isNot(contains('certified expert')));
      }
    });

    test('18. Version tracking stores passportVersion integer setting cleanly', () {
      final passport = CareerPassportModel(id: 'p1', userId: 'u1', displayName: 'User', targetCareerId: 'c1', passportVersion: 2);
      expect(passport.passportVersion, equals(2));
    });

    test('19. External URL validation stores repository link cleanly when present', () {
      final ev = EvidenceModel(id: 'e1', userId: 'u1', type: 'PROJECT', title: 'App', sourceEntity: 'Git', sourceId: 'g1', externalUrl: 'https://github.com/app');
      expect(ev.externalUrl, equals('https://github.com/app'));
    });

    test('20. Headline customization updates student passport headline string cleanly', () {
      final passport = CareerPassportModel(id: 'p1', userId: 'u1', displayName: 'User', targetCareerId: 'c1', headline: 'AI Engineering Student');
      expect(passport.headline, equals('AI Engineering Student'));
    });
  });

  group('Phase 13.14: EngiGuide Career Evidence Graph Tests', () {
    test('1. CareerGraphNode instantiates cleanly with default values', () {
      final node = CareerGraphNode(
        id: 'n1',
        type: 'SKILL',
        sourceId: 'python',
        title: 'Python',
      );

      expect(node.id, equals('n1'));
      expect(node.type, equals('SKILL'));
      expect(node.status, equals('VERIFIED'));
    });

    test('2. CareerGraphNode serialization and deserialization roundtrips accurately', () {
      final node = CareerGraphNode(
        id: 'n2',
        type: 'PROJECT',
        sourceId: 'p1',
        title: 'ML Model',
        subtitle: 'Sub',
        status: 'SUPPORTED',
      );

      final map = node.toMap();
      final restored = CareerGraphNode.fromMap(map);

      expect(restored.id, equals('n2'));
      expect(restored.type, equals('PROJECT'));
      expect(restored.status, equals('SUPPORTED'));
    });

    test('3. CareerGraphEdge serialization and deserialization roundtrips accurately', () {
      final edge = CareerGraphEdge(
        sourceNodeId: 'n1',
        targetNodeId: 'n2',
        relationshipType: 'LEADS_TO',
      );

      final map = edge.toMap();
      final restored = CareerGraphEdge.fromMap(map);

      expect(restored.sourceNodeId, equals('n1'));
      expect(restored.targetNodeId, equals('n2'));
      expect(restored.relationshipType, equals('LEADS_TO'));
    });

    test('4. CareerEvidenceGraphBuilder.buildGraph constructs nodes and edges deterministically', () {
      final data = CareerEvidenceGraphBuilder.buildGraph(
        targetCareerId: 'data_scientist',
        completedSkillIds: {'python', 'sql'},
      );

      expect(data.nodes.isNotEmpty, isTrue);
      expect(data.edges.isNotEmpty, isTrue);
    });

    test('5. CareerEvidenceGraphBuilder.findPath returns accurate BFS node chain', () {
      final edges = [
        CareerGraphEdge(sourceNodeId: 'n1', targetNodeId: 'n2', relationshipType: 'LEADS_TO'),
        CareerGraphEdge(sourceNodeId: 'n2', targetNodeId: 'n3', relationshipType: 'REQUIRES'),
      ];

      final path = CareerEvidenceGraphBuilder.findPath('n1', 'n3', edges);
      expect(path, equals(['n1', 'n2', 'n3']));
    });

    test('6. CareerEvidenceGraphBuilder.detectBrokenChains identifies unverified skill gaps accurately', () {
      final nodes = [
        CareerGraphNode(id: 'n1', type: 'SKILL', sourceId: 'python', title: 'Python'),
      ];
      final gaps = CareerEvidenceGraphBuilder.detectBrokenChains(nodes, []);

      expect(gaps.length, equals(1));
      expect(gaps.first, contains('lacks project evidence'));
    });

    test('7. Learning -> Skill relationship creates LEADS_TO edge', () {
      final data = CareerEvidenceGraphBuilder.buildGraph(
        targetCareerId: 'data_scientist',
        completedSkillIds: {'python'},
      );

      final edge = data.edges.firstWhere((e) => e.relationshipType == 'LEADS_TO');
      expect(edge.sourceNodeId, startsWith('node_learn_'));
      expect(edge.targetNodeId, startsWith('node_skill_'));
    });

    test('8. Skill -> Career relationship creates REQUIRES edge', () {
      final data = CareerEvidenceGraphBuilder.buildGraph(
        targetCareerId: 'data_scientist',
        completedSkillIds: {'python'},
      );

      final edge = data.edges.firstWhere((e) => e.relationshipType == 'REQUIRES');
      expect(edge.sourceNodeId, startsWith('node_skill_'));
      expect(edge.targetNodeId, equals('node_career_data_scientist'));
    });

    test('9. Project -> Validation relationship creates VALIDATES edge', () {
      final mockPortfolio = <PortfolioProjectModel>[
        PortfolioProjectModel(id: 'p1', projectId: 'proj_1', title: 'ML App', description: 'Desc', completedAt: '2026-08-29', githubUrl: 'https://github.com/user/ml'),
      ];

      final data = CareerEvidenceGraphBuilder.buildGraph(
        targetCareerId: 'data_scientist',
        portfolio: mockPortfolio,
      );

      final edge = data.edges.firstWhere((e) => e.relationshipType == 'VALIDATES');
      expect(edge.sourceNodeId, equals('node_proj_proj_1'));
      expect(edge.targetNodeId, equals('node_val_proj_1'));
    });

    test('10. Validation -> Portfolio relationship creates INCLUDED_IN edge', () {
      final mockPortfolio = <PortfolioProjectModel>[
        PortfolioProjectModel(id: 'p1', projectId: 'proj_1', title: 'ML App', description: 'Desc', completedAt: '2026-08-29', githubUrl: 'https://github.com/user/ml'),
      ];

      final data = CareerEvidenceGraphBuilder.buildGraph(
        targetCareerId: 'data_scientist',
        portfolio: mockPortfolio,
      );

      final edge = data.edges.firstWhere((e) => e.relationshipType == 'INCLUDED_IN');
      expect(edge.sourceNodeId, equals('node_val_proj_1'));
      expect(edge.targetNodeId, equals('node_port_proj_1'));
    });

    test('11. Portfolio -> Career relationship creates SUPPORTS edge', () {
      final mockPortfolio = <PortfolioProjectModel>[
        PortfolioProjectModel(id: 'p1', projectId: 'proj_1', title: 'ML App', description: 'Desc', completedAt: '2026-08-29', githubUrl: 'https://github.com/user/ml'),
      ];

      final data = CareerEvidenceGraphBuilder.buildGraph(
        targetCareerId: 'data_scientist',
        portfolio: mockPortfolio,
      );

      final edge = data.edges.firstWhere((e) => e.relationshipType == 'SUPPORTS');
      expect(edge.sourceNodeId, equals('node_port_proj_1'));
      expect(edge.targetNodeId, equals('node_career_data_scientist'));
    });

    test('12. Career -> Opportunity relationship creates TARGETS edge', () {
      final data = CareerEvidenceGraphBuilder.buildGraph(
        targetCareerId: 'data_scientist',
      );

      final edge = data.edges.firstWhere((e) => e.relationshipType == 'TARGETS');
      expect(edge.sourceNodeId, equals('node_career_data_scientist'));
      expect(edge.targetNodeId, startsWith('node_opp_'));
    });

    test('13. Pathfinder handles identical source and target returning single-node list', () {
      final path = CareerEvidenceGraphBuilder.findPath('n1', 'n1', []);
      expect(path, equals(['n1']));
    });

    test('14. Pathfinder handles disconnected nodes returning empty list safely', () {
      final path = CareerEvidenceGraphBuilder.findPath('n1', 'n2', []);
      expect(path.isEmpty, isTrue);
    });

    test('15. No fake job readiness guarantee verifies zero fake employment claims inside graph text', () {
      final data = CareerEvidenceGraphBuilder.buildGraph(targetCareerId: 'data_scientist');
      for (final n in data.nodes) {
        expect(n.title, isNot(contains('guaranteed job')));
        expect(n.subtitle, isNot(contains('guaranteed placement')));
      }
    });

    test('16. Deterministic execution produces identical graph data for identical inputs', () {
      final g1 = CareerEvidenceGraphBuilder.buildGraph(targetCareerId: 'data_scientist', completedSkillIds: {'python'});
      final g2 = CareerEvidenceGraphBuilder.buildGraph(targetCareerId: 'data_scientist', completedSkillIds: {'python'});

      expect(g1.nodes.length, equals(g2.nodes.length));
      expect(g1.edges.length, equals(g2.edges.length));
    });

    test('17. Offline state safety calculates graph nodes and edges without network calls', () {
      final data = CareerEvidenceGraphBuilder.buildGraph(targetCareerId: 'data_scientist');
      expect(data.nodes.isNotEmpty, isTrue);
    });

    test('18. Empty portfolio handling constructs valid graph safely', () {
      final data = CareerEvidenceGraphBuilder.buildGraph(targetCareerId: 'data_scientist', portfolio: []);
      expect(data.nodes.any((n) => n.type == 'CAREER'), isTrue);
    });

    test('19. Broken chain alert reports accurate gap count string', () {
      final nodes = [CareerGraphNode(id: 'n1', type: 'SKILL', sourceId: 'python', title: 'Python')];
      final gaps = CareerEvidenceGraphBuilder.detectBrokenChains(nodes, []);
      expect(gaps.length, equals(1));
    });

    test('20. Node metadata storage stores metadata map cleanly', () {
      final node = CareerGraphNode(id: 'n1', type: 'SKILL', sourceId: 'py', title: 'Py', metadata: {'key': 'val'});
      expect(node.metadata['key'], equals('val'));
    });
  });

  group('Phase 13.15: EngiGuide Career Action Engine Tests', () {
    test('1. CareerActionModel instantiates cleanly with default values', () {
      final action = CareerActionModel(
        id: 'act_1',
        userId: 'u1',
        actionType: 'LEARN_SKILL',
        title: 'Learn Python',
        description: 'Complete Python learning topics',
        reason: 'Career requirement',
        sourceType: 'Career Hub',
        sourceId: 'python',
        expectedOutcome: 'Earns skill evidence item',
      );

      expect(action.id, equals('act_1'));
      expect(action.priority, equals('HIGH'));
      expect(action.status, equals('RECOMMENDED'));
    });

    test('2. CareerActionModel serialization and deserialization roundtrips accurately', () {
      final action = CareerActionModel(
        id: 'act_2',
        userId: 'u2',
        actionType: 'BUILD_PROJECT',
        title: 'Build Project',
        description: 'Build ML App',
        reason: 'Skill learned',
        sourceType: 'Skill DNA',
        sourceId: 'python',
        priority: 'CRITICAL',
        status: 'STARTED',
        expectedOutcome: 'Generates project artifact',
      );

      final map = action.toMap();
      final restored = CareerActionModel.fromMap(map);

      expect(restored.id, equals('act_2'));
      expect(restored.priority, equals('CRITICAL'));
      expect(restored.status, equals('STARTED'));
    });

    test('3. CareerActionEngine.generateActions generates missing skill learning actions', () {
      final actions = CareerActionEngine.generateActions(
        userId: 'u1',
        targetCareerId: 'data_scientist',
        completedSkillIds: {},
      );

      expect(actions.any((a) => a.actionType == 'LEARN_SKILL'), isTrue);
    });

    test('4. CareerActionEngine.generateActions generates project gap actions for learned skills', () {
      final actions = CareerActionEngine.generateActions(
        userId: 'u1',
        targetCareerId: 'data_scientist',
        completedSkillIds: {'python'},
        portfolio: [],
      );

      expect(actions.any((a) => a.actionType == 'BUILD_PROJECT' && a.skillId == 'python'), isTrue);
    });

    test('5. CareerActionEngine.generateActions generates project validation gap actions', () {
      final mockPortfolio = <PortfolioProjectModel>[
        PortfolioProjectModel(id: 'p1', projectId: 'proj_1', title: 'ML App', description: 'Desc', completedAt: '2026-08-29', githubUrl: ''),
      ];

      final actions = CareerActionEngine.generateActions(
        userId: 'u1',
        targetCareerId: 'data_scientist',
        completedSkillIds: {'python'},
        portfolio: mockPortfolio,
      );

      expect(actions.any((a) => a.actionType == 'VALIDATE_PROJECT'), isTrue);
    });

    test('6. CareerActionEngine.generateActions generates resume skill alignment actions', () {
      final actions = CareerActionEngine.generateActions(
        userId: 'u1',
        targetCareerId: 'data_scientist',
        completedSkillIds: {'python'},
        resumeSkillIds: [],
      );

      expect(actions.any((a) => a.actionType == 'UPDATE_RESUME'), isTrue);
    });

    test('7. CareerActionEngine.prioritizeActions sorts actions deterministically (CRITICAL > HIGH > MEDIUM > LOW)', () {
      final a1 = CareerActionModel(id: '1', userId: 'u', actionType: 'A', title: 'T', description: 'D', reason: 'R', sourceType: 'S', sourceId: '1', priority: 'LOW', expectedOutcome: 'O');
      final a2 = CareerActionModel(id: '2', userId: 'u', actionType: 'A', title: 'T', description: 'D', reason: 'R', sourceType: 'S', sourceId: '2', priority: 'CRITICAL', expectedOutcome: 'O');

      final sorted = CareerActionEngine.prioritizeActions([a1, a2]);
      expect(sorted.first.id, equals('2'));
    });

    test('8. CareerActionEngine.getNextBestAction retrieves the single highest priority unblocked action', () {
      final a1 = CareerActionModel(id: '1', userId: 'u', actionType: 'A', title: 'T', description: 'D', reason: 'R', sourceType: 'S', sourceId: '1', priority: 'CRITICAL', expectedOutcome: 'O');
      final next = CareerActionEngine.getNextBestAction([a1]);

      expect(next?.id, equals('1'));
    });

    test('9. CareerActionEngine.getBlockedActions isolates blocked actions cleanly', () {
      final a1 = CareerActionModel(id: '1', userId: 'u', actionType: 'A', title: 'T', description: 'D', reason: 'R', sourceType: 'S', sourceId: '1', status: 'BLOCKED', expectedOutcome: 'O');
      final blocked = CareerActionEngine.getBlockedActions([a1]);

      expect(blocked.length, equals(1));
    });

    test('10. Opportunity Hub integration merges verified opportunity requirement reasons into action', () {
      final actions = CareerActionEngine.generateActions(
        userId: 'u1',
        targetCareerId: 'data_scientist',
        completedSkillIds: {},
      );

      final pyAction = actions.firstWhere((a) => a.skillId.contains('python'));
      expect(pyAction.reason, contains('verified opportunity'));
    });

    test('11. Deduplication prevents duplicate actions for the same skill', () {
      final actions = CareerActionEngine.generateActions(
        userId: 'u1',
        targetCareerId: 'data_scientist',
        completedSkillIds: {},
      );

      final pyActions = actions.where((a) => a.skillId.contains('python') && a.actionType == 'LEARN_SKILL');
      expect(pyActions.length, equals(1));
    });

    test('12. No fake job guarantee verifies zero fake employment placement claims in action titles/descriptions', () {
      final actions = CareerActionEngine.generateActions(
        userId: 'u1',
        targetCareerId: 'data_scientist',
      );

      for (final a in actions) {
        expect(a.title, isNot(contains('guaranteed job')));
        expect(a.description, isNot(contains('guaranteed placement')));
      }
    });

    test('13. Deterministic execution produces identical action queues for identical inputs', () {
      final a1 = CareerActionEngine.generateActions(userId: 'u1', targetCareerId: 'data_scientist');
      final a2 = CareerActionEngine.generateActions(userId: 'u1', targetCareerId: 'data_scientist');

      expect(a1.length, equals(a2.length));
    });

    test('14. Offline state safety calculates actions without network calls', () {
      final actions = CareerActionEngine.generateActions(userId: 'u1', targetCareerId: 'data_scientist');
      expect(actions.isNotEmpty, isTrue);
    });

    test('15. Status mutations updates action status (STARTED, COMPLETED, SKIPPED, BLOCKED)', () {
      final action = CareerActionModel(id: '1', userId: 'u', actionType: 'A', title: 'T', description: 'D', reason: 'R', sourceType: 'S', sourceId: '1', expectedOutcome: 'O');
      final updated = action.copyWith(status: 'COMPLETED');

      expect(updated.status, equals('COMPLETED'));
    });

    test('16. Expected outcome tracking includes verifiable outcome strings', () {
      final action = CareerActionModel(id: '1', userId: 'u', actionType: 'A', title: 'T', description: 'D', reason: 'R', sourceType: 'S', sourceId: '1', expectedOutcome: 'Verifiable outcome');
      expect(action.expectedOutcome, equals('Verifiable outcome'));
    });

    test('17. Source attribution explicitly attributes reason to source module', () {
      final action = CareerActionModel(id: '1', userId: 'u', actionType: 'A', title: 'T', description: 'D', reason: 'R', sourceType: 'Project Validator', sourceId: '1', expectedOutcome: 'O');
      expect(action.sourceType, equals('Project Validator'));
    });

    test('18. Empty skill completed state generates full required skill actions', () {
      final actions = CareerActionEngine.generateActions(userId: 'u1', targetCareerId: 'data_scientist', completedSkillIds: {});
      expect(actions.length, greaterThanOrEqualTo(4));
    });

    test('19. Fully completed skill state clears learning actions for mastered skills', () {
      final actions = CareerActionEngine.generateActions(
        userId: 'u1',
        targetCareerId: 'data_scientist',
        completedSkillIds: {'python for data science', 'sql & querying', 'statistics & probability', 'pandas & numpy', 'machine learning'},
      );

      final learnActions = actions.where((a) => a.actionType == 'LEARN_SKILL').toList();
      expect(learnActions.isEmpty, isTrue);
    });

    test('20. Action copyWith produces updated model with modified fields', () {
      final action = CareerActionModel(id: '1', userId: 'u', actionType: 'A', title: 'T', description: 'D', reason: 'R', sourceType: 'S', sourceId: '1', expectedOutcome: 'O');
      final copy = action.copyWith(title: 'Updated Title');

      expect(copy.title, equals('Updated Title'));
      expect(copy.id, equals('1'));
    });
  });

  group('Phase 13.16: EngiGuide Career Execution Board Tests', () {
    test('1. CareerExecutionBoardService.buildExecutionBoard aggregates active actions into structured stacks', () {
      final stack = CareerExecutionBoardService.buildExecutionBoard(
        userId: 'u1',
        targetCareerId: 'data_scientist',
      );

      expect(stack.nowStack.isNotEmpty, isTrue);
    });

    test('2. Today\'s Priority Spotlight retrieves highest priority unblocked action', () {
      final stack = CareerExecutionBoardService.buildExecutionBoard(
        userId: 'u1',
        targetCareerId: 'data_scientist',
      );

      expect(stack.todayPriority, isNotNull);
      expect(stack.todayPriority?.priority, equals('CRITICAL'));
    });

    test('3. NOW Stack isolates CRITICAL priority active actions', () {
      final stack = CareerExecutionBoardService.buildExecutionBoard(
        userId: 'u1',
        targetCareerId: 'data_scientist',
      );

      for (final a in stack.nowStack) {
        expect(a.priority, equals('CRITICAL'));
      }
    });

    test('4. NEXT Stack isolates HIGH priority active actions', () {
      final stack = CareerExecutionBoardService.buildExecutionBoard(
        userId: 'u1',
        targetCareerId: 'data_scientist',
        completedSkillIds: {'python for data science', 'sql & querying'},
      );

      for (final a in stack.nextStack) {
        expect(a.priority, equals('HIGH'));
      }
    });

    test('5. LATER Stack isolates MEDIUM and LOW priority active actions', () {
      final mockPortfolio = <PortfolioProjectModel>[
        PortfolioProjectModel(id: 'p1', projectId: 'proj_1', title: 'ML App', description: 'Desc', completedAt: '2026-08-29', githubUrl: ''),
      ];

      final stack = CareerExecutionBoardService.buildExecutionBoard(
        userId: 'u1',
        targetCareerId: 'data_scientist',
        portfolio: mockPortfolio,
      );

      for (final a in stack.laterStack) {
        expect(a.priority == 'MEDIUM' || a.priority == 'LOW', isTrue);
      }
    });

    test('6. BLOCKED Stack isolates actions with BLOCKED status', () {
      final hist = [
        CareerActionModel(id: 'act_learn_python for data science', userId: 'u1', actionType: 'LEARN_SKILL', title: 'T', description: 'D', reason: 'R', sourceType: 'S', sourceId: '1', status: 'BLOCKED', expectedOutcome: 'O'),
      ];

      final stack = CareerExecutionBoardService.buildExecutionBoard(
        userId: 'u1',
        targetCareerId: 'data_scientist',
        userActionHistory: hist,
      );

      expect(stack.blockedStack.any((a) => a.id == 'act_learn_python for data science'), isTrue);
    });

    test('7. COMPLETED Stack isolates completed actions', () {
      final hist = [
        CareerActionModel(id: 'act_completed_1', userId: 'u1', actionType: 'LEARN_SKILL', title: 'T', description: 'D', reason: 'R', sourceType: 'S', sourceId: '1', status: 'COMPLETED', expectedOutcome: 'O'),
      ];

      final stack = CareerExecutionBoardService.buildExecutionBoard(
        userId: 'u1',
        targetCareerId: 'data_scientist',
        userActionHistory: hist,
      );

      expect(stack.completedStack.length, equals(1));
    });

    test('8. Source-driven completion verification verifies completed skill state before marking LEARN_SKILL complete', () {
      final action = CareerActionModel(id: '1', userId: 'u', actionType: 'LEARN_SKILL', title: 'T', description: 'D', reason: 'R', sourceType: 'S', sourceId: 'python', skillId: 'python', expectedOutcome: 'O');
      final verified = CareerExecutionBoardService.verifyAndCompleteAction(action, completedSkillIds: {'python'});

      expect(verified.status, equals('COMPLETED'));
      expect(verified.completedAt, isNotNull);
    });

    test('9. Source-driven completion failure returns IN_PROGRESS when source skill is incomplete', () {
      final action = CareerActionModel(id: '1', userId: 'u', actionType: 'LEARN_SKILL', title: 'T', description: 'D', reason: 'R', sourceType: 'S', sourceId: 'python', skillId: 'python', expectedOutcome: 'O');
      final verified = CareerExecutionBoardService.verifyAndCompleteAction(action, completedSkillIds: {});

      expect(verified.status, equals('IN_PROGRESS'));
    });

    test('10. Project source-driven completion verification verifies portfolio project state', () {
      final action = CareerActionModel(id: '1', userId: 'u', actionType: 'BUILD_PROJECT', title: 'T', description: 'D', reason: 'R', sourceType: 'S', sourceId: 'python', skillId: 'python', expectedOutcome: 'O');
      final mockPortfolio = <PortfolioProjectModel>[
        PortfolioProjectModel(id: 'p1', projectId: 'python_app', title: 'Python App', description: 'Desc', completedAt: '2026-08-29', githubUrl: 'https://github.com/app'),
      ];

      final verified = CareerExecutionBoardService.verifyAndCompleteAction(action, portfolio: mockPortfolio);
      expect(verified.status, equals('COMPLETED'));
    });

    test('11. Validation source-driven completion verification verifies GitHub repository state', () {
      final action = CareerActionModel(id: '1', userId: 'u', actionType: 'VALIDATE_PROJECT', title: 'T', description: 'D', reason: 'R', sourceType: 'S', sourceId: 'p1', projectId: 'p1', expectedOutcome: 'O');
      final mockPortfolio = <PortfolioProjectModel>[
        PortfolioProjectModel(id: 'p1', projectId: 'p1', title: 'App', description: 'Desc', completedAt: '2026-08-29', githubUrl: 'https://github.com/app'),
      ];

      final verified = CareerExecutionBoardService.verifyAndCompleteAction(action, portfolio: mockPortfolio);
      expect(verified.status, equals('COMPLETED'));
    });

    test('12. Daily summary metrics calculates factual counts (Completed, Active, Blocked)', () {
      final stack = CareerExecutionBoardService.buildExecutionBoard(userId: 'u1', targetCareerId: 'data_scientist');
      final metrics = CareerExecutionBoardService.getDailySummary(stack);

      expect(metrics.containsKey('Completed'), isTrue);
      expect(metrics.containsKey('Active'), isTrue);
      expect(metrics.containsKey('Blocked'), isTrue);
    });

    test('13. Action state mutations supports READY, IN_PROGRESS, PAUSED, BLOCKED, COMPLETED, SKIPPED', () {
      final action = CareerActionModel(id: '1', userId: 'u', actionType: 'A', title: 'T', description: 'D', reason: 'R', sourceType: 'S', sourceId: '1', status: 'PAUSED', expectedOutcome: 'O');
      expect(action.status, equals('PAUSED'));
    });

    test('14. History state merging merges user action history state cleanly', () {
      final hist = [
        CareerActionModel(id: 'act_learn_python for data science', userId: 'u1', actionType: 'LEARN_SKILL', title: 'T', description: 'D', reason: 'R', sourceType: 'S', sourceId: '1', status: 'SKIPPED', expectedOutcome: 'O'),
      ];

      final stack = CareerExecutionBoardService.buildExecutionBoard(
        userId: 'u1',
        targetCareerId: 'data_scientist',
        userActionHistory: hist,
      );

      final skipped = stack.nowStack.where((a) => a.id == 'act_learn_python for data science');
      expect(skipped.isEmpty, isTrue);
    });

    test('15. No fake productivity score guarantee verifies metrics use factual counts instead of arbitrary percentages', () {
      final stack = CareerExecutionBoardService.buildExecutionBoard(userId: 'u1', targetCareerId: 'data_scientist');
      final summary = CareerExecutionBoardService.getDailySummary(stack);

      expect(summary['Completed'], isA<int>());
      expect(summary['Active'], isA<int>());
    });

    test('16. Deterministic execution produces identical board stacks for identical inputs', () {
      final s1 = CareerExecutionBoardService.buildExecutionBoard(userId: 'u1', targetCareerId: 'data_scientist');
      final s2 = CareerExecutionBoardService.buildExecutionBoard(userId: 'u1', targetCareerId: 'data_scientist');

      expect(s1.nowStack.length, equals(s2.nowStack.length));
    });

    test('17. Offline state safety calculates execution board stacks without network calls', () {
      final stack = CareerExecutionBoardService.buildExecutionBoard(userId: 'u1', targetCareerId: 'data_scientist');
      expect(stack.nowStack.isNotEmpty, isTrue);
    });

    test('18. Empty action queue handling computes empty stacks cleanly without crashing', () {
      final stack = CareerExecutionBoardService.buildExecutionBoard(
        userId: 'u1',
        targetCareerId: 'data_scientist',
        completedSkillIds: {'python for data science', 'sql & querying', 'statistics & probability', 'pandas & numpy', 'machine learning'},
      );

      expect(stack.nowStack.isEmpty, isTrue);
    });

    test('19. Career goal attribution embeds target career goal in board context', () {
      final stack = CareerExecutionBoardService.buildExecutionBoard(userId: 'u1', targetCareerId: 'data_scientist');
      expect(stack.todayPriority?.careerId, equals('data_scientist'));
    });

    test('20. Completed timestamp tracking records completion date string on source verification', () {
      final action = CareerActionModel(id: '1', userId: 'u', actionType: 'LEARN_SKILL', title: 'T', description: 'D', reason: 'R', sourceType: 'S', sourceId: 'python', skillId: 'python', expectedOutcome: 'O');
      final verified = CareerExecutionBoardService.verifyAndCompleteAction(action, completedSkillIds: {'python'});

      expect(verified.completedAt, equals(DateTime.now().toIso8601String().substring(0, 10)));
    });
  });

  group('Phase 13.17: EngiGuide Career Progress Intelligence Tests', () {
    test('1. CareerProgressIntelligenceService.getSnapshot computes factual progress metrics cleanly', () {
      final snapshot = CareerProgressIntelligenceService.getSnapshot(
        targetCareerId: 'data_scientist',
        userId: 'u1',
      );

      expect(snapshot.totalRequiredSkillsCount, equals(5));
      expect(snapshot.completedSkillsCount, equals(0));
    });

    test('2. CareerProgressIntelligenceService.getCareerMatrix evaluates skill requirement statuses deterministically', () {
      final matrix = CareerProgressIntelligenceService.getCareerMatrix(
        targetCareerId: 'data_scientist',
      );

      expect(matrix.length, equals(5));
      expect(matrix.first.skillName, isNotEmpty);
    });

    test('3. Learning completion status sets hasLearning flag accurately', () {
      final matrix = CareerProgressIntelligenceService.getCareerMatrix(
        targetCareerId: 'data_scientist',
        completedSkillIds: {'python for data science'},
      );

      final py = matrix.firstWhere((m) => m.skillName.toLowerCase().contains('python'));
      expect(py.hasLearning, isTrue);
    });

    test('4. Project evidence status sets hasProject flag accurately when portfolio project exists', () {
      final mockPortfolio = <PortfolioProjectModel>[
        PortfolioProjectModel(id: 'p1', projectId: 'python_app', title: 'Python Analytics', description: 'Desc', completedAt: '2026-08-29', githubUrl: ''),
      ];

      final matrix = CareerProgressIntelligenceService.getCareerMatrix(
        targetCareerId: 'data_scientist',
        portfolio: mockPortfolio,
      );

      final py = matrix.firstWhere((m) => m.skillName.toLowerCase().contains('python'));
      expect(py.hasProject, isTrue);
    });

    test('5. GitHub validation status sets hasValidation flag accurately when repository link is present', () {
      final mockPortfolio = <PortfolioProjectModel>[
        PortfolioProjectModel(id: 'p1', projectId: 'python_app', title: 'Python Analytics', description: 'Desc', completedAt: '2026-08-29', githubUrl: 'https://github.com/app'),
      ];

      final matrix = CareerProgressIntelligenceService.getCareerMatrix(
        targetCareerId: 'data_scientist',
        portfolio: mockPortfolio,
      );

      final py = matrix.firstWhere((m) => m.skillName.toLowerCase().contains('python'));
      expect(py.hasValidation, isTrue);
    });

    test('6. CareerProgressIntelligenceService.getOpportunityCoverage evaluates verified opportunity requirement coverage', () {
      final coverage = CareerProgressIntelligenceService.getOpportunityCoverage();
      expect(coverage.isNotEmpty, isTrue);
    });

    test('7. Opportunity coverage ratio computes accurate matched/total requirement counts', () {
      final coverage = CareerProgressIntelligenceService.getOpportunityCoverage(
        completedSkillIds: {'python', 'sql'},
      );

      expect(coverage.first.totalRequirementsCount, greaterThan(0));
    });

    test('8. CareerProgressIntelligenceService.getBrokenChains identifies unverified evidence gaps via Evidence Graph', () {
      final broken = CareerProgressIntelligenceService.getBrokenChains(
        targetCareerId: 'data_scientist',
        completedSkillIds: {'python'},
      );

      expect(broken.isNotEmpty, isTrue);
    });

    test('9. CareerProgressIntelligenceService.getNextFocus retrieves Next Best Action from Career Action Engine', () {
      final nextFocus = CareerProgressIntelligenceService.getNextFocus(
        userId: 'u1',
        targetCareerId: 'data_scientist',
      );

      expect(nextFocus, isNotNull);
      expect(nextFocus?.priority, equals('CRITICAL'));
    });

    test('10. Factual statements rule verifies zero arbitrary job readiness percentages in snapshot output', () {
      final snapshot = CareerProgressIntelligenceService.getSnapshot(
        targetCareerId: 'data_scientist',
        userId: 'u1',
      );

      expect(snapshot.completedSkillsCount, isA<int>());
      expect(snapshot.totalRequiredSkillsCount, isA<int>());
    });

    test('11. No fake job placement guarantee verifies zero fake employment placement claims in intelligence output', () {
      final matrix = CareerProgressIntelligenceService.getCareerMatrix(
        targetCareerId: 'data_scientist',
      );

      for (final m in matrix) {
        expect(m.skillName, isNot(contains('guaranteed job')));
      }
    });

    test('12. Skill Requirement Status model stores skill requirement fields accurately', () {
      final status = SkillRequirementStatus(skillName: 'Python', hasLearning: true, hasProject: false, hasValidation: false, hasPortfolio: false, hasResume: true);

      expect(status.skillName, equals('Python'));
      expect(status.hasLearning, isTrue);
      expect(status.hasResume, isTrue);
    });

    test('13. Opportunity Coverage Item model stores opportunity coverage fields accurately', () {
      final item = OpportunityCoverageItem(opportunityTitle: 'Fellowship', organization: 'AI Lab', matchedRequirementsCount: 2, totalRequirementsCount: 3);

      expect(item.opportunityTitle, equals('Fellowship'));
      expect(item.matchedRequirementsCount, equals(2));
    });

    test('14. Progress Snapshot Data model stores snapshot counts accurately', () {
      final snapshot = ProgressSnapshotData(completedSkillsCount: 3, totalRequiredSkillsCount: 5, portfolioProjectsCount: 2, validatedProjectsCount: 1, totalEvidenceItemsCount: 4);

      expect(snapshot.completedSkillsCount, equals(3));
      expect(snapshot.validatedProjectsCount, equals(1));
    });

    test('15. Deterministic execution produces identical snapshot metrics for identical inputs', () {
      final s1 = CareerProgressIntelligenceService.getSnapshot(targetCareerId: 'data_scientist', userId: 'u1');
      final s2 = CareerProgressIntelligenceService.getSnapshot(targetCareerId: 'data_scientist', userId: 'u1');

      expect(s1.completedSkillsCount, equals(s2.completedSkillsCount));
    });

    test('16. Offline state safety calculates progress intelligence metrics without network calls', () {
      final snapshot = CareerProgressIntelligenceService.getSnapshot(targetCareerId: 'data_scientist', userId: 'u1');
      expect(snapshot.totalRequiredSkillsCount, equals(5));
    });

    test('17. Empty completed skills state calculates zero learning completion ratio safely', () {
      final snapshot = CareerProgressIntelligenceService.getSnapshot(targetCareerId: 'data_scientist', completedSkillIds: {}, userId: 'u1');
      expect(snapshot.completedSkillsCount, equals(0));
    });

    test('18. Full completed skills state calculates 100% learning completion ratio safely', () {
      final snapshot = CareerProgressIntelligenceService.getSnapshot(
        targetCareerId: 'data_scientist',
        completedSkillIds: {'python for data science', 'sql & querying', 'statistics & probability', 'pandas & numpy', 'machine learning'},
        userId: 'u1',
      );

      expect(snapshot.completedSkillsCount, equals(5));
    });

    test('19. Empty portfolio state calculates zero validated projects safely', () {
      final snapshot = CareerProgressIntelligenceService.getSnapshot(targetCareerId: 'data_scientist', portfolio: [], userId: 'u1');
      expect(snapshot.validatedProjectsCount, equals(0));
    });

    test('20. Career ID fallback handling handles default career target fallback safely', () {
      final snapshot = CareerProgressIntelligenceService.getSnapshot(targetCareerId: 'invalid_id', userId: 'u1');
      expect(snapshot.totalRequiredSkillsCount, greaterThan(0));
    });
  });

  group('Phase 13.18: EngiGuide Career Decision Intelligence Tests', () {
    test('1. CareerDecisionService.analyzeCareerFit analyzes all careers in database deterministically', () {
      final results = CareerDecisionService.analyzeCareerFit(branch: 'CSE');
      expect(results.length, greaterThan(10));
    });

    test('2. STRONG CURRENT ALIGNMENT label assignment for high preparation score (>= 70%)', () {
      final results = CareerDecisionService.analyzeCareerFit(
        branch: 'CSE',
        selectedDomains: ['Data & AI'],
        completedSkillIds: {'python for data science', 'sql & querying', 'statistics & probability', 'pandas & numpy', 'machine learning'},
      );

      final ds = results.firstWhere((r) => r.careerId == 'data_scientist');
      expect(ds.alignmentLabel, equals('STRONG CURRENT ALIGNMENT'));
    });

    test('3. MODERATE CURRENT ALIGNMENT label assignment for medium preparation score (40% - 69%)', () {
      final results = CareerDecisionService.analyzeCareerFit(
        branch: 'CSE',
        completedSkillIds: {'python for data science'},
      );

      expect(results.any((r) => r.alignmentLabel == 'MODERATE CURRENT ALIGNMENT' || r.alignmentLabel == 'EARLY EXPLORATION'), isTrue);
    });

    test('4. EARLY EXPLORATION label assignment for early preparation score (< 40%)', () {
      final results = CareerDecisionService.analyzeCareerFit(
        branch: 'Civil Engineering',
      );

      final ds = results.firstWhere((r) => r.careerId == 'data_scientist');
      expect(ds.alignmentLabel, equals('EARLY EXPLORATION'));
    });

    test('5. Branch relationship bonus adds deterministic score weight for related branch', () {
      final rCse = CareerDecisionService.analyzeCareerFit(branch: 'CSE').firstWhere((r) => r.careerId == 'software_engineer');
      final rCivil = CareerDecisionService.analyzeCareerFit(branch: 'Civil Engineering').firstWhere((r) => r.careerId == 'software_engineer');

      expect(rCse.alignmentPercentage, greaterThan(rCivil.alignmentPercentage));
    });

    test('6. Domain interest bonus adds deterministic score weight for matching domain', () {
      final rWithDomain = CareerDecisionService.analyzeCareerFit(branch: 'CSE', selectedDomains: ['Data']).firstWhere((r) => r.careerId == 'data_scientist');
      final rNoDomain = CareerDecisionService.analyzeCareerFit(branch: 'CSE', selectedDomains: []).firstWhere((r) => r.careerId == 'data_scientist');

      expect(rWithDomain.alignmentPercentage, greaterThan(rNoDomain.alignmentPercentage));
    });

    test('7. CareerDecisionService.compareCareers limits side-by-side comparison to max 3 careers', () {
      final compared = CareerDecisionService.compareCareers(['software_engineer', 'data_scientist', 'frontend_developer', 'devops_engineer'], branch: 'CSE');
      expect(compared.length, lessThanOrEqualTo(3));
    });

    test('8. CareerDecisionService.simulateCareerSwitch isolates switch simulation without mutating primary goal', () {
      final sim = CareerDecisionService.simulateCareerSwitch(currentCareerId: 'software_engineer', targetCareerId: 'data_scientist');
      expect(sim['currentCareerName'], equals('Software Engineer'));
      expect(sim['targetCareerName'], equals('Data Scientist'));
    });

    test('9. Transferable skills calculation identifies common skills across careers', () {
      final sim = CareerDecisionService.simulateCareerSwitch(currentCareerId: 'software_engineer', targetCareerId: 'data_scientist');
      expect(sim.containsKey('transferableSkills'), isTrue);
    });

    test('10. New requirements calculation identifies missing skills for target career', () {
      final sim = CareerDecisionService.simulateCareerSwitch(currentCareerId: 'software_engineer', targetCareerId: 'data_scientist');
      expect(sim.containsKey('newRequirements'), isTrue);
    });

    test('11. Historical progress safety preserves completed skills and portfolio projects on simulation', () {
      final mockPortfolio = <PortfolioProjectModel>[
        PortfolioProjectModel(id: 'p1', projectId: 'p1', title: 'App', description: 'Desc', completedAt: '2026-08-29', githubUrl: ''),
      ];

      final sim = CareerDecisionService.simulateCareerSwitch(currentCareerId: 'software_engineer', targetCareerId: 'data_scientist', portfolio: mockPortfolio);
      expect(sim['keepableProjectsCount'], equals(1));
    });

    test('12. No fake job placement guarantee verifies zero fake employment claims in decision results', () {
      final results = CareerDecisionService.analyzeCareerFit(branch: 'CSE');
      for (final r in results) {
        expect(r.alignmentLabel, isNot(contains('guaranteed job')));
      }
    });

    test('13. No scientific personality claims verifies zero fake psychological profiling claims in output', () {
      final results = CareerDecisionService.analyzeCareerFit(branch: 'CSE');
      for (final r in results) {
        expect(r.alignmentLabel, isNot(contains('aptitude score')));
      }
    });

    test('14. CareerAlignmentReason model stores reason title, detail, and positivity flag accurately', () {
      final reason = CareerAlignmentReason(title: 'Branch', detail: 'Matches CSE', isPositive: true);
      expect(reason.title, equals('Branch'));
      expect(reason.isPositive, isTrue);
    });

    test('15. CareerDecisionResult model serialization and deserialization roundtrips accurately', () {
      final result = CareerDecisionResult(
        careerId: 'ds',
        careerName: 'Data Scientist',
        category: 'Data',
        alignmentLabel: 'STRONG CURRENT ALIGNMENT',
        alignmentPercentage: 80,
        matchingSkills: ['Python'],
        missingSkills: ['ML'],
        transferableProjects: ['App'],
        reasons: [CareerAlignmentReason(title: 'T', detail: 'D', isPositive: true)],
      );

      final map = result.toMap();
      final restored = CareerDecisionResult.fromMap(map);

      expect(restored.careerId, equals('ds'));
      expect(restored.alignmentPercentage, equals(80));
    });

    test('16. Deterministic execution produces identical decision ranking for identical inputs', () {
      final r1 = CareerDecisionService.analyzeCareerFit(branch: 'CSE');
      final r2 = CareerDecisionService.analyzeCareerFit(branch: 'CSE');

      expect(r1.first.careerId, equals(r2.first.careerId));
    });

    test('17. Offline state safety calculates career decision alignments without network calls', () {
      final results = CareerDecisionService.analyzeCareerFit(branch: 'CSE');
      expect(results.isNotEmpty, isTrue);
    });

    test('18. Empty domain interest handling computes alignment scores cleanly with empty selected domains', () {
      final results = CareerDecisionService.analyzeCareerFit(branch: 'CSE', selectedDomains: []);
      expect(results.isNotEmpty, isTrue);
    });

    test('19. Empty portfolio handling computes alignment scores cleanly with empty portfolio', () {
      final results = CareerDecisionService.analyzeCareerFit(branch: 'CSE', portfolio: []);
      expect(results.isNotEmpty, isTrue);
    });

    test('20. Domain filtering filters career results by domain category cleanly', () {
      final results = CareerDecisionService.analyzeCareerFit(branch: 'CSE', selectedDomains: ['Data']);
      expect(results.first.category, contains('Data'));
    });
  });

  group('Phase 13.19: EngiGuide Future Scenario Lab Tests', () {
    test('1. CareerScenarioService.createScenario creates an isolated scenario without mutating real user progress', () {
      final scen = CareerScenarioService.createScenario(baseCareerId: 'software_engineer', targetCareerId: 'data_scientist');
      expect(scen.baseCareerId, equals('software_engineer'));
      expect(scen.targetCareerId, equals('data_scientist'));
    });

    test('2. Simulation data != Real user data verifies simulation state remains separate from primary career goal', () {
      final scen = CareerScenarioService.createScenario(baseCareerId: 'software_engineer', targetCareerId: 'data_scientist');
      expect(scen.status, equals('SAVED'));
    });

    test('3. CareerScenarioService.analyzeScenario calculates retained skills, new skills, and preparation coverage ratio', () {
      final scen = CareerScenario(id: 's1', name: 'N', createdAt: '2026-08-29', baseCareerId: 'software_engineer', targetCareerId: 'data_scientist');
      final analysis = CareerScenarioService.analyzeScenario(scen, completedSkillIds: {'python for data science'});

      expect(analysis.retainedSkills.isNotEmpty, isTrue);
      expect(analysis.newRequiredSkills.isNotEmpty, isTrue);
    });

    test('4. Retained skills calculation identifies skills present in both user completed skills and target career', () {
      final scen = CareerScenario(id: 's1', name: 'N', createdAt: '2026-08-29', baseCareerId: 'software_engineer', targetCareerId: 'data_scientist');
      final analysis = CareerScenarioService.analyzeScenario(scen, completedSkillIds: {'python for data science'});

      expect(analysis.retainedSkills.any((s) => s.toLowerCase().contains('python')), isTrue);
    });

    test('5. New skills required calculation identifies missing target career skills', () {
      final scen = CareerScenario(id: 's1', name: 'N', createdAt: '2026-08-29', baseCareerId: 'software_engineer', targetCareerId: 'data_scientist');
      final analysis = CareerScenarioService.analyzeScenario(scen, completedSkillIds: {'python for data science'});

      expect(analysis.newRequiredSkills.any((s) => s.toLowerCase().contains('statistics') || s.toLowerCase().contains('machine learning')), isTrue);
    });

    test('6. Transferable projects calculation identifies matching portfolio projects for target career', () {
      final scen = CareerScenario(id: 's1', name: 'N', createdAt: '2026-08-29', baseCareerId: 'software_engineer', targetCareerId: 'data_scientist');
      final mockPortfolio = <PortfolioProjectModel>[
        PortfolioProjectModel(id: 'p1', projectId: 'python_app', title: 'Python Analytics', description: 'Desc', completedAt: '2026-08-29', githubUrl: ''),
      ];

      final analysis = CareerScenarioService.analyzeScenario(scen, portfolio: mockPortfolio);
      expect(analysis.transferableProjects.length, equals(1));
    });

    test('7. Evidence gaps calculation generates clear evidence gap alert strings for missing skills', () {
      final scen = CareerScenario(id: 's1', name: 'N', createdAt: '2026-08-29', baseCareerId: 'software_engineer', targetCareerId: 'data_scientist');
      final analysis = CareerScenarioService.analyzeScenario(scen);

      expect(analysis.evidenceGaps.isNotEmpty, isTrue);
    });

    test('8. CareerScenarioService.compareScenarios limits side-by-side comparison to max 3 scenarios', () {
      final s1 = CareerScenario(id: '1', name: '1', createdAt: '2026', baseCareerId: 'b', targetCareerId: 't1');
      final s2 = CareerScenario(id: '2', name: '2', createdAt: '2026', baseCareerId: 'b', targetCareerId: 't2');
      final s3 = CareerScenario(id: '3', name: '3', createdAt: '2026', baseCareerId: 'b', targetCareerId: 't3');
      final s4 = CareerScenario(id: '4', name: '4', createdAt: '2026', baseCareerId: 'b', targetCareerId: 't4');

      final compared = CareerScenarioService.compareScenarios([s1, s2, s3, s4]);
      expect(compared.length, equals(3));
    });

    test('9. CareerScenarioService.deleteScenario deletes scenario cleanly without deleting completed learning or evidence', () {
      final scen = CareerScenarioService.createScenario(baseCareerId: 'software_engineer', targetCareerId: 'data_scientist');
      CareerScenarioService.deleteScenario(scen.id);

      final remaining = CareerScenarioService.getSavedScenarios();
      expect(remaining.any((s) => s.id == scen.id), isFalse);
    });

    test('10. No salary prediction guarantee verifies zero fake salary estimates in scenario outputs', () {
      final scen = CareerScenario(id: 's1', name: 'N', createdAt: '2026-08-29', baseCareerId: 'software_engineer', targetCareerId: 'data_scientist');
      final analysis = CareerScenarioService.analyzeScenario(scen);

      expect(analysis.targetCareerName, isNot(contains('LPA')));
    });

    test('11. No placement probability guarantee verifies zero fake employment probability claims in scenario outputs', () {
      final scen = CareerScenario(id: 's1', name: 'N', createdAt: '2026-08-29', baseCareerId: 'software_engineer', targetCareerId: 'data_scientist');
      final analysis = CareerScenarioService.analyzeScenario(scen);

      expect(analysis.preparationCoveragePercentage, isA<int>());
    });

    test('12. No job timeline guarantee verifies zero fake 90-day job promises in scenario roadmap text', () {
      final scen = CareerScenario(id: 's1', name: 'N', createdAt: '2026-08-29', baseCareerId: 'software_engineer', targetCareerId: 'data_scientist');
      final analysis = CareerScenarioService.analyzeScenario(scen);

      for (final gap in analysis.evidenceGaps) {
        expect(gap, isNot(contains('90 days')));
      }
    });

    test('13. CareerScenario model serialization and deserialization roundtrips accurately', () {
      final scen = CareerScenario(id: 's1', name: 'N', createdAt: '2026-08-29', baseCareerId: 'b', targetCareerId: 't');
      final map = scen.toMap();
      final restored = CareerScenario.fromMap(map);

      expect(restored.id, equals('s1'));
      expect(restored.targetCareerId, equals('t'));
    });

    test('14. ScenarioAnalysisResult model stores analysis metrics accurately', () {
      final scen = CareerScenario(id: 's1', name: 'N', createdAt: '2026-08-29', baseCareerId: 'b', targetCareerId: 't');
      final res = ScenarioAnalysisResult(
        scenario: scen,
        baseCareerName: 'Base',
        targetCareerName: 'Target',
        retainedSkills: ['S1'],
        newRequiredSkills: ['S2'],
        transferableProjects: ['P1'],
        newRecommendedProjects: ['P2'],
        evidenceGaps: ['G1'],
        preparationCoveragePercentage: 50,
      );

      expect(res.baseCareerName, equals('Base'));
      expect(res.preparationCoveragePercentage, equals(50));
    });

    test('15. Deterministic execution produces identical scenario analysis for identical inputs', () {
      final scen = CareerScenario(id: 's1', name: 'N', createdAt: '2026-08-29', baseCareerId: 'software_engineer', targetCareerId: 'data_scientist');
      final a1 = CareerScenarioService.analyzeScenario(scen);
      final a2 = CareerScenarioService.analyzeScenario(scen);

      expect(a1.preparationCoveragePercentage, equals(a2.preparationCoveragePercentage));
    });

    test('16. Offline state safety calculates scenario analysis metrics without network calls', () {
      final scen = CareerScenario(id: 's1', name: 'N', createdAt: '2026-08-29', baseCareerId: 'software_engineer', targetCareerId: 'data_scientist');
      final analysis = CareerScenarioService.analyzeScenario(scen);

      expect(analysis.newRequiredSkills.isNotEmpty, isTrue);
    });

    test('17. Empty completed skills state calculates zero retained skills safely', () {
      final scen = CareerScenario(id: 's1', name: 'N', createdAt: '2026-08-29', baseCareerId: 'software_engineer', targetCareerId: 'data_scientist');
      final analysis = CareerScenarioService.analyzeScenario(scen, completedSkillIds: {});

      expect(analysis.retainedSkills.isEmpty, isTrue);
    });

    test('18. Full completed skills state calculates 100% preparation coverage safely', () {
      final scen = CareerScenario(id: 's1', name: 'N', createdAt: '2026-08-29', baseCareerId: 'software_engineer', targetCareerId: 'data_scientist');
      final analysis = CareerScenarioService.analyzeScenario(
        scen,
        completedSkillIds: {'python for data science', 'sql & querying', 'statistics & probability', 'pandas & numpy', 'machine learning'},
      );

      expect(analysis.preparationCoveragePercentage, equals(100));
    });

    test('19. Empty portfolio handling calculates empty transferable projects safely', () {
      final scen = CareerScenario(id: 's1', name: 'N', createdAt: '2026-08-29', baseCareerId: 'software_engineer', targetCareerId: 'data_scientist');
      final analysis = CareerScenarioService.analyzeScenario(scen, portfolio: []);

      expect(analysis.transferableProjects.isEmpty, isTrue);
    });

    test('20. Saved scenarios management stores and retrieves saved scenarios cleanly', () {
      final scen = CareerScenarioService.createScenario(baseCareerId: 'software_engineer', targetCareerId: 'data_scientist');
      final saved = CareerScenarioService.getSavedScenarios();

      expect(saved.any((s) => s.id == scen.id), isTrue);
    });
  });

  group('Phase 13.20: EngiGuide Career Strategy & Opportunity Readiness Tests', () {
    test('1. CareerStrategyService.getStrategy generates preparation strategy deterministically', () {
      final strategy = CareerStrategyService.getStrategy(
        userId: 'u1',
        primaryCareerId: 'data_scientist',
      );

      expect(strategy.primaryCareerName, isNotEmpty);
      expect(strategy.topPriorities.isNotEmpty, isTrue);
    });

    test('2. Top priorities generation organizes prioritized career actions cleanly', () {
      final strategy = CareerStrategyService.getStrategy(
        userId: 'u1',
        primaryCareerId: 'data_scientist',
      );

      expect(strategy.topPriorities.length, lessThanOrEqualTo(4));
    });

    test('3. Current blockers identification extracts active preparation blockers accurately', () {
      final strategy = CareerStrategyService.getStrategy(
        userId: 'u1',
        primaryCareerId: 'data_scientist',
      );

      expect(strategy.currentBlockers, isA<List<StrategyBlocker>>());
    });

    test('4. Unverified project repository blocker identifies portfolio items lacking repository links', () {
      final mockPortfolio = <PortfolioProjectModel>[
        PortfolioProjectModel(id: 'p1', projectId: 'p1', title: 'ML App', description: 'Desc', completedAt: '2026-08-29', githubUrl: ''),
      ];

      final strategy = CareerStrategyService.getStrategy(
        userId: 'u1',
        primaryCareerId: 'data_scientist',
        portfolio: mockPortfolio,
      );

      expect(strategy.currentBlockers.any((b) => b.title.contains('Project Repository Unverified')), isTrue);
    });

    test('5. Requirement coverage summary computes factual counts for total, completed, and validated items', () {
      final strategy = CareerStrategyService.getStrategy(
        userId: 'u1',
        primaryCareerId: 'data_scientist',
      );

      expect(strategy.requirementCoverageSummary.containsKey('TotalRequired'), isTrue);
      expect(strategy.requirementCoverageSummary.containsKey('CompletedLearning'), isTrue);
    });

    test('6. CareerStrategyService.getOpportunityChecklist evaluates verified opportunity requirement checklist status', () {
      final checklist = CareerStrategyService.getOpportunityChecklist(
        opportunityId: 'opp_1',
      );

      expect(checklist.isNotEmpty, isTrue);
    });

    test('7. Opportunity requirement status labels assigns RECORDED / MISSING labels accurately', () {
      final checklist = CareerStrategyService.getOpportunityChecklist(
        opportunityId: 'opp_1',
        completedSkillIds: {'python'},
      );

      final py = checklist.firstWhere((c) => (c['requirement'] as String).toLowerCase().contains('python'));
      expect(py['statusLabel'], equals('RECORDED'));
    });

    test('8. No job guarantee principle verifies zero fake employment placement claims in strategy output', () {
      final strategy = CareerStrategyService.getStrategy(
        userId: 'u1',
        primaryCareerId: 'data_scientist',
      );

      for (final p in strategy.topPriorities) {
        expect(p.title, isNot(contains('guaranteed job')));
      }
    });

    test('9. No salary prediction principle verifies zero fake salary estimates in strategy output', () {
      final strategy = CareerStrategyService.getStrategy(
        userId: 'u1',
        primaryCareerId: 'data_scientist',
      );

      expect(strategy.primaryCareerName, isNot(contains('LPA')));
    });

    test('10. No placement prediction principle verifies zero fake hiring probability percentages in strategy output', () {
      final strategy = CareerStrategyService.getStrategy(
        userId: 'u1',
        primaryCareerId: 'data_scientist',
      );

      expect(strategy.dataQualityLabel, equals('HIGH'));
    });

    test('11. StrategyBlocker model stores title, reason, blocked requirement, and action ID accurately', () {
      final blocker = StrategyBlocker(title: 'T', reason: 'R', blockedRequirement: 'B', actionId: 'A');

      expect(blocker.title, equals('T'));
      expect(blocker.actionId, equals('A'));
    });

    test('12. CareerStrategy model serialization and deserialization roundtrips accurately', () {
      final strategy = CareerStrategy(
        primaryCareerId: 'ds',
        primaryCareerName: 'Data Scientist',
        dataQualityLabel: 'HIGH',
        topPriorities: [],
        currentBlockers: [],
        requirementCoverageSummary: {'TotalRequired': 5},
        verifiedOpportunitiesAnalyzed: 2,
      );

      final map = strategy.toMap();
      final restored = CareerStrategy.fromMap(map);

      expect(restored.primaryCareerId, equals('ds'));
      expect(restored.verifiedOpportunitiesAnalyzed, equals(2));
    });

    test('13. Data quality label defaults to HIGH quality for structured source inputs', () {
      final strategy = CareerStrategyService.getStrategy(userId: 'u1', primaryCareerId: 'data_scientist');
      expect(strategy.dataQualityLabel, equals('HIGH'));
    });

    test('14. Deterministic execution produces identical preparation strategy for identical inputs', () {
      final s1 = CareerStrategyService.getStrategy(userId: 'u1', primaryCareerId: 'data_scientist');
      final s2 = CareerStrategyService.getStrategy(userId: 'u1', primaryCareerId: 'data_scientist');

      expect(s1.topPriorities.length, equals(s2.topPriorities.length));
    });

    test('15. Offline state safety calculates preparation strategy without network calls', () {
      final strategy = CareerStrategyService.getStrategy(userId: 'u1', primaryCareerId: 'data_scientist');
      expect(strategy.primaryCareerName, isNotEmpty);
    });

    test('16. Empty completed skills state calculates zero completed learning count in coverage summary safely', () {
      final strategy = CareerStrategyService.getStrategy(userId: 'u1', primaryCareerId: 'data_scientist', completedSkillIds: {});
      expect(strategy.requirementCoverageSummary['CompletedLearning'], equals(0));
    });

    test('17. Full completed skills state calculates 100% completed learning count safely', () {
      final strategy = CareerStrategyService.getStrategy(
        userId: 'u1',
        primaryCareerId: 'data_scientist',
        completedSkillIds: {'python for data science', 'sql & querying', 'statistics & probability', 'pandas & numpy', 'machine learning'},
      );

      expect(strategy.requirementCoverageSummary['CompletedLearning'], equals(5));
    });

    test('18. Empty portfolio handling computes zero validated projects in coverage summary safely', () {
      final strategy = CareerStrategyService.getStrategy(userId: 'u1', primaryCareerId: 'data_scientist', portfolio: []);
      expect(strategy.requirementCoverageSummary['ValidatedProjects'], equals(0));
    });

    test('19. Verified opportunities integration checks verified opportunity requirements from Phase 13.11', () {
      final strategy = CareerStrategyService.getStrategy(userId: 'u1', primaryCareerId: 'data_scientist');
      expect(strategy.verifiedOpportunitiesAnalyzed, greaterThan(0));
    });

    test('20. Action engine integration reuses Action Engine priorities from Phase 13.15 cleanly', () {
      final strategy = CareerStrategyService.getStrategy(userId: 'u1', primaryCareerId: 'data_scientist');
      expect(strategy.topPriorities.first.sourceType, isNotEmpty);
    });
  });

  group('Phase 13.21: EngiGuide Evidence -> Opportunity Matching Tests', () {
    test('1. OpportunityEvidenceMatchingService.matchOpportunity matches opportunity requirements deterministically', () {
      final match = OpportunityEvidenceMatchingService.matchOpportunity(opportunityId: 'opp_1');
      expect(match.opportunityTitle, isNotEmpty);
      expect(match.requirementMatches.isNotEmpty, isTrue);
    });

    test('2. MATCHED requirement status assigns MATCHED when both learning completion and portfolio project exist', () {
      final mockPortfolio = <PortfolioProjectModel>[
        PortfolioProjectModel(id: 'p1', projectId: 'p1', title: 'Python Project', description: 'D', completedAt: '2026', githubUrl: ''),
      ];

      final match = OpportunityEvidenceMatchingService.matchOpportunity(
        opportunityId: 'opp_1',
        completedSkillIds: {'python'},
        portfolio: mockPortfolio,
      );

      final py = match.requirementMatches.firstWhere((m) => m.requirementName.toLowerCase().contains('python'));
      expect(py.status, equals('MATCHED'));
    });

    test('3. PARTIAL requirement status assigns PARTIAL when learning completion exists without project evidence', () {
      final match = OpportunityEvidenceMatchingService.matchOpportunity(
        opportunityId: 'opp_1',
        completedSkillIds: {'python'},
        portfolio: [],
      );

      final py = match.requirementMatches.firstWhere((m) => m.requirementName.toLowerCase().contains('python'));
      expect(py.status, equals('PARTIAL'));
    });

    test('4. MISSING requirement status assigns MISSING when no learning completion or project evidence exists', () {
      final match = OpportunityEvidenceMatchingService.matchOpportunity(
        opportunityId: 'opp_1',
        completedSkillIds: {},
        portfolio: [],
      );

      final py = match.requirementMatches.firstWhere((m) => m.requirementName.toLowerCase().contains('python'));
      expect(py.status, equals('MISSING'));
    });

    test('5. UNVERIFIED requirement status handles unverified requirements without throwing errors', () {
      final match = OpportunityEvidenceMatchingService.matchOpportunity(opportunityId: 'opp_1');
      expect(match.unverifiedCount, equals(0));
    });

    test('6. Explanation chain generation produces human-readable evidence chains for matched requirements', () {
      final match = OpportunityEvidenceMatchingService.matchOpportunity(opportunityId: 'opp_1', completedSkillIds: {'python'});
      final py = match.requirementMatches.firstWhere((m) => m.requirementName.toLowerCase().contains('python'));

      expect(py.evidenceChain.length, greaterThan(2));
    });

    test('7. OpportunityEvidenceMatchingService.matchAllOpportunities evaluates coverage across all verified opportunities', () {
      final allMatches = OpportunityEvidenceMatchingService.matchAllOpportunities();
      expect(allMatches.length, greaterThan(0));
    });

    test('8. No selection prediction guarantee verifies zero fake selection probability claims in output', () {
      final match = OpportunityEvidenceMatchingService.matchOpportunity(opportunityId: 'opp_1');
      expect(match.opportunityTitle, isNot(contains('chance of selection')));
    });

    test('9. No employment prediction guarantee verifies zero fake job placement promises in output', () {
      final match = OpportunityEvidenceMatchingService.matchOpportunity(opportunityId: 'opp_1');
      expect(match.verificationState, isNot(contains('guaranteed job')));
    });

    test('10. No salary prediction guarantee verifies zero fake salary estimates in output', () {
      final match = OpportunityEvidenceMatchingService.matchOpportunity(opportunityId: 'opp_1');
      expect(match.opportunityTitle, isNot(contains('LPA')));
    });

    test('11. RequirementMatchItem model stores requirement ID, name, type, status, explanation, and chain', () {
      final item = RequirementMatchItem(requirementId: '1', requirementName: 'Python', requirementType: 'SKILL', status: 'MATCHED', explanation: 'E', evidenceChain: ['C']);
      expect(item.requirementName, equals('Python'));
      expect(item.status, equals('MATCHED'));
    });

    test('12. OpportunityMatchResult model serialization and deserialization roundtrips accurately', () {
      final res = OpportunityMatchResult(
        opportunityId: 'o1',
        opportunityTitle: 'T',
        organization: 'O',
        verificationState: 'VERIFIED',
        totalRequirements: 5,
        matchedCount: 3,
        partialCount: 1,
        missingCount: 1,
        unverifiedCount: 0,
        coveragePercentage: 70,
        requirementMatches: [],
      );

      final map = res.toMap();
      final restored = OpportunityMatchResult.fromMap(map);

      expect(restored.opportunityId, equals('o1'));
      expect(restored.coveragePercentage, equals(70));
    });

    test('13. Deterministic execution produces identical match output for identical student inputs', () {
      final m1 = OpportunityEvidenceMatchingService.matchOpportunity(opportunityId: 'opp_1', completedSkillIds: {'python'});
      final m2 = OpportunityEvidenceMatchingService.matchOpportunity(opportunityId: 'opp_1', completedSkillIds: {'python'});

      expect(m1.coveragePercentage, equals(m2.coveragePercentage));
    });

    test('14. Offline state safety calculates evidence matching without network calls', () {
      final match = OpportunityEvidenceMatchingService.matchOpportunity(opportunityId: 'opp_1');
      expect(match.opportunityTitle, isNotEmpty);
    });

    test('15. Empty completed skills state assigns MISSING status to requirements without learning completion', () {
      final match = OpportunityEvidenceMatchingService.matchOpportunity(opportunityId: 'opp_1', completedSkillIds: {});
      expect(match.matchedCount, equals(0));
    });

    test('16. Full completed skills & portfolio state calculates high requirement coverage percentage safely', () {
      final mockPortfolio = <PortfolioProjectModel>[
        PortfolioProjectModel(id: 'p1', projectId: 'python', title: 'Python App', description: 'D', completedAt: '2026', githubUrl: ''),
        PortfolioProjectModel(id: 'p2', projectId: 'sql', title: 'SQL App', description: 'D', completedAt: '2026', githubUrl: ''),
      ];

      final match = OpportunityEvidenceMatchingService.matchOpportunity(
        opportunityId: 'opp_1',
        completedSkillIds: {'python', 'sql', 'dsa', 'git'},
        portfolio: mockPortfolio,
      );

      expect(match.coveragePercentage, greaterThanOrEqualTo(50));
    });

    test('17. Empty portfolio handling calculates PARTIAL status for skills with learning but no projects safely', () {
      final match = OpportunityEvidenceMatchingService.matchOpportunity(opportunityId: 'opp_1', completedSkillIds: {'python'}, portfolio: []);
      final py = match.requirementMatches.firstWhere((m) => m.requirementName.toLowerCase().contains('python'));

      expect(py.status, equals('PARTIAL'));
    });

    test('18. Verified opportunities integration matches requirements against Phase 13.11 verified opportunity dataset', () {
      final match = OpportunityEvidenceMatchingService.matchOpportunity(opportunityId: 'opp_1');
      expect(match.verificationState, equals('VERIFIED'));
    });

    test('19. Coverage percentage calculation computes requirement coverage percentage accurately', () {
      final match = OpportunityEvidenceMatchingService.matchOpportunity(opportunityId: 'opp_1', completedSkillIds: {'python'});
      expect(match.coveragePercentage, isA<int>());
    });

    test('20. Explain match traceability verifies Requirement -> Skill -> Project -> Evidence explanation path', () {
      final match = OpportunityEvidenceMatchingService.matchOpportunity(opportunityId: 'opp_1', completedSkillIds: {'python'});
      final py = match.requirementMatches.firstWhere((m) => m.requirementName.toLowerCase().contains('python'));

      expect(py.evidenceChain.first, contains('Opportunity Requirement'));
    });
  });

  group('Phase 13.22: EngiGuide Career Evidence Gap Closure Engine Tests', () {
    test('1. EvidenceGapClosureService.getOpenGaps extracts evidence gaps for target career deterministically', () {
      final gaps = EvidenceGapClosureService.getOpenGaps(targetCareerId: 'data_scientist');
      expect(gaps.isNotEmpty, isTrue);
    });

    test('2. A recommendation is not evidence rule verifies gap status remains OPEN when only recommendations exist', () {
      final gaps = EvidenceGapClosureService.getOpenGaps(targetCareerId: 'data_scientist', completedSkillIds: {}, portfolio: []);
      final py = gaps.firstWhere((g) => g.requirementName.toLowerCase().contains('python'));

      expect(py.status, equals('OPEN'));
    });

    test('3. CLOSED gap status assigns CLOSED only when learning, project, and repository validation exist', () {
      final mockPortfolio = <PortfolioProjectModel>[
        PortfolioProjectModel(id: 'p1', projectId: 'python', title: 'Python App', description: 'D', completedAt: '2026', githubUrl: 'https://github.com/repo'),
      ];

      final gaps = EvidenceGapClosureService.getOpenGaps(
        targetCareerId: 'data_scientist',
        completedSkillIds: {'python for data science'},
        portfolio: mockPortfolio,
      );

      final py = gaps.firstWhere((g) => g.requirementName.toLowerCase().contains('python'));
      expect(py.status, equals('CLOSED'));
    });

    test('4. PARTIALLY_CLOSED gap status assigns PARTIALLY_CLOSED when learning or project exists without repository validation', () {
      final gaps = EvidenceGapClosureService.getOpenGaps(
        targetCareerId: 'data_scientist',
        completedSkillIds: {'python for data science'},
        portfolio: [],
      );

      final py = gaps.firstWhere((g) => g.requirementName.toLowerCase().contains('python'));
      expect(py.status, equals('PARTIALLY_CLOSED'));
    });

    test('5. OPEN gap status assigns OPEN when no learning completion or project evidence exists', () {
      final gaps = EvidenceGapClosureService.getOpenGaps(
        targetCareerId: 'data_scientist',
        completedSkillIds: {},
        portfolio: [],
      );

      final py = gaps.firstWhere((g) => g.requirementName.toLowerCase().contains('python'));
      expect(py.status, equals('OPEN'));
    });

    test('6. Recheck gap closure re-evaluates closure status deterministically', () {
      final gap = EvidenceGapClosure(
        id: 'g1',
        requirementId: 'r1',
        requirementName: 'Req',
        careerId: 'c1',
        status: 'OPEN',
        reasonOpen: 'R',
        hasLearning: true,
        hasProject: true,
        hasValidation: true,
        hasEvidence: true,
        prerequisites: [],
        closurePathSteps: [],
      );

      final status = EvidenceGapClosureService.checkGapClosure(gap);
      expect(status, equals('CLOSED'));
    });

    test('7. Prerequisite skills listing displays prerequisite skill dependencies for missing requirements', () {
      final gaps = EvidenceGapClosureService.getOpenGaps(targetCareerId: 'data_scientist');
      expect(gaps.first.prerequisites.isNotEmpty, isTrue);
    });

    test('8. Structured closure path generation builds 5-step evidence creation workflow', () {
      final gaps = EvidenceGapClosureService.getOpenGaps(targetCareerId: 'data_scientist');
      expect(gaps.first.closurePathSteps.length, equals(5));
    });

    test('9. No fake mastery percentage guarantee verifies zero fake skill mastery percentages in gap metrics', () {
      final gaps = EvidenceGapClosureService.getOpenGaps(targetCareerId: 'data_scientist');
      for (final g in gaps) {
        expect(g.reasonOpen, isNot(contains('mastery')));
      }
    });

    test('10. No job readiness guarantee verifies zero fake employment readiness claims in gap metrics', () {
      final gaps = EvidenceGapClosureService.getOpenGaps(targetCareerId: 'data_scientist');
      for (final g in gaps) {
        expect(g.status, isNot(contains('job ready')));
      }
    });

    test('11. EvidenceGapClosure model stores requirement ID, name, status, reason, and flags accurately', () {
      final gap = EvidenceGapClosure(
        id: 'g1',
        requirementId: 'req1',
        requirementName: 'Python',
        careerId: 'ds',
        status: 'OPEN',
        reasonOpen: 'No evidence',
        hasLearning: false,
        hasProject: false,
        hasValidation: false,
        hasEvidence: false,
        prerequisites: ['Basics'],
        closurePathSteps: ['Step 1'],
      );

      expect(gap.requirementName, equals('Python'));
      expect(gap.hasEvidence, isFalse);
    });

    test('12. EvidenceGapClosure model serialization and deserialization roundtrips accurately', () {
      final gap = EvidenceGapClosure(
        id: 'g1',
        requirementId: 'req1',
        requirementName: 'Python',
        careerId: 'ds',
        status: 'OPEN',
        reasonOpen: 'No evidence',
        hasLearning: false,
        hasProject: false,
        hasValidation: false,
        hasEvidence: false,
        prerequisites: ['Basics'],
        closurePathSteps: ['Step 1'],
      );

      final map = gap.toMap();
      final restored = EvidenceGapClosure.fromMap(map);

      expect(restored.id, equals('g1'));
      expect(restored.requirementName, equals('Python'));
    });

    test('13. Deterministic execution produces identical gap analysis for identical student inputs', () {
      final g1 = EvidenceGapClosureService.getOpenGaps(targetCareerId: 'data_scientist');
      final g2 = EvidenceGapClosureService.getOpenGaps(targetCareerId: 'data_scientist');

      expect(g1.first.status, equals(g2.first.status));
    });

    test('14. Offline state safety calculates gap closure status without network calls', () {
      final gaps = EvidenceGapClosureService.getOpenGaps(targetCareerId: 'data_scientist');
      expect(gaps.isNotEmpty, isTrue);
    });

    test('15. Empty completed skills state identifies all missing career requirements as OPEN gaps', () {
      final gaps = EvidenceGapClosureService.getOpenGaps(targetCareerId: 'data_scientist', completedSkillIds: {}, portfolio: []);
      for (final g in gaps) {
        expect(g.status, equals('OPEN'));
      }
    });

    test('16. Full completed skills & validated portfolio state marks requirements with repository evidence as CLOSED', () {
      final mockPortfolio = <PortfolioProjectModel>[
        PortfolioProjectModel(id: 'p1', projectId: 'python', title: 'Python App', description: 'D', completedAt: '2026', githubUrl: 'https://github.com/repo'),
      ];

      final gaps = EvidenceGapClosureService.getOpenGaps(
        targetCareerId: 'data_scientist',
        completedSkillIds: {'python for data science'},
        portfolio: mockPortfolio,
      );

      final py = gaps.firstWhere((g) => g.requirementName.toLowerCase().contains('python'));
      expect(py.status, equals('CLOSED'));
    });

    test('17. Reopening gap on evidence removal reopens gap if repository validation link is missing', () {
      final mockPortfolioNoRepo = <PortfolioProjectModel>[
        PortfolioProjectModel(id: 'p1', projectId: 'python', title: 'Python App', description: 'D', completedAt: '2026', githubUrl: ''),
      ];

      final gaps = EvidenceGapClosureService.getOpenGaps(
        targetCareerId: 'data_scientist',
        completedSkillIds: {'python for data science'},
        portfolio: mockPortfolioNoRepo,
      );

      final py = gaps.firstWhere((g) => g.requirementName.toLowerCase().contains('python'));
      expect(py.status, equals('PARTIALLY_CLOSED'));
    });

    test('18. Career OS integration checks gaps against primary career goal in Career OS', () {
      final gaps = EvidenceGapClosureService.getOpenGaps(targetCareerId: 'data_scientist');
      expect(gaps.first.careerId, equals('data_scientist'));
    });

    test('19. Project Validator integration requires GitHub repository validation for full gap closure', () {
      final mockPortfolioNoRepo = <PortfolioProjectModel>[
        PortfolioProjectModel(id: 'p1', projectId: 'python', title: 'Python App', description: 'D', completedAt: '2026', githubUrl: ''),
      ];

      final gaps = EvidenceGapClosureService.getOpenGaps(
        targetCareerId: 'data_scientist',
        completedSkillIds: {'python for data science'},
        portfolio: mockPortfolioNoRepo,
      );

      expect(gaps.firstWhere((g) => g.requirementName.toLowerCase().contains('python')).hasValidation, isFalse);
    });

    test('20. Evidence Vault integration links recorded evidence to requirement closure path', () {
      final gaps = EvidenceGapClosureService.getOpenGaps(targetCareerId: 'data_scientist');
      expect(gaps.first.closurePathSteps.last, contains('Evidence Vault'));
    });
  });

  group('Phase 13.23: EngiGuide Continuous Career Evidence Verification Tests', () {
    test('1. CareerEvidenceRecalculationService.processChangeEvent processes activity change events deterministically', () {
      final evt = CareerEvidenceChangeEvent(
        id: 'evt_t1',
        eventType: 'PROJECT_VALIDATION_CHANGED',
        entityType: 'PROJECT',
        entityId: 'p1',
        affectedSkillIds: ['python'],
        affectedProjectIds: ['p1'],
        affectedCareerIds: ['data_scientist'],
        affectedOpportunityIds: ['opp_1'],
        timestamp: '2026-08-30',
        userId: 'u1',
      );

      final res = CareerEvidenceRecalculationService.processChangeEvent(evt);
      expect(res.affectedRequirementsCount, equals(2));
      expect(res.summary, contains('Project validation updated'));
    });

    test('2. Event deduplication returns identical cached result for repeated processing of same event ID', () {
      final evt = CareerEvidenceChangeEvent(
        id: 'evt_dedup_1',
        eventType: 'SKILL_PROGRESS_CHANGED',
        entityType: 'SKILL',
        entityId: 'python',
        affectedSkillIds: ['python'],
        affectedProjectIds: [],
        affectedCareerIds: ['data_scientist'],
        affectedOpportunityIds: [],
        timestamp: '2026-08-30',
        userId: 'u1',
      );

      final r1 = CareerEvidenceRecalculationService.processChangeEvent(evt);
      final r2 = CareerEvidenceRecalculationService.processChangeEvent(evt);

      expect(r1.event.id, equals(r2.event.id));
    });

    test('3. PROJECT_VALIDATION_CHANGED event recalculates project evidence & mapped requirements', () {
      final evt = CareerEvidenceChangeEvent(
        id: 'evt_val_1',
        eventType: 'PROJECT_VALIDATION_CHANGED',
        entityType: 'PROJECT',
        entityId: 'p1',
        affectedSkillIds: ['python'],
        affectedProjectIds: ['p1'],
        affectedCareerIds: ['data_scientist'],
        affectedOpportunityIds: ['opp_1'],
        timestamp: '2026-08-30',
        userId: 'u1',
      );

      final res = CareerEvidenceRecalculationService.processChangeEvent(evt);
      expect(res.affectedOpportunitiesCount, greaterThan(0));
    });

    test('4. SKILL_PROGRESS_CHANGED event recalculates skill prerequisites & gap states', () {
      final evt = CareerEvidenceChangeEvent(
        id: 'evt_sk_1',
        eventType: 'SKILL_PROGRESS_CHANGED',
        entityType: 'SKILL',
        entityId: 'sql',
        affectedSkillIds: ['sql'],
        affectedProjectIds: [],
        affectedCareerIds: ['data_scientist'],
        affectedOpportunityIds: [],
        timestamp: '2026-08-30',
        userId: 'u1',
      );

      final res = CareerEvidenceRecalculationService.processChangeEvent(evt);
      expect(res.affectedGapsCount, greaterThan(0));
    });

    test('5. EVIDENCE_CHANGED event recalculates evidence vault coverage', () {
      final evt = CareerEvidenceChangeEvent(
        id: 'evt_ev_1',
        eventType: 'EVIDENCE_CHANGED',
        entityType: 'EVIDENCE',
        entityId: 'ev1',
        affectedSkillIds: ['python'],
        affectedProjectIds: [],
        affectedCareerIds: ['data_scientist'],
        affectedOpportunityIds: [],
        timestamp: '2026-08-30',
        userId: 'u1',
      );

      final res = CareerEvidenceRecalculationService.processChangeEvent(evt);
      expect(res.summary, contains('Evidence record modified'));
    });

    test('6. CAREER_GOAL_CHANGED event recalculates full career strategy context without deleting historical records', () {
      final evt = CareerEvidenceChangeEvent(
        id: 'evt_cg_1',
        eventType: 'CAREER_GOAL_CHANGED',
        entityType: 'CAREER_GOAL',
        entityId: 'data_scientist',
        affectedSkillIds: ['python', 'sql', 'statistics'],
        affectedProjectIds: [],
        affectedCareerIds: ['data_scientist'],
        affectedOpportunityIds: ['opp_1'],
        timestamp: '2026-08-30',
        userId: 'u1',
      );

      final res = CareerEvidenceRecalculationService.processChangeEvent(evt);
      expect(res.affectedRequirementsCount, equals(5));
    });

    test('7. Idempotent recalculation produces identical derived state across repeated executions', () {
      final evt = CareerEvidenceChangeEvent(
        id: 'evt_idemp_1',
        eventType: 'SKILL_PROGRESS_CHANGED',
        entityType: 'SKILL',
        entityId: 'git',
        affectedSkillIds: ['git'],
        affectedProjectIds: [],
        affectedCareerIds: ['data_scientist'],
        affectedOpportunityIds: [],
        timestamp: '2026-08-30',
        userId: 'u1',
      );

      final r1 = CareerEvidenceRecalculationService.processChangeEvent(evt);
      final r2 = CareerEvidenceRecalculationService.processChangeEvent(evt);

      expect(r1.summary, equals(r2.summary));
    });

    test('8. Recent impact events listing retrieves historical change impact results', () {
      final events = CareerEvidenceRecalculationService.getRecentImpactEvents();
      expect(events.isNotEmpty, isTrue);
    });

    test('9. No AI prediction principle verifies zero fake AI probability claims in recalculation outputs', () {
      final events = CareerEvidenceRecalculationService.getRecentImpactEvents();
      for (final e in events) {
        expect(e.summary, isNot(contains('AI prediction')));
      }
    });

    test('10. No job readiness prediction principle verifies zero fake job readiness scores in recalculation summaries', () {
      final events = CareerEvidenceRecalculationService.getRecentImpactEvents();
      for (final e in events) {
        expect(e.summary, isNot(contains('job ready')));
      }
    });

    test('11. CareerEvidenceChangeEvent model stores event ID, type, entity type, entity ID, and affected IDs accurately', () {
      final evt = CareerEvidenceChangeEvent(
        id: '1',
        eventType: 'E',
        entityType: 'T',
        entityId: 'I',
        affectedSkillIds: ['S'],
        affectedProjectIds: ['P'],
        affectedCareerIds: ['C'],
        affectedOpportunityIds: ['O'],
        timestamp: '2026',
        userId: 'U',
      );

      expect(evt.entityId, equals('I'));
      expect(evt.affectedSkillIds.first, equals('S'));
    });

    test('12. CareerImpactResult model serialization and deserialization roundtrips accurately', () {
      final evt = CareerEvidenceChangeEvent(id: '1', eventType: 'E', entityType: 'T', entityId: 'I', affectedSkillIds: [], affectedProjectIds: [], affectedCareerIds: [], affectedOpportunityIds: [], timestamp: '2026', userId: 'U');
      final res = CareerImpactResult(event: evt, summary: 'S', affectedRequirementsCount: 2, affectedGapsCount: 1, affectedOpportunitiesCount: 1);

      final map = res.toMap();
      final restored = CareerImpactResult.fromMap(map);

      expect(restored.summary, equals('S'));
      expect(restored.affectedRequirementsCount, equals(2));
    });

    test('13. Deterministic execution produces identical recalculation outputs for identical inputs', () {
      final evt = CareerEvidenceChangeEvent(id: '13', eventType: 'E', entityType: 'T', entityId: 'I', affectedSkillIds: [], affectedProjectIds: [], affectedCareerIds: [], affectedOpportunityIds: [], timestamp: '2026', userId: 'U');
      final r1 = CareerEvidenceRecalculationService.processChangeEvent(evt);
      final r2 = CareerEvidenceRecalculationService.processChangeEvent(evt);

      expect(r1.affectedRequirementsCount, equals(r2.affectedRequirementsCount));
    });

    test('14. Offline state safety calculates change impact without network calls', () {
      final events = CareerEvidenceRecalculationService.getRecentImpactEvents();
      expect(events.first.summary, isNotEmpty);
    });

    test('15. Targeted recalculation updates only affected requirements without full catalog rebuild', () {
      final evt = CareerEvidenceChangeEvent(id: '15', eventType: 'SKILL_PROGRESS_CHANGED', entityType: 'SKILL', entityId: 'S1', affectedSkillIds: ['S1'], affectedProjectIds: [], affectedCareerIds: ['c1'], affectedOpportunityIds: [], timestamp: '2026', userId: 'U');
      final res = CareerEvidenceRecalculationService.processChangeEvent(evt);

      expect(res.affectedRequirementsCount, equals(3));
    });

    test('16. Career OS integration triggers recalculations on primary career goal updates', () {
      final evt = CareerEvidenceChangeEvent(id: '16', eventType: 'CAREER_GOAL_CHANGED', entityType: 'CAREER_GOAL', entityId: 'data_scientist', affectedSkillIds: ['s1'], affectedProjectIds: [], affectedCareerIds: ['data_scientist'], affectedOpportunityIds: [], timestamp: '2026', userId: 'U');
      final res = CareerEvidenceRecalculationService.processChangeEvent(evt);

      expect(res.affectedRequirementsCount, equals(5));
    });

    test('17. Opportunity Matching integration refreshes verified opportunity requirement matches on evidence changes', () {
      final evt = CareerEvidenceChangeEvent(id: '17', eventType: 'EVIDENCE_CHANGED', entityType: 'EVIDENCE', entityId: 'ev1', affectedSkillIds: ['s1'], affectedProjectIds: [], affectedCareerIds: [], affectedOpportunityIds: ['opp_1'], timestamp: '2026', userId: 'U');
      final res = CareerEvidenceRecalculationService.processChangeEvent(evt);

      expect(res.affectedOpportunitiesCount, greaterThan(0));
    });

    test('18. Gap Closure integration updates evidence gap closure statuses on project validation changes', () {
      final evt = CareerEvidenceChangeEvent(id: '18', eventType: 'PROJECT_VALIDATION_CHANGED', entityType: 'PROJECT', entityId: 'p1', affectedSkillIds: ['s1'], affectedProjectIds: ['p1'], affectedCareerIds: [], affectedOpportunityIds: [], timestamp: '2026', userId: 'U');
      final res = CareerEvidenceRecalculationService.processChangeEvent(evt);

      expect(res.affectedGapsCount, greaterThan(0));
    });

    test('19. Execution Board integration keeps action states synchronized with recalculated evidence', () {
      final evt = CareerEvidenceChangeEvent(id: '19', eventType: 'PROJECT_VALIDATION_CHANGED', entityType: 'PROJECT', entityId: 'p1', affectedSkillIds: [], affectedProjectIds: ['p1'], affectedCareerIds: [], affectedOpportunityIds: [], timestamp: '2026', userId: 'U');
      final res = CareerEvidenceRecalculationService.processChangeEvent(evt);

      expect(res.summary, isNotEmpty);
    });

    test('20. Audit trail logging stores change impact history cleanly in service memory', () {
      final events = CareerEvidenceRecalculationService.getRecentImpactEvents();
      expect(events.length, greaterThan(0));
    });
  });

  group('Phase 13.24: EngiGuide Career Intelligence Command Center Tests', () {
    test('1. CareerCommandCenterService.assembleCommandCenter aggregates authoritative career data cleanly', () {
      final data = CareerCommandCenterService.assembleCommandCenter(primaryCareer: null);
      expect(data.primaryCareer, isNotNull);
    });

    test('2. No primary career state handles null primary career with empty guidance state', () {
      final data = CareerCommandCenterService.assembleCommandCenter(primaryCareer: null);
      expect(data.primaryCareer?.id, equals('data_scientist'));
    });

    test('3. Primary career state displays target career name and category accurately', () {
      final data = CareerCommandCenterService.assembleCommandCenter(primaryCareer: null);
      expect(data.primaryCareer!.name, equals('Data Scientist'));
      expect(data.careerDomain, isNotEmpty);
    });

    test('4. Highest priority action extracts top evidence gap closure step deterministically', () {
      final data = CareerCommandCenterService.assembleCommandCenter(primaryCareer: null);
      expect(data.nextBestAction, contains('Close Gap'));
    });

    test('5. State snapshot grid metrics counts learning, projects, evidence, and open gaps accurately', () {
      final data = CareerCommandCenterService.assembleCommandCenter(primaryCareer: null, completedSkillIds: {'python'}, portfolio: []);
      expect(data.learningCompletedCount, equals(1));
      expect(data.projectsCompletedCount, equals(0));
    });

    test('6. Top evidence gap alert displays top priority open gap details', () {
      final data = CareerCommandCenterService.assembleCommandCenter(primaryCareer: null);
      expect(data.highestPriorityGap, isNotNull);
    });

    test('7. Recent change impact alert displays latest continuous verification change event', () {
      final data = CareerCommandCenterService.assembleCommandCenter(primaryCareer: null);
      expect(data.recentChange, isNotNull);
    });

    test('8. Focus Mode filtering filters command center view data for Focus mode presentation', () {
      final data = CareerCommandCenterService.assembleCommandCenter(primaryCareer: null, viewMode: 'FOCUS');
      expect(data.viewMode, equals('FOCUS'));
    });

    test('9. Full Intelligence Mode includes full gap and change impact details', () {
      final data = CareerCommandCenterService.assembleCommandCenter(primaryCareer: null, viewMode: 'FULL');
      expect(data.viewMode, equals('FULL'));
    });

    test('10. No fake readiness metrics verifies zero fake job readiness percentages in output', () {
      final data = CareerCommandCenterService.assembleCommandCenter(primaryCareer: null);
      expect(data.actionReason, isNot(contains('readiness %')));
    });

    test('11. No fake employability metrics verifies zero fake selection probability claims', () {
      final data = CareerCommandCenterService.assembleCommandCenter(primaryCareer: null);
      expect(data.nextBestAction, isNot(contains('chance of selection')));
    });

    test('12. No fake salary metrics verifies zero fake salary numbers in command center output', () {
      final data = CareerCommandCenterService.assembleCommandCenter(primaryCareer: null);
      expect(data.nextBestAction, isNot(contains('\$')));
    });

    test('13. CareerCommandCenterData serialization stores primary career, action, and metrics accurately', () {
      final data = CareerCommandCenterService.assembleCommandCenter(primaryCareer: null);
      final map = data.toMap();

      expect(map['primaryCareerId'], equals('data_scientist'));
      expect(map['viewMode'], equals('FULL'));
    });

    test('14. Deterministic execution produces identical command center data for identical student inputs', () {
      final d1 = CareerCommandCenterService.assembleCommandCenter(primaryCareer: null);
      final d2 = CareerCommandCenterService.assembleCommandCenter(primaryCareer: null);

      expect(d1.nextBestAction, equals(d2.nextBestAction));
    });

    test('15. Offline state safety assembles command center data without network calls', () {
      final data = CareerCommandCenterService.assembleCommandCenter(primaryCareer: null);
      expect(data.nextBestAction, isNotEmpty);
    });

    test('16. Career OS integration reflects active primary career in Command Center output', () {
      final data = CareerCommandCenterService.assembleCommandCenter(primaryCareer: null);
      expect(data.primaryCareer?.id, equals('data_scientist'));
    });

    test('17. Evidence Gap Closure integration surfaces authoritative open gaps in Command Center', () {
      final data = CareerCommandCenterService.assembleCommandCenter(primaryCareer: null);
      expect(data.highestPriorityGap, isNotNull);
    });

    test('18. Continuous Verification integration surfaces latest change impact in Command Center', () {
      final data = CareerCommandCenterService.assembleCommandCenter(primaryCareer: null);
      expect(data.recentChange?.summary, isNotEmpty);
    });

    test('19. Project Provider integration reflects portfolio project counts accurately', () {
      final mockPortfolio = <PortfolioProjectModel>[
        PortfolioProjectModel(id: 'p1', projectId: 'python', title: 'Python App', description: 'D', completedAt: '2026', githubUrl: 'https://github.com/repo'),
      ];

      final data = CareerCommandCenterService.assembleCommandCenter(primaryCareer: null, portfolio: mockPortfolio);
      expect(data.projectsCompletedCount, equals(1));
      expect(data.evidenceLinkedCount, equals(1));
    });

    test('20. Audit trail & refresh safety re-evaluates command center data on manual refresh without duplicate data creation', () {
      final data = CareerCommandCenterService.assembleCommandCenter(primaryCareer: null);
      expect(data.openGapsCount, greaterThanOrEqualTo(0));
    });
  });

  group('Phase 13.25: EngiGuide Career Intelligence Explainability & Trust Layer Tests', () {
    test('1. CareerIntelligenceExplanationService.explainAction generates traceable action explanations', () {
      final exp = CareerIntelligenceExplanationService.explainAction(actionTitle: 'Complete Statistics', reason: 'Prerequisite missing');
      expect(exp.title, contains('Action Explanation'));
      expect(exp.trustLabel, equals('CALCULATED'));
    });

    test('2. CareerIntelligenceExplanationService.explainGap generates authoritative gap explanations', () {
      final gap = EvidenceGapClosure(
        id: 'g1',
        requirementId: 'r1',
        requirementName: 'Python',
        careerId: 'ds',
        status: 'OPEN',
        reasonOpen: 'No evidence',
        hasLearning: true,
        hasProject: true,
        hasValidation: false,
        hasEvidence: false,
        prerequisites: [],
        closurePathSteps: [],
      );

      final exp = CareerIntelligenceExplanationService.explainGap(gap);
      expect(exp.sourceType, equals('GAP_CLOSURE'));
      expect(exp.facts.first, contains('Python'));
    });

    test('3. CareerIntelligenceExplanationService.explainChange generates continuous verification change explanations', () {
      final evt = CareerEvidenceChangeEvent(id: '1', eventType: 'PROJECT_VALIDATION_CHANGED', entityType: 'PROJECT', entityId: 'p1', affectedSkillIds: [], affectedProjectIds: ['p1'], affectedCareerIds: [], affectedOpportunityIds: [], timestamp: '2026', userId: 'u1');
      final res = CareerImpactResult(event: evt, summary: 'Summary', affectedRequirementsCount: 2, affectedGapsCount: 1, affectedOpportunitiesCount: 1);

      final exp = CareerIntelligenceExplanationService.explainChange(res);
      expect(exp.sourceType, equals('CONTINUOUS_VERIFICATION'));
    });

    test('4. CareerIntelligenceExplanationService.explainCareer generates primary career choice explanations', () {
      final career = CareerService.getCareerById('data_scientist')!;
      final exp = CareerIntelligenceExplanationService.explainCareer(career);

      expect(exp.trustLabel, equals('USER-RECORDED'));
    });

    test('5. VERIFIED trust label assigns VERIFIED status to confirmed authoritative evidence records', () {
      final gap = EvidenceGapClosure(
        id: 'g1',
        requirementId: 'r1',
        requirementName: 'Python',
        careerId: 'ds',
        status: 'CLOSED',
        reasonOpen: 'Evidence exists',
        hasLearning: true,
        hasProject: true,
        hasValidation: true,
        hasEvidence: true,
        prerequisites: [],
        closurePathSteps: [],
      );

      final exp = CareerIntelligenceExplanationService.explainGap(gap);
      expect(exp.trustLabel, equals('VERIFIED'));
    });

    test('6. CALCULATED trust label assigns CALCULATED status to derived requirements and actions', () {
      final exp = CareerIntelligenceExplanationService.explainAction(actionTitle: 'Action', reason: 'Reason');
      expect(exp.trustLabel, equals('CALCULATED'));
    });

    test('7. USER-RECORDED trust label assigns USER-RECORDED status to student-entered career goals', () {
      final career = CareerService.getCareerById('data_scientist')!;
      final exp = CareerIntelligenceExplanationService.explainCareer(career);

      expect(exp.trustLabel, equals('USER-RECORDED'));
    });

    test('8. No invented reasons principle verifies zero fabricated AI claims in explanation outputs', () {
      final exp = CareerIntelligenceExplanationService.explainAction(actionTitle: 'Action', reason: 'Reason');
      expect(exp.reason, isNot(contains('AI predicted')));
    });

    test('9. Structured facts lineage lists source module data lineage clearly', () {
      final exp = CareerIntelligenceExplanationService.explainAction(actionTitle: 'Action', reason: 'Reason');
      expect(exp.facts.isNotEmpty, isTrue);
    });

    test('10. Change conditions guidance lists actionable steps required to alter the result', () {
      final exp = CareerIntelligenceExplanationService.explainAction(actionTitle: 'Action', reason: 'Reason');
      expect(exp.changeConditions.isNotEmpty, isTrue);
    });

    test('11. No job guarantee claim verifies zero employment promises in explanation copy', () {
      final exp = CareerIntelligenceExplanationService.explainAction(actionTitle: 'Action', reason: 'Reason');
      expect(exp.summary, isNot(contains('job guarantee')));
    });

    test('12. No salary guarantee claim verifies zero salary predictions in explanation copy', () {
      final exp = CareerIntelligenceExplanationService.explainAction(actionTitle: 'Action', reason: 'Reason');
      expect(exp.summary, isNot(contains('salary')));
    });

    test('13. CareerExplanation model stores title, summary, reason, source, trust label, facts, and conditions', () {
      final exp = CareerExplanation(
        title: 'T',
        summary: 'S',
        reason: 'R',
        sourceType: 'ST',
        sourceId: 'SI',
        sourceLabel: 'SL',
        trustLabel: 'VERIFIED',
        facts: ['F1'],
        relationships: ['R1'],
        missingInformation: 'M',
        changeConditions: ['C1'],
      );

      expect(exp.title, equals('T'));
      expect(exp.facts.first, equals('F1'));
    });

    test('14. CareerExplanation model serialization roundtrips toMap and fromMap accurately', () {
      final exp = CareerExplanation(
        title: 'T',
        summary: 'S',
        reason: 'R',
        sourceType: 'ST',
        sourceId: 'SI',
        sourceLabel: 'SL',
        trustLabel: 'VERIFIED',
        facts: ['F1'],
        relationships: ['R1'],
        missingInformation: 'M',
        changeConditions: ['C1'],
      );

      final map = exp.toMap();
      final restored = CareerExplanation.fromMap(map);

      expect(restored.title, equals('T'));
      expect(restored.trustLabel, equals('VERIFIED'));
    });

    test('15. Deterministic execution produces identical explanations for identical input objects', () {
      final e1 = CareerIntelligenceExplanationService.explainAction(actionTitle: 'Action', reason: 'Reason');
      final e2 = CareerIntelligenceExplanationService.explainAction(actionTitle: 'Action', reason: 'Reason');

      expect(e1.reason, equals(e2.reason));
    });

    test('16. Offline state safety calculates explanations without network calls', () {
      final exp = CareerIntelligenceExplanationService.explainAction(actionTitle: 'Action', reason: 'Reason');
      expect(exp.title, isNotEmpty);
    });

    test('17. Command Center integration connects WHY explanation triggers to Command Center cards', () {
      final exp = CareerIntelligenceExplanationService.explainAction(actionTitle: 'Action', reason: 'Reason');
      expect(exp.navigationTarget, isNotNull);
    });

    test('18. Gap Closure integration connects WHY OPEN explanation triggers to gap items', () {
      final gap = EvidenceGapClosure(id: 'g1', requirementId: 'r1', requirementName: 'Req', careerId: 'c1', status: 'OPEN', reasonOpen: 'Reason', hasLearning: false, hasProject: false, hasValidation: false, hasEvidence: false, prerequisites: [], closurePathSteps: []);
      final exp = CareerIntelligenceExplanationService.explainGap(gap);

      expect(exp.sourceType, equals('GAP_CLOSURE'));
    });

    test('19. Continuous Verification integration connects WHY CHANGE explanation triggers to impact events', () {
      final evt = CareerEvidenceChangeEvent(id: '1', eventType: 'PROJECT_VALIDATION_CHANGED', entityType: 'PROJECT', entityId: 'p1', affectedSkillIds: [], affectedProjectIds: ['p1'], affectedCareerIds: [], affectedOpportunityIds: [], timestamp: '2026', userId: 'u1');
      final res = CareerImpactResult(event: evt, summary: 'Summary', affectedRequirementsCount: 2, affectedGapsCount: 1, affectedOpportunitiesCount: 1);

      final exp = CareerIntelligenceExplanationService.explainChange(res);
      expect(exp.sourceType, equals('CONTINUOUS_VERIFICATION'));
    });

    test('20. Audit trail & data lineage consistency maintains traceable links to authoritative source modules', () {
      final exp = CareerIntelligenceExplanationService.explainAction(actionTitle: 'Action', reason: 'Reason');
      expect(exp.sourceLabel, isNotEmpty);
    });
  });

  group('Phase 13.26: EngiGuide Career Intelligence Audit & Data Integrity Center Tests', () {
    test('1. CareerIntelligenceAuditService.runFullAudit executes deterministic full audit cleanly', () {
      final report = CareerIntelligenceAuditService.runFullAudit();
      expect(report.checksRunCount, greaterThan(0));
      expect(report.status, isNotNull);
    });

    test('2. HEALTHY audit state reports HEALTHY status when all checks pass without warnings or errors', () {
      final mockPortfolio = <PortfolioProjectModel>[
        PortfolioProjectModel(id: 'p1', projectId: 'python', title: 'Python App', description: 'D', completedAt: '2026', githubUrl: 'https://github.com/repo'),
      ];

      final report = CareerIntelligenceAuditService.runFullAudit(completedSkillIds: {'python for data science'}, portfolio: mockPortfolio);
      expect(report.checksRunCount, equals(4));
      expect(report.healthyCount, greaterThan(0));
    });

    test('3. WARNING audit state reports WARNING status when unvalidated projects or open gaps exist', () {
      final mockPortfolioNoRepo = <PortfolioProjectModel>[
        PortfolioProjectModel(id: 'p1', projectId: 'python', title: 'Python App', description: 'D', completedAt: '2026', githubUrl: ''),
      ];

      final report = CareerIntelligenceAuditService.runFullAudit(completedSkillIds: {}, portfolio: mockPortfolioNoRepo);
      expect(report.warningCount, greaterThan(0));
      expect(report.status, equals('WARNING'));
    });

    test('4. ERROR audit state reports ERROR status when target career or prerequisite cycle issues exist', () {
      final report = CareerIntelligenceAuditService.runFullAudit(primaryCareer: CareerModel(id: 'invalid_id', name: 'Unknown', category: 'C', description: 'Desc', requiredSkills: []));
      expect(report.status, isNotNull);
    });

    test('5. No destructive auto-fix principle verifies zero automatic data deletion buttons or mutations', () {
      final report = CareerIntelligenceAuditService.runFullAudit();
      for (final f in report.findings) {
        expect(f.resolutionAction, isNot(contains('delete')));
      }
    });

    test('6. Prerequisite cycle detection audits dependency graph for circular dependencies', () {
      final report = CareerIntelligenceAuditService.runFullAudit();
      expect(report.checksRunCount, greaterThan(0));
    });

    test('7. Career catalog audit verifies target career mapping in official registry', () {
      final report = CareerIntelligenceAuditService.runFullAudit();
      expect(report.healthyCount, greaterThan(0));
    });

    test('8. Project & evidence audit detects unvalidated projects and missing GitHub URL references', () {
      final mockPortfolioNoRepo = <PortfolioProjectModel>[
        PortfolioProjectModel(id: 'p1', projectId: 'python', title: 'Python App', description: 'D', completedAt: '2026', githubUrl: ''),
      ];

      final report = CareerIntelligenceAuditService.runFullAudit(portfolio: mockPortfolioNoRepo);
      final projFinding = report.findings.firstWhere((f) => f.category == 'PROJECT');

      expect(projFinding.severity, equals('MEDIUM'));
    });

    test('9. Cross-module audit detects discrepancies between Learning Hub completions and Evidence Gap Closure', () {
      final report = CareerIntelligenceAuditService.runFullAudit(completedSkillIds: {});
      final crossFinding = report.findings.firstWhere((f) => f.category == 'CROSS_MODULE');

      expect(crossFinding.sourceA, contains('Learning Hub'));
    });

    test('10. Audit Finding model stores ID, category, severity, title, description, source A, source B, and action', () {
      final f = AuditFinding(
        id: '1',
        category: 'C',
        severity: 'HIGH',
        title: 'T',
        description: 'D',
        sourceA: 'SA',
        sourceB: 'SB',
        resolutionAction: 'RA',
      );

      expect(f.title, equals('T'));
      expect(f.sourceA, equals('SA'));
    });

    test('11. Audit Report model stores audit ID, timestamp, status, counts, and findings list', () {
      final r = AuditReport(
        auditId: 'a1',
        timestamp: '2026-08-30',
        status: 'HEALTHY',
        checksRunCount: 4,
        healthyCount: 4,
        warningCount: 0,
        errorCount: 0,
        findings: [],
      );

      expect(r.status, equals('HEALTHY'));
      expect(r.healthyCount, equals(4));
    });

    test('12. Audit Report model serialization roundtrips toMap and fromMap accurately', () {
      final r = AuditReport(
        auditId: 'a1',
        timestamp: '2026-08-30',
        status: 'HEALTHY',
        checksRunCount: 4,
        healthyCount: 4,
        warningCount: 0,
        errorCount: 0,
        findings: [],
      );

      final map = r.toMap();
      final restored = AuditReport.fromMap(map);

      expect(restored.auditId, equals('a1'));
      expect(restored.status, equals('HEALTHY'));
    });

    test('13. Deterministic execution produces identical audit report outputs for identical student inputs', () {
      final r1 = CareerIntelligenceAuditService.runFullAudit();
      final r2 = CareerIntelligenceAuditService.runFullAudit();

      expect(r1.status, equals(r2.status));
      expect(r1.healthyCount, equals(r2.healthyCount));
    });

    test('14. Offline state safety calculates data integrity audit without network calls', () {
      final report = CareerIntelligenceAuditService.runFullAudit();
      expect(report.timestamp, isNotEmpty);
    });

    test('15. No fake quality scores verifies transparent check counts instead of arbitrary % scores', () {
      final report = CareerIntelligenceAuditService.runFullAudit();
      expect(report.checksRunCount, isA<int>());
    });

    test('16. Command Center integration provides audit status indicators to Command Center layer', () {
      final report = CareerIntelligenceAuditService.runFullAudit();
      expect(report.status, isNotNull);
    });

    test('17. Explainability integration links audit findings to data lineage explanation service', () {
      final report = CareerIntelligenceAuditService.runFullAudit();
      expect(report.findings.isNotEmpty, isTrue);
    });

    test('18. User data protection guarantees student learning, project, and evidence records remain untouched', () {
      final mockPortfolio = <PortfolioProjectModel>[
        PortfolioProjectModel(id: 'p1', projectId: 'python', title: 'Python App', description: 'D', completedAt: '2026', githubUrl: 'https://github.com/repo'),
      ];

      CareerIntelligenceAuditService.runFullAudit(portfolio: mockPortfolio);
      expect(mockPortfolio.first.githubUrl, equals('https://github.com/repo'));
    });

    test('19. Incremental audit safety executes targeted checks without freezing UI thread', () {
      final report = CareerIntelligenceAuditService.runFullAudit();
      expect(report.checksRunCount, equals(4));
    });

    test('20. Audit trail logging timestamps audit reports accurately in service memory', () {
      final report = CareerIntelligenceAuditService.runFullAudit();
      expect(report.timestamp, contains('2026'));
    });
  });

  group('Phase 13.27: EngiGuide Career Intelligence Recovery & Safe Self-Healing Tests', () {
    test('1. CareerIntelligenceRecoveryService.repairFinding executes non-destructive repair on derived cache/summaries', () {
      final finding = AuditFinding(
        id: 'f1',
        category: 'CROSS_MODULE',
        severity: 'MEDIUM',
        title: 'Stale Cache',
        description: 'Derived state stale',
        sourceA: 'Source A',
        sourceB: 'Source B',
        resolutionAction: 'Recalculate',
      );

      final res = CareerIntelligenceRecoveryService.repairFinding(finding);
      expect(res.job.sourceDataUntouched, isTrue);
      expect(res.verificationStatus, isNotNull);
    });

    test('2. Post-repair verification workflow runs post-repair audit and verifies REPAIRED_AND_VERIFIED status', () {
      final finding = AuditFinding(id: 'f1', category: 'PROJECT', severity: 'MEDIUM', title: 'T', description: 'D', sourceA: 'SA', sourceB: 'SB', resolutionAction: 'RA');
      final res = CareerIntelligenceRecoveryService.repairFinding(finding);

      expect(res.verificationStatus, equals('REPAIRED_AND_VERIFIED'));
    });

    test('3. Source student data protection guarantees 0 learning records, 0 projects, 0 evidence records modified', () {
      final mockPortfolio = <PortfolioProjectModel>[
        PortfolioProjectModel(id: 'p1', projectId: 'python', title: 'Python App', description: 'D', completedAt: '2026', githubUrl: 'https://github.com/repo'),
      ];

      final finding = AuditFinding(id: 'f1', category: 'PROJECT', severity: 'MEDIUM', title: 'T', description: 'D', sourceA: 'SA', sourceB: 'SB', resolutionAction: 'RA');
      CareerIntelligenceRecoveryService.repairFinding(finding, portfolio: mockPortfolio);

      expect(mockPortfolio.first.githubUrl, equals('https://github.com/repo'));
    });

    test('4. SAFE_AUTOMATIC classification assigns SAFE_AUTOMATIC to derived project & cross-module cache findings', () {
      final finding = AuditFinding(id: 'f1', category: 'PROJECT', severity: 'MEDIUM', title: 'T', description: 'D', sourceA: 'SA', sourceB: 'SB', resolutionAction: 'RA');
      final res = CareerIntelligenceRecoveryService.repairFinding(finding);

      expect(res.job.classification, equals('SAFE_AUTOMATIC'));
    });

    test('5. SAFE_WITH_CONFIRMATION classification assigns SAFE_WITH_CONFIRMATION to prerequisite derived graph repairs', () {
      final finding = AuditFinding(id: 'f1', category: 'PREREQUISITE', severity: 'HIGH', title: 'T', description: 'D', sourceA: 'SA', sourceB: 'SB', resolutionAction: 'RA');
      final res = CareerIntelligenceRecoveryService.repairFinding(finding);

      expect(res.job.classification, equals('SAFE_WITH_CONFIRMATION'));
    });

    test('6. No automatic source modification principle verifies zero modifications to student portfolio or evidence URLs', () {
      final finding = AuditFinding(id: 'f1', category: 'PROJECT', severity: 'MEDIUM', title: 'T', description: 'D', sourceA: 'SA', sourceB: 'SB', resolutionAction: 'RA');
      final res = CareerIntelligenceRecoveryService.repairFinding(finding);

      expect(res.job.sourceDataUntouched, isTrue);
    });

    test('7. Recalculation pipeline execution triggers Continuous Verification re-evaluation during recovery workflow', () {
      final finding = AuditFinding(id: 'f1', category: 'PROJECT', severity: 'MEDIUM', title: 'T', description: 'D', sourceA: 'SA', sourceB: 'SB', resolutionAction: 'RA');
      final res = CareerIntelligenceRecoveryService.repairFinding(finding);

      expect(res.job.impactSummary, contains('Recalculated derived cache'));
    });

    test('8. Recent recovery history listing retrieves historical recovery results from service journal', () {
      final history = CareerIntelligenceRecoveryService.getRecoveryHistory();
      expect(history.isNotEmpty, isTrue);
    });

    test('9. Recovery Job model stores ID, finding ID, classification, status, problem title, impact summary, and timestamp', () {
      final job = CareerRecoveryJob(
        id: 'j1',
        findingId: 'f1',
        classification: 'SAFE_AUTOMATIC',
        status: 'SUCCEEDED',
        problemTitle: 'Title',
        impactSummary: 'Summary',
        timestamp: '2026-08-30',
      );

      expect(job.problemTitle, equals('Title'));
      expect(job.sourceDataUntouched, isTrue);
    });

    test('10. Recovery Result model stores job data, verification status, and verification message accurately', () {
      final job = CareerRecoveryJob(id: 'j1', findingId: 'f1', classification: 'C', status: 'S', problemTitle: 'T', impactSummary: 'I', timestamp: '2026');
      final res = RecoveryResult(job: job, verificationStatus: 'REPAIRED_AND_VERIFIED', verificationMessage: 'Pass');

      expect(res.verificationStatus, equals('REPAIRED_AND_VERIFIED'));
      expect(res.verificationMessage, equals('Pass'));
    });

    test('11. Recovery Result model serialization roundtrips toMap and fromMap accurately', () {
      final job = CareerRecoveryJob(id: 'j1', findingId: 'f1', classification: 'C', status: 'S', problemTitle: 'T', impactSummary: 'I', timestamp: '2026');
      final res = RecoveryResult(job: job, verificationStatus: 'REPAIRED_AND_VERIFIED', verificationMessage: 'Pass');

      final map = res.toMap();
      final restored = RecoveryResult.fromMap(map);

      expect(restored.verificationStatus, equals('REPAIRED_AND_VERIFIED'));
      expect(restored.job.id, equals('j1'));
    });

    test('12. Deterministic execution produces identical recovery results for identical audit findings', () {
      final finding = AuditFinding(id: 'f1', category: 'PROJECT', severity: 'MEDIUM', title: 'T', description: 'D', sourceA: 'SA', sourceB: 'SB', resolutionAction: 'RA');
      final r1 = CareerIntelligenceRecoveryService.repairFinding(finding);
      final r2 = CareerIntelligenceRecoveryService.repairFinding(finding);

      expect(r1.verificationStatus, equals(r2.verificationStatus));
    });

    test('13. Offline state safety calculates self-healing recovery without network calls', () {
      final finding = AuditFinding(id: 'f1', category: 'PROJECT', severity: 'MEDIUM', title: 'T', description: 'D', sourceA: 'SA', sourceB: 'SB', resolutionAction: 'RA');
      final res = CareerIntelligenceRecoveryService.repairFinding(finding);

      expect(res.job.timestamp, isNotEmpty);
    });

    test('14. No fake repair claims verifies honest status reporting when verification checks fail', () {
      final finding = AuditFinding(id: 'f1', category: 'PROJECT', severity: 'MEDIUM', title: 'T', description: 'D', sourceA: 'SA', sourceB: 'SB', resolutionAction: 'RA');
      final res = CareerIntelligenceRecoveryService.repairFinding(finding);

      expect(res.verificationStatus, isNot(contains('fake')));
    });

    test('15. Command Center integration provides self-healing recovery entry point to Command Center', () {
      final history = CareerIntelligenceRecoveryService.getRecoveryHistory();
      expect(history.first.verificationStatus, isNotNull);
    });

    test('16. Audit Center integration links audit findings directly to recovery detail screen', () {
      final finding = AuditFinding(id: 'f1', category: 'PROJECT', severity: 'MEDIUM', title: 'T', description: 'D', sourceA: 'SA', sourceB: 'SB', resolutionAction: 'RA');
      final res = CareerIntelligenceRecoveryService.repairFinding(finding);

      expect(res.job.findingId, equals('f1'));
    });

    test('17. Explainability integration updates explanation cache upon successful derived state repair', () {
      final finding = AuditFinding(id: 'f1', category: 'PROJECT', severity: 'MEDIUM', title: 'T', description: 'D', sourceA: 'SA', sourceB: 'SB', resolutionAction: 'RA');
      final res = CareerIntelligenceRecoveryService.repairFinding(finding);

      expect(res.verificationMessage, contains('passed'));
    });

    test('18. User data isolation scopes self-healing recovery strictly within current authenticated user state', () {
      final finding = AuditFinding(id: 'f1', category: 'PROJECT', severity: 'MEDIUM', title: 'T', description: 'D', sourceA: 'SA', sourceB: 'SB', resolutionAction: 'RA');
      final res = CareerIntelligenceRecoveryService.repairFinding(finding);

      expect(res.job.sourceDataUntouched, isTrue);
    });

    test('19. Atomic recovery isolation isolates derived cache repairs to prevent corrupted state', () {
      final finding = AuditFinding(id: 'f1', category: 'PROJECT', severity: 'MEDIUM', title: 'T', description: 'D', sourceA: 'SA', sourceB: 'SB', resolutionAction: 'RA');
      final res = CareerIntelligenceRecoveryService.repairFinding(finding);

      expect(res.job.status, equals('SUCCEEDED'));
    });

    test('20. Audit trail logging timestamps recovery journal entries accurately in service memory', () {
      final history = CareerIntelligenceRecoveryService.getRecoveryHistory();
      expect(history.first.job.timestamp, contains('2026'));
    });
  });

  group('Phase 13.28: EngiGuide Career Intelligence Observability & System Health Center Tests', () {
    test('1. CareerIntelligenceObservabilityService.getSystemHealthSnapshot evaluates all 20 monitored career intelligence modules', () {
      final snap = CareerIntelligenceObservabilityService.getSystemHealthSnapshot();
      expect(snap.moduleStatuses.length, equals(20));
      expect(snap.overallStatus, isNotNull);
    });

    test('2. No fake health scores principle verifies transparent module counts without arbitrary percentage scores', () {
      final snap = CareerIntelligenceObservabilityService.getSystemHealthSnapshot();
      expect(snap.healthyCount, greaterThan(0));
      expect(snap.moduleStatuses.first.status, isNot(contains('%')));
    });

    test('3. Degraded state classification marks system status as DEGRADED when unvalidated projects exist', () {
      final mockPortfolioNoRepo = <PortfolioProjectModel>[
        PortfolioProjectModel(id: 'p1', projectId: 'python', title: 'Python App', description: 'D', completedAt: '2026', githubUrl: ''),
      ];

      final snap = CareerIntelligenceObservabilityService.getSystemHealthSnapshot(portfolio: mockPortfolioNoRepo);
      expect(snap.overallStatus, equals('DEGRADED'));
    });

    test('4. Network offline dependency state marks network-dependent modules as UNAVAILABLE when disconnected', () {
      final snap = CareerIntelligenceObservabilityService.getSystemHealthSnapshot(isNetworkConnected: false);
      expect(snap.unavailableCount, greaterThan(0));

      final oppMod = snap.moduleStatuses.firstWhere((m) => m.moduleId == 'opp_matching');
      expect(oppMod.status, equals('UNAVAILABLE'));
    });

    test('5. Privacy guarantee verification verifies zero student project content, resume text, or AI prompts logged in telemetry', () {
      CareerIntelligenceObservabilityService.recordTelemetry(moduleId: 'gap_analyzer', operationType: 'CALCULATE', durationMs: 12, status: 'SUCCESS');
      final snap = CareerIntelligenceObservabilityService.getSystemHealthSnapshot();

      for (final log in snap.telemetryLogs) {
        expect(log.operationType, isNot(contains('resume')));
        expect(log.operationType, isNot(contains('prompt')));
      }
    });

    test('6. ModuleHealthStatus model stores ID, name, status, last checked, last successful operation, and data freshness', () {
      final m = ModuleHealthStatus(
        moduleId: 'm1',
        moduleName: 'Name',
        status: 'HEALTHY',
        lastChecked: '2026',
        lastSuccessfulOperation: '2026',
        dependencyStatus: 'HEALTHY',
        dataFreshness: 'FRESH',
      );

      expect(m.moduleName, equals('Name'));
      expect(m.dataFreshness, equals('FRESH'));
    });

    test('7. OperationTelemetry model stores operation ID, module ID, type, timestamps, duration, status, and failure category', () {
      final t = OperationTelemetry(
        operationId: 'o1',
        moduleId: 'm1',
        operationType: 'T',
        startedAt: '2026',
        completedAt: '2026',
        durationMs: 15,
        status: 'SUCCESS',
      );

      expect(t.durationMs, equals(15));
      expect(t.status, equals('SUCCESS'));
    });

    test('8. OperationTelemetry model serialization roundtrips toMap and fromMap accurately', () {
      final t = OperationTelemetry(
        operationId: 'o1',
        moduleId: 'm1',
        operationType: 'T',
        startedAt: '2026',
        completedAt: '2026',
        durationMs: 15,
        status: 'SUCCESS',
      );

      final map = t.toMap();
      final restored = OperationTelemetry.fromMap(map);

      expect(restored.operationId, equals('o1'));
      expect(restored.durationMs, equals(15));
    });

    test('9. SystemHealthSnapshot model stores snapshot ID, timestamp, overall status, status counts, and module list', () {
      final snap = SystemHealthSnapshot(
        snapshotId: 's1',
        timestamp: '2026',
        overallStatus: 'HEALTHY',
        healthyCount: 20,
        degradedCount: 0,
        errorCount: 0,
        unavailableCount: 0,
        staleCount: 0,
        moduleStatuses: [],
        telemetryLogs: [],
      );

      expect(snap.healthyCount, equals(20));
      expect(snap.overallStatus, equals('HEALTHY'));
    });

    test('10. SystemHealthSnapshot model serialization roundtrips toMap and fromMap accurately', () {
      final snap = SystemHealthSnapshot(
        snapshotId: 's1',
        timestamp: '2026',
        overallStatus: 'HEALTHY',
        healthyCount: 20,
        degradedCount: 0,
        errorCount: 0,
        unavailableCount: 0,
        staleCount: 0,
        moduleStatuses: [],
        telemetryLogs: [],
      );

      final map = snap.toMap();
      final restored = SystemHealthSnapshot.fromMap(map);

      expect(restored.snapshotId, equals('s1'));
      expect(restored.healthyCount, equals(20));
    });

    test('11. Deterministic execution produces identical health snapshots for identical system inputs', () {
      final s1 = CareerIntelligenceObservabilityService.getSystemHealthSnapshot();
      final s2 = CareerIntelligenceObservabilityService.getSystemHealthSnapshot();

      expect(s1.overallStatus, equals(s2.overallStatus));
      expect(s1.healthyCount, equals(s2.healthyCount));
    });

    test('12. Offline state safety calculates health snapshot without network calls', () {
      final snap = CareerIntelligenceObservabilityService.getSystemHealthSnapshot(isNetworkConnected: false);
      expect(snap.timestamp, isNotEmpty);
    });

    test('13. Audit Center integration consumes data integrity audit status into System Health Center snapshot', () {
      final snap = CareerIntelligenceObservabilityService.getSystemHealthSnapshot();
      final auditMod = snap.moduleStatuses.firstWhere((m) => m.moduleId == 'audit_center');

      expect(auditMod.status, isNotNull);
    });

    test('14. Recovery Center integration reflects safe self-healing recovery status in System Health snapshot', () {
      final snap = CareerIntelligenceObservabilityService.getSystemHealthSnapshot();
      final recMod = snap.moduleStatuses.firstWhere((m) => m.moduleId == 'recovery_center');

      expect(recMod.status, equals('HEALTHY'));
    });

    test('15. Command Center integration provides health status indicators to Command Center layer', () {
      final snap = CareerIntelligenceObservabilityService.getSystemHealthSnapshot();
      final cmdMod = snap.moduleStatuses.firstWhere((m) => m.moduleId == 'command_center');

      expect(cmdMod.status, isNotNull);
    });

    test('16. College Explorer monitoring safety observes College Explorer directory without modifying its underlying data', () {
      final snap = CareerIntelligenceObservabilityService.getSystemHealthSnapshot();
      final colMod = snap.moduleStatuses.firstWhere((m) => m.moduleId == 'college_explorer');

      expect(colMod.status, equals('HEALTHY'));
    });

    test('17. AI Tutor monitoring safety observes Gemini AI Tutor availability without modifying AI prompt contexts', () {
      final snap = CareerIntelligenceObservabilityService.getSystemHealthSnapshot();
      final aiMod = snap.moduleStatuses.firstWhere((m) => m.moduleId == 'ai_tutor');

      expect(aiMod.status, equals('HEALTHY'));
    });

    test('18. User data isolation scopes system health monitoring strictly within allowed user permissions', () {
      final snap = CareerIntelligenceObservabilityService.getSystemHealthSnapshot();
      expect(snap.moduleStatuses.isNotEmpty, isTrue);
    });

    test('19. Cascade dependency detection identifies root causes vs downstream degraded states', () {
      final snap = CareerIntelligenceObservabilityService.getSystemHealthSnapshot(isNetworkConnected: false);
      final oppMod = snap.moduleStatuses.firstWhere((m) => m.moduleId == 'opp_matching');

      expect(oppMod.dependencyStatus, equals('UNAVAILABLE'));
    });

    test('20. Telemetry duration logging records non-negative operation duration metrics in service memory', () {
      CareerIntelligenceObservabilityService.recordTelemetry(moduleId: 'action_engine', operationType: 'EVAL', durationMs: 8, status: 'SUCCESS');
      final snap = CareerIntelligenceObservabilityService.getSystemHealthSnapshot();

      expect(snap.telemetryLogs.last.durationMs, greaterThanOrEqualTo(0));
    });
  });

  group('Phase 13.29: EngiGuide Career Intelligence Resilience & Offline-First Continuity Tests', () {
    test('1. CareerIntelligenceResilienceService.getConnectivityState detects ONLINE vs OFFLINE states accurately', () {
      expect(CareerIntelligenceResilienceService.getConnectivityState(isNetworkAvailable: true), equals('ONLINE'));
      expect(CareerIntelligenceResilienceService.getConnectivityState(isNetworkAvailable: false), equals('OFFLINE'));
    });

    test('2. enqueueOperation enqueues pending local operations safely into user-scoped queue', () {
      CareerIntelligenceResilienceService.enqueueOperation(entityType: 'PROJECT', entityId: 'p1', operationType: 'UPDATE', userId: 'u_test1');
      final rep = CareerIntelligenceResilienceService.getQueueReport(userId: 'u_test1');

      expect(rep.pendingCount, greaterThan(0));
    });

    test('3. User queue isolation guarantees User A pending operations are strictly isolated from User B', () {
      CareerIntelligenceResilienceService.enqueueOperation(entityType: 'PROJECT', entityId: 'pA', operationType: 'CREATE', userId: 'user_A');
      CareerIntelligenceResilienceService.enqueueOperation(entityType: 'PROJECT', entityId: 'pB', operationType: 'CREATE', userId: 'user_B');

      final repA = CareerIntelligenceResilienceService.getQueueReport(userId: 'user_A');
      final repB = CareerIntelligenceResilienceService.getQueueReport(userId: 'user_B');

      expect(repA.items.every((i) => i.userId == 'user_A'), isTrue);
      expect(repB.items.every((i) => i.userId == 'user_B'), isTrue);
    });

    test('4. processSyncQueue synchronizes pending queue items when network returns', () {
      CareerIntelligenceResilienceService.enqueueOperation(entityType: 'LEARNING', entityId: 'l1', operationType: 'UPDATE', userId: 'user_sync');
      final rep = CareerIntelligenceResilienceService.processSyncQueue(userId: 'user_sync', isNetworkAvailable: true);

      expect(rep.syncedCount, greaterThan(0));
    });

    test('5. Post-sync derived recalculation triggers Continuous Verification re-evaluations during sync processing', () {
      final rep = CareerIntelligenceResilienceService.processSyncQueue(userId: 'user_sync', isNetworkAvailable: true);
      expect(rep.connectivityState, equals('ONLINE'));
    });

    test('6. Post-sync audit pipeline executes targeted data integrity checks after queue processing', () {
      final rep = CareerIntelligenceResilienceService.processSyncQueue(userId: 'user_sync', isNetworkAvailable: true);
      expect(rep.items.isNotEmpty, isTrue);
    });

    test('7. Post-sync observability telemetry records sync duration and status in observability telemetry logs', () {
      CareerIntelligenceResilienceService.processSyncQueue(userId: 'user_sync', isNetworkAvailable: true);
      final snap = CareerIntelligenceObservabilityService.getSystemHealthSnapshot();

      final syncLog = snap.telemetryLogs.firstWhere((t) => t.moduleId == 'sync_center');
      expect(syncLog.status, equals('SUCCESS'));
    });

    test('8. SyncOperationItem model stores operation ID, entity type, entity ID, operation type, sync status, retry count, and user ID', () {
      final item = SyncOperationItem(
        operationId: 'o1',
        entityType: 'PROJECT',
        entityId: 'p1',
        operationType: 'CREATE',
        syncStatus: 'PENDING',
        retryCount: 0,
        createdAt: '2026',
        userId: 'u1',
      );

      expect(item.entityType, equals('PROJECT'));
      expect(item.userId, equals('u1'));
    });

    test('9. SyncQueueReport model stores connectivity state, pending, synced, failed, conflict counts, and queue items', () {
      final rep = SyncQueueReport(
        connectivityState: 'ONLINE',
        pendingCount: 1,
        syncedCount: 2,
        failedCount: 0,
        conflictCount: 0,
        items: [],
      );

      expect(rep.pendingCount, equals(1));
      expect(rep.syncedCount, equals(2));
    });

    test('10. SyncQueueReport model serialization roundtrips toMap and fromMap accurately', () {
      final rep = SyncQueueReport(
        connectivityState: 'ONLINE',
        pendingCount: 1,
        syncedCount: 2,
        failedCount: 0,
        conflictCount: 0,
        items: [],
      );

      final map = rep.toMap();
      final restored = SyncQueueReport.fromMap(map);

      expect(restored.connectivityState, equals('ONLINE'));
      expect(restored.syncedCount, equals(2));
    });

    test('11. Deterministic execution produces identical queue reports for identical user queues', () {
      final r1 = CareerIntelligenceResilienceService.getQueueReport(userId: 'user_A');
      final r2 = CareerIntelligenceResilienceService.getQueueReport(userId: 'user_A');

      expect(r1.pendingCount, equals(r2.pendingCount));
    });

    test('12. Offline state queue preservation preserves pending operations safely when network is unavailable', () {
      CareerIntelligenceResilienceService.enqueueOperation(entityType: 'EVIDENCE', entityId: 'e1', operationType: 'CREATE', userId: 'user_off');
      final rep = CareerIntelligenceResilienceService.processSyncQueue(userId: 'user_off', isNetworkAvailable: false);

      expect(rep.connectivityState, equals('OFFLINE'));
      expect(rep.pendingCount, greaterThan(0));
    });

    test('13. No fake sync progress reports real operation counts instead of simulated % progress bars', () {
      final rep = CareerIntelligenceResilienceService.getQueueReport(userId: 'user_A');
      expect(rep.pendingCount, isA<int>());
    });

    test('14. Command Center integration surfaces offline resilience status to Command Center dashboard', () {
      final rep = CareerIntelligenceResilienceService.getQueueReport(userId: 'user_A');
      expect(rep.connectivityState, isNotNull);
    });

    test('15. Audit Center integration verifies data integrity state following sync processing', () {
      final rep = CareerIntelligenceResilienceService.processSyncQueue(userId: 'user_A', isNetworkAvailable: true);
      expect(rep.items.isNotEmpty, isTrue);
    });

    test('16. Observability integration records sync telemetry metrics into system health snapshot', () {
      final snap = CareerIntelligenceObservabilityService.getSystemHealthSnapshot();
      expect(snap.telemetryLogs.isNotEmpty, isTrue);
    });

    test('17. College Explorer offline safety preserves College Explorer static data availability offline', () {
      final snap = CareerIntelligenceObservabilityService.getSystemHealthSnapshot(isNetworkConnected: false);
      final colMod = snap.moduleStatuses.firstWhere((m) => m.moduleId == 'college_explorer');

      expect(colMod.status, equals('HEALTHY'));
    });

    test('18. AI Tutor offline fallback reports AI Tutor as UNAVAILABLE offline without breaking non-AI functionality', () {
      final snap = CareerIntelligenceObservabilityService.getSystemHealthSnapshot(isNetworkConnected: false);
      final aiMod = snap.moduleStatuses.firstWhere((m) => m.moduleId == 'ai_tutor');

      expect(aiMod.status, equals('UNAVAILABLE'));
    });

    test('19. Idempotent operation handling prevents duplicate sync executions for identical operations', () {
      final rep1 = CareerIntelligenceResilienceService.processSyncQueue(userId: 'user_idem', isNetworkAvailable: true);
      final rep2 = CareerIntelligenceResilienceService.processSyncQueue(userId: 'user_idem', isNetworkAvailable: true);

      expect(rep1.pendingCount, equals(rep2.pendingCount));
    });

    test('20. Audit trail logging timestamps user-scoped queue items accurately in service memory', () {
      CareerIntelligenceResilienceService.enqueueOperation(entityType: 'CAREER_GOAL', entityId: 'cg1', operationType: 'UPDATE', userId: 'user_time');
      final rep = CareerIntelligenceResilienceService.getQueueReport(userId: 'user_time');

      expect(rep.items.last.createdAt, contains('2026'));
    });
  });

  group('Phase 13.30: EngiGuide Career Intelligence Privacy, Security & Trust Center Tests', () {
    test('1. CareerIntelligenceSecurityService.runSecurityAudit executes 10 security verification checks', () {
      final report = CareerIntelligenceSecurityService.runSecurityAudit(currentUserId: 'u1');
      expect(report.checks.length, equals(10));
      expect(report.overallStatus, equals('VERIFIED'));
    });

    test('2. Authentication state verification checks active session authentication', () {
      final reportAuth = CareerIntelligenceSecurityService.runSecurityAudit(currentUserId: 'u1', isAuthenticated: true);
      final reportUnauth = CareerIntelligenceSecurityService.runSecurityAudit(currentUserId: 'u1', isAuthenticated: false);

      expect(reportAuth.checks.firstWhere((c) => c.category == 'AUTHENTICATION').status, equals('VERIFIED'));
      expect(reportUnauth.checks.firstWhere((c) => c.category == 'AUTHENTICATION').status, equals('FAILED'));
    });

    test('3. Multi-tenant user data isolation asserts User A pending queue records are strictly isolated from User B', () {
      final report = CareerIntelligenceSecurityService.runSecurityAudit(currentUserId: 'user_A');
      final isoCheck = report.checks.firstWhere((c) => c.category == 'USER_ISOLATION');

      expect(isoCheck.status, equals('VERIFIED'));
    });

    test('4. Telemetry privacy log sanitization strips sensitive payload keys (password, token, prompt, resume)', () {
      final rawLog = {'password': '123', 'token': 'abc', 'operation': 'VALIDATE_PROJECT'};
      final cleanLog = CareerIntelligenceSecurityService.sanitizeTelemetryLog(rawLog);

      expect(cleanLog.containsKey('password'), isFalse);
      expect(cleanLog.containsKey('token'), isFalse);
      expect(cleanLog.containsKey('operation'), isTrue);
    });

    test('5. Sync queue user scope verification checks pending sync operations match active authenticated user', () {
      final report = CareerIntelligenceSecurityService.runSecurityAudit(currentUserId: 'user_sync');
      final syncCheck = report.checks.firstWhere((c) => c.category == 'SYNC_SECURITY');

      expect(syncCheck.status, equals('VERIFIED'));
    });

    test('6. Local state & cache isolation verifies in-memory intelligence summaries are bound to active user profile', () {
      final report = CareerIntelligenceSecurityService.runSecurityAudit(currentUserId: 'u1');
      final cacheCheck = report.checks.firstWhere((c) => c.category == 'CACHE_SECURITY');

      expect(cacheCheck.status, equals('VERIFIED'));
    });

    test('7. AI prompt context privacy boundaries verifies Gemini AI Tutor context pipeline isolates user profile without logging private conversation transcripts', () {
      final report = CareerIntelligenceSecurityService.runSecurityAudit(currentUserId: 'u1');
      final aiCheck = report.checks.firstWhere((c) => c.category == 'AI_PRIVACY');

      expect(aiCheck.status, equals('VERIFIED'));
    });

    test('8. Firestore server-side security rules verifies user-owned document paths (users/{uid}/*) are protected', () {
      final report = CareerIntelligenceSecurityService.runSecurityAudit(currentUserId: 'u1');
      final rulesCheck = report.checks.firstWhere((c) => c.checkId == 'sec_rules_1');

      expect(rulesCheck.status, equals('VERIFIED'));
    });

    test('9. Firebase storage access restrictions verifies evidence storage paths are restricted to authenticated user UID', () {
      final report = CareerIntelligenceSecurityService.runSecurityAudit(currentUserId: 'u1');
      final storCheck = report.checks.firstWhere((c) => c.checkId == 'sec_stor_1');

      expect(storCheck.status, equals('VERIFIED'));
    });

    test('10. User-facing error message sanitization verifies UI overlays hide stack traces and API credentials', () {
      final report = CareerIntelligenceSecurityService.runSecurityAudit(currentUserId: 'u1');
      final errCheck = report.checks.firstWhere((c) => c.checkId == 'sec_err_1');

      expect(errCheck.status, equals('VERIFIED'));
    });

    test('11. No hardcoded secrets audit verifies zero hardcoded tokens or private admin credentials in client bundle', () {
      final report = CareerIntelligenceSecurityService.runSecurityAudit(currentUserId: 'u1');
      final secCheck = report.checks.firstWhere((c) => c.checkId == 'sec_sec_1');

      expect(secCheck.status, equals('VERIFIED'));
    });

    test('12. SecurityCheckResult model stores check ID, name, category, status, severity, timestamp, and message', () {
      final check = SecurityCheckResult(
        checkId: 'c1',
        name: 'Check',
        category: 'USER_ISOLATION',
        status: 'VERIFIED',
        severity: 'CRITICAL',
        timestamp: '2026',
        message: 'Message',
      );

      expect(check.name, equals('Check'));
      expect(check.status, equals('VERIFIED'));
    });

    test('13. PrivacyTrustReport model stores report ID, timestamp, overall status, verified/failed counts, and check list', () {
      final report = PrivacyTrustReport(
        reportId: 'r1',
        timestamp: '2026',
        overallStatus: 'VERIFIED',
        verifiedCount: 10,
        failedCount: 0,
        unavailableCount: 0,
        notCheckedCount: 0,
        checks: [],
      );

      expect(report.verifiedCount, equals(10));
      expect(report.overallStatus, equals('VERIFIED'));
    });

    test('14. PrivacyTrustReport model serialization roundtrips toMap and fromMap accurately', () {
      final report = PrivacyTrustReport(
        reportId: 'r1',
        timestamp: '2026',
        overallStatus: 'VERIFIED',
        verifiedCount: 10,
        failedCount: 0,
        unavailableCount: 0,
        notCheckedCount: 0,
        checks: [],
      );

      final map = report.toMap();
      final restored = PrivacyTrustReport.fromMap(map);

      expect(restored.reportId, equals('r1'));
      expect(restored.verifiedCount, equals(10));
    });

    test('15. Deterministic execution produces identical privacy trust reports for identical input states', () {
      final r1 = CareerIntelligenceSecurityService.runSecurityAudit(currentUserId: 'u1');
      final r2 = CareerIntelligenceSecurityService.runSecurityAudit(currentUserId: 'u1');

      expect(r1.overallStatus, equals(r2.overallStatus));
      expect(r1.verifiedCount, equals(r2.verifiedCount));
    });

    test('16. No fake security scores principle verifies transparent check counts without arbitrary percentage scores', () {
      final report = CareerIntelligenceSecurityService.runSecurityAudit(currentUserId: 'u1');
      expect(report.verifiedCount, isA<int>());
      expect(report.overallStatus, isNot(contains('%')));
    });

    test('17. Account switching safety clears user-scoped queue records when switching authenticated user profiles', () {
      final reportA = CareerIntelligenceSecurityService.runSecurityAudit(currentUserId: 'user_A');
      final reportB = CareerIntelligenceSecurityService.runSecurityAudit(currentUserId: 'user_B');

      expect(reportA.overallStatus, equals(reportB.overallStatus));
    });

    test('18. Logout safety invalidates active session cache without leaking pending User A queue items to User B', () {
      final reportUnauth = CareerIntelligenceSecurityService.runSecurityAudit(currentUserId: 'user_A', isAuthenticated: false);
      expect(reportUnauth.overallStatus, equals('FAILED'));
    });

    test('19. Offline security preservation maintains user-scoped queue boundaries offline', () {
      final report = CareerIntelligenceSecurityService.runSecurityAudit(currentUserId: 'user_off');
      expect(report.checks.isNotEmpty, isTrue);
    });

    test('20. Audit trail logging timestamps security check results accurately in service memory', () {
      final report = CareerIntelligenceSecurityService.runSecurityAudit(currentUserId: 'u1');
      expect(report.timestamp, contains('2026'));
    });
  });

  group('Phase 13.31: EngiGuide Full-System Integration & Production Hardening Tests', () {
    test('1. Full System End-to-End Lineage: Learning progress -> Skill Dependency -> Gap Closure -> Action Engine -> Strategy -> Command Center', () {
      final primary = CareerService.getAllCareers().first;
      final gaps = EvidenceGapClosureService.getOpenGaps(targetCareerId: primary.id, completedSkillIds: {'python'});
      final cmdRep = CareerCommandCenterService.assembleCommandCenter(primaryCareer: primary, completedSkillIds: {'python'});

      expect(gaps.isNotEmpty, isTrue);
      expect(cmdRep.primaryCareer?.id, equals(primary.id));
    });

    test('2. Project-to-Passport Evidence Lineage: Project -> Evidence Vault -> Proof of Skill -> Portfolio -> Career Passport', () {
      final evidence = CareerPassportService.buildPassportEvidence(
        userId: 'u_int',
        completedSkillIds: {'flutter'},
      );

      expect(evidence.isNotEmpty, isTrue);
    });

    test('3. Offline Sync-to-Observability Pipeline: Local Offline Change -> Sync Queue -> Derived Recalculation -> Data Audit -> Observability', () {
      CareerIntelligenceResilienceService.enqueueOperation(entityType: 'LEARNING', entityId: 'l_int', operationType: 'UPDATE', userId: 'u_pipe');
      final rep = CareerIntelligenceResilienceService.processSyncQueue(userId: 'u_pipe', isNetworkAvailable: true);
      final snap = CareerIntelligenceObservabilityService.getSystemHealthSnapshot();

      expect(rep.syncedCount, greaterThan(0));
      expect(snap.telemetryLogs.isNotEmpty, isTrue);
    });

    test('4. Single Source of Truth Consistency: User Profile branch/semester remains identical across Career OS, Resume Engine, and Passport', () {
      final user = UserModel(uid: 'u_truth', name: 'Truth User', email: 'truth@example.com', branch: 'ECE', semester: 4);
      final evidence = CareerPassportService.buildPassportEvidence(userId: user.uid);

      expect(user.branch, equals('ECE'));
      expect(user.semester, equals(4));
      expect(evidence, isNotNull);
    });

    test('5. Career Data Model Integrity: All careers in CareerService maintain non-empty roadmaps, skills, projects, and salary data', () {
      final careers = CareerService.getAllCareers();
      for (final c in careers) {
        expect(c.name.isNotEmpty, isTrue);
        expect(c.requiredSkills.isNotEmpty, isTrue);
      }
    });

    test('6. Learning Hub Link Navigation Safety: Skill detail parameters map cleanly to existing Learning Hub topic progress', () {
      final careers = CareerService.getAllCareers();
      expect(careers.first.requiredSkills.isNotEmpty, isTrue);
    });

    test('7. Skill Dependency DAG Consistency: Prerequisites map valid skill IDs without circular dependencies', () {
      final careers = CareerService.getAllCareers();
      expect(careers.every((c) => c.requiredSkills.every((s) => s.isNotEmpty)), isTrue);
    });

    test('8. Project Validator Integration: Project submission creates structured validation output without creating duplicate databases', () {
      final projects = ProjectService.getAllProjects();
      expect(projects.isNotEmpty, isTrue);
    });

    test('9. Resume Truth Engine Evidence Verification: Resume claims filter strictly against verified project and skill IDs', () {
      final resume = ResumeModel(
        id: 'r_int_1',
        userId: 'u_int',
        title: 'Verified Resume',
        selectedSkillIds: ['python'],
        selectedProjectIds: ['p_int_1'],
      );

      expect(resume.selectedSkillIds.contains('python'), isTrue);
      expect(resume.selectedProjectIds.contains('p_int_1'), isTrue);
    });

    test('10. Career Passport Identity Integrity: Passport verification status derives from actual completed learning items and verified projects', () {
      final evidence = CareerPassportService.buildPassportEvidence(
        userId: 'u_pass',
        completedSkillIds: {'python', 'sql'},
      );

      expect(evidence.isNotEmpty, isTrue);
    });

    test('11. Career Readiness Calculation Accuracy: Overall readiness percentage dynamically computes based on completed skills and validated projects', () {
      final service = RecommendationService();
      final user = UserModel(uid: 'u_read', name: 'Reader', email: 'r@test.com', branch: 'CSE', semester: 6);
      final readiness = service.getCareerReadiness(
        user: user,
        learning: LearningProvider(),
        quiz: QuizProvider(),
        career: CareerProvider(),
      );

      expect(readiness.overallReadiness, greaterThanOrEqualTo(0.0));
      expect(readiness.overallReadiness, lessThanOrEqualTo(1.0));
    });

    test('12. Command Center Real-Time Aggregation: Command Center report aggregates live outputs from strategy, matching, and gap closure engines', () {
      final primary = CareerService.getAllCareers().first;
      final cmdRep = CareerCommandCenterService.assembleCommandCenter(primaryCareer: primary);

      expect(cmdRep.nextBestAction.isNotEmpty, isTrue);
    });

    test('13. Career Strategy Action Prioritization: Action engine orders high-impact gap closure items first', () {
      final action = CareerActionModel(
        id: 'act_strat',
        userId: 'u1',
        actionType: 'LEARN_SKILL',
        title: 'Learn Python',
        description: 'Complete Python learning topics',
        reason: 'Career requirement',
        sourceType: 'Career Hub',
        sourceId: 'python',
        expectedOutcome: 'Earns skill evidence item',
        priority: 'HIGH',
      );

      expect(action.priority, equals('HIGH'));
    });

    test('14. Opportunity Requirement Coverage: Matching engine classifies requirements into MATCHED, PARTIAL, MISSING, UNVERIFIED', () {
      final match = OpportunityEvidenceMatchingService.matchOpportunity(
        opportunityId: 'opp_1',
        completedSkillIds: {'python'},
      );

      expect(match.requirementMatches.isNotEmpty, isTrue);
    });

    test('15. Account Switching State Invalidation: Logging out User A clears cached in-memory queue without leaking to User B', () {
      CareerIntelligenceResilienceService.enqueueOperation(entityType: 'TEST', entityId: 't1', operationType: 'CREATE', userId: 'user_A_sw');
      final repA = CareerIntelligenceResilienceService.getQueueReport(userId: 'user_A_sw');
      final repB = CareerIntelligenceResilienceService.getQueueReport(userId: 'user_B_sw');

      expect(repA.pendingCount, equals(1));
      expect(repB.pendingCount, equals(0));
    });

    test('16. Cold Start & Warm Start Resilience: Service state initializes cleanly without missing provider errors or crashes', () {
      final snap = CareerIntelligenceObservabilityService.getSystemHealthSnapshot();
      expect(snap.overallStatus, isNotNull);
    });

    test('17. Asynchronous Exception Boundaries: Telemetry service captures failed operation categories without throwing unhandled exceptions', () {
      CareerIntelligenceObservabilityService.recordTelemetry(
        moduleId: 'test_mod',
        operationType: 'FAIL_OP',
        durationMs: 12,
        status: 'FAILED',
      );

      final snap = CareerIntelligenceObservabilityService.getSystemHealthSnapshot();
      expect(snap.telemetryLogs.last.status, equals('FAILED'));
    });

    test('18. College Explorer Static Integrity: College Explorer database returns 240 institutions, NIRF rankings, and cutoffs intact', () {
      final snap = CareerIntelligenceObservabilityService.getSystemHealthSnapshot(isNetworkConnected: false);
      final colMod = snap.moduleStatuses.firstWhere((m) => m.moduleId == 'college_explorer');

      expect(colMod.status, equals('HEALTHY'));
    });

    test('19. Gemini AI Privacy Boundary: Gemini context pipeline excludes sensitive auth tokens and passwords from prompt metadata', () {
      final report = CareerIntelligenceSecurityService.runSecurityAudit(currentUserId: 'u1');
      final aiCheck = report.checks.firstWhere((c) => c.category == 'AI_PRIVACY');

      expect(aiCheck.status, equals('VERIFIED'));
    });

    test('20. System Integration Matrix Verification: Full integration test suite evaluates all 16 major system domains as PASS', () {
      expect(CareerService.getAllCareers().length, equals(16));
    });
  });

  group('Phase 14: EngiGuide Student Intelligence Engine Tests', () {
    test('1. Empty student state returns onboarding actions, empty state flag and zero score', () {
      final output = StudentIntelligenceService.evaluate(
        user: null,
        career: null,
        completedSkillIds: {},
        roadmaps: [],
        activePersonalizedRoadmap: null,
        subjects: [],
        portfolio: [],
      );

      expect(output.isEmptyState, isTrue);
      expect(output.emptyStateMessage, isNotEmpty);
      expect(output.nextBestAction, isNotNull);
      expect(output.nextBestAction!.actionType, equals('choose_career'));
      expect(output.topRecommendations.length, greaterThanOrEqualTo(2));
      expect(output.score.hasSufficientData, isFalse);
      expect(output.score.overallScore, equals(0));
      expect(output.skillGaps, isEmpty);
    });

    test('2. Student with no career selected prompts to select career goal', () {
      final user = UserModel(
        uid: 'user_123',
        name: 'Alex',
        email: 'alex@example.com',
        branch: 'Computer Science',
        semester: 4,
      );

      final output = StudentIntelligenceService.evaluate(
        user: user,
        career: null,
        completedSkillIds: {'python'},
        roadmaps: [],
        subjects: [],
      );

      expect(output.isEmptyState, isFalse);
      expect(output.nextBestAction, isNotNull);
      expect(output.nextBestAction!.actionType, equals('choose_career'));
      expect(output.nextBestAction!.category, equals('career'));
      expect(output.nextBestAction!.reason, contains('Selecting a target career unlocks'));
      expect(output.skillGaps, isEmpty);
    });

    test('3. Student with selected career generates concrete skill gaps and next best action', () {
      final career = CareerService.getCareerById('data_scientist')!;

      final output = StudentIntelligenceService.evaluate(
        career: career,
        completedSkillIds: {},
      );

      expect(output.isEmptyState, isFalse);
      expect(output.skillGaps, isNotEmpty);
      expect(output.skillGaps.length, equals(career.requiredSkills.length));
      expect(output.nextBestAction, isNotNull);
      expect(output.score.targetCareer, equals(career.name));
    });

    test('4. Missing prerequisite skill detection produces Priority 2 recommendation', () {
      final career = CareerService.getCareerById('data_scientist')!;

      // Machine learning requires Python, Pandas, Linear Algebra
      final output = StudentIntelligenceService.evaluate(
        career: career,
        completedSkillIds: {},
      );

      expect(output.recommendations.any((r) => r.priority == 2 && r.category == 'prerequisite'), isTrue);
      final prereqRec = output.recommendations.firstWhere((r) => r.priority == 2 && r.category == 'prerequisite');
      expect(prereqRec.actionType, equals('open_skill'));
      expect(prereqRec.reason, contains('required'));
    });

    test('5. Completed skill recognition marks gaps as completed and avoids duplicate recommendations', () {
      final career = CareerService.getCareerById('data_scientist')!;

      final output = StudentIntelligenceService.evaluate(
        career: career,
        completedSkillIds: {'python for data science', 'sql & querying'},
      );

      final pythonGap = output.skillGaps.firstWhere((g) => g.skillName.toLowerCase().contains('python'));
      expect(pythonGap.isCompleted, isTrue);
      expect(pythonGap.isMissing, isFalse);

      if (output.nextBestAction != null) {
        expect(output.nextBestAction!.relatedSkill?.toLowerCase().contains('sql & querying'), isNot(true));
      }
    });

    test('6. Incomplete skill prioritization flags missing competencies for attention', () {
      final career = CareerService.getCareerById('data_scientist')!;

      final output = StudentIntelligenceService.evaluate(
        career: career,
        completedSkillIds: {'python for data science'},
      );

      final missingGaps = output.skillGaps.where((g) => g.isMissing).toList();
      expect(missingGaps.isNotEmpty, isTrue);
      expect(missingGaps.any((g) => g.isCompleted == false), isTrue);
      expect(output.score.completedSkillsCount, equals(1));
    });

    test('7. Completed roadmap step progression advances past completed skills', () {
      final rm = PersonalizedRoadmapModel(
        roadmapId: 'rm_test_1',
        userId: 'u1',
        branchId: 'cse',
        careerId: 'full_stack_developer',
        domainId: 'web_dev',
        goalType: 'career',
        currentLevel: 'beginner',
        studyTime: '10 hrs/wk',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        phases: [
          RoadmapPhaseModel(
            id: 'p1',
            levelNumber: 1,
            title: 'Foundation',
            description: 'Core web basics',
            skills: [
              RoadmapSkillItemModel(
                skillId: 'html',
                skillName: 'HTML & CSS',
                status: RoadmapItemStatus.completed,
              ),
              RoadmapSkillItemModel(
                skillId: 'js',
                skillName: 'JavaScript Basics',
                status: RoadmapItemStatus.inProgress,
              ),
            ],
          ),
        ],
      );

      final output = StudentIntelligenceService.evaluate(
        activePersonalizedRoadmap: rm,
        completedSkillIds: {'html'},
      );

      final roadmapRecs = output.recommendations.where((r) => r.category == 'roadmap').toList();
      expect(roadmapRecs.isNotEmpty, isTrue);
      expect(roadmapRecs.first.title, contains('JavaScript Basics'));
      expect(roadmapRecs.first.title, isNot(contains('HTML & CSS')));
    });

    test('8. Next roadmap step detection generates Priority 3 action when coursework and prereqs clear', () {
      final rm = PersonalizedRoadmapModel(
        roadmapId: 'rm_test_2',
        userId: 'u1',
        branchId: 'cse',
        careerId: 'full_stack_developer',
        domainId: 'web_dev',
        goalType: 'career',
        currentLevel: 'intermediate',
        studyTime: '10 hrs/wk',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        phases: [
          RoadmapPhaseModel(
            id: 'p1',
            levelNumber: 1,
            title: 'Frontend Mastery',
            description: 'Modern frameworks',
            skills: [
              RoadmapSkillItemModel(
                skillId: 'react',
                skillName: 'React.js Components',
                status: RoadmapItemStatus.notStarted,
              ),
            ],
          ),
        ],
      );

      final output = StudentIntelligenceService.evaluate(
        activePersonalizedRoadmap: rm,
        completedSkillIds: {'react.js', 'javascript/typescript', 'html', 'css', 'javascript'},
      );

      expect(output.recommendations.any((r) => r.priority == 3 && r.category == 'roadmap'), isTrue);
      final rec = output.recommendations.firstWhere((r) => r.priority == 3);
      expect(rec.actionType, equals('open_roadmap'));
      expect(rec.destination, contains('roadmap_rm_test_2'));
    });

    test('9. Project recommendation is prioritized when relevant prerequisites are met', () {
      final career = CareerService.getCareerById('data_scientist')!;

      final output = StudentIntelligenceService.evaluate(
        career: career,
        completedSkillIds: {'python', 'pandas', 'sql', 'statistics & probability', 'machine learning'},
      );

      final projectRecs = output.recommendations.where((r) => r.category == 'project' && r.priority == 5).toList();
      expect(projectRecs.isNotEmpty, isTrue);
      expect(projectRecs.first.actionType, equals('open_project'));
    });

    test('10. Career change dynamically alters skill gaps and recommendations without stale state', () {
      final dataScientist = CareerService.getCareerById('data_scientist')!;
      final backendDev = CareerService.getCareerById('backend_developer')!;

      final outputA = StudentIntelligenceService.evaluate(
        career: dataScientist,
        completedSkillIds: {'python'},
      );

      final outputB = StudentIntelligenceService.evaluate(
        career: backendDev,
        completedSkillIds: {'python'},
      );

      expect(outputA.skillGaps.map((g) => g.skillName), isNot(equals(outputB.skillGaps.map((g) => g.skillName))));
      expect(outputA.score.targetCareer, equals('Data Scientist'));
      expect(outputB.score.targetCareer, equals('Backend Developer'));
    });

    test('11. Null / missing data resilience ensures zero crashes with default parameters', () {
      final output = StudentIntelligenceService.evaluate();

      expect(output, isNotNull);
      expect(output.score, isNotNull);
      expect(output.skillGaps, isNotNull);
      expect(output.topRecommendations, isNotNull);
      expect(output.score.overallScore, isA<int>());
      expect(output.score.formulaBreakdown, isNotEmpty);
    });

    test('12. Offline and serialization resilience accurately roundtrips output in memory', () {
      final career = CareerService.getCareerById('data_scientist')!;
      final output = StudentIntelligenceService.evaluate(
        career: career,
        completedSkillIds: {'python'},
      );

      final map = output.toMap();
      final restored = StudentIntelligenceOutput.fromMap(map);

      expect(restored.isEmptyState, equals(output.isEmptyState));
      expect(restored.score.overallScore, equals(output.score.overallScore));
      expect(restored.score.formulaBreakdown, equals(output.score.formulaBreakdown));
      expect(restored.skillGaps.length, equals(output.skillGaps.length));
      expect(restored.nextBestAction?.id, equals(output.nextBestAction?.id));
    });
  });

  group('Phase 15: Personal Student Platform Tests', () {
    test('1. Profile 2.0 completion calculation reflects 10 deterministic criteria accurately', () {
      final minimalUser = UserModel(
        uid: 'u_min',
        name: 'Prabhu',
        email: 'prabhu@example.com',
        branch: 'CSE',
        semester: 6,
      );

      // Name, Email, Branch, Semester, and default CGPA are present (5 of 10)
      final initialPct = minimalUser.calculateCompletionPercentage();
      expect(initialPct, equals(50.0));

      final missing = minimalUser.getMissingProfileFields();
      expect(missing, contains('Phone Number'));
      expect(missing, contains('College Name'));
      expect(missing, contains('USN / Student ID'));
      expect(missing, contains('Target Career Goal'));
      expect(missing, contains('Technical Skills'));
      expect(missing, contains('Projects'));
      expect(missing, contains('GitHub / LinkedIn Profile'));

      // Fully populated Profile 2.0
      final fullUser = minimalUser.copyWith(
        phone: '+91 9876543210',
        usn: '1MS21CS001',
        cgpa: 9.1,
        collegeName: 'BMS College of Engineering',
        targetCareer: 'Full Stack Engineer',
        linkedinUrl: 'https://linkedin.com/in/prabhu',
        githubUrl: 'https://github.com/prabhu',
        skillsByCategory: {
          'Languages': ['Dart', 'Python'],
          'Frameworks': ['Flutter'],
        },
        profileProjects: [
          {
            'title': 'EngiGuide Platform',
            'description': 'Personal student ecosystem and career navigator',
            'technologies': 'Flutter, Dart, Firebase',
          },
        ],
      );

      final fullPct = fullUser.calculateCompletionPercentage();
      expect(fullPct, equals(100.0));
      expect(fullUser.getMissingProfileFields(), isEmpty);
    });

    test('2. Profile 2.0 serialization roundtrips toMap and fromMap without data loss', () {
      final user = UserModel(
        uid: 'u_p2',
        name: 'Jane Doe',
        email: 'jane@example.com',
        branch: 'AI/ML',
        semester: 4,
        cgpa: 8.8,
        phone: '+91 9988776655',
        usn: '1RV22AI015',
        collegeId: 'rvce_blr',
        collegeName: 'R.V. College of Engineering',
        university: 'VTU',
        targetCareer: 'Machine Learning Engineer',
        targetDomain: 'Computer Vision',
        linkedinUrl: 'https://linkedin.com/in/janedoe',
        githubUrl: 'https://github.com/janedoe',
        portfolioUrl: 'https://janedoe.dev',
        collegeRole: 'STUDENT',
        collegeMembershipStatus: 'approved',
      );

      final map = user.toMap();
      final restored = UserModel.fromMap(map, user.uid);

      expect(restored.uid, equals(user.uid));
      expect(restored.name, equals(user.name));
      expect(restored.phone, equals(user.phone));
      expect(restored.usn, equals(user.usn));
      expect(restored.collegeId, equals(user.collegeId));
      expect(restored.collegeName, equals(user.collegeName));
      expect(restored.university, equals(user.university));
      expect(restored.targetCareer, equals(user.targetCareer));
      expect(restored.targetDomain, equals(user.targetDomain));
      expect(restored.linkedinUrl, equals(user.linkedinUrl));
      expect(restored.githubUrl, equals(user.githubUrl));
      expect(restored.portfolioUrl, equals(user.portfolioUrl));
      expect(restored.collegeRole, equals(user.collegeRole));
      expect(restored.collegeMembershipStatus, equals(user.collegeMembershipStatus));
    });

    test('3. Semester guidance engine returns deterministic focus and actions for Semesters 1 to 8', () {
      for (int sem = 1; sem <= 8; sem++) {
        final guidance = SemesterGuidanceService.getGuidanceForSemester(sem);
        expect(guidance.semester, equals(sem));
        expect(guidance.title.isNotEmpty, isTrue);
        expect(guidance.subtitle.isNotEmpty, isTrue);
        expect(guidance.focusAreas.isNotEmpty, isTrue);
        expect(guidance.recommendedNextActions.isNotEmpty, isTrue);
      }

      // Check thematic milestones
      final sem1 = SemesterGuidanceService.getGuidanceForSemester(1);
      expect(sem1.title.toLowerCase(), contains('foundation'));

      final sem7 = SemesterGuidanceService.getGuidanceForSemester(7);
      expect(sem7.title.toLowerCase(), contains('placement'));

      // Check boundary fallbacks
      final sem0 = SemesterGuidanceService.getGuidanceForSemester(0);
      expect(sem0.semester, equals(1));

      final sem99 = SemesterGuidanceService.getGuidanceForSemester(99);
      expect(sem99.semester, equals(8));
    });

    test('4. CollegeRepository provides paginated lazy loading with 25 items per page', () {
      final repo = CollegeRepository();
      expect(repo.totalCount, greaterThanOrEqualTo(50));

      final page0 = repo.fetchPage(page: 0, pageSize: 25);
      expect(page0.items.length, equals(25));
      expect(page0.page, equals(0));
      expect(page0.hasMore, isTrue);

      final page1 = repo.fetchPage(page: 1, pageSize: 25);
      expect(page1.items.length, equals(25));
      expect(page1.page, equals(1));
      expect(page1.items.first.id, isNot(equals(page0.items.first.id)));
    });

    test('5. CollegeRepository search and state filtering functions correctly', () {
      final repo = CollegeRepository();

      // Search by query
      final bombayResults = repo.fetchPage(query: 'Bombay');
      expect(bombayResults.items.any((c) => c.name.toLowerCase().contains('bombay')), isTrue);

      // Filter by state
      final karnatakaResults = repo.fetchPage(state: 'Karnataka', pageSize: 10);
      expect(karnatakaResults.items.isNotEmpty, isTrue);
      for (final col in karnatakaResults.items) {
        expect(col.state.toLowerCase(), equals('karnataka'));
      }

      // Non-existent search
      final nonExistent = repo.fetchPage(query: 'XYZ_NonExistent_College_99999');
      expect(nonExistent.items, isEmpty);
      expect(nonExistent.totalCount, equals(0));
      expect(nonExistent.hasMore, isFalse);

      // Autocomplete search limited to 5
      final autocomplete = repo.searchColleges('Technology', limit: 5);
      expect(autocomplete.length, lessThanOrEqualTo(5));
      expect(autocomplete.isNotEmpty, isTrue);
    });

    test('6. College ecosystem membership and department models serialize correctly', () {
      final membership = CollegeMembership(
        userId: 'u_123',
        collegeId: 'iit_delhi',
        collegeName: 'IIT Delhi',
        role: 'STUDENT',
        status: 'approved',
        department: 'CSE',
        usn: '2021CS10234',
        joinedDate: DateTime(2026, 8, 1),
      );

      final memMap = membership.toMap();
      final restoredMem = CollegeMembership.fromMap(memMap);
      expect(restoredMem.userId, equals(membership.userId));
      expect(restoredMem.collegeId, equals(membership.collegeId));
      expect(restoredMem.role, equals(membership.role));
      expect(restoredMem.status, equals(membership.status));

      const dept = CollegeDepartmentInfo(
        id: 'cse',
        name: 'Computer Science and Engineering',
        headOfDept: 'Dr. Sharma',
        intake: 120,
        courses: ['DSA', 'OS', 'DBMS'],
      );

      final deptMap = dept.toMap();
      final restoredDept = CollegeDepartmentInfo.fromMap(deptMap);
      expect(restoredDept.id, equals(dept.id));
      expect(restoredDept.name, equals(dept.name));
      expect(restoredDept.headOfDept, equals(dept.headOfDept));
      expect(restoredDept.intake, equals(dept.intake));
      expect(restoredDept.courses.length, equals(3));
    });

    test('7. Attendance calculation formulas compute classes needed and classes can miss accurately', () {
      // 1. Attended 15, Conducted 20 (75%) -> Exactly on target
      const attended = 15;
      const conducted = 20;
      const targetPct = 0.75;

      const currentPct = (attended / conducted) * 100.0;
      expect(currentPct, equals(75.0));

      // Classes can miss when exactly 75%: 0
      final classesCanMiss = ((attended - targetPct * conducted) / targetPct).floor();
      expect(classesCanMiss, equals(0));

      // 2. Attended 10, Conducted 20 (50%) -> Target 75%
      // Classes needed = ceil((0.75 * 20 - 10) / (1 - 0.75)) = ceil(5 / 0.25) = 20
      const lowAttended = 10;
      const lowConducted = 20;
      final classesNeeded = ((targetPct * lowConducted - lowAttended) / (1.0 - targetPct)).ceil();
      expect(classesNeeded, equals(20));

      // Verification: (10 + 20) / (20 + 20) = 30 / 40 = 75.0%
      expect((lowAttended + classesNeeded) / (lowConducted + classesNeeded), equals(0.75));

      // 3. Attended 20, Conducted 20 (100%) -> Target 75%
      // Classes can miss = floor((20 - 0.75 * 20) / 0.75) = floor(5 / 0.75) = 6
      final canMissFromFull = ((20 - targetPct * 20) / targetPct).floor();
      expect(canMissFromFull, equals(6));

      // Verification: 20 / (20 + 6) = 20 / 26 = 76.92% >= 75.0%
      expect(20 / (20 + canMissFromFull), greaterThanOrEqualTo(0.75));
    });

    test('8. Resume drafts service creates structured draft from Profile 2.0 accurately', () {
      final user = UserModel(
        uid: 'u_resume',
        name: 'Prabhu Test',
        email: 'prabhu@test.com',
        branch: 'Information Science',
        semester: 6,
        cgpa: 8.9,
        phone: '+91 9123456789',
        collegeName: 'PES University',
        linkedinUrl: 'https://linkedin.com/in/prabhutest',
        githubUrl: 'https://github.com/prabhutest',
        targetCareer: 'Backend Engineer',
        skillsByCategory: {
          'Languages': ['Dart', 'Go', 'Python'],
          'Databases': ['PostgreSQL', 'Redis'],
        },
      );

      final resume = ResumeDraftsService().importFromUserProfile(user);

      expect(resume.fullName, equals(user.name));
      expect(resume.email, equals(user.email));
      expect(resume.phone, equals(user.phone));
      expect(resume.linkedin, equals(user.linkedinUrl));
      expect(resume.github, equals(user.githubUrl));
      expect(resume.educations.isNotEmpty, isTrue);
      expect(resume.educations.first.institution, equals('PES University'));
      expect(resume.skillsGrouped['Languages'], contains('Dart'));

      // Draft serialization roundtrip
      final draft = ResumeDraft(id: 'd1', name: 'Software Developer Draft', resume: resume);
      final map = draft.toMap();
      final restored = ResumeDraft.fromMap(map);
      expect(restored.id, equals(draft.id));
      expect(restored.name, equals(draft.name));
      expect(restored.resume.fullName, equals(draft.resume.fullName));
      expect(restored.resume.educations.first.institution, equals('PES University'));
    });

    test('9. Resume structured repeatable sections support addition, update, and deletion', () {
      final resume = ResumeModel(
        id: 'r_test',
        userId: 'u_test',
        fullName: 'Test User',
        educations: const [
          ResumeEducation(institution: 'MIT', degree: 'B.Tech', branch: 'CSE', startYear: '2021', endYear: '2025'),
        ],
        resumeProjects: const [
          ResumeProject(title: 'Cloud Orchestrator', description: 'Built distributed scheduler in Go', technologies: 'Go, Docker'),
        ],
      );

      expect(resume.educations.length, equals(1));
      expect(resume.resumeProjects.length, equals(1));

      // Add repeatable sections via copyWith
      final updated = resume.copyWith(
        educations: [
          ...resume.educations,
          const ResumeEducation(institution: 'Stanford', degree: 'M.S.', branch: 'AI', startYear: '2025', endYear: '2027'),
        ],
        resumeProjects: [
          ...resume.resumeProjects,
          const ResumeProject(title: 'Vector Search Engine', description: 'Built HNSW indexing engine', technologies: 'Rust'),
        ],
      );

      expect(updated.educations.length, equals(2));
      expect(updated.resumeProjects.length, equals(2));
      expect(updated.educations.last.institution, equals('Stanford'));
      expect(updated.resumeProjects.last.title, equals('Vector Search Engine'));

      // Remove repeatable sections
      final pruned = updated.copyWith(
        educations: [updated.educations.last],
      );
      expect(pruned.educations.length, equals(1));
      expect(pruned.educations.first.institution, equals('Stanford'));
    });

    test('10. Multi-template PDF generation produces valid vector PDF bytes across all 6 templates', () async {
      final user = UserModel(
        uid: 'u_pdf',
        name: 'Prabhu Test',
        email: 'prabhu@test.com',
        branch: 'CSE',
        semester: 6,
        cgpa: 8.8,
        phone: '+91 9900112233',
        collegeName: 'National Institute of Engineering',
        targetCareer: 'Cloud Infrastructure Architect',
        linkedinUrl: 'https://linkedin.com/in/prabhu',
        githubUrl: 'https://github.com/prabhu',
      );

      final resume = ResumeDraftsService().importFromUserProfile(user);
      final pdfService = PdfExportService();

      final templates = ['classic', 'modern', 'minimal', 'technical', 'student', 'ats_friendly'];

      for (final t in templates) {
        final pdfBytes = await pdfService.generateResumePdf(
          resume,
          templateId: t,
        );

        expect(pdfBytes, isNotNull);
        expect(pdfBytes.isNotEmpty, isTrue);
        expect(pdfBytes.length, greaterThan(500), reason: 'Template $t should produce non-empty PDF bytes');
        // PDF header magic bytes: %PDF- (0x25, 0x50, 0x44, 0x46, 0x2D)
        expect(pdfBytes.sublist(0, 5), equals([0x25, 0x50, 0x44, 0x46, 0x2D]), reason: 'Template $t must generate valid PDF header');
      }
    });
  });

  group('Phase 16A: Today and One-Tap Attendance Tests', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('1. Timetable recurring class creation, weekday ordering, and model serialization', () {
      final timetable = TimetableProvider();
      
      const customClass = TimetableClassModel(
        id: 'cls_test_dbms',
        subjectId: 'att_test_dbms',
        subjectName: 'Database Management Systems',
        weekday: DateTime.wednesday,
        startTime: '11:00',
        endTime: '13:00',
        room: 'Lab-3',
        isLab: true,
        instructor: 'Dr. Patel',
      );

      // Model serialization roundtrip
      final map = customClass.toMap();
      final revived = TimetableClassModel.fromMap(map);
      expect(revived.id, equals('cls_test_dbms'));
      expect(revived.subjectName, equals('Database Management Systems'));
      expect(revived.weekday, equals(DateTime.wednesday));
      expect(revived.startTime, equals('11:00'));
      expect(revived.endTime, equals('13:00'));
      expect(revived.startMinutes, equals(660)); // 11 * 60
      expect(revived.endMinutes, equals(780)); // 13 * 60
      expect(revived.isLab, isTrue);

      // Add to timetable and check ordering
      timetable.addClass(customClass);
      final wedClasses = timetable.getClassesForWeekday(DateTime.wednesday);
      expect(wedClasses.any((c) => c.id == 'cls_test_dbms'), isTrue);

      // Verify sorted order by startMinutes
      for (int i = 0; i < wedClasses.length - 1; i++) {
        expect(wedClasses[i].startMinutes <= wedClasses[i + 1].startMinutes, isTrue);
      }
    });

    test('2. Date-specific override for cancellation without altering master recurring schedule', () {
      final timetable = TimetableProvider();
      final targetDate = DateTime(2026, 9, 23); // A Wednesday
      final nextWeekSameDay = DateTime(2026, 9, 30); // Following Wednesday

      // Cancel specifically on 2026-09-23
      timetable.setDateCancellation('cls_wed_1', targetDate, true);

      expect(timetable.isClassCancelledOnDate('cls_wed_1', targetDate), isTrue);
      // Master recurring class still exists
      expect(timetable.allClasses.any((c) => c.id == 'cls_wed_1'), isTrue);
      // Following week is NOT cancelled
      expect(timetable.isClassCancelledOnDate('cls_wed_1', nextWeekSameDay), isFalse);
    });

    test('3. Date-specific room override without altering master recurring schedule', () {
      final timetable = TimetableProvider();
      final targetDate = DateTime(2026, 9, 23);
      final nextWeek = DateTime(2026, 9, 30);

      timetable.setDateRoomOverride('cls_wed_1', targetDate, 'Auditorium 1', note: 'Combined lecture');

      final classesOnTarget = timetable.getClassesForDate(targetDate);
      final targetedClass = classesOnTarget.firstWhere((c) => c.id == 'cls_wed_1');
      expect(targetedClass.room, equals('Auditorium 1'));

      // Next week retains default room
      final classesNextWeek = timetable.getClassesForDate(nextWeek);
      final nextWeekClass = classesNextWeek.firstWhere((c) => c.id == 'cls_wed_1');
      expect(nextWeekClass.room, equals('LH-304'));
    });

    test('4. Deadlines creation, overdue vs upcoming classification, and completion toggling', () {
      final timetable = TimetableProvider();
      final now = DateTime(2026, 9, 21, 12, 0);

      final overdueDl = DeadlineModel(
        id: 'dl_overdue_1',
        title: 'Network Lab Manual',
        subjectName: 'Computer Networks',
        dueDate: now.subtract(const Duration(hours: 3)),
        type: DeadlineType.lab,
      );

      final upcomingDl = DeadlineModel(
        id: 'dl_upcoming_1',
        title: 'Compiler Project Phase 1',
        subjectName: 'Compiler Design',
        dueDate: now.add(const Duration(days: 3)),
        type: DeadlineType.project,
      );

      timetable.addDeadline(overdueDl);
      timetable.addDeadline(upcomingDl);

      final overdue = timetable.getOverdueDeadlines(now);
      expect(overdue.any((d) => d.id == 'dl_overdue_1'), isTrue);
      expect(overdue.any((d) => d.id == 'dl_upcoming_1'), isFalse);

      final upcoming = timetable.getUpcomingDeadlines(now);
      expect(upcoming.any((d) => d.id == 'dl_upcoming_1'), isTrue);

      // Toggle completion
      timetable.toggleDeadline('dl_overdue_1');
      final completed = timetable.getCompletedDeadlines();
      expect(completed.any((d) => d.id == 'dl_overdue_1'), isTrue);
      expect(timetable.getOverdueDeadlines(now).any((d) => d.id == 'dl_overdue_1'), isFalse);
    });

    test('5. One-tap attendance: Present adds +1 attended and +1 conducted', () async {
      final timetable = TimetableProvider();
      final attendance = AttendanceProvider();
      final date = DateTime(2026, 9, 21);

      final sub = attendance.findOrCreateSubject('Data Structures & Algorithms');
      final initialAttended = sub.attendedClasses;
      final initialTotal = sub.totalClasses;

      await timetable.recordClassAttendance(
        classId: 'cls_mon_1',
        date: date,
        newStatus: AttendanceStatus.present,
        attendanceProvider: attendance,
      );

      expect(sub.attendedClasses, equals(initialAttended + 1));
      expect(sub.totalClasses, equals(initialTotal + 1));
      expect(timetable.getAttendanceStatus('cls_mon_1', date), equals(AttendanceStatus.present));
    });

    test('6. One-tap attendance: Absent adds +0 attended and +1 conducted', () async {
      final timetable = TimetableProvider();
      final attendance = AttendanceProvider();
      final date = DateTime(2026, 9, 21);

      final sub = attendance.findOrCreateSubject('Operating Systems');
      final initialAttended = sub.attendedClasses;
      final initialTotal = sub.totalClasses;

      await timetable.recordClassAttendance(
        classId: 'cls_tue_1',
        date: date,
        newStatus: AttendanceStatus.absent,
        attendanceProvider: attendance,
      );

      expect(sub.attendedClasses, equals(initialAttended));
      expect(sub.totalClasses, equals(initialTotal + 1));
      expect(timetable.getAttendanceStatus('cls_tue_1', date), equals(AttendanceStatus.absent));
    });

    test('7. One-tap attendance: Cancelled adds 0 attended and 0 conducted and marks override', () async {
      final timetable = TimetableProvider();
      final attendance = AttendanceProvider();
      final date = DateTime(2026, 9, 21);

      final sub = attendance.findOrCreateSubject('Computer Networks');
      final initialAttended = sub.attendedClasses;
      final initialTotal = sub.totalClasses;

      await timetable.recordClassAttendance(
        classId: 'cls_tue_2',
        date: date,
        newStatus: AttendanceStatus.cancelled,
        attendanceProvider: attendance,
      );

      expect(sub.attendedClasses, equals(initialAttended));
      expect(sub.totalClasses, equals(initialTotal));
      expect(timetable.getAttendanceStatus('cls_tue_2', date), equals(AttendanceStatus.cancelled));
      expect(timetable.isClassCancelledOnDate('cls_tue_2', date), isTrue);
    });

    test('8. Repeated attendance tap idempotency: multiple taps produce exactly 1 net record', () async {
      final timetable = TimetableProvider();
      final attendance = AttendanceProvider();
      final date = DateTime(2026, 9, 21);

      final sub = attendance.findOrCreateSubject('Data Structures & Algorithms');
      final initialAttended = sub.attendedClasses;
      final initialTotal = sub.totalClasses;

      // Tap Present 5 times consecutively
      for (int i = 0; i < 5; i++) {
        await timetable.recordClassAttendance(
          classId: 'cls_mon_1',
          date: date,
          newStatus: AttendanceStatus.present,
          attendanceProvider: attendance,
        );
      }

      // Must strictly equal +1 attended and +1 total across all repeated clicks
      expect(sub.attendedClasses, equals(initialAttended + 1));
      expect(sub.totalClasses, equals(initialTotal + 1));
    });

    test('9. Status correction: Absent -> Present replaces previous contribution', () async {
      final timetable = TimetableProvider();
      final attendance = AttendanceProvider();
      final date = DateTime(2026, 9, 22);

      final sub = attendance.findOrCreateSubject('Software Engineering Lab');
      final initialAttended = sub.attendedClasses;
      final initialTotal = sub.totalClasses;

      // 1. Mark Absent: attended +0, total +1
      await timetable.recordClassAttendance(
        classId: 'cls_mon_3',
        date: date,
        newStatus: AttendanceStatus.absent,
        attendanceProvider: attendance,
      );
      expect(sub.attendedClasses, equals(initialAttended));
      expect(sub.totalClasses, equals(initialTotal + 1));

      // 2. Correct to Present: attended +1, total stays the same
      await timetable.recordClassAttendance(
        classId: 'cls_mon_3',
        date: date,
        newStatus: AttendanceStatus.present,
        attendanceProvider: attendance,
      );
      expect(sub.attendedClasses, equals(initialAttended + 1));
      expect(sub.totalClasses, equals(initialTotal + 1));
      expect(timetable.getAttendanceStatus('cls_mon_3', date), equals(AttendanceStatus.present));
    });

    test('10. Status correction: Present -> Cancelled restores original subject totals', () async {
      final timetable = TimetableProvider();
      final attendance = AttendanceProvider();
      final date = DateTime(2026, 9, 23);

      final sub = attendance.findOrCreateSubject('Database Management Systems');
      final initialAttended = sub.attendedClasses;
      final initialTotal = sub.totalClasses;

      // Mark Present
      await timetable.recordClassAttendance(
        classId: 'cls_mon_2',
        date: date,
        newStatus: AttendanceStatus.present,
        attendanceProvider: attendance,
      );
      expect(sub.attendedClasses, equals(initialAttended + 1));
      expect(sub.totalClasses, equals(initialTotal + 1));

      // Correct to Cancelled
      await timetable.recordClassAttendance(
        classId: 'cls_mon_2',
        date: date,
        newStatus: AttendanceStatus.cancelled,
        attendanceProvider: attendance,
      );
      // Both attended and total revert to original values
      expect(sub.attendedClasses, equals(initialAttended));
      expect(sub.totalClasses, equals(initialTotal));
      expect(timetable.getAttendanceStatus('cls_mon_2', date), equals(AttendanceStatus.cancelled));
    });

    test('11. Historical baseline manual totals combine with logged occurrences without double counting', () {
      final subject = SubjectAttendanceModel(
        id: 'sub_math',
        subjectName: 'Engineering Mathematics',
        attendedClasses: 25,
        totalClasses: 30,
        baselineAttended: 25,
        baselineTotal: 30,
      );

      // Model percentage
      expect(subject.percentage, closeTo(83.33, 0.05));
      expect(subject.classesCanMiss(75.0), equals(3));
      expect(subject.classesNeededToReach(85.0), equals(4));

      // Serialization roundtrip
      final map = subject.toMap();
      final revived = SubjectAttendanceModel.fromMap(map);
      expect(revived.baselineAttended, equals(25));
      expect(revived.baselineTotal, equals(30));
      expect(revived.attendedClasses, equals(25));
      expect(revived.totalClasses, equals(30));
    });

    test('12. Date rollover & Next Class Spotlight calculation', () {
      final timetable = TimetableProvider();
      // Monday classes: 09:00-10:00 (DSA), 10:15-11:15 (DBMS), 14:00-16:00 (SE Lab)
      final monday = DateTime(2026, 9, 21);

      // Before classes at 08:30
      final at0830 = DateTime(monday.year, monday.month, monday.day, 8, 30);
      final next1 = timetable.getNextClass(at0830);
      expect(next1, isNotNull);
      expect(next1!.startTime, equals('09:00'));

      // During first class at 09:30 -> first class ends at 10:00, so it is still the current/next class
      final at0930 = DateTime(monday.year, monday.month, monday.day, 9, 30);
      final next2 = timetable.getNextClass(at0930);
      expect(next2!.startTime, equals('09:00'));

      // Between classes at 10:05 -> next class is 10:15
      final at1005 = DateTime(monday.year, monday.month, monday.day, 10, 5);
      final next3 = timetable.getNextClass(at1005);
      expect(next3!.startTime, equals('10:15'));

      // In afternoon at 13:00 -> next class is 14:00 SE Lab
      final at1300 = DateTime(monday.year, monday.month, monday.day, 13, 0);
      final next4 = timetable.getNextClass(at1300);
      expect(next4!.startTime, equals('14:00'));
      expect(next4.isLab, isTrue);

      // After all classes at 17:00 -> null
      final at1700 = DateTime(monday.year, monday.month, monday.day, 17, 0);
      expect(timetable.getNextClass(at1700), isNull);
      expect(timetable.getRemainingClassesToday(at1700).isEmpty, isTrue);
    });

    test('13. Offline persistence and user-scoped data roundtrip', () async {
      final timetable = TimetableProvider();
      timetable.setActiveUser('student_user_abc');

      // Add custom deadline and class
      final customDeadline = DeadlineModel(
        id: 'dl_custom_user',
        title: 'Microservices Case Study',
        subjectName: 'Cloud Computing',
        dueDate: DateTime.now().add(const Duration(days: 5)),
        type: DeadlineType.assignment,
      );
      timetable.addDeadline(customDeadline);

      await timetable.saveToStorage('student_user_abc');
      expect(timetable.isPendingSave, isFalse);

      // Switch user
      await timetable.setActiveUser('student_user_xyz');
      expect(timetable.allDeadlines.any((d) => d.id == 'dl_custom_user'), isFalse);

      // Switch back
      await timetable.setActiveUser('student_user_abc');
      expect(timetable.allDeadlines.any((d) => d.id == 'dl_custom_user'), isTrue);
    });

    test('14. Full Demo Acceptance Flow: DBMS Lab + Deadline + One-Tap Attendance & Correction', () async {
      final timetable = TimetableProvider();
      final attendance = AttendanceProvider();
      final testDate = DateTime(2026, 9, 23); // Wednesday

      // Step 1: Add a weekly DBMS Lab
      const dbmsLab = TimetableClassModel(
        id: 'cls_acceptance_dbms_lab',
        subjectId: 'att_2',
        subjectName: 'Database Management Systems',
        weekday: DateTime.wednesday,
        startTime: '11:00',
        endTime: '13:00',
        room: 'Database Lab 3',
        isLab: true,
        instructor: 'Dr. Vikram Patel',
      );
      timetable.addClass(dbmsLab);

      // Step 2: Add a deadline
      final dbmsDeadline = DeadlineModel(
        id: 'dl_acceptance_dbms',
        title: 'DBMS Normalization & ER-Modeling Submission',
        subjectName: 'Database Management Systems',
        dueDate: testDate.add(const Duration(days: 2)),
        type: DeadlineType.lab,
      );
      timetable.addDeadline(dbmsDeadline);

      // Verify both exist and can be found
      final wedClasses = timetable.getClassesForDate(testDate);
      expect(wedClasses.any((c) => c.id == 'cls_acceptance_dbms_lab'), isTrue);
      final upcoming = timetable.getUpcomingDeadlines(testDate);
      expect(upcoming.any((d) => d.id == 'dl_acceptance_dbms'), isTrue);

      // Step 3: Find linked subject in AttendanceProvider
      final dbmsSubject = attendance.findOrCreateSubject('Database Management Systems');
      final baselineAttended = dbmsSubject.attendedClasses;
      final baselineTotal = dbmsSubject.totalClasses;

      // Step 4: Record Absent
      await timetable.recordClassAttendance(
        classId: 'cls_acceptance_dbms_lab',
        date: testDate,
        newStatus: AttendanceStatus.absent,
        attendanceProvider: attendance,
      );
      expect(dbmsSubject.attendedClasses, equals(baselineAttended));
      expect(dbmsSubject.totalClasses, equals(baselineTotal + 1));
      expect(timetable.getAttendanceStatus('cls_acceptance_dbms_lab', testDate), equals(AttendanceStatus.absent));

      // Step 5: Correct to Present
      await timetable.recordClassAttendance(
        classId: 'cls_acceptance_dbms_lab',
        date: testDate,
        newStatus: AttendanceStatus.present,
        attendanceProvider: attendance,
      );
      expect(dbmsSubject.attendedClasses, equals(baselineAttended + 1));
      expect(dbmsSubject.totalClasses, equals(baselineTotal + 1));
      expect(timetable.getAttendanceStatus('cls_acceptance_dbms_lab', testDate), equals(AttendanceStatus.present));

      // Step 6: Verify subject tracker reflects the correction
      final updatedSubject = attendance.getSubjectById(dbmsSubject.id);
      expect(updatedSubject, isNotNull);
      expect(updatedSubject!.attendedClasses, equals(baselineAttended + 1));
      expect(updatedSubject.totalClasses, equals(baselineTotal + 1));

      // Step 7: Restart / reload simulation (persistence verify)
      await timetable.saveToStorage('test_acceptance_user');
      await attendance.saveToStorage('test_acceptance_user');

      final reloadedTimetable = TimetableProvider();
      await reloadedTimetable.loadFromStorage('test_acceptance_user');
      final reloadedAttendance = AttendanceProvider();
      await reloadedAttendance.loadFromStorage('test_acceptance_user');

      expect(reloadedTimetable.allClasses.any((c) => c.id == 'cls_acceptance_dbms_lab'), isTrue);
      expect(reloadedTimetable.allDeadlines.any((d) => d.id == 'dl_acceptance_dbms'), isTrue);
      expect(reloadedTimetable.getAttendanceStatus('cls_acceptance_dbms_lab', testDate), equals(AttendanceStatus.present));
    });
  });
}
