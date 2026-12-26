import 'dart:ui';
import 'timetable_model.dart';

enum TimetableLayoutFormat {
  formatAWeekdayRows, // Weekday rows, Time-slot columns
  formatBWeekdayColumns, // Weekday columns, Time-slot rows
  unknown,
}

/// Represents an OCR line with bounding box for spatial analysis.
class OcrLine {
  final String text;
  final Rect boundingBox;

  const OcrLine({
    required this.text,
    required this.boundingBox,
  });

  double get left => boundingBox.left;
  double get top => boundingBox.top;
  double get right => boundingBox.right;
  double get bottom => boundingBox.bottom;
  double get width => boundingBox.width;
  double get height => boundingBox.height;
  double get centerX => boundingBox.left + boundingBox.width / 2;
  double get centerY => boundingBox.top + boundingBox.height / 2;
}

/// A parsed candidate class from a timetable screenshot.
class ParsedClassItem {
  String id;
  String subjectName;
  int weekday; // 1 = Monday, 7 = Sunday
  String startTime; // "HH:mm" (24h)
  String endTime; // "HH:mm" (24h)
  String? room;
  String? instructor;
  bool isLab;
  bool isAmbiguousTime;
  bool isUnrecognized;
  String originalOcrText;
  double confidenceScore;

  ParsedClassItem({
    required this.id,
    required this.subjectName,
    required this.weekday,
    required this.startTime,
    required this.endTime,
    this.room,
    this.instructor,
    this.isLab = false,
    this.isAmbiguousTime = false,
    this.isUnrecognized = false,
    this.originalOcrText = '',
    this.confidenceScore = 1.0,
  });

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

  TimetableClassModel toTimetableClassModel({required String subjectId}) {
    return TimetableClassModel(
      id: id,
      subjectId: subjectId,
      subjectName: subjectName,
      weekday: weekday,
      startTime: startTime,
      endTime: endTime,
      room: room,
      instructor: instructor,
      isLab: isLab,
    );
  }

  ParsedClassItem copyWith({
    String? id,
    String? subjectName,
    int? weekday,
    String? startTime,
    String? endTime,
    String? room,
    String? instructor,
    bool? isLab,
    bool? isAmbiguousTime,
    bool? isUnrecognized,
    String? originalOcrText,
    double? confidenceScore,
  }) {
    return ParsedClassItem(
      id: id ?? this.id,
      subjectName: subjectName ?? this.subjectName,
      weekday: weekday ?? this.weekday,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      room: room ?? this.room,
      instructor: instructor ?? this.instructor,
      isLab: isLab ?? this.isLab,
      isAmbiguousTime: isAmbiguousTime ?? this.isAmbiguousTime,
      isUnrecognized: isUnrecognized ?? this.isUnrecognized,
      originalOcrText: originalOcrText ?? this.originalOcrText,
      confidenceScore: confidenceScore ?? this.confidenceScore,
    );
  }
}

/// Output of timetable OCR parsing.
class TimetableParseResult {
  final bool parseSuccess;
  final TimetableLayoutFormat layoutFormat;
  final List<ParsedClassItem> parsedClasses;
  final List<String> rawExtractedLines;
  final List<String> detectedWeekdays;
  final List<String> detectedTimeSlots;
  final String? errorMessage;

  const TimetableParseResult({
    required this.parseSuccess,
    required this.layoutFormat,
    required this.parsedClasses,
    required this.rawExtractedLines,
    this.detectedWeekdays = const [],
    this.detectedTimeSlots = const [],
    this.errorMessage,
  });

  int get totalClasses => parsedClasses.length;
  int get ambiguousTimeCount => parsedClasses.where((c) => c.isAmbiguousTime).length;
  int get unrecognizedCount => parsedClasses.where((c) => c.isUnrecognized).length;
}
