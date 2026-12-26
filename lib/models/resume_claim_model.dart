class ResumeClaimModel {
  final String claimText;
  final String status; // 'VERIFIED', 'SUPPORTED', 'USER_PROVIDED', 'UNVERIFIED', 'CONFLICTING', 'MISSING'
  final String evidenceSource;
  final String explanation;

  ResumeClaimModel({
    required this.claimText,
    this.status = 'VERIFIED',
    required this.evidenceSource,
    required this.explanation,
  });

  factory ResumeClaimModel.fromMap(Map<String, dynamic> map) {
    return ResumeClaimModel(
      claimText: map['claimText'] ?? '',
      status: map['status'] ?? 'VERIFIED',
      evidenceSource: map['evidenceSource'] ?? '',
      explanation: map['explanation'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'claimText': claimText,
      'status': status,
      'evidenceSource': evidenceSource,
      'explanation': explanation,
    };
  }
}
