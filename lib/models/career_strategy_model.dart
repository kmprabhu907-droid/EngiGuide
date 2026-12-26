import 'career_action_model.dart';

class StrategyBlocker {
  final String title;
  final String reason;
  final String blockedRequirement;
  final String actionId;

  StrategyBlocker({
    required this.title,
    required this.reason,
    required this.blockedRequirement,
    required this.actionId,
  });

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'reason': reason,
      'blockedRequirement': blockedRequirement,
      'actionId': actionId,
    };
  }

  factory StrategyBlocker.fromMap(Map<String, dynamic> map) {
    return StrategyBlocker(
      title: map['title'] ?? '',
      reason: map['reason'] ?? '',
      blockedRequirement: map['blockedRequirement'] ?? '',
      actionId: map['actionId'] ?? '',
    );
  }
}

class CareerStrategy {
  final String primaryCareerId;
  final String primaryCareerName;
  final String dataQualityLabel;
  final List<CareerActionModel> topPriorities;
  final List<StrategyBlocker> currentBlockers;
  final Map<String, int> requirementCoverageSummary;
  final int verifiedOpportunitiesAnalyzed;

  CareerStrategy({
    required this.primaryCareerId,
    required this.primaryCareerName,
    required this.dataQualityLabel,
    required this.topPriorities,
    required this.currentBlockers,
    required this.requirementCoverageSummary,
    required this.verifiedOpportunitiesAnalyzed,
  });

  Map<String, dynamic> toMap() {
    return {
      'primaryCareerId': primaryCareerId,
      'primaryCareerName': primaryCareerName,
      'dataQualityLabel': dataQualityLabel,
      'topPriorities': topPriorities.map((p) => p.toMap()).toList(),
      'currentBlockers': currentBlockers.map((b) => b.toMap()).toList(),
      'requirementCoverageSummary': requirementCoverageSummary,
      'verifiedOpportunitiesAnalyzed': verifiedOpportunitiesAnalyzed,
    };
  }

  factory CareerStrategy.fromMap(Map<String, dynamic> map) {
    return CareerStrategy(
      primaryCareerId: map['primaryCareerId'] ?? '',
      primaryCareerName: map['primaryCareerName'] ?? '',
      dataQualityLabel: map['dataQualityLabel'] ?? 'HIGH',
      topPriorities: (map['topPriorities'] as List<dynamic>?)?.map((p) => CareerActionModel.fromMap(p)).toList() ?? [],
      currentBlockers: (map['currentBlockers'] as List<dynamic>?)?.map((b) => StrategyBlocker.fromMap(b)).toList() ?? [],
      requirementCoverageSummary: Map<String, int>.from(map['requirementCoverageSummary'] ?? {}),
      verifiedOpportunitiesAnalyzed: map['verifiedOpportunitiesAnalyzed'] ?? 0,
    );
  }
}
