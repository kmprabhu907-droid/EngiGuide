import 'package:intl/intl.dart';

/// Represents a topic candidate in an exam revision plan.
class ExamRevisionTopic {
  final String id;
  final String name;
  final int estimatedMinutes;
  final String priority; // 'high', 'medium', 'low'
  final bool isSelected;
  final String? matchedResourceTitle;
  final String? matchedResourceUrl;

  const ExamRevisionTopic({
    required this.id,
    required this.name,
    this.estimatedMinutes = 45,
    this.priority = 'medium',
    this.isSelected = true,
    this.matchedResourceTitle,
    this.matchedResourceUrl,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'estimatedMinutes': estimatedMinutes,
      'priority': priority,
      'isSelected': isSelected,
      'matchedResourceTitle': matchedResourceTitle,
      'matchedResourceUrl': matchedResourceUrl,
    };
  }

  factory ExamRevisionTopic.fromMap(Map<String, dynamic> map) {
    return ExamRevisionTopic(
      id: map['id']?.toString() ?? '',
      name: map['name']?.toString() ?? '',
      estimatedMinutes: int.tryParse(map['estimatedMinutes']?.toString() ?? '45') ?? 45,
      priority: map['priority']?.toString() ?? 'medium',
      isSelected: map['isSelected'] != false,
      matchedResourceTitle: map['matchedResourceTitle']?.toString(),
      matchedResourceUrl: map['matchedResourceUrl']?.toString(),
    );
  }

  ExamRevisionTopic copyWith({
    String? id,
    String? name,
    int? estimatedMinutes,
    String? priority,
    bool? isSelected,
    String? matchedResourceTitle,
    String? matchedResourceUrl,
  }) {
    return ExamRevisionTopic(
      id: id ?? this.id,
      name: name ?? this.name,
      estimatedMinutes: estimatedMinutes ?? this.estimatedMinutes,
      priority: priority ?? this.priority,
      isSelected: isSelected ?? this.isSelected,
      matchedResourceTitle: matchedResourceTitle ?? this.matchedResourceTitle,
      matchedResourceUrl: matchedResourceUrl ?? this.matchedResourceUrl,
    );
  }
}

/// An individual scheduled revision task allocated to a specific day.
class RevisionTaskItem {
  final String id;
  final String planId;
  final String examDeadlineId;
  final String subjectName;
  final String topicName;
  final int estimatedMinutes;
  final String scheduledDateKey; // "YYYY-MM-DD"
  final int dayNumber; // 1, 2, 3...
  final bool isCompleted;
  final DateTime? completedAt;
  final String? resourceTitle;
  final String? resourceUrl;
  final String priority; // 'high', 'medium', 'low'
  final bool reminderEnabled;
  final DateTime? reminderAt;

  const RevisionTaskItem({
    required this.id,
    required this.planId,
    required this.examDeadlineId,
    required this.subjectName,
    required this.topicName,
    required this.estimatedMinutes,
    required this.scheduledDateKey,
    this.dayNumber = 1,
    this.isCompleted = false,
    this.completedAt,
    this.resourceTitle,
    this.resourceUrl,
    this.priority = 'medium',
    this.reminderEnabled = false,
    this.reminderAt,
  });

  bool isDueToday(DateTime now) {
    final todayKey = DateFormat('yyyy-MM-dd').format(now);
    return scheduledDateKey == todayKey;
  }

  bool isOverdue(DateTime now) {
    if (isCompleted) return false;
    final todayKey = DateFormat('yyyy-MM-dd').format(now);
    return scheduledDateKey.compareTo(todayKey) < 0;
  }

  bool get hasActiveReminder => reminderEnabled && !isCompleted && reminderAt != null;

  String? get formattedReminderAt {
    if (reminderAt == null) return null;
    return DateFormat('EEE, MMM d • h:mm a').format(reminderAt!);
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'planId': planId,
      'examDeadlineId': examDeadlineId,
      'subjectName': subjectName,
      'topicName': topicName,
      'estimatedMinutes': estimatedMinutes,
      'scheduledDateKey': scheduledDateKey,
      'dayNumber': dayNumber,
      'isCompleted': isCompleted,
      'completedAt': completedAt?.toIso8601String(),
      'resourceTitle': resourceTitle,
      'resourceUrl': resourceUrl,
      'priority': priority,
      'reminderEnabled': reminderEnabled,
      'reminderAt': reminderAt?.toIso8601String(),
    };
  }

  factory RevisionTaskItem.fromMap(Map<String, dynamic> map) {
    return RevisionTaskItem(
      id: map['id']?.toString() ?? '',
      planId: map['planId']?.toString() ?? '',
      examDeadlineId: map['examDeadlineId']?.toString() ?? '',
      subjectName: map['subjectName']?.toString() ?? '',
      topicName: map['topicName']?.toString() ?? '',
      estimatedMinutes: int.tryParse(map['estimatedMinutes']?.toString() ?? '45') ?? 45,
      scheduledDateKey: map['scheduledDateKey']?.toString() ?? '',
      dayNumber: int.tryParse(map['dayNumber']?.toString() ?? '1') ?? 1,
      isCompleted: map['isCompleted'] == true,
      completedAt: map['completedAt'] != null ? DateTime.tryParse(map['completedAt'].toString()) : null,
      resourceTitle: map['resourceTitle']?.toString(),
      resourceUrl: map['resourceUrl']?.toString(),
      priority: map['priority']?.toString() ?? 'medium',
      reminderEnabled: map['reminderEnabled'] == true,
      reminderAt: map['reminderAt'] != null ? DateTime.tryParse(map['reminderAt'].toString()) : null,
    );
  }

  RevisionTaskItem copyWith({
    String? id,
    String? planId,
    String? examDeadlineId,
    String? subjectName,
    String? topicName,
    int? estimatedMinutes,
    String? scheduledDateKey,
    int? dayNumber,
    bool? isCompleted,
    DateTime? completedAt,
    String? resourceTitle,
    String? resourceUrl,
    String? priority,
    bool? reminderEnabled,
    DateTime? reminderAt,
    bool clearReminderAt = false,
  }) {
    return RevisionTaskItem(
      id: id ?? this.id,
      planId: planId ?? this.planId,
      examDeadlineId: examDeadlineId ?? this.examDeadlineId,
      subjectName: subjectName ?? this.subjectName,
      topicName: topicName ?? this.topicName,
      estimatedMinutes: estimatedMinutes ?? this.estimatedMinutes,
      scheduledDateKey: scheduledDateKey ?? this.scheduledDateKey,
      dayNumber: dayNumber ?? this.dayNumber,
      isCompleted: isCompleted ?? this.isCompleted,
      completedAt: completedAt ?? this.completedAt,
      resourceTitle: resourceTitle ?? this.resourceTitle,
      resourceUrl: resourceUrl ?? this.resourceUrl,
      priority: priority ?? this.priority,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
      reminderAt: clearReminderAt ? null : (reminderAt ?? this.reminderAt),
    );
  }
}

/// Represents a complete personalized Exam Sprint revision plan.
class ExamRevisionPlanModel {
  final String id;
  final String deadlineId;
  final String subjectName;
  final String examTitle;
  final DateTime examDate;
  final DateTime createdAt;
  final int availableMinutesPerDay;
  final List<ExamRevisionTopic> topics;
  final List<RevisionTaskItem> tasks;
  final bool isCompleted;
  final bool remindersEnabled;
  final int reminderHour;
  final int reminderMinute;

  const ExamRevisionPlanModel({
    required this.id,
    required this.deadlineId,
    required this.subjectName,
    required this.examTitle,
    required this.examDate,
    required this.createdAt,
    this.availableMinutesPerDay = 90,
    this.topics = const [],
    this.tasks = const [],
    this.isCompleted = false,
    this.remindersEnabled = false,
    this.reminderHour = 19,
    this.reminderMinute = 0,
  });

  int get totalRequiredMinutes {
    return topics
        .where((t) => t.isSelected)
        .fold<int>(0, (sum, t) => sum + t.estimatedMinutes);
  }

  int get daysUntilExam {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final examDay = DateTime(examDate.year, examDate.month, examDate.day);
    final diff = examDay.difference(today).inDays;
    return diff > 0 ? diff : 1;
  }

  int get totalAvailableMinutes {
    return daysUntilExam * availableMinutesPerDay;
  }

  int get shortfallMinutes {
    final diff = totalRequiredMinutes - totalAvailableMinutes;
    return diff > 0 ? diff : 0;
  }

  bool get hasShortfall => shortfallMinutes > 0;

  int get completedTasksCount => tasks.where((t) => t.isCompleted).length;
  int get totalTasksCount => tasks.length;

  double get completionPercentage {
    if (tasks.isEmpty) return 0.0;
    return completedTasksCount / tasks.length;
  }

  List<RevisionTaskItem> getTasksForDate(DateTime date) {
    final key = DateFormat('yyyy-MM-dd').format(date);
    return tasks.where((t) => t.scheduledDateKey == key).toList();
  }

  /// Returns the next pending revision task for today or the closest upcoming date.
  RevisionTaskItem? getNextPendingTask([DateTime? currentTime]) {
    final now = currentTime ?? DateTime.now();
    final todayKey = DateFormat('yyyy-MM-dd').format(now);

    // 1. First look for uncompleted tasks scheduled for today or earlier (overdue)
    final overdueOrToday = tasks.where((t) => !t.isCompleted && t.scheduledDateKey.compareTo(todayKey) <= 0).toList();
    if (overdueOrToday.isNotEmpty) {
      overdueOrToday.sort((a, b) => a.scheduledDateKey.compareTo(b.scheduledDateKey));
      return overdueOrToday.first;
    }

    // 2. Next look for upcoming uncompleted tasks
    final upcoming = tasks.where((t) => !t.isCompleted).toList();
    if (upcoming.isNotEmpty) {
      upcoming.sort((a, b) => a.scheduledDateKey.compareTo(b.scheduledDateKey));
      return upcoming.first;
    }

    return null;
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'deadlineId': deadlineId,
      'subjectName': subjectName,
      'examTitle': examTitle,
      'examDate': examDate.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
      'availableMinutesPerDay': availableMinutesPerDay,
      'topics': topics.map((t) => t.toMap()).toList(),
      'tasks': tasks.map((t) => t.toMap()).toList(),
      'isCompleted': isCompleted,
      'remindersEnabled': remindersEnabled,
      'reminderHour': reminderHour,
      'reminderMinute': reminderMinute,
    };
  }

  factory ExamRevisionPlanModel.fromMap(Map<String, dynamic> map) {
    final rawTopics = map['topics'];
    final rawTasks = map['tasks'];

    return ExamRevisionPlanModel(
      id: map['id']?.toString() ?? '',
      deadlineId: map['deadlineId']?.toString() ?? '',
      subjectName: map['subjectName']?.toString() ?? '',
      examTitle: map['examTitle']?.toString() ?? '',
      examDate: DateTime.tryParse(map['examDate']?.toString() ?? '') ?? DateTime.now(),
      createdAt: DateTime.tryParse(map['createdAt']?.toString() ?? '') ?? DateTime.now(),
      availableMinutesPerDay: int.tryParse(map['availableMinutesPerDay']?.toString() ?? '90') ?? 90,
      topics: rawTopics is List
          ? rawTopics.map((item) => ExamRevisionTopic.fromMap(Map<String, dynamic>.from(item))).toList()
          : [],
      tasks: rawTasks is List
          ? rawTasks.map((item) => RevisionTaskItem.fromMap(Map<String, dynamic>.from(item))).toList()
          : [],
      isCompleted: map['isCompleted'] == true,
      remindersEnabled: map['remindersEnabled'] == true,
      reminderHour: int.tryParse(map['reminderHour']?.toString() ?? '19') ?? 19,
      reminderMinute: int.tryParse(map['reminderMinute']?.toString() ?? '0') ?? 0,
    );
  }

  ExamRevisionPlanModel copyWith({
    String? id,
    String? deadlineId,
    String? subjectName,
    String? examTitle,
    DateTime? examDate,
    DateTime? createdAt,
    int? availableMinutesPerDay,
    List<ExamRevisionTopic>? topics,
    List<RevisionTaskItem>? tasks,
    bool? isCompleted,
    bool? remindersEnabled,
    int? reminderHour,
    int? reminderMinute,
  }) {
    return ExamRevisionPlanModel(
      id: id ?? this.id,
      deadlineId: deadlineId ?? this.deadlineId,
      subjectName: subjectName ?? this.subjectName,
      examTitle: examTitle ?? this.examTitle,
      examDate: examDate ?? this.examDate,
      createdAt: createdAt ?? this.createdAt,
      availableMinutesPerDay: availableMinutesPerDay ?? this.availableMinutesPerDay,
      topics: topics ?? this.topics,
      tasks: tasks ?? this.tasks,
      isCompleted: isCompleted ?? this.isCompleted,
      remindersEnabled: remindersEnabled ?? this.remindersEnabled,
      reminderHour: reminderHour ?? this.reminderHour,
      reminderMinute: reminderMinute ?? this.reminderMinute,
    );
  }
}
