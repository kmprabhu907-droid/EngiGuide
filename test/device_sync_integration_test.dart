import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:engiguide/models/timetable_model.dart';
import 'package:engiguide/services/timetable_sharing_service.dart';
import 'package:engiguide/providers/timetable_provider.dart';
import 'package:engiguide/providers/attendance_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Phase 16C: Two-Device Export/Import Integration & Next Class Verification', () {
    test('1. Full Flow: Device 1 Export -> Device 2 Import -> Today Next Class Updated', () async {
      // -----------------------------------------------------------------------
      // DEVICE 1 (Sharer: Rahul)
      // -----------------------------------------------------------------------
      final device1Timetable = TimetableProvider();
      await device1Timetable.setActiveUser('student_device1_rahul');

      // Rahul adds a Saturday Special Lab to his timetable
      const satLabClass = TimetableClassModel(
        id: 'cls_sat_robotics_lab',
        subjectId: 'sub_rob_1',
        subjectName: 'Autonomous Robotics Lab',
        weekday: DateTime.saturday,
        startTime: '10:00',
        endTime: '12:00',
        room: 'Robotics Workshop 1',
        instructor: 'Dr. K. Srinivas',
        isLab: true,
      );
      device1Timetable.addClass(satLabClass);

      // Rahul exports his timetable (excludes user ID, attendance, overrides)
      final rahulExportJson = TimetableSharingService.exportToJson(device1Timetable.allClasses);
      final decoded = jsonDecode(rahulExportJson) as Map<String, dynamic>;

      expect(decoded['format'], equals('engiguide_timetable'));
      expect(decoded['version'], equals(1));
      expect(rahulExportJson, contains('Autonomous Robotics Lab'));
      expect(rahulExportJson.contains('student_device1_rahul'), isFalse, reason: 'Must not leak user ID');

      // -----------------------------------------------------------------------
      // DEVICE 2 (Receiver: Sneha)
      // -----------------------------------------------------------------------
      final device2Timetable = TimetableProvider();
      final device2Attendance = AttendanceProvider();
      await device2Timetable.setActiveUser('student_device2_sneha');
      await device2Attendance.setActiveUser('student_device2_sneha');

      // Sneha receives and validates the file
      final validationResult = TimetableSharingService.validateAndParseJson(rahulExportJson);
      expect(validationResult.isValid, isTrue);
      expect(validationResult.parsedClasses.isNotEmpty, isTrue);

      // Convert parsed classes to models (as done in TimetableReviewScreen)
      final List<TimetableClassModel> incomingClasses = validationResult.parsedClasses.map((item) {
        final sub = device2Attendance.findOrCreateSubject(item.subjectName);
        return item.toTimetableClassModel(subjectId: sub.id);
      }).toList();

      // First Import on Device 2
      final importResult = await device2Timetable.importClasses(incomingClasses, skipDuplicates: true);
      expect(importResult.addedCount, greaterThan(0));

      // Confirm Saturday class is present in Sneha's timetable
      final satClasses = device2Timetable.getClassesForWeekday(DateTime.saturday);
      expect(satClasses.any((c) => c.subjectName == 'Autonomous Robotics Lab'), isTrue);

      // Confirm Today query shows the correct next class
      final saturdayMorning = DateTime(2026, 11, 28, 9, 30); // Saturday 09:30 AM
      final nextClass = device2Timetable.getNextClass(saturdayMorning);
      expect(nextClass, isNotNull);
      expect(nextClass!.subjectName, equals('Autonomous Robotics Lab'));
      expect(nextClass.room, equals('Robotics Workshop 1'));
      expect(nextClass.formattedTime, equals('10:00 - 12:00'));
      expect(nextClass.isLab, isTrue);

      // -----------------------------------------------------------------------
      // Repeat Import: Sneha imports the EXACT SAME file again
      // -----------------------------------------------------------------------
      final repeatResult = await device2Timetable.importClasses(incomingClasses, skipDuplicates: true);
      expect(repeatResult.addedCount, equals(0), reason: 'Repeat import must skip all exact duplicates');
      expect(repeatResult.skippedDuplicatesCount, equals(incomingClasses.length));

      // -----------------------------------------------------------------------
      // Malformed File Check: Corrupted / invalid file leaves timetable untouched
      // -----------------------------------------------------------------------
      final countBeforeMalformed = device2Timetable.allClasses.length;
      const corruptJson = '{"format": "invalid_system", "version": 999}';
      final badValidation = TimetableSharingService.validateAndParseJson(corruptJson);
      expect(badValidation.isValid, isFalse);

      // Timetable must remain 100% untouched
      expect(device2Timetable.allClasses.length, equals(countBeforeMalformed));
    });
  });
}
