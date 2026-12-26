class CareerPassportModel {
  final String id;
  final String userId;
  final String displayName;
  final String headline;
  final String targetCareerId;
  final List<String> evidenceIds;
  final bool isPublic;
  final String publicToken;
  final int passportVersion;
  final String updatedAt;

  CareerPassportModel({
    required this.id,
    required this.userId,
    required this.displayName,
    this.headline = 'Engineering Student | Verified Skill & Project Passport',
    required this.targetCareerId,
    this.evidenceIds = const [],
    this.isPublic = false,
    this.publicToken = '',
    this.passportVersion = 1,
    String? updatedAt,
  }) : updatedAt = updatedAt ?? DateTime.now().toIso8601String().substring(0, 10);

  factory CareerPassportModel.fromMap(Map<String, dynamic> map) {
    return CareerPassportModel(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      displayName: map['displayName'] ?? '',
      headline: map['headline'] ?? '',
      targetCareerId: map['targetCareerId'] ?? '',
      evidenceIds: List<String>.from(map['evidenceIds'] ?? []),
      isPublic: map['isPublic'] ?? false,
      publicToken: map['publicToken'] ?? '',
      passportVersion: map['passportVersion'] ?? 1,
      updatedAt: map['updatedAt'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'displayName': displayName,
      'headline': headline,
      'targetCareerId': targetCareerId,
      'evidenceIds': evidenceIds,
      'isPublic': isPublic,
      'publicToken': publicToken,
      'passportVersion': passportVersion,
      'updatedAt': updatedAt,
    };
  }

  CareerPassportModel copyWith({
    String? id,
    String? userId,
    String? displayName,
    String? headline,
    String? targetCareerId,
    List<String>? evidenceIds,
    bool? isPublic,
    String? publicToken,
    int? passportVersion,
    String? updatedAt,
  }) {
    return CareerPassportModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      displayName: displayName ?? this.displayName,
      headline: headline ?? this.headline,
      targetCareerId: targetCareerId ?? this.targetCareerId,
      evidenceIds: evidenceIds ?? this.evidenceIds,
      isPublic: isPublic ?? this.isPublic,
      publicToken: publicToken ?? this.publicToken,
      passportVersion: passportVersion ?? this.passportVersion,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
