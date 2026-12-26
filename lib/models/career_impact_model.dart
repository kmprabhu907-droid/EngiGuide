class CareerEvidenceChangeEvent {
  final String id;
  final String eventType; // 'SKILL_PROGRESS_CHANGED', 'PROJECT_VALIDATION_CHANGED', etc.
  final String entityType; // 'SKILL', 'PROJECT', 'EVIDENCE', 'CAREER_GOAL'
  final String entityId;
  final List<String> affectedSkillIds;
  final List<String> affectedProjectIds;
  final List<String> affectedCareerIds;
  final List<String> affectedOpportunityIds;
  final String timestamp;
  final String userId;

  CareerEvidenceChangeEvent({
    required this.id,
    required this.eventType,
    required this.entityType,
    required this.entityId,
    required this.affectedSkillIds,
    required this.affectedProjectIds,
    required this.affectedCareerIds,
    required this.affectedOpportunityIds,
    required this.timestamp,
    required this.userId,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'eventType': eventType,
      'entityType': entityType,
      'entityId': entityId,
      'affectedSkillIds': affectedSkillIds,
      'affectedProjectIds': affectedProjectIds,
      'affectedCareerIds': affectedCareerIds,
      'affectedOpportunityIds': affectedOpportunityIds,
      'timestamp': timestamp,
      'userId': userId,
    };
  }

  factory CareerEvidenceChangeEvent.fromMap(Map<String, dynamic> map) {
    return CareerEvidenceChangeEvent(
      id: map['id'] ?? '',
      eventType: map['eventType'] ?? 'SKILL_PROGRESS_CHANGED',
      entityType: map['entityType'] ?? 'SKILL',
      entityId: map['entityId'] ?? '',
      affectedSkillIds: List<String>.from(map['affectedSkillIds'] ?? []),
      affectedProjectIds: List<String>.from(map['affectedProjectIds'] ?? []),
      affectedCareerIds: List<String>.from(map['affectedCareerIds'] ?? []),
      affectedOpportunityIds: List<String>.from(map['affectedOpportunityIds'] ?? []),
      timestamp: map['timestamp'] ?? '',
      userId: map['userId'] ?? '',
    );
  }
}

class CareerImpactResult {
  final CareerEvidenceChangeEvent event;
  final String summary;
  final int affectedRequirementsCount;
  final int affectedGapsCount;
  final int affectedOpportunitiesCount;

  CareerImpactResult({
    required this.event,
    required this.summary,
    required this.affectedRequirementsCount,
    required this.affectedGapsCount,
    required this.affectedOpportunitiesCount,
  });

  Map<String, dynamic> toMap() {
    return {
      'event': event.toMap(),
      'summary': summary,
      'affectedRequirementsCount': affectedRequirementsCount,
      'affectedGapsCount': affectedGapsCount,
      'affectedOpportunitiesCount': affectedOpportunitiesCount,
    };
  }

  factory CareerImpactResult.fromMap(Map<String, dynamic> map) {
    return CareerImpactResult(
      event: CareerEvidenceChangeEvent.fromMap(map['event'] ?? {}),
      summary: map['summary'] ?? '',
      affectedRequirementsCount: map['affectedRequirementsCount'] ?? 0,
      affectedGapsCount: map['affectedGapsCount'] ?? 0,
      affectedOpportunitiesCount: map['affectedOpportunitiesCount'] ?? 0,
    );
  }
}
