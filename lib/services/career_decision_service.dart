import '../models/career_decision_model.dart';
import '../models/project_model.dart';
import 'career_service.dart';

class CareerDecisionService {
  /// Analyzes career fit deterministically across all careers in database
  static List<CareerDecisionResult> analyzeCareerFit({
    required String branch,
    List<String> selectedDomains = const [],
    Set<String> completedSkillIds = const {},
    List<PortfolioProjectModel> portfolio = const [],
  }) {
    final allCareers = CareerService.getAllCareers();
    final List<CareerDecisionResult> results = [];

    for (final career in allCareers) {
      final requiredSkills = career.requiredSkills;
      final List<String> matchingSkills = [];
      final List<String> missingSkills = [];

      for (final req in requiredSkills) {
        final reqClean = req.toLowerCase();
        if (completedSkillIds.any((c) => c.toLowerCase().contains(reqClean) || reqClean.contains(c.toLowerCase()))) {
          matchingSkills.add(req);
        } else {
          missingSkills.add(req);
        }
      }

      final List<String> transferableProjects = [];
      for (final p in portfolio) {
        final pTitle = p.title.toLowerCase();
        final pId = p.projectId.toLowerCase();
        if (requiredSkills.any((req) => pTitle.contains(req.toLowerCase()) || pId.contains(req.toLowerCase()) || req.toLowerCase().contains('python'))) {
          transferableProjects.add(p.title);
        }
      }

      final List<CareerAlignmentReason> reasons = [];

      // 1. Branch match reason
      final bool isBranchRelated = career.relatedBranches.any((b) => b.toLowerCase() == branch.toLowerCase() || branch.toLowerCase().contains(b.toLowerCase()));
      if (isBranchRelated) {
        reasons.add(CareerAlignmentReason(title: 'Branch Relation', detail: 'Commonly chosen by $branch students', isPositive: true));
      }

      // 2. Domain interest match reason
      final bool isDomainMatch = selectedDomains.any((d) => career.category.toLowerCase().contains(d.toLowerCase()) || career.relatedDomains.any((rd) => rd.toLowerCase().contains(d.toLowerCase())));
      if (isDomainMatch) {
        reasons.add(CareerAlignmentReason(title: 'Domain Interest', detail: 'Matches selected interest domain', isPositive: true));
      }

      // 3. Recorded skill reasons
      if (matchingSkills.isNotEmpty) {
        reasons.add(CareerAlignmentReason(title: 'Recorded Skills', detail: '${matchingSkills.length} of ${requiredSkills.length} required skills completed', isPositive: true));
      }
      if (missingSkills.isNotEmpty) {
        reasons.add(CareerAlignmentReason(title: 'Missing Preparation', detail: '${missingSkills.length} core skills remain incomplete', isPositive: false));
      }

      // Compute deterministic percentage
      int score = 0;
      if (requiredSkills.isNotEmpty) {
        score += ((matchingSkills.length / requiredSkills.length) * 60).round();
      }
      if (isBranchRelated) score += 20;
      if (isDomainMatch) score += 20;

      String alignmentLabel = 'EARLY EXPLORATION';
      if (score >= 70) {
        alignmentLabel = 'STRONG CURRENT ALIGNMENT';
      } else if (score >= 40) {
        alignmentLabel = 'MODERATE CURRENT ALIGNMENT';
      }

      results.add(
        CareerDecisionResult(
          careerId: career.id,
          careerName: career.name,
          category: career.category,
          alignmentLabel: alignmentLabel,
          alignmentPercentage: score,
          matchingSkills: matchingSkills,
          missingSkills: missingSkills,
          transferableProjects: transferableProjects,
          reasons: reasons,
        ),
      );
    }

    results.sort((a, b) => b.alignmentPercentage.compareTo(a.alignmentPercentage));
    return results;
  }

  /// Compares up to 3 selected careers side-by-side
  static List<CareerDecisionResult> compareCareers(
    List<String> careerIds, {
    required String branch,
    Set<String> completedSkillIds = const {},
    List<PortfolioProjectModel> portfolio = const [],
  }) {
    final targetIds = careerIds.take(3).toList();
    final allResults = analyzeCareerFit(
      branch: branch,
      completedSkillIds: completedSkillIds,
      portfolio: portfolio,
    );

    return allResults.where((r) => targetIds.contains(r.careerId)).toList();
  }

  /// Simulates switching from current career to target career
  static Map<String, dynamic> simulateCareerSwitch({
    required String currentCareerId,
    required String targetCareerId,
    Set<String> completedSkillIds = const {},
    List<PortfolioProjectModel> portfolio = const [],
  }) {
    final currentCareer = CareerService.getCareerById(currentCareerId);
    final targetCareer = CareerService.getCareerById(targetCareerId);

    final currentReqs = currentCareer?.requiredSkills ?? [];
    final targetReqs = targetCareer?.requiredSkills ?? [];

    final transferableSkills = currentReqs.where((s) => targetReqs.any((tr) => tr.toLowerCase() == s.toLowerCase())).toList();
    final newRequirements = targetReqs.where((tr) => !currentReqs.any((cr) => cr.toLowerCase() == tr.toLowerCase())).toList();

    return {
      'currentCareerName': currentCareer?.name ?? 'Current Goal',
      'targetCareerName': targetCareer?.name ?? 'Target Goal',
      'transferableSkills': transferableSkills,
      'newRequirements': newRequirements,
      'keepableProjectsCount': portfolio.length,
    };
  }
}
