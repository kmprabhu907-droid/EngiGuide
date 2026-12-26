import '../models/project_model.dart';
import '../models/career_action_model.dart';
import 'career_service.dart';
import 'career_passport_service.dart';
import 'career_evidence_graph_builder.dart';
import 'career_action_engine.dart';
import 'opportunity_service.dart';

class ProgressSnapshotData {
  final int completedSkillsCount;
  final int totalRequiredSkillsCount;
  final int portfolioProjectsCount;
  final int validatedProjectsCount;
  final int totalEvidenceItemsCount;

  ProgressSnapshotData({
    required this.completedSkillsCount,
    required this.totalRequiredSkillsCount,
    required this.portfolioProjectsCount,
    required this.validatedProjectsCount,
    required this.totalEvidenceItemsCount,
  });
}

class SkillRequirementStatus {
  final String skillName;
  final bool hasLearning;
  final bool hasProject;
  final bool hasValidation;
  final bool hasPortfolio;
  final bool hasResume;

  SkillRequirementStatus({
    required this.skillName,
    required this.hasLearning,
    required this.hasProject,
    required this.hasValidation,
    required this.hasPortfolio,
    required this.hasResume,
  });
}

class OpportunityCoverageItem {
  final String opportunityTitle;
  final String organization;
  final int matchedRequirementsCount;
  final int totalRequirementsCount;

  OpportunityCoverageItem({
    required this.opportunityTitle,
    required this.organization,
    required this.matchedRequirementsCount,
    required this.totalRequirementsCount,
  });
}

class CareerProgressIntelligenceService {
  /// Computes factual progress snapshot data
  static ProgressSnapshotData getSnapshot({
    required String targetCareerId,
    Set<String> completedSkillIds = const {},
    List<PortfolioProjectModel> portfolio = const [],
    required String userId,
  }) {
    final career = CareerService.getCareerById(targetCareerId);
    final requiredSkills = career?.requiredSkills ?? ['python for data science', 'sql & querying', 'statistics & probability', 'pandas & numpy', 'machine learning'];

    int completedCount = 0;
    for (final req in requiredSkills) {
      final reqClean = req.toLowerCase();
      if (completedSkillIds.any((c) => c.toLowerCase().contains(reqClean) || reqClean.contains(c.toLowerCase()))) {
        completedCount++;
      }
    }

    final validatedCount = portfolio.where((p) => p.githubUrl.isNotEmpty).length;

    final evidenceList = CareerPassportService.buildPassportEvidence(
      userId: userId,
      completedSkillIds: completedSkillIds,
      portfolio: portfolio,
    );

    return ProgressSnapshotData(
      completedSkillsCount: completedCount,
      totalRequiredSkillsCount: requiredSkills.length,
      portfolioProjectsCount: portfolio.length,
      validatedProjectsCount: validatedCount,
      totalEvidenceItemsCount: evidenceList.length,
    );
  }

  /// Builds requirement status matrix for target career skills
  static List<SkillRequirementStatus> getCareerMatrix({
    required String targetCareerId,
    Set<String> completedSkillIds = const {},
    List<PortfolioProjectModel> portfolio = const [],
    List<String> resumeSkillIds = const [],
  }) {
    final career = CareerService.getCareerById(targetCareerId);
    final requiredSkills = career?.requiredSkills ?? ['python for data science', 'sql & querying', 'statistics & probability', 'pandas & numpy', 'machine learning'];

    final List<SkillRequirementStatus> matrix = [];

    for (final skill in requiredSkills) {
      final skillClean = skill.toLowerCase();
      final skillWords = skillClean.split(' ').where((w) => w.length > 3).toList();

      final hasLearning = completedSkillIds.any((c) => c.toLowerCase().contains(skillClean) || skillClean.contains(c.toLowerCase()));
      final hasProj = portfolio.any((p) {
        final pId = p.projectId.toLowerCase();
        final pTitle = p.title.toLowerCase();
        return pId.contains(skillClean) || skillClean.contains(pId) || pTitle.contains(skillClean) || skillClean.contains(pTitle) || skillWords.any((w) => pId.contains(w) || pTitle.contains(w));
      });
      final hasVal = portfolio.any((p) {
        final pId = p.projectId.toLowerCase();
        final pTitle = p.title.toLowerCase();
        final isMatch = pId.contains(skillClean) || skillClean.contains(pId) || pTitle.contains(skillClean) || skillClean.contains(pTitle) || skillWords.any((w) => pId.contains(w) || pTitle.contains(w));
        return isMatch && p.githubUrl.isNotEmpty;
      });
      final hasPort = hasProj;
      final hasRes = resumeSkillIds.any((r) => r.toLowerCase().contains(skillClean) || skillClean.contains(r.toLowerCase()));

      matrix.add(
        SkillRequirementStatus(
          skillName: skill,
          hasLearning: hasLearning,
          hasProject: hasProj,
          hasValidation: hasVal,
          hasPortfolio: hasPort,
          hasResume: hasRes,
        ),
      );
    }

    return matrix;
  }

  /// Calculates requirement coverage across verified opportunities
  static List<OpportunityCoverageItem> getOpportunityCoverage({
    Set<String> completedSkillIds = const {},
  }) {
    final opps = OpportunityService.getVerifiedOpportunities();
    final List<OpportunityCoverageItem> coverage = [];

    for (final opp in opps) {
      int matched = 0;
      for (final req in opp.requiredSkillIds) {
        final reqClean = req.toLowerCase();
        if (completedSkillIds.any((c) => c.toLowerCase().contains(reqClean) || reqClean.contains(c.toLowerCase()))) {
          matched++;
        }
      }

      coverage.add(
        OpportunityCoverageItem(
          opportunityTitle: opp.title,
          organization: opp.organization,
          matchedRequirementsCount: matched,
          totalRequirementsCount: opp.requiredSkillIds.length,
        ),
      );
    }

    return coverage;
  }

  /// Retrieves evidence gap strings from graph engine
  static List<String> getBrokenChains({
    required String targetCareerId,
    Set<String> completedSkillIds = const {},
    List<PortfolioProjectModel> portfolio = const [],
  }) {
    final graph = CareerEvidenceGraphBuilder.buildGraph(
      targetCareerId: targetCareerId,
      completedSkillIds: completedSkillIds,
      portfolio: portfolio,
    );
    return CareerEvidenceGraphBuilder.detectBrokenChains(graph.nodes, graph.edges);
  }

  /// Retrieves the single Next Best Action spotlight item
  static CareerActionModel? getNextFocus({
    required String userId,
    required String targetCareerId,
    Set<String> completedSkillIds = const {},
    List<PortfolioProjectModel> portfolio = const [],
  }) {
    final actions = CareerActionEngine.generateActions(
      userId: userId,
      targetCareerId: targetCareerId,
      completedSkillIds: completedSkillIds,
      portfolio: portfolio,
    );
    return CareerActionEngine.getNextBestAction(actions);
  }
}
