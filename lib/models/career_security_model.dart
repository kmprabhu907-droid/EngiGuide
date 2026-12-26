class SecurityCheckResult {
  final String checkId;
  final String name;
  final String category; // 'AUTHENTICATION', 'AUTHORIZATION', 'USER_ISOLATION', 'SYNC_SECURITY', 'CACHE_SECURITY', 'AI_PRIVACY', 'TELEMETRY_PRIVACY'
  final String status; // 'VERIFIED', 'FAILED', 'REQUIRES_CONFIGURATION', 'UNAVAILABLE', 'NOT_CHECKED'
  final String severity; // 'CRITICAL', 'HIGH', 'MEDIUM', 'LOW', 'INFO'
  final String timestamp;
  final String message;

  SecurityCheckResult({
    required this.checkId,
    required this.name,
    required this.category,
    required this.status,
    required this.severity,
    required this.timestamp,
    required this.message,
  });

  Map<String, dynamic> toMap() {
    return {
      'checkId': checkId,
      'name': name,
      'category': category,
      'status': status,
      'severity': severity,
      'timestamp': timestamp,
      'message': message,
    };
  }

  factory SecurityCheckResult.fromMap(Map<String, dynamic> map) {
    return SecurityCheckResult(
      checkId: map['checkId'] ?? '',
      name: map['name'] ?? '',
      category: map['category'] ?? 'USER_ISOLATION',
      status: map['status'] ?? 'NOT_CHECKED',
      severity: map['severity'] ?? 'MEDIUM',
      timestamp: map['timestamp'] ?? '',
      message: map['message'] ?? '',
    );
  }
}

class PrivacyTrustReport {
  final String reportId;
  final String timestamp;
  final String overallStatus; // 'VERIFIED', 'REQUIRES_CONFIGURATION', 'FAILED'
  final int verifiedCount;
  final int failedCount;
  final int unavailableCount;
  final int notCheckedCount;
  final List<SecurityCheckResult> checks;

  PrivacyTrustReport({
    required this.reportId,
    required this.timestamp,
    required this.overallStatus,
    required this.verifiedCount,
    required this.failedCount,
    required this.unavailableCount,
    required this.notCheckedCount,
    required this.checks,
  });

  Map<String, dynamic> toMap() {
    return {
      'reportId': reportId,
      'timestamp': timestamp,
      'overallStatus': overallStatus,
      'verifiedCount': verifiedCount,
      'failedCount': failedCount,
      'unavailableCount': unavailableCount,
      'notCheckedCount': notCheckedCount,
      'checks': checks.map((c) => c.toMap()).toList(),
    };
  }

  factory PrivacyTrustReport.fromMap(Map<String, dynamic> map) {
    return PrivacyTrustReport(
      reportId: map['reportId'] ?? '',
      timestamp: map['timestamp'] ?? '',
      overallStatus: map['overallStatus'] ?? 'VERIFIED',
      verifiedCount: map['verifiedCount'] ?? 0,
      failedCount: map['failedCount'] ?? 0,
      unavailableCount: map['unavailableCount'] ?? 0,
      notCheckedCount: map['notCheckedCount'] ?? 0,
      checks: (map['checks'] as List<dynamic>?)?.map((x) => SecurityCheckResult.fromMap(x)).toList() ?? [],
    );
  }
}
