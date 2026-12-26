class ModuleHealthStatus {
  final String moduleId;
  final String moduleName;
  final String status; // 'HEALTHY', 'DEGRADED', 'ERROR', 'UNAVAILABLE', 'STALE', 'NOT_CHECKED'
  final String lastChecked;
  final String lastSuccessfulOperation;
  final String? lastFailure;
  final String dependencyStatus;
  final String dataFreshness; // 'FRESH', 'STALE', 'UNKNOWN'
  final String version;

  ModuleHealthStatus({
    required this.moduleId,
    required this.moduleName,
    required this.status,
    required this.lastChecked,
    required this.lastSuccessfulOperation,
    this.lastFailure,
    required this.dependencyStatus,
    required this.dataFreshness,
    this.version = '1.0.0',
  });

  Map<String, dynamic> toMap() {
    return {
      'moduleId': moduleId,
      'moduleName': moduleName,
      'status': status,
      'lastChecked': lastChecked,
      'lastSuccessfulOperation': lastSuccessfulOperation,
      'lastFailure': lastFailure,
      'dependencyStatus': dependencyStatus,
      'dataFreshness': dataFreshness,
      'version': version,
    };
  }

  factory ModuleHealthStatus.fromMap(Map<String, dynamic> map) {
    return ModuleHealthStatus(
      moduleId: map['moduleId'] ?? '',
      moduleName: map['moduleName'] ?? '',
      status: map['status'] ?? 'NOT_CHECKED',
      lastChecked: map['lastChecked'] ?? '',
      lastSuccessfulOperation: map['lastSuccessfulOperation'] ?? '',
      lastFailure: map['lastFailure'],
      dependencyStatus: map['dependencyStatus'] ?? 'HEALTHY',
      dataFreshness: map['dataFreshness'] ?? 'FRESH',
      version: map['version'] ?? '1.0.0',
    );
  }
}

class OperationTelemetry {
  final String operationId;
  final String moduleId;
  final String operationType;
  final String startedAt;
  final String completedAt;
  final int durationMs;
  final String status; // 'SUCCESS', 'FAILED', 'DEGRADED'
  final String? failureType; // 'NETWORK', 'DATABASE', 'CACHE', 'VALIDATION'

  OperationTelemetry({
    required this.operationId,
    required this.moduleId,
    required this.operationType,
    required this.startedAt,
    required this.completedAt,
    required this.durationMs,
    required this.status,
    this.failureType,
  });

  Map<String, dynamic> toMap() {
    return {
      'operationId': operationId,
      'moduleId': moduleId,
      'operationType': operationType,
      'startedAt': startedAt,
      'completedAt': completedAt,
      'durationMs': durationMs,
      'status': status,
      'failureType': failureType,
    };
  }

  factory OperationTelemetry.fromMap(Map<String, dynamic> map) {
    return OperationTelemetry(
      operationId: map['operationId'] ?? '',
      moduleId: map['moduleId'] ?? '',
      operationType: map['operationType'] ?? '',
      startedAt: map['startedAt'] ?? '',
      completedAt: map['completedAt'] ?? '',
      durationMs: map['durationMs'] ?? 0,
      status: map['status'] ?? 'SUCCESS',
      failureType: map['failureType'],
    );
  }
}

class SystemHealthSnapshot {
  final String snapshotId;
  final String timestamp;
  final String overallStatus; // 'HEALTHY', 'DEGRADED', 'ERROR', 'PARTIAL'
  final int healthyCount;
  final int degradedCount;
  final int errorCount;
  final int unavailableCount;
  final int staleCount;
  final List<ModuleHealthStatus> moduleStatuses;
  final List<OperationTelemetry> telemetryLogs;

  SystemHealthSnapshot({
    required this.snapshotId,
    required this.timestamp,
    required this.overallStatus,
    required this.healthyCount,
    required this.degradedCount,
    required this.errorCount,
    required this.unavailableCount,
    required this.staleCount,
    required this.moduleStatuses,
    required this.telemetryLogs,
  });

  Map<String, dynamic> toMap() {
    return {
      'snapshotId': snapshotId,
      'timestamp': timestamp,
      'overallStatus': overallStatus,
      'healthyCount': healthyCount,
      'degradedCount': degradedCount,
      'errorCount': errorCount,
      'unavailableCount': unavailableCount,
      'staleCount': staleCount,
      'moduleStatuses': moduleStatuses.map((m) => m.toMap()).toList(),
      'telemetryLogs': telemetryLogs.map((t) => t.toMap()).toList(),
    };
  }

  factory SystemHealthSnapshot.fromMap(Map<String, dynamic> map) {
    return SystemHealthSnapshot(
      snapshotId: map['snapshotId'] ?? '',
      timestamp: map['timestamp'] ?? '',
      overallStatus: map['overallStatus'] ?? 'HEALTHY',
      healthyCount: map['healthyCount'] ?? 0,
      degradedCount: map['degradedCount'] ?? 0,
      errorCount: map['errorCount'] ?? 0,
      unavailableCount: map['unavailableCount'] ?? 0,
      staleCount: map['staleCount'] ?? 0,
      moduleStatuses: (map['moduleStatuses'] as List<dynamic>?)?.map((x) => ModuleHealthStatus.fromMap(x)).toList() ?? [],
      telemetryLogs: (map['telemetryLogs'] as List<dynamic>?)?.map((x) => OperationTelemetry.fromMap(x)).toList() ?? [],
    );
  }
}
