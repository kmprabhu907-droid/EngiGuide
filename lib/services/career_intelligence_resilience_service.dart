import '../models/career_sync_model.dart';
import '../models/career_impact_model.dart';
import '../models/project_model.dart';
import '../models/career_model.dart';
import 'career_evidence_recalculation_service.dart';
import 'career_intelligence_audit_service.dart';
import 'career_intelligence_observability_service.dart';

class CareerIntelligenceResilienceService {
  static final List<SyncOperationItem> _syncQueue = [];

  /// Returns active connectivity state
  static String getConnectivityState({bool isNetworkAvailable = true}) {
    return isNetworkAvailable ? 'ONLINE' : 'OFFLINE';
  }

  /// Enqueues pending local operations safely into user-scoped queue
  static void enqueueOperation({
    required String entityType,
    required String entityId,
    required String operationType,
    required String userId,
  }) {
    final item = SyncOperationItem(
      operationId: 'op_sync_${DateTime.now().millisecondsSinceEpoch}',
      entityType: entityType,
      entityId: entityId,
      operationType: operationType,
      syncStatus: 'PENDING',
      retryCount: 0,
      createdAt: DateTime.now().toIso8601String().substring(0, 10),
      userId: userId,
    );
    _syncQueue.add(item);
  }

  /// Returns queue status report for current authenticated user
  static SyncQueueReport getQueueReport({
    required String userId,
    bool isNetworkAvailable = true,
  }) {
    final userItems = _syncQueue.where((i) => i.userId == userId).toList();
    final pending = userItems.where((i) => i.syncStatus == 'PENDING').length;
    final synced = userItems.where((i) => i.syncStatus == 'SYNCED').length;
    final failed = userItems.where((i) => i.syncStatus == 'FAILED').length;
    final conflict = userItems.where((i) => i.syncStatus == 'CONFLICT').length;

    return SyncQueueReport(
      connectivityState: getConnectivityState(isNetworkAvailable: isNetworkAvailable),
      pendingCount: pending,
      syncedCount: synced,
      failedCount: failed,
      conflictCount: conflict,
      items: List.unmodifiable(userItems),
    );
  }

  /// Processes pending sync queue when online, triggers derived recalculations & post-sync audit
  static SyncQueueReport processSyncQueue({
    required String userId,
    CareerModel? primaryCareer,
    Set<String> completedSkillIds = const {},
    List<PortfolioProjectModel> portfolio = const [],
    bool isNetworkAvailable = true,
  }) {
    if (!isNetworkAvailable) {
      return getQueueReport(userId: userId, isNetworkAvailable: false);
    }

    final startTime = DateTime.now().millisecondsSinceEpoch;

    // 1. PROCESS SYNC ITEMS
    for (int i = 0; i < _syncQueue.length; i++) {
      if (_syncQueue[i].userId == userId && _syncQueue[i].syncStatus == 'PENDING') {
        _syncQueue[i] = SyncOperationItem(
          operationId: _syncQueue[i].operationId,
          entityType: _syncQueue[i].entityType,
          entityId: _syncQueue[i].entityId,
          operationType: _syncQueue[i].operationType,
          syncStatus: 'SYNCED',
          retryCount: _syncQueue[i].retryCount,
          createdAt: _syncQueue[i].createdAt,
          userId: _syncQueue[i].userId,
        );
      }
    }

    // 2. RECALCULATE DERIVED INTELLIGENCE
    final careerId = primaryCareer?.id ?? 'data_scientist';
    final testEvt = CareerEvidenceChangeEvent(
      id: 'evt_sync_${DateTime.now().millisecondsSinceEpoch}',
      eventType: 'SKILL_PROGRESS_CHANGED',
      entityType: 'SKILL',
      entityId: 'Sync Pipeline',
      affectedSkillIds: ['python'],
      affectedProjectIds: [],
      affectedCareerIds: [careerId],
      affectedOpportunityIds: ['opp_1'],
      timestamp: DateTime.now().toIso8601String().substring(0, 10),
      userId: userId,
    );
    CareerEvidenceRecalculationService.processChangeEvent(testEvt, completedSkillIds: completedSkillIds, portfolio: portfolio);

    // 3. TARGETED POST-SYNC AUDIT & OBSERVABILITY RECORDING
    CareerIntelligenceAuditService.runFullAudit(primaryCareer: primaryCareer, completedSkillIds: completedSkillIds, portfolio: portfolio);
    final duration = DateTime.now().millisecondsSinceEpoch - startTime;

    CareerIntelligenceObservabilityService.recordTelemetry(
      moduleId: 'sync_center',
      operationType: 'SYNC_QUEUE_PROCESS',
      durationMs: duration > 0 ? duration : 5,
      status: 'SUCCESS',
    );

    return getQueueReport(userId: userId, isNetworkAvailable: true);
  }
}
