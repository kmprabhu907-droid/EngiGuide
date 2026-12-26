import '../models/personalized_roadmap_model.dart';
import 'branch_service.dart';
import 'career_service.dart';
import 'skill_service.dart';

class RoadmapService {
  /// Generates a tailored 6-level personalized roadmap from student inputs
  static PersonalizedRoadmapModel generatePersonalizedRoadmap({
    required String userId,
    required String branchId,
    required String currentLevel, // Beginner, Intermediate, Advanced
    required String careerId,
    required String domainId,
    required String goalType,
    required String studyTime,
    List<String> knownSkills = const [],
  }) {
    final cleanKnown = knownSkills.map((s) => s.toLowerCase().trim()).toSet();

    final branch = BranchService.getBranchById(branchId);
    final career = CareerService.getCareerById(careerId);
    final domain = CareerService.getDomainById(domainId);

    final allSkills = SkillService.getAllSkills();

    // ----------------------------------------------------
    // LEVEL 1: FOUNDATION (Programming, DSA, Git, CLI)
    // ----------------------------------------------------
    final List<RoadmapSkillItemModel> level1Skills = [];

    // Language selection based on branch & career
    String baseLang = 'python';
    String baseLangName = 'Python Programming';
    if (branchId.toLowerCase().contains('ece') || branchId.toLowerCase().contains('me') || branchId.toLowerCase().contains('embedded')) {
      baseLang = 'cpp';
      baseLangName = 'C++ Foundations';
    }

    final isLangKnown = cleanKnown.contains(baseLang) ||
        cleanKnown.contains(baseLangName.toLowerCase()) ||
        cleanKnown.contains('python') ||
        cleanKnown.contains('c++') ||
        cleanKnown.contains('java');

    level1Skills.add(
      RoadmapSkillItemModel(
        skillId: baseLang,
        skillName: baseLangName,
        status: isLangKnown ? RoadmapItemStatus.completed : RoadmapItemStatus.notStarted,
        priority: RoadmapPriority.high,
        estimatedHours: 25,
        prerequisites: const [],
        topics: [
          RoadmapTopicItemModel(id: 'l1_vars', title: 'Variables, Conditionals & Loops', isCompleted: isLangKnown),
          RoadmapTopicItemModel(id: 'l1_funcs', title: 'Functions, Scopes & Modularity', isCompleted: isLangKnown),
          RoadmapTopicItemModel(id: 'l1_oop', title: 'Object-Oriented Programming (OOP)', isCompleted: isLangKnown),
        ],
      ),
    );

    // Git & Version Control
    final isGitKnown = cleanKnown.contains('git') || cleanKnown.contains('github');
    level1Skills.add(
      RoadmapSkillItemModel(
        skillId: 'git',
        skillName: 'Git & GitHub Version Control',
        status: isGitKnown ? RoadmapItemStatus.completed : RoadmapItemStatus.notStarted,
        priority: RoadmapPriority.high,
        estimatedHours: 10,
        prerequisites: const [],
        topics: [
          RoadmapTopicItemModel(id: 'l1_git_cli', title: 'Git Commits, Branches & Merges', isCompleted: isGitKnown),
          RoadmapTopicItemModel(id: 'l1_git_pull', title: 'GitHub Remote Pull Requests & Conflicts', isCompleted: isGitKnown),
        ],
      ),
    );

    // Data Structures & Algorithms Foundations
    final isDsaKnown = cleanKnown.contains('dsa') || cleanKnown.contains('data structures');
    level1Skills.add(
      RoadmapSkillItemModel(
        skillId: 'dsa',
        skillName: 'Data Structures & Algorithmic Problem Solving',
        status: isDsaKnown ? RoadmapItemStatus.completed : RoadmapItemStatus.notStarted,
        priority: RoadmapPriority.high,
        estimatedHours: 40,
        prerequisites: [baseLangName],
        topics: [
          RoadmapTopicItemModel(id: 'l1_dsa_arrays', title: 'Arrays, Strings & Pointers', isCompleted: isDsaKnown),
          RoadmapTopicItemModel(id: 'l1_dsa_linked', title: 'Linked Lists, Stacks & Queues', isCompleted: isDsaKnown),
          RoadmapTopicItemModel(id: 'l1_dsa_sorting', title: 'Searching, Sorting & Big-O Complexity', isCompleted: isDsaKnown),
        ],
      ),
    );

    final phase1 = RoadmapPhaseModel(
      id: 'phase_foundation',
      levelNumber: 1,
      title: 'Level 1: Engineering Foundations',
      description: 'Master core programming, algorithm complexity, and version control discipline.',
      estimatedDuration: currentLevel == 'Advanced' ? '1 Week' : '3-4 Weeks',
      skills: level1Skills,
      milestones: [
        RoadmapMilestoneItemModel(
          id: 'm1_cli_project',
          title: 'Build a CLI Utility Application',
          description: 'Create and push a modular command-line tool with Git commits.',
          isCompleted: isLangKnown && isGitKnown,
        ),
      ],
    );

    // ----------------------------------------------------
    // LEVEL 2: CORE BRANCH TECHNICAL SKILLS
    // ----------------------------------------------------
    final List<RoadmapSkillItemModel> level2Skills = [];
    final branchName = branch?.shortName ?? 'Core Engineering';

    if (branchId.toLowerCase().contains('cse') || branchId.toLowerCase().contains('ise') || branchId.toLowerCase().contains('it') || branchId.toLowerCase().contains('data') || branchId.toLowerCase().contains('ai')) {
      // CS Core: Database & OS
      final isSqlKnown = cleanKnown.contains('sql') || cleanKnown.contains('database');
      level2Skills.add(
        RoadmapSkillItemModel(
          skillId: 'sql',
          skillName: 'Relational Database Design & SQL',
          status: isSqlKnown ? RoadmapItemStatus.completed : RoadmapItemStatus.notStarted,
          priority: RoadmapPriority.high,
          estimatedHours: 20,
          prerequisites: const ['Programming Foundations'],
          topics: [
            RoadmapTopicItemModel(id: 'l2_sql_queries', title: 'SQL Joins, Aggregations & Group By', isCompleted: isSqlKnown),
            RoadmapTopicItemModel(id: 'l2_sql_schema', title: 'Schema Normalization & Indexes', isCompleted: isSqlKnown),
          ],
        ),
      );

      level2Skills.add(
        RoadmapSkillItemModel(
          skillId: 'operating_systems',
          skillName: 'Operating Systems & Linux Command Line',
          status: RoadmapItemStatus.notStarted,
          priority: RoadmapPriority.medium,
          estimatedHours: 15,
          prerequisites: const [],
          topics: [
            RoadmapTopicItemModel(id: 'l2_os_process', title: 'Processes, Threads & Concurrency', isCompleted: false),
            RoadmapTopicItemModel(id: 'l2_os_memory', title: 'Memory Management & File Systems', isCompleted: false),
          ],
        ),
      );
    } else if (branchId.toLowerCase().contains('ece') || branchId.toLowerCase().contains('eee')) {
      // Electronics Core
      level2Skills.add(
        RoadmapSkillItemModel(
          skillId: 'embedded_c',
          skillName: 'Embedded C & Microcontroller Architecture',
          status: cleanKnown.contains('embedded c') ? RoadmapItemStatus.completed : RoadmapItemStatus.notStarted,
          priority: RoadmapPriority.high,
          estimatedHours: 30,
          prerequisites: const ['C++ Foundations'],
          topics: [
            RoadmapTopicItemModel(id: 'l2_emb_gpio', title: 'GPIO Registers & Interrupts', isCompleted: false),
            RoadmapTopicItemModel(id: 'l2_emb_buses', title: 'UART, I2C & SPI Serial Communication', isCompleted: false),
          ],
        ),
      );
    } else {
      // Mechanical / Civil / General Core
      level2Skills.add(
        RoadmapSkillItemModel(
          skillId: 'cad_design',
          skillName: 'Engineering Modeling & 3D CAD',
          status: cleanKnown.contains('cad') || cleanKnown.contains('solidworks') ? RoadmapItemStatus.completed : RoadmapItemStatus.notStarted,
          priority: RoadmapPriority.high,
          estimatedHours: 25,
          prerequisites: const [],
          topics: [
            RoadmapTopicItemModel(id: 'l2_cad_modeling', title: 'Parametric Part Modeling & Assembly', isCompleted: false),
            RoadmapTopicItemModel(id: 'l2_cad_drafting', title: 'GD&T Manufacturing Tolerances', isCompleted: false),
          ],
        ),
      );
    }

    final phase2 = RoadmapPhaseModel(
      id: 'phase_core',
      levelNumber: 2,
      title: 'Level 2: $branchName Core Technical Skills',
      description: 'Strengthen fundamental engineering discipline concepts and system architectures.',
      estimatedDuration: '3-4 Weeks',
      skills: level2Skills,
      milestones: [
        RoadmapMilestoneItemModel(
          id: 'm2_core_eval',
          title: 'Complete $branchName Technical Assessment',
          description: 'Solve core system architecture exercises and scenario challenges.',
          isCompleted: false,
        ),
      ],
    );

    // ----------------------------------------------------
    // LEVEL 3: CAREER & DOMAIN SPECIALIZATION
    // ----------------------------------------------------
    final List<RoadmapSkillItemModel> level3Skills = [];
    final targetCareerName = career?.name ?? 'Software Engineer';
    final targetDomainName = domain?.name ?? 'Software Engineering';

    if (career != null) {
      for (final reqSkill in career.requiredSkills) {
        final isKnown = cleanKnown.contains(reqSkill.toLowerCase().trim());
        final pScore = career.skillPriorityMatrix[reqSkill] ?? 4;
        final priority = pScore >= 5
            ? RoadmapPriority.high
            : (pScore >= 4 ? RoadmapPriority.medium : RoadmapPriority.optional);

        // Match with Phase 3 skill topics if available
        final matchedSkill = allSkills.firstWhere(
          (s) => s.title.toLowerCase().contains(reqSkill.toLowerCase()) ||
              reqSkill.toLowerCase().contains(s.title.toLowerCase()),
          orElse: () => allSkills.first,
        );

        final topics = matchedSkill.beginnerTopics.take(3).map((topicTitle) {
          return RoadmapTopicItemModel(
            id: 'top_${topicTitle.hashCode}',
            title: topicTitle,
            isCompleted: isKnown,
          );
        }).toList();

        level3Skills.add(
          RoadmapSkillItemModel(
            skillId: matchedSkill.id,
            skillName: reqSkill,
            status: isKnown ? RoadmapItemStatus.completed : RoadmapItemStatus.notStarted,
            priority: priority,
            estimatedHours: 25,
            prerequisites: career.careerPrerequisites,
            topics: topics.isNotEmpty
                ? topics
                : [
                    RoadmapTopicItemModel(id: 't_core_${reqSkill.hashCode}', title: 'Core $reqSkill Syntax & Patterns', isCompleted: isKnown),
                    RoadmapTopicItemModel(id: 't_adv_${reqSkill.hashCode}', title: 'Advanced $reqSkill Industry Workflows', isCompleted: isKnown),
                  ],
          ),
        );
      }
    }

    final phase3 = RoadmapPhaseModel(
      id: 'phase_specialization',
      levelNumber: 3,
      title: 'Level 3: $targetCareerName Specialization',
      description: 'Master industry-required tech stack for $targetCareerName in the $targetDomainName domain.',
      estimatedDuration: '4-6 Weeks',
      skills: level3Skills,
      milestones: [
        RoadmapMilestoneItemModel(
          id: 'm3_spec_eval',
          title: '$targetDomainName Tech Stack Proficiency',
          description: 'Demonstrate functional mastery of ${career?.programmingLanguages.take(2).join(' and ') ?? 'core tools'}.',
          isCompleted: false,
        ),
      ],
    );

    // ----------------------------------------------------
    // LEVEL 4: APPLIED PROJECTS
    // ----------------------------------------------------
    final recommendedProjectNames = career?.recommendedProjects ?? [
      'Interactive Full-Stack Web Application',
      'Data Analytics Dashboard with ETL Pipeline',
      'End-to-End Microservice with Automated Tests',
    ];

    final phase4 = RoadmapPhaseModel(
      id: 'phase_projects',
      levelNumber: 4,
      title: 'Level 4: Real-World Applied Projects',
      description: 'Build production-grade systems, clean architectures, and deployed applications.',
      estimatedDuration: '4-5 Weeks',
      skills: const [],
      projects: recommendedProjectNames,
      milestones: recommendedProjectNames.map((projTitle) {
        return RoadmapMilestoneItemModel(
          id: 'proj_${projTitle.hashCode}',
          title: projTitle,
          description: 'Design, code, test, and document $projTitle with live demo link.',
          isCompleted: false,
        );
      }).toList(),
    );

    // ----------------------------------------------------
    // LEVEL 5: PORTFOLIO & PERSONAL BRAND
    // ----------------------------------------------------
    final phase5 = RoadmapPhaseModel(
      id: 'phase_portfolio',
      levelNumber: 5,
      title: 'Level 5: Portfolio & Engineering Brand',
      description: 'Package your projects into high-impact GitHub documentation and modern resumes.',
      estimatedDuration: '2 Weeks',
      skills: const [],
      milestones: [
        RoadmapMilestoneItemModel(
          id: 'm5_github_readmes',
          title: 'Craft Comprehensive GitHub READMEs',
          description: 'Include architecture diagrams, live demo URLs, and installation steps.',
          isCompleted: false,
        ),
        RoadmapMilestoneItemModel(
          id: 'm5_resume_audit',
          title: 'ATS-Optimized Engineering Resume',
          description: 'Highlight measurable impact (metrics, latency, users) using ENGIGUIDE Resume guidelines.',
          isCompleted: false,
        ),
        RoadmapMilestoneItemModel(
          id: 'm5_portfolio_site',
          title: 'Deploy Personal Portfolio Website',
          description: 'Host an interactive developer portfolio showcasing your projects and contact links.',
          isCompleted: false,
        ),
      ],
    );

    // ----------------------------------------------------
    // LEVEL 6: INTERVIEW PREPARATION
    // ----------------------------------------------------
    final interviewTopics = career?.interviewTopics ?? [
      'Data Structures & Algorithmic Problem Solving',
      'System Architecture & Low-Level Design (LLD)',
      'Behavioral & STAR Method Interview Questions',
    ];

    final phase6 = RoadmapPhaseModel(
      id: 'phase_interview',
      levelNumber: 6,
      title: 'Level 6: Interview & Placement Preparation',
      description: 'Sharpen technical problem solving, system design mock interviews, and behavioral fluency.',
      estimatedDuration: '3-4 Weeks',
      skills: const [],
      milestones: [
        ...interviewTopics.map((topic) {
          return RoadmapMilestoneItemModel(
            id: 'int_${topic.hashCode}',
            title: topic,
            description: 'Practice high-frequency interview scenarios on $topic.',
            isCompleted: false,
          );
        }),
        RoadmapMilestoneItemModel(
          id: 'm6_mock_interview',
          title: 'Complete 2 Full-Length Mock Interviews',
          description: 'Simulate real industry interview constraints and time limits.',
          isCompleted: false,
        ),
      ],
    );

    return PersonalizedRoadmapModel(
      roadmapId: 'road_${DateTime.now().millisecondsSinceEpoch}',
      userId: userId,
      branchId: branchId,
      careerId: careerId,
      domainId: domainId,
      goalType: goalType,
      currentLevel: currentLevel,
      studyTime: studyTime,
      knownSkills: knownSkills,
      phases: [phase1, phase2, phase3, phase4, phase5, phase6],
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
  }

  /// Finds the immediate next incomplete item and rationale
  static Map<String, dynamic>? getNextBestAction(PersonalizedRoadmapModel roadmap) {
    for (final phase in roadmap.phases) {
      for (final skill in phase.skills) {
        for (final topic in skill.topics) {
          if (!topic.isCompleted) {
            return {
              'phaseTitle': phase.title,
              'skillId': skill.skillId,
              'skillName': skill.skillName,
              'topicTitle': topic.title,
              'reason': skill.prerequisites.isNotEmpty
                  ? 'Prerequisite for ${skill.skillName} specialization in ${roadmap.careerId.replaceAll('_', ' ')}.'
                  : 'Foundational concept required for ${phase.title}.',
            };
          }
        }
        if (!skill.isCompleted) {
          return {
            'phaseTitle': phase.title,
            'skillId': skill.skillId,
            'skillName': skill.skillName,
            'topicTitle': 'Complete ${skill.skillName} core milestones',
            'reason': 'Directly recommended for your ${roadmap.careerId.replaceAll('_', ' ')} career goal.',
          };
        }
      }

      for (final milestone in phase.milestones) {
        if (!milestone.isCompleted) {
          return {
            'phaseTitle': phase.title,
            'skillId': null,
            'skillName': phase.title,
            'topicTitle': milestone.title,
            'reason': milestone.description,
          };
        }
      }
    }

    return null;
  }
}
