import '../models/career_explanation_model.dart';
import '../models/evidence_gap_closure_model.dart';
import '../models/career_impact_model.dart';
import '../models/career_model.dart';

class CareerIntelligenceExplanationService {
  /// Explains a recommended action from Action Engine / Command Center
  static CareerExplanation explainAction({
    required String actionTitle,
    required String reason,
    EvidenceGapClosure? relatedGap,
  }) {
    final facts = <String>[
      'Action source: Career Action Engine / Gap Closure Workspace',
      'Target career: Data Scientist',
    ];

    if (relatedGap != null) {
      facts.add('Requirement: ${relatedGap.requirementName}');
      facts.add('Learning state: ${relatedGap.hasLearning ? "Completed ✓" : "Incomplete ✗"}');
      facts.add('Project state: ${relatedGap.hasProject ? "Built ✓" : "Not built ✗"}');
      facts.add('Validation state: ${relatedGap.hasValidation ? "Validated ✓" : "Unvalidated ✗"}');
    }

    final relationships = <String>[
      'Prerequisite Skill -> Career Requirement',
      'Project Evidence -> Validation Status',
      'Evidence Status -> Gap Closure State',
    ];

    final conditions = <String>[
      '✓ Complete required learning module in Learning Hub',
      '✓ Build or improve practical project for requirement',
      '✓ Add verified GitHub repository link in Project Validator',
    ];

    return CareerExplanation(
      title: 'Action Explanation: $actionTitle',
      summary: 'Recommended based on your current open evidence gap requirements.',
      reason: reason,
      sourceType: 'ACTION_ENGINE',
      sourceId: 'action_${actionTitle.hashCode}',
      sourceLabel: 'Career Action Engine',
      trustLabel: 'CALCULATED',
      facts: facts,
      relationships: relationships,
      missingInformation: relatedGap?.hasValidation == false ? 'GitHub repository validation record is missing.' : 'None',
      changeConditions: conditions,
      navigationTarget: 'GAP_CLOSURE',
    );
  }

  /// Explains an evidence gap status
  static CareerExplanation explainGap(EvidenceGapClosure gap) {
    return CareerExplanation(
      title: 'Gap Explanation: ${gap.requirementName}',
      summary: 'Requirement status is currently ${gap.status}.',
      reason: gap.reasonOpen,
      sourceType: 'GAP_CLOSURE',
      sourceId: gap.id,
      sourceLabel: 'Evidence Gap Closure Engine',
      trustLabel: gap.hasEvidence ? 'VERIFIED' : 'CALCULATED',
      facts: [
        'Requirement Name: ${gap.requirementName}',
        'Learning Record: ${gap.hasLearning ? "Found" : "Not Found"}',
        'Project Record: ${gap.hasProject ? "Found" : "Not Found"}',
        'Repository Validation: ${gap.hasValidation ? "Verified" : "Missing"}',
      ],
      relationships: [
        'Learning Module -> Practical Skill',
        'Portfolio Project -> Repository Link',
        'Repository Link -> Authoritative Evidence',
      ],
      missingInformation: !gap.hasValidation ? 'Verified GitHub URL in Project Validator.' : 'None',
      changeConditions: [
        'Link a verified GitHub repository in Project Validator to achieve CLOSED status.',
      ],
      navigationTarget: 'PROJECT_VALIDATOR',
    );
  }

  /// Explains a continuous verification change impact
  static CareerExplanation explainChange(CareerImpactResult result) {
    return CareerExplanation(
      title: 'Change Explanation: ${result.event.eventType}',
      summary: result.summary,
      reason: 'Continuous Verification Engine detected an activity change for ${result.event.entityId}.',
      sourceType: 'CONTINUOUS_VERIFICATION',
      sourceId: result.event.id,
      sourceLabel: 'Continuous Career Evidence Verification',
      trustLabel: 'CALCULATED',
      facts: [
        'Event Type: ${result.event.eventType}',
        'Entity ID: ${result.event.entityId}',
        'Affected Requirements: ${result.affectedRequirementsCount}',
        'Affected Gaps: ${result.affectedGapsCount}',
        'Affected Opportunities: ${result.affectedOpportunitiesCount}',
      ],
      relationships: [
        'Source Activity -> Targeted Re-evaluation',
        'Derived State -> Updated Gap / Requirement Match',
      ],
      missingInformation: 'None. Event data lineage fully recorded.',
      changeConditions: [
        'Re-running manual recheck will verify identical deterministic state.',
      ],
      navigationTarget: 'CHANGE_IMPACT',
    );
  }

  /// Explains a target career selection
  static CareerExplanation explainCareer(CareerModel career) {
    return CareerExplanation(
      title: 'Career Explanation: ${career.name}',
      summary: 'Target career goal selected by student.',
      reason: 'You selected ${career.name} as your primary career goal in EngiGuide Career OS.',
      sourceType: 'CAREER_OS',
      sourceId: career.id,
      sourceLabel: 'EngiGuide Career OS',
      trustLabel: 'USER-RECORDED',
      facts: [
        'Career Name: ${career.name}',
        'Category: ${career.category}',
        'Required Skills Count: ${career.requiredSkills.length}',
      ],
      relationships: [
        'Primary Career Goal -> Requirement Mapping',
        'Requirement Mapping -> Evidence Gap Analysis',
      ],
      missingInformation: 'None. User choice is explicit.',
      changeConditions: [
        'Changing primary career goal in Career OS updates target requirements context.',
      ],
      navigationTarget: 'CAREER_OS',
    );
  }
}
