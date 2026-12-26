import '../models/evidence_gap_closure_model.dart';
import '../models/project_model.dart';
import 'career_service.dart';

class EvidenceGapClosureService {
  /// Evaluates open gaps for a target career against real student progress
  static List<EvidenceGapClosure> getOpenGaps({
    required String targetCareerId,
    Set<String> completedSkillIds = const {},
    List<PortfolioProjectModel> portfolio = const [],
  }) {
    final career = CareerService.getCareerById(targetCareerId);
    final reqs = career?.requiredSkills ?? ['python for data science', 'sql & querying', 'statistics & probability', 'pandas & numpy', 'machine learning'];

    final List<EvidenceGapClosure> gaps = [];

    for (final req in reqs) {
      final reqClean = req.toLowerCase();

      final bool hasLearning = completedSkillIds.any((c) => c.toLowerCase().contains(reqClean) || reqClean.contains(c.toLowerCase()));

      final matchingProjects = portfolio.where((p) {
        final pTitle = p.title.toLowerCase();
        final pId = p.projectId.toLowerCase();
        final reqWords = reqClean.split(' ').where((w) => w.length > 3).toList();
        return pTitle.contains(reqClean) || reqClean.contains(pTitle) ||
               pId.contains(reqClean) || reqClean.contains(pId) ||
               reqWords.any((w) => pTitle.contains(w) || pId.contains(w));
      }).toList();

      final bool hasProject = matchingProjects.isNotEmpty;
      final bool hasValidation = matchingProjects.any((p) => p.githubUrl.isNotEmpty);
      final bool hasEvidence = hasLearning && hasProject && hasValidation;

      String status;
      String reason;

      if (hasEvidence) {
        status = 'CLOSED';
        reason = 'Authoritative evidence records exist (Learning, Project, Repository Validation).';
      } else if (hasLearning || hasProject) {
        status = 'PARTIALLY_CLOSED';
        if (!hasLearning) {
          reason = 'Project exists but learning completion is not recorded.';
        } else if (!hasProject) {
          reason = 'Learning completion recorded, but no portfolio project is linked.';
        } else {
          reason = 'Project exists but lacks verified GitHub repository evidence.';
        }
      } else {
        status = 'OPEN';
        reason = 'No recorded learning or project evidence found for this requirement.';
      }

      final List<String> steps = [
        '1. Complete prerequisite requirements',
        '2. Complete $req learning module in Learning Hub',
        '3. Build or improve practical project for $req',
        '4. Validate project via GitHub repository link',
        '5. Record verified evidence in Evidence Vault',
      ];

      gaps.add(
        EvidenceGapClosure(
          id: 'gap_${req.hashCode}',
          requirementId: req,
          requirementName: req,
          careerId: targetCareerId,
          status: status,
          reasonOpen: reason,
          hasLearning: hasLearning,
          hasProject: hasProject,
          hasValidation: hasValidation,
          hasEvidence: hasEvidence,
          prerequisites: ['Python Basics', 'Git Fundamentals'],
          closurePathSteps: steps,
        ),
      );
    }

    return gaps;
  }

  /// Rechecks gap closure status deterministically
  static String checkGapClosure(EvidenceGapClosure gap) {
    if (gap.hasEvidence) return 'CLOSED';
    if (gap.hasLearning || gap.hasProject) return 'PARTIALLY_CLOSED';
    return 'OPEN';
  }
}
