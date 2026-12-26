class RequirementMatchItem {
  final String requirementId;
  final String requirementName;
  final String requirementType; // 'SKILL', 'PROJECT', 'TOOL', etc.
  final String status; // 'MATCHED', 'PARTIAL', 'MISSING', 'UNVERIFIED'
  final String explanation;
  final List<String> evidenceChain;

  RequirementMatchItem({
    required this.requirementId,
    required this.requirementName,
    required this.requirementType,
    required this.status,
    required this.explanation,
    required this.evidenceChain,
  });

  Map<String, dynamic> toMap() {
    return {
      'requirementId': requirementId,
      'requirementName': requirementName,
      'requirementType': requirementType,
      'status': status,
      'explanation': explanation,
      'evidenceChain': evidenceChain,
    };
  }

  factory RequirementMatchItem.fromMap(Map<String, dynamic> map) {
    return RequirementMatchItem(
      requirementId: map['requirementId'] ?? '',
      requirementName: map['requirementName'] ?? '',
      requirementType: map['requirementType'] ?? 'SKILL',
      status: map['status'] ?? 'MISSING',
      explanation: map['explanation'] ?? '',
      evidenceChain: List<String>.from(map['evidenceChain'] ?? []),
    );
  }
}

class OpportunityMatchResult {
  final String opportunityId;
  final String opportunityTitle;
  final String organization;
  final String verificationState; // 'VERIFIED', 'STALE'
  final int totalRequirements;
  final int matchedCount;
  final int partialCount;
  final int missingCount;
  final int unverifiedCount;
  final int coveragePercentage;
  final List<RequirementMatchItem> requirementMatches;

  OpportunityMatchResult({
    required this.opportunityId,
    required this.opportunityTitle,
    required this.organization,
    required this.verificationState,
    required this.totalRequirements,
    required this.matchedCount,
    required this.partialCount,
    required this.missingCount,
    required this.unverifiedCount,
    required this.coveragePercentage,
    required this.requirementMatches,
  });

  Map<String, dynamic> toMap() {
    return {
      'opportunityId': opportunityId,
      'opportunityTitle': opportunityTitle,
      'organization': organization,
      'verificationState': verificationState,
      'totalRequirements': totalRequirements,
      'matchedCount': matchedCount,
      'partialCount': partialCount,
      'missingCount': missingCount,
      'unverifiedCount': unverifiedCount,
      'coveragePercentage': coveragePercentage,
      'requirementMatches': requirementMatches.map((m) => m.toMap()).toList(),
    };
  }

  factory OpportunityMatchResult.fromMap(Map<String, dynamic> map) {
    return OpportunityMatchResult(
      opportunityId: map['opportunityId'] ?? '',
      opportunityTitle: map['opportunityTitle'] ?? '',
      organization: map['organization'] ?? '',
      verificationState: map['verificationState'] ?? 'VERIFIED',
      totalRequirements: map['totalRequirements'] ?? 0,
      matchedCount: map['matchedCount'] ?? 0,
      partialCount: map['partialCount'] ?? 0,
      missingCount: map['missingCount'] ?? 0,
      unverifiedCount: map['unverifiedCount'] ?? 0,
      coveragePercentage: map['coveragePercentage'] ?? 0,
      requirementMatches: (map['requirementMatches'] as List<dynamic>?)?.map((m) => RequirementMatchItem.fromMap(m)).toList() ?? [],
    );
  }
}
