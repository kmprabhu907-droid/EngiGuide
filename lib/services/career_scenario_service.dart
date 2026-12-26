import '../models/career_scenario_model.dart';
import '../models/project_model.dart';
import 'career_service.dart';

class ScenarioAnalysisResult {
  final CareerScenario scenario;
  final String baseCareerName;
  final String targetCareerName;
  final List<String> retainedSkills;
  final List<String> newRequiredSkills;
  final List<String> transferableProjects;
  final List<String> newRecommendedProjects;
  final List<String> evidenceGaps;
  final int preparationCoveragePercentage;

  ScenarioAnalysisResult({
    required this.scenario,
    required this.baseCareerName,
    required this.targetCareerName,
    required this.retainedSkills,
    required this.newRequiredSkills,
    required this.transferableProjects,
    required this.newRecommendedProjects,
    required this.evidenceGaps,
    required this.preparationCoveragePercentage,
  });
}

class CareerScenarioService {
  static final List<CareerScenario> _savedScenarios = [];

  /// Creates an isolated scenario without modifying real user state
  static CareerScenario createScenario({
    required String baseCareerId,
    required String targetCareerId,
    String selectedDomain = '',
  }) {
    final baseCareer = CareerService.getCareerById(baseCareerId);
    final targetCareer = CareerService.getCareerById(targetCareerId);

    final String name = '${baseCareer?.name ?? "Base"} → ${targetCareer?.name ?? "Target"}';
    final scenario = CareerScenario(
      id: 'scen_${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      createdAt: DateTime.now().toIso8601String().substring(0, 10),
      baseCareerId: baseCareerId,
      targetCareerId: targetCareerId,
      selectedDomain: selectedDomain,
    );

    _savedScenarios.add(scenario);
    return scenario;
  }

  /// Analyzes a scenario against current completed skills & portfolio items
  static ScenarioAnalysisResult analyzeScenario(
    CareerScenario scenario, {
    Set<String> completedSkillIds = const {},
    List<PortfolioProjectModel> portfolio = const [],
  }) {
    final baseCareer = CareerService.getCareerById(scenario.baseCareerId);
    final targetCareer = CareerService.getCareerById(scenario.targetCareerId);

    final targetReqs = targetCareer?.requiredSkills ?? ['python for data science', 'sql & querying', 'statistics & probability', 'pandas & numpy', 'machine learning'];

    final List<String> retainedSkills = [];
    final List<String> newRequiredSkills = [];

    for (final req in targetReqs) {
      final reqClean = req.toLowerCase();
      if (completedSkillIds.any((c) => c.toLowerCase().contains(reqClean) || reqClean.contains(c.toLowerCase()))) {
        retainedSkills.add(req);
      } else {
        newRequiredSkills.add(req);
      }
    }

    final List<String> transferableProjects = [];
    for (final p in portfolio) {
      final pTitle = p.title.toLowerCase();
      final pId = p.projectId.toLowerCase();
      final isMatch = targetReqs.any((req) {
        final reqClean = req.toLowerCase();
        final reqWords = reqClean.split(' ').where((w) => w.length > 3).toList();
        return pTitle.contains(reqClean) || reqClean.contains(pTitle) ||
               pId.contains(reqClean) || reqClean.contains(pId) ||
               reqWords.any((w) => pTitle.contains(w) || pId.contains(w));
      });
      if (isMatch) {
        transferableProjects.add(p.title);
      }
    }

    final List<String> newRecommendedProjects = targetCareer?.recommendedProjects ?? ['Data Analysis Project', 'ML Classifier Pipeline'];

    final List<String> evidenceGaps = newRequiredSkills.map((s) => 'Missing verified evidence for $s').toList();

    int coverage = 0;
    if (targetReqs.isNotEmpty) {
      coverage = ((retainedSkills.length / targetReqs.length) * 100).round();
    }

    return ScenarioAnalysisResult(
      scenario: scenario,
      baseCareerName: baseCareer?.name ?? 'Base Goal',
      targetCareerName: targetCareer?.name ?? 'Target Goal',
      retainedSkills: retainedSkills,
      newRequiredSkills: newRequiredSkills,
      transferableProjects: transferableProjects,
      newRecommendedProjects: newRecommendedProjects,
      evidenceGaps: evidenceGaps,
      preparationCoveragePercentage: coverage,
    );
  }

  /// Returns saved scenarios list
  static List<CareerScenario> getSavedScenarios() {
    return List.unmodifiable(_savedScenarios);
  }

  /// Deletes a saved scenario cleanly without erasing user records
  static void deleteScenario(String id) {
    _savedScenarios.removeWhere((s) => s.id == id);
  }

  /// Compares up to 3 scenarios side-by-side
  static List<ScenarioAnalysisResult> compareScenarios(
    List<CareerScenario> scenarios, {
    Set<String> completedSkillIds = const {},
    List<PortfolioProjectModel> portfolio = const [],
  }) {
    final targets = scenarios.take(3).toList();
    return targets.map((s) => analyzeScenario(s, completedSkillIds: completedSkillIds, portfolio: portfolio)).toList();
  }
}
