class MilestoneItemModel {
  final String id;
  final String title;
  final String description;
  final bool isCompleted;

  MilestoneItemModel({
    required this.id,
    required this.title,
    required this.description,
    this.isCompleted = false,
  });

  MilestoneItemModel copyWith({bool? isCompleted}) {
    return MilestoneItemModel(
      id: id,
      title: title,
      description: description,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}

class CareerRoadmapModel {
  final String id;
  final String title;
  final String description;
  final String iconName;
  final String salaryRange;
  final List<String> requiredSkills;
  final List<MilestoneItemModel> milestones;

  CareerRoadmapModel({
    required this.id,
    required this.title,
    required this.description,
    required this.iconName,
    required this.salaryRange,
    required this.requiredSkills,
    required this.milestones,
  });

  double get completionPercentage {
    if (milestones.isEmpty) return 0.0;
    final done = milestones.where((m) => m.isCompleted).length;
    return done / milestones.length;
  }

  int get completedMilestonesCount => milestones.where((m) => m.isCompleted).length;
}
