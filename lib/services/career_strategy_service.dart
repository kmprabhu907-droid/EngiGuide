import '../models/career_strategy_model.dart';
import '../models/project_model.dart';
import 'career_service.dart';
import 'career_action_engine.dart';
import 'career_progress_intelligence_service.dart';
import 'opportunity_service.dart';

class CareerStrategyService {
  /// Generates structured preparation strategy by organizing authoritative service data
  static CareerStrategy getStrategy({
    required String userId,
    required String primaryCareerId,
    Set<String> completedSkillIds = const {},
    List<PortfolioProjectModel> portfolio = const [],
    List<String> resumeSkillIds = const [],
  }) {
    final career = CareerService.getCareerById(primaryCareerId);
    final careerName = career?.name ?? 'Target Career Goal';

    final actions = CareerActionEngine.generateActions(
      userId: userId,
      targetCareerId: primaryCareerId,
      completedSkillIds: completedSkillIds,
      portfolio: portfolio,
      resumeSkillIds: resumeSkillIds,
    );

    final snapshot = CareerProgressIntelligenceService.getSnapshot(
      targetCareerId: primaryCareerId,
      completedSkillIds: completedSkillIds,
      portfolio: portfolio,
      userId: userId,
    );

    final List<StrategyBlocker> blockers = [];
    final blockedActions = CareerActionEngine.getBlockedActions(actions);
    for (final b in blockedActions) {
      blockers.add(
        StrategyBlocker(
          title: b.title,
          reason: b.reason,
          blockedRequirement: b.skillId,
          actionId: b.id,
        ),
      );
    }

    // Add unverified project blockers if portfolio items lack GitHub URLs
    for (final p in portfolio) {
      if (p.githubUrl.isEmpty) {
        blockers.add(
          StrategyBlocker(
            title: 'Project Repository Unverified: ${p.title}',
            reason: 'Project exists in portfolio but lacks verified repository evidence',
            blockedRequirement: p.title,
            actionId: 'act_val_${p.projectId}',
          ),
        );
      }
    }

    final opps = OpportunityService.getVerifiedOpportunities();

    final coverageSummary = {
      'TotalRequired': snapshot.totalRequiredSkillsCount,
      'CompletedLearning': snapshot.completedSkillsCount,
      'ValidatedProjects': snapshot.validatedProjectsCount,
      'EvidenceRecords': snapshot.totalEvidenceItemsCount,
    };

    return CareerStrategy(
      primaryCareerId: primaryCareerId,
      primaryCareerName: careerName,
      dataQualityLabel: 'HIGH',
      topPriorities: actions.take(4).toList(),
      currentBlockers: blockers,
      requirementCoverageSummary: coverageSummary,
      verifiedOpportunitiesAnalyzed: opps.length,
    );
  }

  /// Evaluates verified opportunity checklist status
  static List<Map<String, dynamic>> getOpportunityChecklist({
    required String opportunityId,
    Set<String> completedSkillIds = const {},
  }) {
    final opps = OpportunityService.getVerifiedOpportunities();
    final opp = opps.firstWhere((o) => o.id == opportunityId, orElse: () => opps.first);

    final List<Map<String, dynamic>> checklist = [];

    for (final req in opp.requiredSkillIds) {
      final reqClean = req.toLowerCase();
      final isDone = completedSkillIds.any((c) => c.toLowerCase().contains(reqClean) || reqClean.contains(c.toLowerCase()));

      checklist.add({
        'requirement': req,
        'isRecorded': isDone,
        'statusLabel': isDone ? 'RECORDED' : 'MISSING',
      });
    }

    return checklist;
  }
}
