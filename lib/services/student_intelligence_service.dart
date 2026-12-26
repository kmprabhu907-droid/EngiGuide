import '../models/student_recommendation_model.dart';
import '../models/user_model.dart';
import '../models/career_model.dart';
import '../models/roadmap_model.dart';
import '../models/personalized_roadmap_model.dart';
import '../models/subject_model.dart';
import '../models/project_model.dart';
import 'skill_service.dart';
import 'project_service.dart';

class StudentIntelligenceService {
  /// Evaluates real student state and generates deterministic recommendations,
  /// career gaps, roadmap progression, and transparent progress score.
  static StudentIntelligenceOutput evaluate({
    UserModel? user,
    CareerModel? career,
    Set<String> completedSkillIds = const {},
    List<CareerRoadmapModel> roadmaps = const [],
    PersonalizedRoadmapModel? activePersonalizedRoadmap,
    List<SubjectModel> subjects = const [],
    List<PortfolioProjectModel> portfolio = const [],
    List<String> weakTopicNames = const [],
    double dsaProgress = 0.0,
    List<ProjectModel>? projectsPool,
  }) {
    // 1. EMPTY STATE DETECTION
    final hasActiveCareer = career != null;
    final hasSkills = completedSkillIds.isNotEmpty;
    final hasPortfolio = portfolio.isNotEmpty;
    final hasSubjectProgress = subjects.any((s) => s.topics.any((t) => t.isCompleted));

    if (!hasActiveCareer && !hasSkills && !hasPortfolio && !hasSubjectProgress) {
      return _buildEmptyState(user);
    }

    // Normalized completed skills set (lowercase)
    final normalizedCompletedSkills = completedSkillIds.map((s) => s.toLowerCase().trim()).toSet();

    // 2. CAREER SKILL GAPS
    final skillGaps = <StudentSkillGap>[];
    if (career != null) {
      for (final skillName in career.requiredSkills) {
        final norm = skillName.toLowerCase().trim();
        final isDone = normalizedCompletedSkills.contains(norm);
        skillGaps.add(
          StudentSkillGap(
            skillName: skillName,
            skillId: _resolveSkillId(skillName),
            isMissing: !isDone,
            isCompleted: isDone,
            priority: career.skillPriorityMatrix[skillName] ?? (isDone ? 5 : 1),
            reason: isDone
                ? 'Verified competency in your career portfolio.'
                : 'Required core competency for ${career.name}.',
          ),
        );
      }
    }

    // 3. CANDIDATE RECOMMENDATIONS ACCUMULATOR
    final candidates = <StudentRecommendation>[];

    // --- PRIORITY 1: Unfinished Current Learning Topic ---
    TopicModel? activeUnfinishedTopic;
    SubjectModel? parentSubject;
    for (final sub in subjects) {
      for (final top in sub.topics) {
        if (!top.isCompleted) {
          activeUnfinishedTopic = top;
          parentSubject = sub;
          break;
        }
      }
      if (activeUnfinishedTopic != null) break;
    }

    if (activeUnfinishedTopic != null && parentSubject != null) {
      candidates.add(
        StudentRecommendation(
          id: 'rec_learning_${activeUnfinishedTopic.id}',
          title: 'Continue ${activeUnfinishedTopic.title}',
          description: 'Topic in ${parentSubject.name} (${parentSubject.code})',
          category: 'learning',
          priority: 1,
          reason: 'You have active coursework in ${parentSubject.name}. Completing this module maintains study momentum.',
          actionType: 'continue_learning',
          destination: 'subject_${parentSubject.id}_topic_${activeUnfinishedTopic.id}',
          progress: 0.5,
          estimatedEffort: '25-35 mins',
          actionLabel: 'Resume Learning',
        ),
      );
    }

    // --- PRIORITY 2: Missing Prerequisite Skills for Career / Roadmap ---
    if (career != null) {
      for (final reqSkill in career.requiredSkills) {
        final skillObj = SkillService.getSkillById(_resolveSkillId(reqSkill));
        if (skillObj != null) {
          for (final prereq in skillObj.prerequisites) {
            final normPrereq = prereq.toLowerCase().trim();
            if (normPrereq.isNotEmpty &&
                normPrereq != 'basic computer literacy' &&
                !normalizedCompletedSkills.contains(normPrereq)) {
              candidates.add(
                StudentRecommendation(
                  id: 'rec_prereq_${_resolveSkillId(prereq)}',
                  title: 'Learn Prerequisite: $prereq',
                  description: 'Required foundation before advancing in ${skillObj.name}',
                  category: 'prerequisite',
                  priority: 2,
                  reason: '$prereq is required for ${skillObj.name} in your ${career.name} track and is currently incomplete.',
                  actionType: 'open_skill',
                  destination: _resolveSkillId(prereq),
                  relatedSkill: prereq,
                  relatedCareer: career.name,
                  progress: 0.0,
                  prerequisites: [prereq],
                  estimatedEffort: '2-4 hours',
                  actionLabel: 'Learn Prerequisite',
                ),
              );
              break; // One primary prereq recommendation is sufficient
            }
          }
        }
      }
    } else {
      candidates.add(
        const StudentRecommendation(
          id: 'rec_select_career_goal',
          title: 'Select a Career Goal',
          description: 'Choose a target engineering role to unlock tailored roadmap and skill gap intelligence.',
          category: 'career',
          priority: 2,
          reason: 'Selecting a target career unlocks tailored skill gap analysis, recommended milestones, and relevant projects.',
          actionType: 'choose_career',
          destination: 'career_explorer',
          estimatedEffort: '2 mins',
          actionLabel: 'Choose Career',
        ),
      );
    }

    // --- PRIORITY 3: Next Roadmap Step / Milestone ---
    if (activePersonalizedRoadmap != null && activePersonalizedRoadmap.phases.isNotEmpty) {
      for (final phase in activePersonalizedRoadmap.phases) {
        for (final skill in phase.skills) {
          if (skill.status != RoadmapItemStatus.completed) {
            candidates.add(
              StudentRecommendation(
                id: 'rec_roadmap_step_${skill.skillId}',
                title: 'Roadmap Milestone: ${skill.skillName}',
                description: 'Phase: ${phase.title}',
                category: 'roadmap',
                priority: 3,
                reason: 'This is the next milestone in your personalized engineering roadmap.',
                actionType: 'open_roadmap',
                destination: 'roadmap_${activePersonalizedRoadmap.roadmapId}',
                relatedSkill: skill.skillName,
                progress: skill.topicProgress,
                estimatedEffort: skill.estimatedHours > 0 ? '${skill.estimatedHours} hrs' : '3-5 hours',
                actionLabel: 'View Roadmap',
              ),
            );
            break;
          }
        }
        if (candidates.any((c) => c.priority == 3)) break;
      }
    } else if (roadmaps.isNotEmpty) {
      final activeRoadmap = roadmaps.firstWhere(
        (r) => career != null && r.title.toLowerCase().contains(career.name.toLowerCase()),
        orElse: () => roadmaps.first,
      );

      final nextMilestone = activeRoadmap.milestones.firstWhere(
        (m) => !m.isCompleted,
        orElse: () => activeRoadmap.milestones.last,
      );

      candidates.add(
        StudentRecommendation(
          id: 'rec_roadmap_${nextMilestone.id}',
          title: 'Roadmap Target: ${nextMilestone.title}',
          description: nextMilestone.description,
          category: 'roadmap',
          priority: 3,
          reason: 'Next milestone in your ${activeRoadmap.title} pathway.',
          actionType: 'open_roadmap',
          destination: 'career_roadmap_${activeRoadmap.id}',
          relatedCareer: activeRoadmap.title,
          progress: activeRoadmap.completionPercentage,
          estimatedEffort: '1-2 weeks',
          actionLabel: 'View Roadmap',
        ),
      );
    }

    // --- PRIORITY 4: Improve Identified Weak Skill ---
    if (weakTopicNames.isNotEmpty) {
      final weakTopic = weakTopicNames.first;
      candidates.add(
        StudentRecommendation(
          id: 'rec_weak_${_resolveSkillId(weakTopic)}',
          title: 'Strengthen Weak Skill: $weakTopic',
          description: 'Recent assessment accuracy is below 55%',
          category: 'weak_skill',
          priority: 4,
          reason: 'Your recent quiz accuracy in $weakTopic is below 55%. Practicing this will eliminate knowledge gaps.',
          actionType: 'practice_quiz',
          destination: 'quiz_$weakTopic',
          relatedSkill: weakTopic,
          progress: 0.35,
          estimatedEffort: '15-20 mins',
          actionLabel: 'Practice Now',
        ),
      );
    }

    // --- PRIORITY 5: Start a Relevant Project ---
    final allProjects = projectsPool ?? ProjectService.getAllProjects();
    final completedProjectTitles = portfolio.map((p) => p.title.toLowerCase()).toSet();

    for (final proj in allProjects) {
      if (completedProjectTitles.contains(proj.title.toLowerCase())) continue;

      // Check if student meets prerequisites
      final meetsRequired = proj.requiredSkills.any(
        (s) => normalizedCompletedSkills.contains(s.toLowerCase().trim()),
      );

      final isCareerMatch = career == null ||
          proj.relatedCareers.any((c) => c.toLowerCase().contains(career.name.toLowerCase())) ||
          (user != null && proj.relatedBranches.any((b) => user.branch.toLowerCase().contains(b.toLowerCase())));

      if (meetsRequired && isCareerMatch) {
        candidates.add(
          StudentRecommendation(
            id: 'rec_proj_${proj.id}',
            title: 'Build Project: ${proj.title}',
            description: proj.shortDescription,
            category: 'project',
            priority: 5,
            reason: 'You have learned key required skills (${proj.requiredSkills.take(2).join(", ")}). Building this project will produce verifiable portfolio evidence.',
            actionType: 'open_project',
            destination: proj.id,
            relatedCareer: career?.name,
            prerequisites: proj.requiredSkills,
            estimatedEffort: proj.estimatedTime,
            actionLabel: 'Start Project',
          ),
        );
        break; // Recommend one best matching project
      }
    }

    // --- PRIORITY 6: Practice Coding / Interview Skills ---
    if (dsaProgress < 0.8) {
      candidates.add(
        StudentRecommendation(
          id: 'rec_practice_dsa',
          title: 'Solve DSA Practice Challenge',
          description: 'Strengthen algorithmic problem solving for tech interviews',
          category: 'practice',
          priority: 6,
          reason: 'Consistent coding practice improves technical interview speed and placement qualification.',
          actionType: 'practice_quiz',
          destination: 'dsa_hub',
          progress: dsaProgress,
          estimatedEffort: '30 mins',
          actionLabel: 'Practice DSA',
        ),
      );
    }

    // --- PRIORITY 7: Explore Next Career Skill ---
    if (career != null) {
      final missingReqs = career.requiredSkills.where(
        (s) => !normalizedCompletedSkills.contains(s.toLowerCase().trim()),
      ).toList();

      if (missingReqs.isNotEmpty) {
        final nextSkill = missingReqs.first;
        candidates.add(
          StudentRecommendation(
            id: 'rec_next_skill_${_resolveSkillId(nextSkill)}',
            title: 'Master Skill: $nextSkill',
            description: 'Core requirement for ${career.name}',
            category: 'career',
            priority: 7,
            reason: '$nextSkill is required for your target career role (${career.name}).',
            actionType: 'open_skill',
            destination: _resolveSkillId(nextSkill),
            relatedSkill: nextSkill,
            relatedCareer: career.name,
            progress: 0.0,
            estimatedEffort: '15-20 hours',
            actionLabel: 'Explore Skill',
          ),
        );
      }
    }

    // Sort candidates strictly by priority (1 to 7)
    candidates.sort((a, b) => a.priority.compareTo(b.priority));

    // Next best action is top candidate
    final nextBestAction = candidates.isNotEmpty ? candidates.first : null;

    // Up to 3 additional recommendations
    final topRecommendations = candidates.length > 1
        ? candidates.skip(1).take(3).toList()
        : <StudentRecommendation>[];

    // 4. TRANSPARENT INTELLIGENCE SCORE COMPUTATION
    final score = _computeScore(
      career: career,
      completedSkills: normalizedCompletedSkills,
      roadmaps: roadmaps,
      activePersonalizedRoadmap: activePersonalizedRoadmap,
      portfolio: portfolio,
    );

    return StudentIntelligenceOutput(
      nextBestAction: nextBestAction,
      topRecommendations: topRecommendations,
      score: score,
      skillGaps: skillGaps,
      isEmptyState: false,
    );
  }

  /// Transparent, non-AI formula explaining progress metrics
  static StudentIntelligenceScore _computeScore({
    required CareerModel? career,
    required Set<String> completedSkills,
    required List<CareerRoadmapModel> roadmaps,
    required PersonalizedRoadmapModel? activePersonalizedRoadmap,
    required List<PortfolioProjectModel> portfolio,
  }) {
    if (career == null && completedSkills.isEmpty && portfolio.isEmpty) {
      return const StudentIntelligenceScore(hasSufficientData: false);
    }

    final totalSkills = career != null && career.requiredSkills.isNotEmpty ? career.requiredSkills.length : 8;
    int matchedSkills = 0;
    if (career != null) {
      matchedSkills = career.requiredSkills.where(
        (s) => completedSkills.contains(s.toLowerCase().trim()),
      ).length;
    } else {
      matchedSkills = completedSkills.length;
    }

    final skillsRatio = (matchedSkills / (totalSkills > 0 ? totalSkills : 1)).clamp(0.0, 1.0);

    // Roadmap steps
    int completedSteps = 0;
    int totalSteps = 10;
    if (activePersonalizedRoadmap != null && activePersonalizedRoadmap.phases.isNotEmpty) {
      totalSteps = activePersonalizedRoadmap.phases.fold<int>(0, (sum, p) => sum + p.skills.length);
      for (final p in activePersonalizedRoadmap.phases) {
        completedSteps += p.skills.where((s) => s.status == RoadmapItemStatus.completed).length;
      }
    } else if (roadmaps.isNotEmpty) {
      final rm = roadmaps.first;
      totalSteps = rm.milestones.length;
      completedSteps = rm.milestones.where((m) => m.isCompleted).length;
    }

    final roadmapRatio = (completedSteps / (totalSteps > 0 ? totalSteps : 1)).clamp(0.0, 1.0);

    // Projects
    final completedProjects = portfolio.length;
    const targetProjects = 3;
    final projectRatio = (completedProjects / targetProjects).clamp(0.0, 1.0);

    // Weighted formula: 50% skills, 30% roadmap, 20% projects
    final overallPercentage = ((skillsRatio * 0.50 + roadmapRatio * 0.30 + projectRatio * 0.20) * 100)
        .clamp(0.0, 100.0);

    final explanation =
        'Readiness is computed transparently: 50% core skill coverage ($matchedSkills/$totalSkills), 30% roadmap progression ($completedSteps/$totalSteps), and 20% verified projects ($completedProjects/$targetProjects).';

    return StudentIntelligenceScore(
      targetCareer: career?.name ?? '',
      careerProgressPercentage: overallPercentage,
      completedSkillsCount: matchedSkills,
      totalSkillsCount: totalSkills,
      completedRoadmapSteps: completedSteps,
      totalRoadmapSteps: totalSteps,
      completedProjectsCount: completedProjects,
      targetProjectsCount: targetProjects,
      calculationExplanation: explanation,
      hasSufficientData: true,
    );
  }

  /// Builds a welcoming onboarding state for new students with no data
  static StudentIntelligenceOutput _buildEmptyState(UserModel? user) {
    const nextBestAction = StudentRecommendation(
      id: 'rec_onboarding_career',
      title: 'Choose Your Career Direction',
      description: 'Select a primary target career to activate personalized recommendations',
      category: 'career',
      priority: 1,
      reason: 'Selecting a target career unlocks customized learning roadmaps, gap identification, and project suggestions.',
      actionType: 'choose_career',
      destination: 'career_explorer',
      estimatedEffort: '2 mins',
      actionLabel: 'Choose Career',
    );

    const topRecs = [
      StudentRecommendation(
        id: 'rec_onboarding_roadmap',
        title: 'Explore Engineering Roadmaps',
        description: 'Discover structured semester-by-semester industry pathways',
        category: 'roadmap',
        priority: 2,
        reason: 'Browse industry roadmaps for Software, AI, Cloud, Cybersecurity, and Data Science.',
        actionType: 'open_roadmap',
        destination: 'career_roadmaps',
        estimatedEffort: '5 mins',
        actionLabel: 'Explore Roadmaps',
      ),
      StudentRecommendation(
        id: 'rec_onboarding_skills',
        title: 'Browse Core Engineering Skills',
        description: 'Explore programming languages, frameworks, and tools',
        category: 'learning',
        priority: 3,
        reason: 'Start with foundational languages like Python, Java, or C++.',
        actionType: 'open_skill',
        destination: 'python',
        estimatedEffort: '10 mins',
        actionLabel: 'Browse Skills',
      ),
      StudentRecommendation(
        id: 'rec_onboarding_quiz',
        title: 'Take Baseline Engineering Quiz',
        description: 'Assess current knowledge in DSA, DBMS, and OS',
        category: 'practice',
        priority: 4,
        reason: 'Quick 5-question baseline assessment to identify your current strengths.',
        actionType: 'practice_quiz',
        destination: 'quiz_dsa',
        estimatedEffort: '5 mins',
        actionLabel: 'Take Quiz',
      ),
    ];

    return const StudentIntelligenceOutput(
      nextBestAction: nextBestAction,
      topRecommendations: topRecs,
      score: StudentIntelligenceScore(hasSufficientData: false),
      skillGaps: [],
      isEmptyState: true,
      emptyStateMessage: "Let's build your personalized engineering path. Choose a career goal or explore roadmaps to get started.",
    );
  }

  static String _resolveSkillId(String name) {
    final clean = name.toLowerCase().trim();
    if (clean.contains('python')) return 'python';
    if (clean.contains('dsa') || clean.contains('data struct')) return 'dsa';
    if (clean.contains('sql') || clean.contains('database') || clean.contains('dbms')) return 'sql';
    if (clean.contains('git')) return 'git';
    if (clean.contains('docker')) return 'docker';
    if (clean.contains('flutter') || clean.contains('dart')) return 'flutter';
    if (clean.contains('react') || clean.contains('web')) return 'react';
    if (clean.contains('machine learn') || clean.contains('ml')) return 'machine_learning';
    if (clean.contains('cloud') || clean.contains('aws')) return 'cloud';
    return clean.replaceAll(RegExp(r'[^a-z0-9_]'), '_');
  }
}
