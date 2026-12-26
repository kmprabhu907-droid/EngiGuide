class EvidenceModel {
  final String id;
  final String userId;
  final String type; // 'LEARNING', 'PROJECT', 'CERTIFICATE', 'ACHIEVEMENT'
  final String title;
  final String sourceEntity; // 'Learning Hub', 'Project Validator', 'Portfolio', 'Student Profile'
  final String sourceId;
  final String status; // 'VERIFIED', 'SUPPORTED', 'USER_PROVIDED', 'PENDING_REVIEW', 'EXPIRED', 'INVALID', 'MISSING'
  final String externalUrl;
  final String createdAt;

  EvidenceModel({
    required this.id,
    required this.userId,
    required this.type,
    required this.title,
    required this.sourceEntity,
    required this.sourceId,
    this.status = 'VERIFIED',
    this.externalUrl = '',
    String? createdAt,
  }) : createdAt = createdAt ?? DateTime.now().toIso8601String().substring(0, 10);

  factory EvidenceModel.fromMap(Map<String, dynamic> map) {
    return EvidenceModel(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      type: map['type'] ?? 'LEARNING',
      title: map['title'] ?? '',
      sourceEntity: map['sourceEntity'] ?? '',
      sourceId: map['sourceId'] ?? '',
      status: map['status'] ?? 'VERIFIED',
      externalUrl: map['externalUrl'] ?? '',
      createdAt: map['createdAt'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'type': type,
      'title': title,
      'sourceEntity': sourceEntity,
      'sourceId': sourceId,
      'status': status,
      'externalUrl': externalUrl,
      'createdAt': createdAt,
    };
  }
}
