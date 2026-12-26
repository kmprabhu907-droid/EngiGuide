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

  group('Phase 16C: Timetable Sharing, Export, Import & Attendance Guard Tests', () {
    test('1. Timetable Export & Privacy Scoping (Zero Private Data Leakage)', () {
      final sampleClasses = [
        const TimetableClassModel(
          id: 'cls_1',
          subjectId: 'sub_private_123',
          subjectName: 'Artificial Intelligence',
          weekday: DateTime.monday,
          startTime: '09:00',
          endTime: '10:00',
          room: 'LH-401',
          instructor: 'Dr. Ramesh Sharma',
          isLab: false,
        ),
        const TimetableClassModel(
          id: 'cls_2',
          subjectId: 'sub_private_456',
          subjectName: 'AI & Robotics Lab',
          weekday: DateTime.monday,
          startTime: '14:00',
          endTime: '16:00',
          room: 'Robotics Lab',
          isLab: true,
        ),
      ];

      final jsonString = TimetableSharingService.exportToJson(sampleClasses);
      final decoded = jsonDecode(jsonString) as Map<String, dynamic>;

      // Verify required metadata
      expect(decoded['format'], equals('engiguide_timetable'));
      expect(decoded['version'], equals(1));
      expect(decoded['exportedAt'], isNotNull);

      final classes = decoded['classes'] as List;
      expect(classes.length, equals(2));

      // Verify class fields are included
      final cls1 = classes[0] as Map<String, dynamic>;
      expect(cls1['subjectName'], equals('Artificial Intelligence'));
      expect(cls1['weekday'], equals(1));
      expect(cls1['startTime'], equals('09:00'));
      expect(cls1['endTime'], equals('10:00'));
      expect(cls1['room'], equals('LH-401'));
      expect(cls1['instructor'], equals('Dr. Ramesh Sharma'));
      expect(cls1['isLab'], isFalse);

      final cls2 = classes[1] as Map<String, dynamic>;
      expect(cls2['isLab'], isTrue);

      // CRITICAL PRIVACY VERIFICATION:
      // Absolutely NO user IDs, student identifiers, attendance records, deadlines, or overrides!
      expect(decoded.containsKey('userId'), isFalse);
      expect(decoded.containsKey('user'), isFalse);
      expect(decoded.containsKey('studentId'), isFalse);
      expect(decoded.containsKey('attendance'), isFalse);
      expect(decoded.containsKey('deadlines'), isFalse);
      expect(decoded.containsKey('overrides'), isFalse);

      expect(cls1.containsKey('subjectId'), isFalse);
      expect(cls1.containsKey('id'), isFalse);
      expect(cls1.containsKey('attendedClasses'), isFalse);
      expect(cls1.containsKey('totalClasses'), isFalse);
      expect(cls1.containsKey('status'), isFalse);
    });

    test('2. File Validation: Rejection of Malformed / Invalid Timetable Files', () {
      // Test 2a: Malformed non-JSON string
      final res1 = TimetableSharingService.validateAndParseJson('{ invalid json');
      expect(res1.isValid, isFalse);
      expect(res1.errorMessage, contains('JSON parse error'));

      // Test 2b: Wrong format header
      final res2 = TimetableSharingService.validateAndParseJson(jsonEncode({
        'format': 'unrecognized_format',
        'version': 1,
        'classes': [],
      }));
      expect(res2.isValid, isFalse);
      expect(res2.errorMessage, contains('Invalid file format'));

      // Test 2c: Missing version
      final res3 = TimetableSharingService.validateAndParseJson(jsonEncode({
        'format': 'engiguide_timetable',
        'classes': [],
      }));
      expect(res3.isValid, isFalse);
      expect(res3.errorMessage, contains('schema version'));

      // Test 2d: Empty classes list
      final res4 = TimetableSharingService.validateAndParseJson(jsonEncode({
        'format': 'engiguide_timetable',
        'version': 1,
        'classes': [],
      }));
      expect(res4.isValid, isFalse);
      expect(res4.errorMessage, contains('contains no classes'));

      // Test 2e: Invalid weekday (0 or > 7)
      final res5 = TimetableSharingService.validateAndParseJson(jsonEncode({
        'format': 'engiguide_timetable',
        'version': 1,
        'classes': [
          {'subjectName': 'Math', 'weekday': 9, 'startTime': '09:00', 'endTime': '10:00'}
        ],
      }));
      expect(res5.isValid, isFalse);
      expect(res5.errorMessage, contains('invalid weekday'));

      // Test 2f: Invalid time format
      final res6 = TimetableSharingService.validateAndParseJson(jsonEncode({
        'format': 'engiguide_timetable',
        'version': 1,
        'classes': [
          {'subjectName': 'Math', 'weekday': 1, 'startTime': '9 AM', 'endTime': '10:00'}
        ],
      }));
      expect(res6.isValid, isFalse);
      expect(res6.errorMessage, contains('invalid time format'));
    });

    test('3. Malformed File Leaves Existing Timetable Untouched', () async {
      final timetable = TimetableProvider();
      await timetable.setActiveUser('user_safety_check');

      final initialClassCount = timetable.allClasses.length;
      expect(initialClassCount, greaterThan(0));

      const malformedJson = '{"format": "wrong", "version": 0}';
      final validation = TimetableSharingService.validateAndParseJson(malformedJson);
      expect(validation.isValid, isFalse);

      // Timetable state must be identical to baseline
      expect(timetable.allClasses.length, equals(initialClassCount));
    });

    test('4. Attendance Guard: Present/Absent Available ONLY After Occurrence Starts (Phase 16C)', () async {
      final timetable = TimetableProvider();
      final attendance = AttendanceProvider();
      await timetable.setActiveUser('test_attendance_guard_user');
      await attendance.setActiveUser('test_attendance_guard_user');

      // Setup a class scheduled for 15:00 - 16:00
      const testClass = TimetableClassModel(
        id: 'cls_afternoon_lecture',
        subjectId: 'att_guard_sub',
        subjectName: 'Cyber Security & Cryptography',
        weekday: DateTime.monday,
        startTime: '15:00',
        endTime: '16:00',
        room: 'LH-101',
      );
      timetable.addClass(testClass);

      final today = DateTime.now();
      final todayDate = DateTime(today.year, today.month, today.day);

      // Scenario A: It is morning today (10:00 AM). Class starts at 15:00.
      final morningTime = DateTime(today.year, today.month, today.day, 10, 0);

      expect(
        timetable.hasClassOccurrenceStarted(testClass.id, todayDate, morningTime),
        isFalse,
        reason: 'Class at 15:00 has NOT started at 10:00 AM',
      );

      // Marking Present before start time must throw ArgumentError
      expect(
        () => timetable.recordClassAttendance(
          classId: testClass.id,
          date: todayDate,
          newStatus: AttendanceStatus.present,
          attendanceProvider: attendance,
          currentTime: morningTime,
        ),
        throwsA(isA<ArgumentError>()),
        reason: 'Cannot mark Present before class occurrence starts',
      );

      // Marking Absent before start time must throw ArgumentError
      expect(
        () => timetable.recordClassAttendance(
          classId: testClass.id,
          date: todayDate,
          newStatus: AttendanceStatus.absent,
          attendanceProvider: attendance,
          currentTime: morningTime,
        ),
        throwsA(isA<ArgumentError>()),
        reason: 'Cannot mark Absent before class occurrence starts',
      );

      // Advance cancellation before start time IS permitted
      await timetable.recordClassAttendance(
        classId: testClass.id,
        date: todayDate,
        newStatus: AttendanceStatus.cancelled,
        attendanceProvider: attendance,
        currentTime: morningTime,
      );
      expect(timetable.getAttendanceStatus(testClass.id, todayDate), equals(AttendanceStatus.cancelled));
      expect(timetable.isClassCancelledOnDate(testClass.id, todayDate), isTrue);

      // Scenario B: Time advances to 15:05 PM (occurrence has started).
      final classTime = DateTime(today.year, today.month, today.day, 15, 5);

      expect(
        timetable.hasClassOccurrenceStarted(testClass.id, todayDate, classTime),
        isTrue,
        reason: 'Class at 15:00 has started by 15:05 PM',
      );

      // Marking Present now succeeds!
      await timetable.recordClassAttendance(
        classId: testClass.id,
        date: todayDate,
        newStatus: AttendanceStatus.present,
        attendanceProvider: attendance,
        currentTime: classTime,
      );
      expect(timetable.getAttendanceStatus(testClass.id, todayDate), equals(AttendanceStatus.present));

      final sub = attendance.findOrCreateSubject('Cyber Security & Cryptography');
      expect(sub.attendedClasses, equals(1));
      expect(sub.totalClasses, equals(1));

      // Correcting to Absent succeeds!
      await timetable.recordClassAttendance(
        classId: testClass.id,
        date: todayDate,
        newStatus: AttendanceStatus.absent,
        attendanceProvider: attendance,
        currentTime: classTime,
      );
      expect(timetable.getAttendanceStatus(testClass.id, todayDate), equals(AttendanceStatus.absent));
      expect(sub.attendedClasses, equals(0));
      expect(sub.totalClasses, equals(1));

      // Scenario C: Past dates (e.g. yesterday) - past corrections must succeed and be preserved
      final yesterday = todayDate.subtract(const Duration(days: 1));
      await timetable.recordClassAttendance(
        classId: testClass.id,
        date: yesterday,
        newStatus: AttendanceStatus.present,
        attendanceProvider: attendance,
        currentTime: classTime,
      );
      expect(timetable.getAttendanceStatus(testClass.id, yesterday), equals(AttendanceStatus.present));
    });

    test('5. Multi-Device Sharing Simulation (Device 1 Export -> Device 2 Import & Next Class Verification)', () async {
      // -----------------------------------------------------------------------
      // DEVICE 1 (Sharer: Amit)
      // -----------------------------------------------------------------------
      final device1Timetable = TimetableProvider();
      await device1Timetable.setActiveUser('device1_amit');

      // Amit adds an Afternoon Cloud Computing class on Friday
      const amitClass = TimetableClassModel(
        id: 'cls_cloud_friday',
        subjectId: 'att_cloud',
        subjectName: 'Cloud Computing & DevOps',
        weekday: DateTime.friday,
        startTime: '11:00',
        endTime: '12:00',
        room: 'Lab 4',
        instructor: 'Dr. Swati Sen',
        isLab: false,
      );
      device1Timetable.addClass(amitClass);

      // Amit exports timetable to shared JSON file
      final sharedJson = TimetableSharingService.exportToJson(device1Timetable.allClasses);
      expect(sharedJson, contains('Cloud Computing & DevOps'));

      // -----------------------------------------------------------------------
      // DEVICE 2 (Receiver: Sneha)
      // -----------------------------------------------------------------------
      final device2Timetable = TimetableProvider();
      final device2Attendance = AttendanceProvider();
      await device2Timetable.setActiveUser('device2_sneha');
      await device2Attendance.setActiveUser('device2_sneha');

      // Sneha receives and validates the file
      final validation = TimetableSharingService.validateAndParseJson(sharedJson);
      expect(validation.isValid, isTrue);
      expect(validation.parsedClasses.isNotEmpty, isTrue);

      // Sneha reviews and imports the shared schedule
      final List<TimetableClassModel> incomingModels = validation.parsedClasses.map((item) {
        final sub = device2Attendance.findOrCreateSubject(item.subjectName);
        return item.toTimetableClassModel(subjectId: sub.id);
      }).toList();

      // First Import: Skips exact duplicates already present in Sneha's timetable,
      // and successfully adds new classes (such as Cloud Computing & DevOps)
      final importResult = await device2Timetable.importClasses(incomingModels, skipDuplicates: true);
      expect(importResult.addedCount, greaterThan(0));

      final snehaFridayClasses = device2Timetable.getClassesForWeekday(DateTime.friday);
      expect(snehaFridayClasses.any((c) => c.subjectName == 'Cloud Computing & DevOps'), isTrue);

      // Verify Today query shows the correct next class for Friday
      final simulatedFridayTime = DateTime(2026, 11, 27, 10, 30); // Friday 10:30 AM
      final nextClass = device2Timetable.getNextClass(simulatedFridayTime);
      expect(nextClass, isNotNull);
      expect(nextClass!.subjectName, equals('Cloud Computing & DevOps'));
      expect(nextClass.formattedTime, equals('11:00 - 12:00'));

      // -----------------------------------------------------------------------
      // Repeat Import: Sneha imports the EXACT SAME file again
      // -----------------------------------------------------------------------
      final repeatResult = await device2Timetable.importClasses(incomingModels, skipDuplicates: true);
      expect(repeatResult.addedCount, equals(0), reason: 'All classes already exist and must be skipped');
      expect(repeatResult.skippedDuplicatesCount, equals(incomingModels.length));
    });
  });
}
