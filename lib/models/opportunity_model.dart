class OpportunityModel {
  final String id;
  final String title;
  final String organization;
  final String type; // 'INTERNSHIP', 'JOB', 'HACKATHON', 'FELLOWSHIP'
  final String description;
  final List<String> requiredSkillIds;
  final String externalUrl;
  final bool isVerified;

  OpportunityModel({
    required this.id,
    required this.title,
    required this.organization,
    required this.type,
    required this.description,
    this.requiredSkillIds = const [],
    this.externalUrl = '',
    this.isVerified = true,
  });

  factory OpportunityModel.fromMap(Map<String, dynamic> map) {
    return OpportunityModel(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      organization: map['organization'] ?? '',
      type: map['type'] ?? 'INTERNSHIP',
      description: map['description'] ?? '',
      requiredSkillIds: List<String>.from(map['requiredSkillIds'] ?? []),
      externalUrl: map['externalUrl'] ?? '',
      isVerified: map['isVerified'] ?? true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'organization': organization,
      'type': type,
      'description': description,
      'requiredSkillIds': requiredSkillIds,
      'externalUrl': externalUrl,
      'isVerified': isVerified,
    };
  }
}
