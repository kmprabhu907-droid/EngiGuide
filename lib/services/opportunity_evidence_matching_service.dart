import '../models/opportunity_match_model.dart';
import '../models/project_model.dart';
import 'opportunity_service.dart';

class OpportunityEvidenceMatchingService {
  /// Evaluates an opportunity against student's recorded progress deterministically
  static OpportunityMatchResult matchOpportunity({
    required String opportunityId,
    Set<String> completedSkillIds = const {},
    List<PortfolioProjectModel> portfolio = const [],
  }) {
    final opps = OpportunityService.getVerifiedOpportunities();
    final opp = opps.firstWhere((o) => o.id == opportunityId, orElse: () => opps.first);

    final List<RequirementMatchItem> matches = [];

    int matchedCount = 0;
    int partialCount = 0;
    int missingCount = 0;
    int unverifiedCount = 0;

    for (final req in opp.requiredSkillIds) {
      final reqClean = req.toLowerCase();

      final bool hasLearning = completedSkillIds.any((c) => c.toLowerCase().contains(reqClean) || reqClean.contains(c.toLowerCase()));
      final bool hasProject = portfolio.any((p) => p.title.toLowerCase().contains(reqClean) || p.projectId.toLowerCase().contains(reqClean));

      String status;
      String explanation;
      final List<String> chain = [];

      if (hasLearning && hasProject) {
        status = 'MATCHED';
        matchedCount++;
        explanation = 'Verified learning completion & portfolio project evidence recorded.';
        chain.addAll([
          'Opportunity Requirement: $req',
          'Skill Learning Record: Completed',
          'Portfolio Project: Recorded',
          'Evidence Status: MATCHED',
        ]);
      } else if (hasLearning) {
        status = 'PARTIAL';
        partialCount++;
        explanation = 'Learning completion recorded, but no validated project evidence is currently linked.';
        chain.addAll([
          'Opportunity Requirement: $req',
          'Skill Learning Record: Completed',
          'Portfolio Project: Missing',
          'Evidence Status: PARTIAL',
        ]);
      } else {
        status = 'MISSING';
        missingCount++;
        explanation = 'No recorded learning or project evidence found for this requirement.';
        chain.addAll([
          'Opportunity Requirement: $req',
          'Skill Learning Record: Missing',
          'Portfolio Project: Missing',
          'Evidence Status: MISSING',
        ]);
      }

      matches.add(
        RequirementMatchItem(
          requirementId: 'req_${req.hashCode}',
          requirementName: req,
          requirementType: 'SKILL',
          status: status,
          explanation: explanation,
          evidenceChain: chain,
        ),
      );
    }

    final total = opp.requiredSkillIds.length;
    int coverage = 0;
    if (total > 0) {
      coverage = (((matchedCount + (partialCount * 0.5)) / total) * 100).round();
    }

    return OpportunityMatchResult(
      opportunityId: opp.id,
      opportunityTitle: opp.title,
      organization: opp.organization,
      verificationState: opp.isVerified ? 'VERIFIED' : 'UNVERIFIED',
      totalRequirements: total,
      matchedCount: matchedCount,
      partialCount: partialCount,
      missingCount: missingCount,
      unverifiedCount: unverifiedCount,
      coveragePercentage: coverage,
      requirementMatches: matches,
    );
  }

  /// Evaluates requirement coverage across all verified opportunities
  static List<OpportunityMatchResult> matchAllOpportunities({
    Set<String> completedSkillIds = const {},
    List<PortfolioProjectModel> portfolio = const [],
  }) {
    final opps = OpportunityService.getVerifiedOpportunities();
    return opps.map((o) => matchOpportunity(opportunityId: o.id, completedSkillIds: completedSkillIds, portfolio: portfolio)).toList();
  }
}
