import 'career_model.dart';
import 'evidence_gap_closure_model.dart';
import 'career_impact_model.dart';

class CareerCommandCenterData {
  final CareerModel? primaryCareer;
  final String careerDomain;
  final String nextBestAction;
  final String actionReason;
  final int learningCompletedCount;
  final int projectsCompletedCount;
  final int evidenceLinkedCount;
  final int openGapsCount;
  final EvidenceGapClosure? highestPriorityGap;
  final CareerImpactResult? recentChange;
  final String viewMode; // 'FOCUS' or 'FULL'

  CareerCommandCenterData({
    required this.primaryCareer,
    required this.careerDomain,
    required this.nextBestAction,
    required this.actionReason,
    required this.learningCompletedCount,
    required this.projectsCompletedCount,
    required this.evidenceLinkedCount,
    required this.openGapsCount,
    required this.highestPriorityGap,
    required this.recentChange,
    this.viewMode = 'FULL',
  });

  Map<String, dynamic> toMap() {
    return {
      'primaryCareerId': primaryCareer?.id,
      'primaryCareerName': primaryCareer?.name,
      'careerDomain': careerDomain,
      'nextBestAction': nextBestAction,
      'actionReason': actionReason,
      'learningCompletedCount': learningCompletedCount,
      'projectsCompletedCount': projectsCompletedCount,
      'evidenceLinkedCount': evidenceLinkedCount,
      'openGapsCount': openGapsCount,
      'highestPriorityGap': highestPriorityGap?.toMap(),
      'recentChange': recentChange?.toMap(),
      'viewMode': viewMode,
    };
  }
}
