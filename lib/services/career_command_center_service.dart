import '../models/command_center_model.dart';
import '../models/career_model.dart';
import '../models/project_model.dart';
import 'evidence_gap_closure_service.dart';
import 'career_evidence_recalculation_service.dart';
import 'career_service.dart';

import 'student_intelligence_service.dart';

class CareerCommandCenterService {
  /// Aggregates authoritative outputs from existing modules into a unified presentation state
  static CareerCommandCenterData assembleCommandCenter({
    required CareerModel? primaryCareer,
    Set<String> completedSkillIds = const {},
    List<PortfolioProjectModel> portfolio = const [],
    String viewMode = 'FULL',
  }) {
    final careerId = primaryCareer?.id ?? 'data_scientist';
    final career = primaryCareer ?? CareerService.getCareerById(careerId);

    // Fetch authoritative evidence gaps
    final gaps = EvidenceGapClosureService.getOpenGaps(
      targetCareerId: careerId,
      completedSkillIds: completedSkillIds,
      portfolio: portfolio,
    );

    final openGaps = gaps.where((g) => g.status == 'OPEN' || g.status == 'PARTIALLY_CLOSED').toList();
    final topGap = openGaps.isNotEmpty ? openGaps.first : null;

    // Fetch recent change impact
    final recentImpacts = CareerEvidenceRecalculationService.getRecentImpactEvents();
    final latestChange = recentImpacts.isNotEmpty ? recentImpacts.first : null;

    // Determine next best action based on Student Intelligence Engine
    final intelligence = StudentIntelligenceService.evaluate(
      career: career,
      completedSkillIds: completedSkillIds,
      portfolio: portfolio,
    );

    String actionName;
    String actionWhy;

    if (topGap != null) {
      actionName = 'Close Gap: Complete ${topGap.requirementName} evidence path';
      actionWhy = topGap.reasonOpen;
    } else if (intelligence.nextBestAction != null) {
      actionName = intelligence.nextBestAction!.title;
      actionWhy = intelligence.nextBestAction!.reason;
    } else {
      actionName = 'Review Career Strategy & Explore Verified Opportunities';
      actionWhy = 'All primary career requirements currently have recorded evidence.';
    }

    return CareerCommandCenterData(
      primaryCareer: career,
      careerDomain: career?.category ?? 'Data / AI',
      nextBestAction: actionName,
      actionReason: actionWhy,
      learningCompletedCount: completedSkillIds.length,
      projectsCompletedCount: portfolio.length,
      evidenceLinkedCount: portfolio.where((p) => p.githubUrl.isNotEmpty).length,
      openGapsCount: openGaps.length,
      highestPriorityGap: topGap,
      recentChange: latestChange,
      viewMode: viewMode,
    );
  }
}
