import '../models/career_graph_model.dart';
import '../models/project_model.dart';
import 'career_service.dart';
import 'opportunity_service.dart';

class CareerGraphData {
  final List<CareerGraphNode> nodes;
  final List<CareerGraphEdge> edges;

  CareerGraphData({
    required this.nodes,
    required this.edges,
  });
}

class CareerEvidenceGraphBuilder {
  /// Deterministically builds graph nodes and edges from existing structured data
  static CareerGraphData buildGraph({
    required String targetCareerId,
    Set<String> completedSkillIds = const {},
    List<PortfolioProjectModel> portfolio = const [],
  }) {
    final List<CareerGraphNode> nodes = [];
    final List<CareerGraphEdge> edges = [];

    // 1. Target Career Node
    final career = CareerService.getCareerById(targetCareerId);
    final String careerNodeId = 'node_career_$targetCareerId';
    nodes.add(
      CareerGraphNode(
        id: careerNodeId,
        type: 'CAREER',
        sourceId: targetCareerId,
        title: career?.name ?? 'Target Career Goal',
        subtitle: 'Primary Target Goal',
        status: 'VERIFIED',
      ),
    );

    // 2. Skill & Learning Nodes
    for (final skill in completedSkillIds) {
      final String learnNodeId = 'node_learn_$skill';
      final String skillNodeId = 'node_skill_$skill';

      nodes.add(
        CareerGraphNode(
          id: learnNodeId,
          type: 'LEARNING',
          sourceId: skill,
          title: '${skill.toUpperCase()} Topic Module',
          subtitle: 'Learning Hub Completed',
          status: 'VERIFIED',
        ),
      );

      nodes.add(
        CareerGraphNode(
          id: skillNodeId,
          type: 'SKILL',
          sourceId: skill,
          title: 'Skill: ${skill.toUpperCase()}',
          subtitle: 'Demonstrated Competency',
          status: 'VERIFIED',
        ),
      );

      edges.add(CareerGraphEdge(sourceNodeId: learnNodeId, targetNodeId: skillNodeId, relationshipType: 'LEADS_TO'));
      edges.add(CareerGraphEdge(sourceNodeId: skillNodeId, targetNodeId: careerNodeId, relationshipType: 'REQUIRES'));
    }

    // 3. Project & Portfolio Nodes
    for (final p in portfolio) {
      final String projNodeId = 'node_proj_${p.projectId}';
      final String valNodeId = 'node_val_${p.projectId}';
      final String portNodeId = 'node_port_${p.projectId}';

      nodes.add(
        CareerGraphNode(
          id: projNodeId,
          type: 'PROJECT',
          sourceId: p.projectId,
          title: p.title,
          subtitle: 'Project Artifact',
          status: 'SUPPORTED',
        ),
      );

      nodes.add(
        CareerGraphNode(
          id: valNodeId,
          type: 'VALIDATION',
          sourceId: p.projectId,
          title: '${p.title} Audit',
          subtitle: 'Project Validator Checked',
          status: 'VERIFIED',
        ),
      );

      nodes.add(
        CareerGraphNode(
          id: portNodeId,
          type: 'PORTFOLIO',
          sourceId: p.id,
          title: '${p.title} Portfolio Entry',
          subtitle: 'Portfolio Engine Showcase',
          status: 'VERIFIED',
        ),
      );

      edges.add(CareerGraphEdge(sourceNodeId: projNodeId, targetNodeId: valNodeId, relationshipType: 'VALIDATES'));
      edges.add(CareerGraphEdge(sourceNodeId: valNodeId, targetNodeId: portNodeId, relationshipType: 'INCLUDED_IN'));
      edges.add(CareerGraphEdge(sourceNodeId: portNodeId, targetNodeId: careerNodeId, relationshipType: 'SUPPORTS'));
    }

    // 4. Verified Opportunity Nodes
    final opps = OpportunityService.getVerifiedOpportunities();
    for (final opp in opps.take(2)) {
      final String oppNodeId = 'node_opp_${opp.id}';
      nodes.add(
        CareerGraphNode(
          id: oppNodeId,
          type: 'OPPORTUNITY',
          sourceId: opp.id,
          title: opp.title,
          subtitle: opp.organization,
          status: 'VERIFIED',
        ),
      );

      edges.add(CareerGraphEdge(sourceNodeId: careerNodeId, targetNodeId: oppNodeId, relationshipType: 'TARGETS'));
    }

    return CareerGraphData(nodes: nodes, edges: edges);
  }

  /// Deterministic BFS graph pathfinder returning ordered list of node IDs
  static List<String> findPath(String fromNodeId, String toNodeId, List<CareerGraphEdge> edges) {
    if (fromNodeId == toNodeId) return [fromNodeId];

    final Map<String, String> parentMap = {};
    final Set<String> visited = {fromNodeId};
    final List<String> queue = [fromNodeId];

    while (queue.isNotEmpty) {
      final current = queue.removeAt(0);
      if (current == toNodeId) break;

      final neighbors = edges
          .where((e) => e.sourceNodeId == current)
          .map((e) => e.targetNodeId);

      for (final next in neighbors) {
        if (!visited.contains(next)) {
          visited.add(next);
          parentMap[next] = current;
          queue.add(next);
        }
      }
    }

    if (!parentMap.containsKey(toNodeId)) return [];

    final List<String> path = [toNodeId];
    String? curr = toNodeId;
    while (curr != null && curr != fromNodeId) {
      curr = parentMap[curr];
      if (curr != null) path.insert(0, curr);
    }

    return path;
  }

  /// Detects evidence gaps across nodes and edges
  static List<String> detectBrokenChains(List<CareerGraphNode> nodes, List<CareerGraphEdge> edges) {
    final List<String> gaps = [];

    final skillNodes = nodes.where((n) => n.type == 'SKILL').toList();
    for (final skill in skillNodes) {
      final hasProject = edges.any((e) => e.sourceNodeId == skill.id && nodes.any((n) => n.id == e.targetNodeId && n.type == 'PROJECT'));
      if (!hasProject) {
        gaps.add('Skill ${skill.title} has completed learning but lacks project evidence.');
      }
    }

    return gaps;
  }
}
