import 'dart:convert';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../models/timetable_model.dart';
import '../models/timetable_ocr_models.dart';

/// Result of validating a shared timetable JSON export.
class TimetableImportValidationResult {
  final bool isValid;
  final List<ParsedClassItem> parsedClasses;
  final int version;
  final String? exportedAt;
  final String? errorMessage;

  const TimetableImportValidationResult({
    required this.isValid,
    required this.parsedClasses,
    this.version = 1,
    this.exportedAt,
    this.errorMessage,
  });
}

/// Service handling privacy-preserving timetable export and file import.
class TimetableSharingService {
  static const String formatIdentifier = 'engiguide_timetable';
  static const int currentVersion = 1;

  /// Serializes weekly recurring classes into a versioned JSON string.
  /// EXCLUDES: user IDs, attendance records, deadlines, and personal/date-specific overrides.
  static String exportToJson(List<TimetableClassModel> classes) {
    final exportData = {
      'format': formatIdentifier,
      'version': currentVersion,
      'exportedAt': DateTime.now().toUtc().toIso8601String(),
      'classes': classes.map((c) => {
        'subjectName': c.subjectName,
        'weekday': c.weekday,
        'startTime': c.startTime,
        'endTime': c.endTime,
        if (c.room != null && c.room!.isNotEmpty) 'room': c.room,
        if (c.instructor != null && c.instructor!.isNotEmpty) 'instructor': c.instructor,
        'isLab': c.isLab,
      }).toList(),
    };

    return const JsonEncoder.withIndent('  ').convert(exportData);
  }

  /// Writes export file to a temporary location and triggers the Android share sheet.
  static Future<File> createExportFile(List<TimetableClassModel> classes) async {
    final jsonString = exportToJson(classes);
    final tempDir = await getTemporaryDirectory();
    final file = File('${tempDir.path}/engiguide_timetable.json');
    await file.writeAsString(jsonString);
    return file;
  }

  /// Exports and opens native share sheet (or copies JSON to clipboard on Web).
  static Future<void> shareTimetable(List<TimetableClassModel> classes) async {
    final jsonString = exportToJson(classes);
    if (kIsWeb) {
      await Clipboard.setData(ClipboardData(text: jsonString));
      await SharePlus.instance.share(
        ShareParams(
          text: jsonString,
          subject: 'EngiGuide Weekly Timetable',
        ),
      );
      return;
    }
    final file = await createExportFile(classes);
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: 'application/json')],
        subject: 'EngiGuide Weekly Timetable',
        text: 'Here is my weekly engineering timetable from EngiGuide.',
      ),
    );
  }

  /// Validates a raw JSON string against the EngiGuide timetable schema.
  static TimetableImportValidationResult validateAndParseJson(String jsonString) {
    try {
      final dynamic decoded = jsonDecode(jsonString);
      if (decoded is! Map<String, dynamic>) {
        return const TimetableImportValidationResult(
          isValid: false,
          parsedClasses: [],
          errorMessage: 'Malformed file: Root element must be a JSON object.',
        );
      }

      if (decoded['format'] != formatIdentifier) {
        return const TimetableImportValidationResult(
          isValid: false,
          parsedClasses: [],
          errorMessage: 'Invalid file format: Expected "$formatIdentifier" header.',
        );
      }

      final version = decoded['version'];
      if (version == null || version is! int || version < 1) {
        return const TimetableImportValidationResult(
          isValid: false,
          parsedClasses: [],
          errorMessage: 'Invalid or missing schema version.',
        );
      }

      final dynamic rawClasses = decoded['classes'];
      if (rawClasses is! List) {
        return const TimetableImportValidationResult(
          isValid: false,
          parsedClasses: [],
          errorMessage: 'Missing "classes" list in timetable file.',
        );
      }

      if (rawClasses.isEmpty) {
        return const TimetableImportValidationResult(
          isValid: false,
          parsedClasses: [],
          errorMessage: 'Timetable file contains no classes.',
        );
      }

      final List<ParsedClassItem> parsedItems = [];
      for (int i = 0; i < rawClasses.length; i++) {
        final item = rawClasses[i];
        if (item is! Map) {
          return TimetableImportValidationResult(
            isValid: false,
            parsedClasses: [],
            errorMessage: 'Class item at index $i is malformed.',
          );
        }

        final subjectName = item['subjectName']?.toString().trim() ?? '';
        if (subjectName.isEmpty) {
          return TimetableImportValidationResult(
            isValid: false,
            parsedClasses: [],
            errorMessage: 'Class at index $i is missing "subjectName".',
          );
        }

        final weekday = item['weekday'];
        if (weekday is! int || weekday < 1 || weekday > 7) {
          return TimetableImportValidationResult(
            isValid: false,
            parsedClasses: [],
            errorMessage: 'Class "$subjectName" has invalid weekday ($weekday). Must be 1 to 7.',
          );
        }

        final startTime = item['startTime']?.toString().trim() ?? '';
        final endTime = item['endTime']?.toString().trim() ?? '';
        final timeRegex = RegExp(r'^\d{1,2}:\d{2}$');
        if (!timeRegex.hasMatch(startTime) || !timeRegex.hasMatch(endTime)) {
          return TimetableImportValidationResult(
            isValid: false,
            parsedClasses: [],
            errorMessage: 'Class "$subjectName" has invalid time format. Expected HH:mm.',
          );
        }

        final room = item['room']?.toString().trim();
        final instructor = item['instructor']?.toString().trim();
        final isLab = item['isLab'] == true;

        parsedItems.add(ParsedClassItem(
          id: 'shared_${weekday}_${startTime.replaceAll(':', '')}_$i',
          subjectName: subjectName,
          weekday: weekday,
          startTime: startTime,
          endTime: endTime,
          room: (room != null && room.isNotEmpty) ? room : null,
          instructor: (instructor != null && instructor.isNotEmpty) ? instructor : null,
          isLab: isLab,
          isAmbiguousTime: false,
          isUnrecognized: false,
        ));
      }

      return TimetableImportValidationResult(
        isValid: true,
        parsedClasses: parsedItems,
        version: version,
        exportedAt: decoded['exportedAt']?.toString(),
      );
    } catch (e) {
      return TimetableImportValidationResult(
        isValid: false,
        parsedClasses: [],
        errorMessage: 'JSON parse error: $e',
      );
    }
  }

  /// Opens file picker to select a JSON timetable file and validates it.
  static Future<TimetableImportValidationResult?> pickAndImportFile() async {
    final files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['json', 'egtt'],
    );

    if (files.isEmpty) {
      return null; // User cancelled
    }

    final picked = files.first;
    final bytes = await picked.readAsBytes();
    final content = utf8.decode(bytes);
    return validateAndParseJson(content);
  }
}
