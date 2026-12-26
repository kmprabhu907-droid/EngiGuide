import 'package:intl/intl.dart';

enum DeadlineType {
  assignment,
  lab,
  exam,
  project,
  other;

  String get displayName {
    switch (this) {
      case DeadlineType.assignment:
        return 'Assignment';
      case DeadlineType.lab:
        return 'Lab';
      case DeadlineType.exam:
        return 'Exam';
      case DeadlineType.project:
        return 'Project';
      case DeadlineType.other:
        return 'Task';
    }
  }

  static DeadlineType fromString(String? val) {
    switch (val?.toLowerCase()) {
      case 'assignment':
        return DeadlineType.assignment;
      case 'lab':
        return DeadlineType.lab;
      case 'exam':
        return DeadlineType.exam;
      case 'project':
        return DeadlineType.project;
      default:
        return DeadlineType.other;
    }
  }
}

enum AttendanceStatus {
  unrecorded,
  present,
  absent,
  cancelled;

  String get displayName {
    switch (this) {
      case AttendanceStatus.present:
        return 'Present';
      case AttendanceStatus.absent:
        return 'Absent';
      case AttendanceStatus.cancelled:
        return 'Cancelled';
      case AttendanceStatus.unrecorded:
        return 'Not Marked';
    }
  }

  static AttendanceStatus fromString(String? val) {
    switch (val?.toLowerCase()) {
      case 'present':
        return AttendanceStatus.present;
      case 'absent':
        return AttendanceStatus.absent;
      case 'cancelled':
        return AttendanceStatus.cancelled;
      default:
        return AttendanceStatus.unrecorded;
    }
  }
}

/// Represents a recurring weekly class in the student's timetable.
class TimetableClassModel {
  final String id;
  final String subjectId;
  final String subjectName;
  final int weekday; // 1 = Monday, 7 = Sunday
  final String startTime; // "HH:mm" (24h)
  final String endTime; // "HH:mm" (24h)
  final String? room;
  final String? instructor;
  final bool isLab;

  const TimetableClassModel({
    required this.id,
    required this.subjectId,
    required this.subjectName,
    required this.weekday,
    required this.startTime,
    required this.endTime,
    this.room,
    this.instructor,
    this.isLab = false,
  });

  /// Total minutes from midnight for sorting and comparison
  int get startMinutes {
    final parts = startTime.split(':');
    if (parts.length >= 2) {
      return (int.tryParse(parts[0]) ?? 0) * 60 + (int.tryParse(parts[1]) ?? 0);
    }
    return 0;
  }

  int get endMinutes {
    final parts = endTime.split(':');
    if (parts.length >= 2) {
      return (int.tryParse(parts[0]) ?? 0) * 60 + (int.tryParse(parts[1]) ?? 0);
    }
    return 0;
  }

  String get formattedTime {
    return '$startTime - $endTime';
  }

  String get weekdayName {
    switch (weekday) {
      case DateTime.monday:
        return 'Monday';
      case DateTime.tuesday:
        return 'Tuesday';
      case DateTime.wednesday:
        return 'Wednesday';
      case DateTime.thursday:
        return 'Thursday';
      case DateTime.friday:
        return 'Friday';
      case DateTime.saturday:
        return 'Saturday';
      case DateTime.sunday:
        return 'Sunday';
      default:
        return 'Day $weekday';
    }
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'subjectId': subjectId,
      'subjectName': subjectName,
      'weekday': weekday,
      'startTime': startTime,
      'endTime': endTime,
      'room': room,
      'instructor': instructor,
      'isLab': isLab,
    };
  }

  factory TimetableClassModel.fromMap(Map<String, dynamic> map) {
    return TimetableClassModel(
      id: map['id']?.toString() ?? '',
      subjectId: map['subjectId']?.toString() ?? '',
      subjectName: map['subjectName']?.toString() ?? 'Unnamed Class',
      weekday: map['weekday'] is int ? map['weekday'] : (int.tryParse(map['weekday']?.toString() ?? '1') ?? 1),
      startTime: map['startTime']?.toString() ?? '09:00',
      endTime: map['endTime']?.toString() ?? '10:00',
      room: map['room']?.toString(),
      instructor: map['instructor']?.toString(),
      isLab: map['isLab'] == true,
    );
  }

  TimetableClassModel copyWith({
    String? id,
    String? subjectId,
    String? subjectName,
    int? weekday,
    String? startTime,
    String? endTime,
    String? room,
    String? instructor,
    bool? isLab,
  }) {
    return TimetableClassModel(
      id: id ?? this.id,
      subjectId: subjectId ?? this.subjectId,
      subjectName: subjectName ?? this.subjectName,
      weekday: weekday ?? this.weekday,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      room: room ?? this.room,
      instructor: instructor ?? this.instructor,
      isLab: isLab ?? this.isLab,
    );
  }
}

/// Date-specific override for a recurring class without altering the master schedule.
class ClassOverrideModel {
  final String classId;
  final String dateString; // "YYYY-MM-DD"
  final bool isCancelled;
  final String? roomOverride;
  final String? note;

  const ClassOverrideModel({
    required this.classId,
    required this.dateString,
    this.isCancelled = false,
    this.roomOverride,
    this.note,
  });

  Map<String, dynamic> toMap() {
    return {
      'classId': classId,
      'dateString': dateString,
      'isCancelled': isCancelled,
      'roomOverride': roomOverride,
      'note': note,
    };
  }

  factory ClassOverrideModel.fromMap(Map<String, dynamic> map) {
    return ClassOverrideModel(
      classId: map['classId']?.toString() ?? '',
      dateString: map['dateString']?.toString() ?? '',
      isCancelled: map['isCancelled'] == true,
      roomOverride: map['roomOverride']?.toString(),
      note: map['note']?.toString(),
    );
  }
}

/// Represents an academic deadline (assignment, lab, exam, or project).
class DeadlineModel {
  final String id;
  final String title;
  final String subjectName;
  final DateTime dueDate;
  final DeadlineType type;
  final bool isCompleted;
  final DateTime? completedAt;
  final String priority; // 'high', 'medium', 'low'
  final bool reminderEnabled;
  final DateTime? reminderAt;

  const DeadlineModel({
    required this.id,
    required this.title,
    required this.subjectName,
    required this.dueDate,
    this.type = DeadlineType.assignment,
    this.isCompleted = false,
    this.completedAt,
    this.priority = 'medium',
    this.reminderEnabled = false,
    this.reminderAt,
  });

  bool isOverdue(DateTime now) {
    return !isCompleted && dueDate.isBefore(now);
  }

  bool get hasActiveReminder => reminderEnabled && !isCompleted && reminderAt != null;

  String get formattedDueDate {
    return DateFormat('EEE, MMM d, y • h:mm a').format(dueDate);
  }

  String? get formattedReminderAt {
    if (reminderAt == null) return null;
    return DateFormat('EEE, MMM d • h:mm a').format(reminderAt!);
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'subjectName': subjectName,
      'dueDate': dueDate.toIso8601String(),
      'type': type.name,
      'isCompleted': isCompleted,
      'completedAt': completedAt?.toIso8601String(),
      'priority': priority,
      'reminderEnabled': reminderEnabled,
      'reminderAt': reminderAt?.toIso8601String(),
    };
  }

  factory DeadlineModel.fromMap(Map<String, dynamic> map) {
    return DeadlineModel(
      id: map['id']?.toString() ?? '',
      title: map['title']?.toString() ?? 'Untitled Deadline',
      subjectName: map['subjectName']?.toString() ?? '',
      dueDate: DateTime.tryParse(map['dueDate']?.toString() ?? '') ?? DateTime.now(),
      type: DeadlineType.fromString(map['type']?.toString()),
      isCompleted: map['isCompleted'] == true,
      completedAt: map['completedAt'] != null ? DateTime.tryParse(map['completedAt'].toString()) : null,
      priority: map['priority']?.toString() ?? 'medium',
      reminderEnabled: map['reminderEnabled'] == true,
      reminderAt: map['reminderAt'] != null ? DateTime.tryParse(map['reminderAt'].toString()) : null,
    );
  }

  DeadlineModel copyWith({
    String? id,
    String? title,
    String? subjectName,
    DateTime? dueDate,
    DeadlineType? type,
    bool? isCompleted,
    DateTime? completedAt,
    String? priority,
    bool? reminderEnabled,
    DateTime? reminderAt,
    bool clearReminderAt = false,
  }) {
    return DeadlineModel(
      id: id ?? this.id,
      title: title ?? this.title,
      subjectName: subjectName ?? this.subjectName,
      dueDate: dueDate ?? this.dueDate,
      type: type ?? this.type,
      isCompleted: isCompleted ?? this.isCompleted,
      completedAt: completedAt ?? this.completedAt,
      priority: priority ?? this.priority,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
      reminderAt: clearReminderAt ? null : (reminderAt ?? this.reminderAt),
    );
  }
}

/// Represents an individual class attendance record on a specific date.
class ClassAttendanceRecordModel {
  final String id; // Format: "${classId}_${dateString}"
  final String classId;
  final String subjectId;
  final String subjectName;
  final String dateString; // "YYYY-MM-DD"
  final AttendanceStatus status;
  final DateTime timestamp;

  const ClassAttendanceRecordModel({
    required this.id,
    required this.classId,
    required this.subjectId,
    required this.subjectName,
    required this.dateString,
    required this.status,
    required this.timestamp,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'classId': classId,
      'subjectId': subjectId,
      'subjectName': subjectName,
      'dateString': dateString,
      'status': status.name,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory ClassAttendanceRecordModel.fromMap(Map<String, dynamic> map) {
    return ClassAttendanceRecordModel(
      id: map['id']?.toString() ?? '',
      classId: map['classId']?.toString() ?? '',
      subjectId: map['subjectId']?.toString() ?? '',
      subjectName: map['subjectName']?.toString() ?? '',
      dateString: map['dateString']?.toString() ?? '',
      status: AttendanceStatus.fromString(map['status']?.toString()),
      timestamp: DateTime.tryParse(map['timestamp']?.toString() ?? '') ?? DateTime.now(),
    );
  }
}
