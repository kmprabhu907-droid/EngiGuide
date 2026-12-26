class CareerActionModel {
  final String id;
  final String userId;
  final String actionType; // 'LEARN_SKILL', 'BUILD_PROJECT', 'VALIDATE_PROJECT', 'ADD_TO_PORTFOLIO', 'UPDATE_RESUME', 'REVIEW_OPPORTUNITY'
  final String title;
  final String description;
  final String reason; // Explanation of why this action exists
  final String sourceType; // 'Career Hub', 'Skill DNA', 'Project Validator', 'Portfolio Engine', 'Resume Engine', 'Opportunity Hub'
  final String sourceId;
  final String careerId;
  final String skillId;
  final String projectId;
  final String opportunityId;
  final String priority; // 'CRITICAL', 'HIGH', 'MEDIUM', 'LOW'
  final String status; // 'RECOMMENDED', 'STARTED', 'COMPLETED', 'SKIPPED', 'BLOCKED', 'EXPIRED'
  final String expectedOutcome;
  final String createdAt;
  final String? completedAt;

  CareerActionModel({
    required this.id,
    required this.userId,
    required this.actionType,
    required this.title,
    required this.description,
    required this.reason,
    required this.sourceType,
    required this.sourceId,
    this.careerId = '',
    this.skillId = '',
    this.projectId = '',
    this.opportunityId = '',
    this.priority = 'HIGH',
    this.status = 'RECOMMENDED',
    required this.expectedOutcome,
    String? createdAt,
    this.completedAt,
  }) : createdAt = createdAt ?? DateTime.now().toIso8601String().substring(0, 10);

  factory CareerActionModel.fromMap(Map<String, dynamic> map) {
    return CareerActionModel(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      actionType: map['actionType'] ?? 'LEARN_SKILL',
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      reason: map['reason'] ?? '',
      sourceType: map['sourceType'] ?? 'Career Hub',
      sourceId: map['sourceId'] ?? '',
      careerId: map['careerId'] ?? '',
      skillId: map['skillId'] ?? '',
      projectId: map['projectId'] ?? '',
      opportunityId: map['opportunityId'] ?? '',
      priority: map['priority'] ?? 'HIGH',
      status: map['status'] ?? 'RECOMMENDED',
      expectedOutcome: map['expectedOutcome'] ?? '',
      createdAt: map['createdAt'],
      completedAt: map['completedAt'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'actionType': actionType,
      'title': title,
      'description': description,
      'reason': reason,
      'sourceType': sourceType,
      'sourceId': sourceId,
      'careerId': careerId,
      'skillId': skillId,
      'projectId': projectId,
      'opportunityId': opportunityId,
      'priority': priority,
      'status': status,
      'expectedOutcome': expectedOutcome,
      'createdAt': createdAt,
      'completedAt': completedAt,
    };
  }

  CareerActionModel copyWith({
    String? id,
    String? userId,
    String? actionType,
    String? title,
    String? description,
    String? reason,
    String? sourceType,
    String? sourceId,
    String? careerId,
    String? skillId,
    String? projectId,
    String? opportunityId,
    String? priority,
    String? status,
    String? expectedOutcome,
    String? createdAt,
    String? completedAt,
  }) {
    return CareerActionModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      actionType: actionType ?? this.actionType,
      title: title ?? this.title,
      description: description ?? this.description,
      reason: reason ?? this.reason,
      sourceType: sourceType ?? this.sourceType,
      sourceId: sourceId ?? this.sourceId,
      careerId: careerId ?? this.careerId,
      skillId: skillId ?? this.skillId,
      projectId: projectId ?? this.projectId,
      opportunityId: opportunityId ?? this.opportunityId,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      expectedOutcome: expectedOutcome ?? this.expectedOutcome,
      createdAt: createdAt ?? this.createdAt,
      completedAt: completedAt ?? this.completedAt,
    );
  }
}
