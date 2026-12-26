class SyncOperationItem {
  final String operationId;
  final String entityType; // 'PROJECT', 'LEARNING', 'EVIDENCE', 'CAREER_GOAL'
  final String entityId;
  final String operationType; // 'CREATE', 'UPDATE', 'DELETE'
  final String syncStatus; // 'PENDING', 'SYNCING', 'SYNCED', 'FAILED', 'CONFLICT'
  final int retryCount;
  final String createdAt;
  final String userId;

  SyncOperationItem({
    required this.operationId,
    required this.entityType,
    required this.entityId,
    required this.operationType,
    required this.syncStatus,
    required this.retryCount,
    required this.createdAt,
    required this.userId,
  });

  Map<String, dynamic> toMap() {
    return {
      'operationId': operationId,
      'entityType': entityType,
      'entityId': entityId,
      'operationType': operationType,
      'syncStatus': syncStatus,
      'retryCount': retryCount,
      'createdAt': createdAt,
      'userId': userId,
    };
  }

  factory SyncOperationItem.fromMap(Map<String, dynamic> map) {
    return SyncOperationItem(
      operationId: map['operationId'] ?? '',
      entityType: map['entityType'] ?? '',
      entityId: map['entityId'] ?? '',
      operationType: map['operationType'] ?? 'UPDATE',
      syncStatus: map['syncStatus'] ?? 'PENDING',
      retryCount: map['retryCount'] ?? 0,
      createdAt: map['createdAt'] ?? '',
      userId: map['userId'] ?? '',
    );
  }
}

class SyncQueueReport {
  final String connectivityState; // 'ONLINE', 'OFFLINE', 'RECONNECTING'
  final int pendingCount;
  final int syncedCount;
  final int failedCount;
  final int conflictCount;
  final List<SyncOperationItem> items;

  SyncQueueReport({
    required this.connectivityState,
    required this.pendingCount,
    required this.syncedCount,
    required this.failedCount,
    required this.conflictCount,
    required this.items,
  });

  Map<String, dynamic> toMap() {
    return {
      'connectivityState': connectivityState,
      'pendingCount': pendingCount,
      'syncedCount': syncedCount,
      'failedCount': failedCount,
      'conflictCount': conflictCount,
      'items': items.map((i) => i.toMap()).toList(),
    };
  }

  factory SyncQueueReport.fromMap(Map<String, dynamic> map) {
    return SyncQueueReport(
      connectivityState: map['connectivityState'] ?? 'ONLINE',
      pendingCount: map['pendingCount'] ?? 0,
      syncedCount: map['syncedCount'] ?? 0,
      failedCount: map['failedCount'] ?? 0,
      conflictCount: map['conflictCount'] ?? 0,
      items: (map['items'] as List<dynamic>?)?.map((x) => SyncOperationItem.fromMap(x)).toList() ?? [],
    );
  }
}
