class EvidenceGapClosure {
  final String id;
  final String requirementId;
  final String requirementName;
  final String careerId;
  final String status; // 'OPEN', 'PARTIALLY_CLOSED', 'CLOSED', 'UNVERIFIED'
  final String reasonOpen;
  final bool hasLearning;
  final bool hasProject;
  final bool hasValidation;
  final bool hasEvidence;
  final List<String> prerequisites;
  final List<String> closurePathSteps;

  EvidenceGapClosure({
    required this.id,
    required this.requirementId,
    required this.requirementName,
    required this.careerId,
    required this.status,
    required this.reasonOpen,
    required this.hasLearning,
    required this.hasProject,
    required this.hasValidation,
    required this.hasEvidence,
    required this.prerequisites,
    required this.closurePathSteps,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'requirementId': requirementId,
      'requirementName': requirementName,
      'careerId': careerId,
      'status': status,
      'reasonOpen': reasonOpen,
      'hasLearning': hasLearning,
      'hasProject': hasProject,
      'hasValidation': hasValidation,
      'hasEvidence': hasEvidence,
      'prerequisites': prerequisites,
      'closurePathSteps': closurePathSteps,
    };
  }

  factory EvidenceGapClosure.fromMap(Map<String, dynamic> map) {
    return EvidenceGapClosure(
      id: map['id'] ?? '',
      requirementId: map['requirementId'] ?? '',
      requirementName: map['requirementName'] ?? '',
      careerId: map['careerId'] ?? '',
      status: map['status'] ?? 'OPEN',
      reasonOpen: map['reasonOpen'] ?? '',
      hasLearning: map['hasLearning'] ?? false,
      hasProject: map['hasProject'] ?? false,
      hasValidation: map['hasValidation'] ?? false,
      hasEvidence: map['hasEvidence'] ?? false,
      prerequisites: List<String>.from(map['prerequisites'] ?? []),
      closurePathSteps: List<String>.from(map['closurePathSteps'] ?? []),
    );
  }
}
