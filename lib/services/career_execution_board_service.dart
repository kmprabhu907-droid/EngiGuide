import '../models/career_action_model.dart';
import '../models/project_model.dart';
import 'career_action_engine.dart';

class ExecutionBoardStack {
  final CareerActionModel? todayPriority;
  final List<CareerActionModel> nowStack;
  final List<CareerActionModel> nextStack;
  final List<CareerActionModel> laterStack;
  final List<CareerActionModel> blockedStack;
  final List<CareerActionModel> completedStack;

  ExecutionBoardStack({
    this.todayPriority,
    required this.nowStack,
    required this.nextStack,
    required this.laterStack,
    required this.blockedStack,
    required this.completedStack,
  });
}

class CareerExecutionBoardService {
  /// Aggregates and categorizes career actions into execution board stacks
  static ExecutionBoardStack buildExecutionBoard({
    required String userId,
    required String targetCareerId,
    Set<String> completedSkillIds = const {},
    List<PortfolioProjectModel> portfolio = const [],
    List<String> resumeSkillIds = const [],
    List<CareerActionModel> userActionHistory = const [],
  }) {
    final generatedActions = CareerActionEngine.generateActions(
      userId: userId,
      targetCareerId: targetCareerId,
      completedSkillIds: completedSkillIds,
      portfolio: portfolio,
      resumeSkillIds: resumeSkillIds,
    );

    // Combine generated actions with user history state mutations (e.g. SKIPPED, IN_PROGRESS)
    final Map<String, CareerActionModel> mergedMap = {};
    for (final act in generatedActions) {
      mergedMap[act.id] = act;
    }
    for (final hist in userActionHistory) {
      if (mergedMap.containsKey(hist.id)) {
        mergedMap[hist.id] = mergedMap[hist.id]!.copyWith(status: hist.status);
      } else if (hist.status == 'COMPLETED') {
        mergedMap[hist.id] = hist;
      }
    }

    final allActions = mergedMap.values.toList();

    final todayPriority = CareerActionEngine.getNextBestAction(allActions);
    final nowStack = allActions.where((a) => a.priority == 'CRITICAL' && a.status != 'COMPLETED' && a.status != 'SKIPPED').toList();
    final nextStack = allActions.where((a) => a.priority == 'HIGH' && a.status != 'COMPLETED' && a.status != 'SKIPPED').toList();
    final laterStack = allActions.where((a) => (a.priority == 'MEDIUM' || a.priority == 'LOW') && a.status != 'COMPLETED' && a.status != 'SKIPPED').toList();
    final blockedStack = allActions.where((a) => a.status == 'BLOCKED').toList();
    final completedStack = allActions.where((a) => a.status == 'COMPLETED').toList();

    return ExecutionBoardStack(
      todayPriority: todayPriority,
      nowStack: nowStack,
      nextStack: nextStack,
      laterStack: laterStack,
      blockedStack: blockedStack,
      completedStack: completedStack,
    );
  }

  /// Verifies source state completion before updating action status
  static CareerActionModel verifyAndCompleteAction(
    CareerActionModel action, {
    Set<String> completedSkillIds = const {},
    List<PortfolioProjectModel> portfolio = const [],
  }) {
    bool isSourceVerified = false;

    if (action.actionType == 'LEARN_SKILL') {
      isSourceVerified = completedSkillIds.any((s) => s.toLowerCase().contains(action.skillId.toLowerCase()) || action.skillId.toLowerCase().contains(s.toLowerCase()));
    } else if (action.actionType == 'BUILD_PROJECT') {
      isSourceVerified = portfolio.any((p) => p.projectId.toLowerCase().contains(action.skillId.toLowerCase()) || p.title.toLowerCase().contains(action.skillId.toLowerCase()));
    } else if (action.actionType == 'VALIDATE_PROJECT') {
      isSourceVerified = portfolio.any((p) => p.projectId == action.projectId && p.githubUrl.isNotEmpty);
    } else {
      isSourceVerified = true;
    }

    if (isSourceVerified) {
      return action.copyWith(
        status: 'COMPLETED',
        completedAt: DateTime.now().toIso8601String().substring(0, 10),
      );
    }

    return action.copyWith(status: 'IN_PROGRESS');
  }

  /// Returns factual metrics summary (Completed, Active, Blocked counts)
  static Map<String, int> getDailySummary(ExecutionBoardStack stack) {
    return {
      'Completed': stack.completedStack.length,
      'Active': stack.nowStack.length + stack.nextStack.length + stack.laterStack.length,
      'Blocked': stack.blockedStack.length,
    };
  }
}
