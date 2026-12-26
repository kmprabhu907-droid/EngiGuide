class CareerRecoveryJob {
  final String id;
  final String findingId;
  final String classification; // 'SAFE_AUTOMATIC', 'SAFE_WITH_CONFIRMATION', 'MANUAL_ONLY', 'UNSAFE'
  final String status; // 'PENDING', 'RUNNING', 'SUCCEEDED', 'FAILED', 'VERIFICATION_FAILED'
  final String problemTitle;
  final String impactSummary;
  final bool sourceDataUntouched;
  final String timestamp;

  CareerRecoveryJob({
    required this.id,
    required this.findingId,
    required this.classification,
    required this.status,
    required this.problemTitle,
    required this.impactSummary,
    this.sourceDataUntouched = true,
    required this.timestamp,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'findingId': findingId,
      'classification': classification,
      'status': status,
      'problemTitle': problemTitle,
      'impactSummary': impactSummary,
      'sourceDataUntouched': sourceDataUntouched,
      'timestamp': timestamp,
    };
  }

  factory CareerRecoveryJob.fromMap(Map<String, dynamic> map) {
    return CareerRecoveryJob(
      id: map['id'] ?? '',
      findingId: map['findingId'] ?? '',
      classification: map['classification'] ?? 'SAFE_AUTOMATIC',
      status: map['status'] ?? 'PENDING',
      problemTitle: map['problemTitle'] ?? '',
      impactSummary: map['impactSummary'] ?? '',
      sourceDataUntouched: map['sourceDataUntouched'] ?? true,
      timestamp: map['timestamp'] ?? '',
    );
  }
}

class RecoveryResult {
  final CareerRecoveryJob job;
  final String verificationStatus; // 'REPAIRED_AND_VERIFIED', 'VERIFICATION_FAILED', 'MANUAL_REVIEW_REQUIRED'
  final String verificationMessage;

  RecoveryResult({
    required this.job,
    required this.verificationStatus,
    required this.verificationMessage,
  });

  Map<String, dynamic> toMap() {
    return {
      'job': job.toMap(),
      'verificationStatus': verificationStatus,
      'verificationMessage': verificationMessage,
    };
  }

  factory RecoveryResult.fromMap(Map<String, dynamic> map) {
    return RecoveryResult(
      job: CareerRecoveryJob.fromMap(map['job'] ?? {}),
      verificationStatus: map['verificationStatus'] ?? 'REPAIRED_AND_VERIFIED',
      verificationMessage: map['verificationMessage'] ?? '',
    );
  }
}
