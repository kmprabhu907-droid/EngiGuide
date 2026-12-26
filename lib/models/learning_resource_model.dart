enum ResourceType {
  youtube,
  documentation,
  article,
  course,
  practice,
  github,
  officialWebsite,
}

enum ResourceStatus {
  active,
  unconfigured,
  invalid,
}

enum ResourceTier {
  startHere,
  beginner,
  intermediate,
  advanced,
}

class LearningResourceModel {
  final String id;
  final String title;
  final String description;
  final String provider;
  final String? url;
  final ResourceType type;
  final String category;
  final String skillId;
  final String topicId;
  final String difficulty;
  final String duration;
  final String language;
  final ResourceTier tier;
  final bool isVerified;
  final ResourceStatus status;
  final String lastChecked;
  final String? thumbnail;

  // Backward compatibility fields
  final String topic;
  final String branch;
  final String skill;

  LearningResourceModel({
    required this.id,
    required this.title,
    required this.description,
    required this.provider,
    this.url,
    required this.type,
    this.category = 'General Engineering',
    this.skillId = 'general',
    this.topicId = 'general',
    this.difficulty = 'All Levels',
    this.duration = 'Self-paced',
    this.language = 'English',
    this.tier = ResourceTier.startHere,
    this.isVerified = false,
    this.status = ResourceStatus.active,
    this.lastChecked = '2026-08-27',
    this.thumbnail,
    String? topic,
    String? branch,
    String? skill,
    String? youtubeUrl,
  })  : topic = topic ?? topicId,
        branch = branch ?? category,
        skill = skill ?? skillId;

  bool get isActionable {
    if (status != ResourceStatus.active) return false;
    if (url == null || url!.trim().isEmpty) return false;
    final uri = Uri.tryParse(url!.trim());
    return uri != null && (uri.isScheme('http') || uri.isScheme('https'));
  }

  String get platform => provider;

  String get youtubeUrl => (type == ResourceType.youtube ? url : null) ?? '';

  String get typeLabel {
    switch (type) {
      case ResourceType.youtube:
        return 'YouTube Video';
      case ResourceType.documentation:
        return 'Official Documentation';
      case ResourceType.article:
        return 'In-Depth Article';
      case ResourceType.course:
        return 'Full Course';
      case ResourceType.practice:
        return 'Practice Platform';
      case ResourceType.github:
        return 'GitHub Repository';
      case ResourceType.officialWebsite:
        return 'Official Website';
    }
  }

  String get tierLabel {
    switch (tier) {
      case ResourceTier.startHere:
        return 'START HERE';
      case ResourceTier.beginner:
        return 'BEGINNER';
      case ResourceTier.intermediate:
        return 'INTERMEDIATE';
      case ResourceTier.advanced:
        return 'ADVANCED';
    }
  }

  factory LearningResourceModel.fromMap(Map<String, dynamic> map) {
    ResourceType parseType(String? t) {
      if (t == 'youtube' || t == 'youtubeVideo' || t == 'youtube_video') {
        return ResourceType.youtube;
      }
      if (t == 'documentation') return ResourceType.documentation;
      if (t == 'article') return ResourceType.article;
      if (t == 'practice') return ResourceType.practice;
      if (t == 'github') return ResourceType.github;
      if (t == 'officialWebsite') return ResourceType.officialWebsite;
      return ResourceType.course;
    }

    ResourceStatus parseStatus(String? s) {
      if (s == 'unconfigured') return ResourceStatus.unconfigured;
      if (s == 'invalid') return ResourceStatus.invalid;
      return ResourceStatus.active;
    }

    ResourceTier parseTier(String? tr) {
      if (tr == 'beginner') return ResourceTier.beginner;
      if (tr == 'intermediate') return ResourceTier.intermediate;
      if (tr == 'advanced') return ResourceTier.advanced;
      return ResourceTier.startHere;
    }

    return LearningResourceModel(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      provider: map['provider'] ?? 'Unknown Provider',
      url: map['url'] ?? map['youtubeUrl'],
      type: parseType(map['type']),
      category: map['category'] ?? map['branch'] ?? 'General Engineering',
      skillId: map['skillId'] ?? map['skill'] ?? 'general',
      topicId: map['topicId'] ?? map['topic'] ?? 'general',
      difficulty: map['difficulty'] ?? 'All Levels',
      duration: map['duration'] ?? 'Self-paced',
      language: map['language'] ?? 'English',
      tier: parseTier(map['tier']),
      isVerified: map['isVerified'] ?? false,
      status: parseStatus(map['status']),
      lastChecked: map['lastChecked'] ?? '2026-08-27',
      thumbnail: map['thumbnail'],
      topic: map['topic'],
      branch: map['branch'],
      skill: map['skill'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'provider': provider,
      'url': url,
      'type': type.name,
      'category': category,
      'skillId': skillId,
      'topicId': topicId,
      'difficulty': difficulty,
      'duration': duration,
      'language': language,
      'tier': tier.name,
      'isVerified': isVerified,
      'status': status.name,
      'lastChecked': lastChecked,
      'thumbnail': thumbnail,
      'topic': topic,
      'branch': branch,
      'skill': skill,
    };
  }
}
