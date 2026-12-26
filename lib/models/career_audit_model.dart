class AuditFinding {
  final String id;
  final String category; // 'CAREER', 'SKILL', 'PREREQUISITE', 'PROJECT', 'EVIDENCE', 'CROSS_MODULE'
  final String severity; // 'CRITICAL', 'HIGH', 'MEDIUM', 'LOW', 'INFO'
  final String title;
  final String description;
  final String sourceA;
  final String sourceB;
  final String resolutionAction;
  final String? navigationTarget;

  AuditFinding({
    required this.id,
    required this.category,
    required this.severity,
    required this.title,
    required this.description,
    required this.sourceA,
    required this.sourceB,
    required this.resolutionAction,
    this.navigationTarget,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'category': category,
      'severity': severity,
      'title': title,
      'description': description,
      'sourceA': sourceA,
      'sourceB': sourceB,
      'resolutionAction': resolutionAction,
      'navigationTarget': navigationTarget,
    };
  }

  factory AuditFinding.fromMap(Map<String, dynamic> map) {
    return AuditFinding(
      id: map['id'] ?? '',
      category: map['category'] ?? 'CROSS_MODULE',
      severity: map['severity'] ?? 'MEDIUM',
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      sourceA: map['sourceA'] ?? '',
      sourceB: map['sourceB'] ?? '',
      resolutionAction: map['resolutionAction'] ?? '',
      navigationTarget: map['navigationTarget'],
    );
  }
}

class AuditReport {
  final String auditId;
  final String timestamp;
  final String status; // 'HEALTHY', 'WARNING', 'ERROR', 'PARTIAL'
  final int checksRunCount;
  final int healthyCount;
  final int warningCount;
  final int errorCount;
  final List<AuditFinding> findings;

  AuditReport({
    required this.auditId,
    required this.timestamp,
    required this.status,
    required this.checksRunCount,
    required this.healthyCount,
    required this.warningCount,
    required this.errorCount,
    required this.findings,
  });

  Map<String, dynamic> toMap() {
    return {
      'auditId': auditId,
      'timestamp': timestamp,
      'status': status,
      'checksRunCount': checksRunCount,
      'healthyCount': healthyCount,
      'warningCount': warningCount,
      'errorCount': errorCount,
      'findings': findings.map((f) => f.toMap()).toList(),
    };
  }

  factory AuditReport.fromMap(Map<String, dynamic> map) {
    return AuditReport(
      auditId: map['auditId'] ?? '',
      timestamp: map['timestamp'] ?? '',
      status: map['status'] ?? 'HEALTHY',
      checksRunCount: map['checksRunCount'] ?? 0,
      healthyCount: map['healthyCount'] ?? 0,
      warningCount: map['warningCount'] ?? 0,
      errorCount: map['errorCount'] ?? 0,
      findings: (map['findings'] as List<dynamic>?)?.map((x) => AuditFinding.fromMap(x)).toList() ?? [],
    );
  }
}
