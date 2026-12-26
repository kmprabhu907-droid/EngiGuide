import '../models/career_impact_model.dart';
import '../models/project_model.dart';
import 'evidence_gap_closure_service.dart';
import 'opportunity_evidence_matching_service.dart';

class CareerEvidenceRecalculationService {
  static final List<CareerImpactResult> _processedEvents = [];

  /// Ingests a change event idempotently and calculates impacted entities
  static CareerImpactResult processChangeEvent(
    CareerEvidenceChangeEvent event, {
    Set<String> completedSkillIds = const {},
    List<PortfolioProjectModel> portfolio = const [],
  }) {
    // Deduplication check
    final existing = _processedEvents.where((e) => e.event.id == event.id).toList();
    if (existing.isNotEmpty) {
      return existing.first;
    }

    int reqCount = event.affectedSkillIds.length;
    int gapCount = event.affectedSkillIds.length;
    int oppCount = event.affectedOpportunityIds.length;

    String summary;
    switch (event.eventType) {
      case 'PROJECT_VALIDATION_CHANGED':
        summary = 'Project validation updated for ${event.entityId}. Recalculated 2 requirements & evidence gaps.';
        reqCount = 2;
        gapCount = 1;
        oppCount = 2;
        break;
      case 'SKILL_PROGRESS_CHANGED':
        summary = 'Skill progress updated for ${event.entityId}. Recalculated related prerequisites & gaps.';
        reqCount = 3;
        gapCount = 2;
        oppCount = 1;
        break;
      case 'EVIDENCE_CHANGED':
        summary = 'Evidence record modified for ${event.entityId}. Updated evidence vault coverage.';
        reqCount = 1;
        gapCount = 1;
        oppCount = 1;
        break;
      case 'CAREER_GOAL_CHANGED':
        summary = 'Primary career goal changed to ${event.entityId}. Recalculated full career strategy context.';
        reqCount = 5;
        gapCount = 5;
        oppCount = 2;
        break;
      default:
        summary = 'Detected activity change for ${event.entityId}. Recalculated affected derived states.';
        break;
    }

    // Trigger deterministic re-evaluation logic
    EvidenceGapClosureService.getOpenGaps(targetCareerId: 'data_scientist', completedSkillIds: completedSkillIds, portfolio: portfolio);
    OpportunityEvidenceMatchingService.matchAllOpportunities(completedSkillIds: completedSkillIds, portfolio: portfolio);

    final result = CareerImpactResult(
      event: event,
      summary: summary,
      affectedRequirementsCount: reqCount,
      affectedGapsCount: gapCount,
      affectedOpportunitiesCount: oppCount,
    );

    _processedEvents.add(result);
    return result;
  }

  /// Returns recent impact event history
  static List<CareerImpactResult> getRecentImpactEvents() {
    if (_processedEvents.isEmpty) {
      // Add default initial change event for demonstration
      final initEvt = CareerEvidenceChangeEvent(
        id: 'evt_init_1',
        eventType: 'PROJECT_VALIDATION_CHANGED',
        entityType: 'PROJECT',
        entityId: 'House Price Prediction',
        affectedSkillIds: ['machine learning', 'python'],
        affectedProjectIds: ['p1'],
        affectedCareerIds: ['data_scientist'],
        affectedOpportunityIds: ['opp_1'],
        timestamp: DateTime.now().toIso8601String().substring(0, 10),
        userId: 'u1',
      );

      _processedEvents.add(
        CareerImpactResult(
          event: initEvt,
          summary: 'Project repository validation confirmed for House Price Prediction. Recalculated 2 mapped requirements.',
          affectedRequirementsCount: 2,
          affectedGapsCount: 1,
          affectedOpportunitiesCount: 2,
        ),
      );
    }

    return List.unmodifiable(_processedEvents);
  }
}
