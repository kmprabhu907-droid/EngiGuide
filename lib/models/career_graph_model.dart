class CareerGraphNode {
  final String id;
  final String type; // 'LEARNING', 'SKILL', 'PRACTICE', 'PROJECT', 'VALIDATION', 'PORTFOLIO', 'RESUME', 'CAREER', 'OPPORTUNITY', 'CERTIFICATE', 'ACHIEVEMENT'
  final String sourceId;
  final String title;
  final String subtitle;
  final String status; // 'VERIFIED', 'SUPPORTED', 'USER_PROVIDED', 'MISSING', 'IN_PROGRESS'
  final Map<String, String> metadata;

  CareerGraphNode({
    required this.id,
    required this.type,
    required this.sourceId,
    required this.title,
    this.subtitle = '',
    this.status = 'VERIFIED',
    this.metadata = const {},
  });

  factory CareerGraphNode.fromMap(Map<String, dynamic> map) {
    return CareerGraphNode(
      id: map['id'] ?? '',
      type: map['type'] ?? 'SKILL',
      sourceId: map['sourceId'] ?? '',
      title: map['title'] ?? '',
      subtitle: map['subtitle'] ?? '',
      status: map['status'] ?? 'VERIFIED',
      metadata: Map<String, String>.from(map['metadata'] ?? {}),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'type': type,
      'sourceId': sourceId,
      'title': title,
      'subtitle': subtitle,
      'status': status,
      'metadata': metadata,
    };
  }
}

class CareerGraphEdge {
  final String sourceNodeId;
  final String targetNodeId;
  final String relationshipType; // 'LEADS_TO', 'DEMONSTRATES', 'VALIDATES', 'INCLUDED_IN', 'SUPPORTS', 'REQUIRES', 'TARGETS', 'RELATED_TO'

  CareerGraphEdge({
    required this.sourceNodeId,
    required this.targetNodeId,
    required this.relationshipType,
  });

  factory CareerGraphEdge.fromMap(Map<String, dynamic> map) {
    return CareerGraphEdge(
      sourceNodeId: map['sourceNodeId'] ?? '',
      targetNodeId: map['targetNodeId'] ?? '',
      relationshipType: map['relationshipType'] ?? 'RELATED_TO',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'sourceNodeId': sourceNodeId,
      'targetNodeId': targetNodeId,
      'relationshipType': relationshipType,
    };
  }
}
