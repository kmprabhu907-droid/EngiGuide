import '../models/career_action_model.dart';
import '../models/project_model.dart';
import 'career_service.dart';
import 'opportunity_service.dart';

class CareerActionEngine {
  /// Deterministically generates prioritized career actions from existing source data
  static List<CareerActionModel> generateActions({
    required String userId,
    required String targetCareerId,
    Set<String> completedSkillIds = const {},
    List<PortfolioProjectModel> portfolio = const [],
    List<String> resumeSkillIds = const [],
  }) {
    final Map<String, CareerActionModel> actionMap = {};

    final career = CareerService.getCareerById(targetCareerId);
    final requiredSkills = career?.requiredSkills ?? ['Python for Data Science', 'SQL & Querying', 'Statistics & Probability', 'Machine Learning'];

    // 1. Missing Core Skill Learning Actions
    for (final skill in requiredSkills) {
      final skillClean = skill.toLowerCase();
      final isCompleted = completedSkillIds.any((c) {
        final cClean = c.toLowerCase();
        return skillClean.contains(cClean) || cClean.contains(skillClean);
      });

      if (!isCompleted) {
        final String actionId = 'act_learn_$skillClean';
        actionMap[actionId] = CareerActionModel(
          id: actionId,
          userId: userId,
          actionType: 'LEARN_SKILL',
          title: 'Master Core Skill: ${skill.toUpperCase()}',
          description: 'Complete fundamental learning topics for ${skill.toUpperCase()} in Learning Hub.',
          reason: 'Core requirement for target career goal ${career?.name ?? "Engineering Target"} with no recorded evidence.',
          sourceType: 'Career Hub',
          sourceId: skillClean,
          careerId: targetCareerId,
          skillId: skillClean,
          priority: 'CRITICAL',
          status: 'RECOMMENDED',
          expectedOutcome: 'Earns verified skill evidence item in Skill DNA and Evidence Vault.',
        );
      }
    }

    // 2. Project Gaps for Completed Skills
    for (final skill in completedSkillIds) {
      final skillClean = skill.toLowerCase();
      final hasProject = portfolio.any((p) => p.projectId.toLowerCase().contains(skillClean) || p.title.toLowerCase().contains(skillClean));
      if (!hasProject) {
        final String actionId = 'act_proj_$skillClean';
        actionMap[actionId] = CareerActionModel(
          id: actionId,
          userId: userId,
          actionType: 'BUILD_PROJECT',
          title: 'Build ${skill.toUpperCase()} Practical Project',
          description: 'Construct a hands-on project demonstrating practical application of ${skill.toUpperCase()}.',
          reason: 'Skill $skill is learned but lacks practical project evidence in Portfolio Engine.',
          sourceType: 'Skill DNA',
          sourceId: skillClean,
          careerId: targetCareerId,
          skillId: skillClean,
          priority: 'HIGH',
          status: 'RECOMMENDED',
          expectedOutcome: 'Generates a project artifact for Project Validator audit.',
        );
      }
    }

    // 3. Project Validation Gaps
    for (final p in portfolio) {
      if (p.githubUrl.isEmpty) {
        final String actionId = 'act_val_${p.projectId}';
        actionMap[actionId] = CareerActionModel(
          id: actionId,
          userId: userId,
          actionType: 'VALIDATE_PROJECT',
          title: 'Validate Project Repository: ${p.title}',
          description: 'Add a valid GitHub repository URL to pass Project Validator checks.',
          reason: 'Project ${p.title} exists in portfolio but lacks verified repository evidence.',
          sourceType: 'Project Validator',
          sourceId: p.projectId,
          projectId: p.projectId,
          priority: 'MEDIUM',
          status: 'RECOMMENDED',
          expectedOutcome: 'Upgrades project evidence status from USER_PROVIDED to SUPPORTED.',
        );
      }
    }

    // 4. Resume Skill Alignment Gaps
    for (final skill in requiredSkills) {
      final skillClean = skill.toLowerCase();
      final isCompleted = completedSkillIds.any((c) {
        final cClean = c.toLowerCase();
        return skillClean.contains(cClean) || cClean.contains(skillClean);
      });
      final inResume = resumeSkillIds.any((r) {
        final rClean = r.toLowerCase();
        return skillClean.contains(rClean) || rClean.contains(skillClean);
      });

      if (isCompleted && !inResume) {
        final String actionId = 'act_res_$skillClean';
        actionMap[actionId] = CareerActionModel(
          id: actionId,
          userId: userId,
          actionType: 'UPDATE_RESUME',
          title: 'Add ${skill.toUpperCase()} to Resume',
          description: 'Include verified ${skill.toUpperCase()} skill in your Resume Studio master profile.',
          reason: 'Verified skill $skill is completed but missing from target career resume.',
          sourceType: 'Resume Engine',
          sourceId: skillClean,
          skillId: skillClean,
          priority: 'MEDIUM',
          status: 'RECOMMENDED',
          expectedOutcome: 'Improves ATS Keyword Match percentage for target career resume.',
        );
      }
    }

    // 5. Opportunity Requirement Alignment
    final opps = OpportunityService.getVerifiedOpportunities();
    for (final opp in opps) {
      for (final reqSkill in opp.requiredSkillIds) {
        final reqClean = reqSkill.toLowerCase();
        final isCompleted = completedSkillIds.any((c) {
          final cClean = c.toLowerCase();
          return reqClean.contains(cClean) || cClean.contains(reqClean);
        });

        if (!isCompleted) {
          final matchingKey = actionMap.keys.firstWhere(
            (k) => k.contains(reqClean) || reqClean.contains(k.replaceAll('act_learn_', '')),
            orElse: () => '',
          );
          if (matchingKey.isNotEmpty) {
            final existing = actionMap[matchingKey]!;
            actionMap[matchingKey] = existing.copyWith(
              reason: '${existing.reason} Also required by verified opportunity: ${opp.title} (${opp.organization}).',
              priority: 'CRITICAL',
              opportunityId: opp.id,
            );
          }
        }
      }
    }

    return prioritizeActions(actionMap.values.toList());
  }

  /// Sorts actions by priority (CRITICAL > HIGH > MEDIUM > LOW)
  static List<CareerActionModel> prioritizeActions(List<CareerActionModel> actions) {
    final priorityOrder = {'CRITICAL': 0, 'HIGH': 1, 'MEDIUM': 2, 'LOW': 3};
    final sorted = List<CareerActionModel>.from(actions);
    sorted.sort((a, b) {
      final pA = priorityOrder[a.priority] ?? 4;
      final pB = priorityOrder[b.priority] ?? 4;
      return pA.compareTo(pB);
    });
    return sorted;
  }

  /// Returns the single highest priority unblocked action
  static CareerActionModel? getNextBestAction(List<CareerActionModel> actions) {
    final available = actions.where((a) => a.status == 'RECOMMENDED' || a.status == 'STARTED').toList();
    if (available.isEmpty) return null;
    return prioritizeActions(available).first;
  }

  /// Identifies blocked actions
  static List<CareerActionModel> getBlockedActions(List<CareerActionModel> actions) {
    return actions.where((a) => a.status == 'BLOCKED').toList();
  }
}
