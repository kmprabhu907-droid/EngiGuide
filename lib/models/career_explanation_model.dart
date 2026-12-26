class CareerExplanation {
  final String title;
  final String summary;
  final String reason;
  final String sourceType; // 'CAREER_OS', 'GAP_CLOSURE', 'OPPORTUNITY_MATCH', 'ACTION_ENGINE', 'CONTINUOUS_VERIFICATION'
  final String sourceId;
  final String sourceLabel;
  final String trustLabel; // 'VERIFIED', 'CALCULATED', 'USER-RECORDED', 'EXTERNAL', 'UNAVAILABLE'
  final List<String> facts;
  final List<String> relationships;
  final String missingInformation;
  final List<String> changeConditions;
  final String? navigationTarget;

  CareerExplanation({
    required this.title,
    required this.summary,
    required this.reason,
    required this.sourceType,
    required this.sourceId,
    required this.sourceLabel,
    required this.trustLabel,
    required this.facts,
    required this.relationships,
    required this.missingInformation,
    required this.changeConditions,
    this.navigationTarget,
  });

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'summary': summary,
      'reason': reason,
      'sourceType': sourceType,
      'sourceId': sourceId,
      'sourceLabel': sourceLabel,
      'trustLabel': trustLabel,
      'facts': facts,
      'relationships': relationships,
      'missingInformation': missingInformation,
      'changeConditions': changeConditions,
      'navigationTarget': navigationTarget,
    };
  }

  factory CareerExplanation.fromMap(Map<String, dynamic> map) {
    return CareerExplanation(
      title: map['title'] ?? '',
      summary: map['summary'] ?? '',
      reason: map['reason'] ?? '',
      sourceType: map['sourceType'] ?? '',
      sourceId: map['sourceId'] ?? '',
      sourceLabel: map['sourceLabel'] ?? '',
      trustLabel: map['trustLabel'] ?? 'CALCULATED',
      facts: List<String>.from(map['facts'] ?? []),
      relationships: List<String>.from(map['relationships'] ?? []),
      missingInformation: map['missingInformation'] ?? '',
      changeConditions: List<String>.from(map['changeConditions'] ?? []),
      navigationTarget: map['navigationTarget'],
    );
  }
}
