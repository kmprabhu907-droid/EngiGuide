class CareerAlignmentReason {
  final String title;
  final String detail;
  final bool isPositive;

  CareerAlignmentReason({
    required this.title,
    required this.detail,
    required this.isPositive,
  });

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'detail': detail,
      'isPositive': isPositive,
    };
  }

  factory CareerAlignmentReason.fromMap(Map<String, dynamic> map) {
    return CareerAlignmentReason(
      title: map['title'] ?? '',
      detail: map['detail'] ?? '',
      isPositive: map['isPositive'] ?? true,
    );
  }
}

class CareerDecisionResult {
  final String careerId;
  final String careerName;
  final String category;
  final String alignmentLabel;
  final int alignmentPercentage;
  final List<String> matchingSkills;
  final List<String> missingSkills;
  final List<String> transferableProjects;
  final List<CareerAlignmentReason> reasons;

  CareerDecisionResult({
    required this.careerId,
    required this.careerName,
    required this.category,
    required this.alignmentLabel,
    required this.alignmentPercentage,
    required this.matchingSkills,
    required this.missingSkills,
    required this.transferableProjects,
    required this.reasons,
  });

  Map<String, dynamic> toMap() {
    return {
      'careerId': careerId,
      'careerName': careerName,
      'category': category,
      'alignmentLabel': alignmentLabel,
      'alignmentPercentage': alignmentPercentage,
      'matchingSkills': matchingSkills,
      'missingSkills': missingSkills,
      'transferableProjects': transferableProjects,
      'reasons': reasons.map((r) => r.toMap()).toList(),
    };
  }

  factory CareerDecisionResult.fromMap(Map<String, dynamic> map) {
    return CareerDecisionResult(
      careerId: map['careerId'] ?? '',
      careerName: map['careerName'] ?? '',
      category: map['category'] ?? '',
      alignmentLabel: map['alignmentLabel'] ?? '',
      alignmentPercentage: map['alignmentPercentage'] ?? 0,
      matchingSkills: List<String>.from(map['matchingSkills'] ?? []),
      missingSkills: List<String>.from(map['missingSkills'] ?? []),
      transferableProjects: List<String>.from(map['transferableProjects'] ?? []),
      reasons: (map['reasons'] as List<dynamic>?)?.map((r) => CareerAlignmentReason.fromMap(r)).toList() ?? [],
    );
  }
}
