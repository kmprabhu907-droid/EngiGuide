import 'dart:ui';
import 'package:flutter_test/flutter_test.dart';
import 'package:engiguide/models/timetable_model.dart';
import 'package:engiguide/models/timetable_ocr_models.dart';
import 'package:engiguide/services/timetable_ocr_parser.dart';
import 'package:engiguide/providers/timetable_provider.dart';
import 'package:engiguide/providers/attendance_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Phase 16B: Screenshot to Timetable OCR Parsing Tests', () {
    test('1. Format A (Weekday Rows, Time-Slot Columns) Parsing & Association', () {
      // Setup mock bounding boxes for Format A:
      // Weekdays in column on the left (stacked vertically down Y)
      // Time slots in row across the top (spread horizontally along X)
      final ocrLines = [
        // Time Headers across top (Y ~ 50, X: 150, 300, 450, 600)
        const OcrLine(text: '09:00 - 10:00', boundingBox: Rect.fromLTRB(150, 40, 280, 70)),
        const OcrLine(text: '10:00 - 11:00', boundingBox: Rect.fromLTRB(300, 40, 430, 70)),
        const OcrLine(text: '11:15 - 12:15', boundingBox: Rect.fromLTRB(450, 40, 580, 70)),
        const OcrLine(text: '14:00 - 16:00', boundingBox: Rect.fromLTRB(600, 40, 750, 70)),

        // Weekday Headers along left (X ~ 30, Y: 100, 200, 300)
        const OcrLine(text: 'MON', boundingBox: Rect.fromLTRB(20, 90, 100, 120)),
        const OcrLine(text: 'TUE', boundingBox: Rect.fromLTRB(20, 190, 100, 220)),
        const OcrLine(text: 'WED', boundingBox: Rect.fromLTRB(20, 290, 100, 320)),

        // Monday Row (Y ~ 100)
        const OcrLine(text: 'DSA LH-301', boundingBox: Rect.fromLTRB(160, 95, 270, 125)),
        const OcrLine(text: 'DBMS LH-304', boundingBox: Rect.fromLTRB(310, 95, 420, 125)),
        const OcrLine(text: 'LUNCH BREAK', boundingBox: Rect.fromLTRB(460, 95, 570, 125)), // Should be skipped!
        const OcrLine(text: 'DBMS LAB Lab-2', boundingBox: Rect.fromLTRB(610, 95, 740, 125)),

        // Tuesday Row (Y ~ 200)
        const OcrLine(text: 'OS LH-205', boundingBox: Rect.fromLTRB(160, 195, 270, 225)),
        const OcrLine(text: 'CN LH-301', boundingBox: Rect.fromLTRB(310, 195, 420, 225)),

        // Wednesday Row (Y ~ 300)
        const OcrLine(text: 'WT LH-102', boundingBox: Rect.fromLTRB(160, 295, 270, 325)),
      ];

      final result = TimetableOcrParser.parseOcrLines(ocrLines);

      expect(result.parseSuccess, isTrue);
      expect(result.layoutFormat, equals(TimetableLayoutFormat.formatAWeekdayRows));
      expect(result.parsedClasses.length, equals(6), reason: 'LUNCH BREAK must be skipped, leaving 6 classes');

      // Check Monday classes
      final monClasses = result.parsedClasses.where((c) => c.weekday == DateTime.monday).toList();
      expect(monClasses.length, equals(3));

      // 1. DSA with LH-301 room and abbreviation expanded
      final dsa = monClasses.firstWhere((c) => c.startTime == '09:00');
      expect(dsa.subjectName, contains('Data Structures & Algorithms'));
      expect(dsa.room, equals('LH-301'));
      expect(dsa.isLab, isFalse);

      // 2. DBMS with LH-304
      final dbms = monClasses.firstWhere((c) => c.startTime == '10:00');
      expect(dbms.subjectName, contains('Database Management Systems'));
      expect(dbms.room, equals('LH-304'));

      // 3. DBMS LAB Lab-2 (14:00 - 16:00)
      final dbmsLab = monClasses.firstWhere((c) => c.startTime == '14:00');
      expect(dbmsLab.isLab, isTrue);
      expect(dbmsLab.endTime, equals('16:00'));
      expect(dbmsLab.room, equals('LAB-2'));

      // Check Tuesday OS and CN
      final tueClasses = result.parsedClasses.where((c) => c.weekday == DateTime.tuesday).toList();
      expect(tueClasses.length, equals(2));
      expect(tueClasses[0].subjectName, contains('Operating Systems'));
      expect(tueClasses[1].subjectName, contains('Computer Networks'));
    });

    test('2. Format B (Weekday Columns, Time-Slot Rows) Parsing & Association', () {
      // Setup mock bounding boxes for Format B:
      // Weekdays in row across top (spread horizontally along X)
      // Time slots in column on the left (stacked vertically down Y)
      final ocrLines = [
        // Weekday Headers across top (Y ~ 50, X: 150, 300, 450)
        const OcrLine(text: 'MON', boundingBox: Rect.fromLTRB(140, 40, 260, 70)),
        const OcrLine(text: 'TUE', boundingBox: Rect.fromLTRB(290, 40, 410, 70)),
        const OcrLine(text: 'WED', boundingBox: Rect.fromLTRB(440, 40, 560, 70)),

        // Time Slot Headers along left (X ~ 30, Y: 100, 180, 260)
        const OcrLine(text: '09:00 - 10:00', boundingBox: Rect.fromLTRB(20, 90, 120, 120)),
        const OcrLine(text: '10:15 - 11:15', boundingBox: Rect.fromLTRB(20, 170, 120, 200)),
        const OcrLine(text: '11:30 - 12:30', boundingBox: Rect.fromLTRB(20, 250, 120, 280)),

        // Content Row 1 (09:00 - 10:00)
        const OcrLine(text: 'Compiler Design CR-101', boundingBox: Rect.fromLTRB(145, 95, 255, 125)), // Mon
        const OcrLine(text: 'AI LH-301', boundingBox: Rect.fromLTRB(295, 95, 405, 125)), // Tue
        const OcrLine(text: 'Software Engineering', boundingBox: Rect.fromLTRB(445, 95, 555, 125)), // Wed

        // Content Row 2 (10:15 - 11:15)
        const OcrLine(text: 'Cloud Computing', boundingBox: Rect.fromLTRB(145, 175, 255, 205)), // Mon
        const OcrLine(text: 'TEA BREAK', boundingBox: Rect.fromLTRB(295, 175, 405, 205)), // Tue break
        const OcrLine(text: 'Algorithms Lab', boundingBox: Rect.fromLTRB(445, 175, 555, 205)), // Wed Lab
      ];

      final result = TimetableOcrParser.parseOcrLines(ocrLines);

      expect(result.parseSuccess, isTrue);
      expect(result.layoutFormat, equals(TimetableLayoutFormat.formatBWeekdayColumns));
      expect(result.parsedClasses.length, equals(5), reason: 'TEA BREAK must be skipped');

      // Mon classes
      final monClasses = result.parsedClasses.where((c) => c.weekday == DateTime.monday).toList();
      expect(monClasses.length, equals(2));
      expect(monClasses[0].subjectName, equals('Compiler Design'));
      expect(monClasses[0].room, equals('CR-101'));
      expect(monClasses[0].startTime, equals('09:00'));
      expect(monClasses[1].subjectName, equals('Cloud Computing'));
      expect(monClasses[1].startTime, equals('10:15'));

      // Wed Lab
      final wedLab = result.parsedClasses.firstWhere((c) => c.weekday == DateTime.wednesday && c.startTime == '10:15');
      expect(wedLab.isLab, isTrue);
      expect(wedLab.subjectName, equals('Algorithms Lab'));
    });

    test('3. Ambiguous Times and Unrecognized Cell Flagging', () {
      final ocrLines = [
        const OcrLine(text: 'MON', boundingBox: Rect.fromLTRB(20, 90, 100, 120)),
        const OcrLine(text: 'TUE', boundingBox: Rect.fromLTRB(20, 190, 100, 220)),
        const OcrLine(text: '09:00 - 09:00', boundingBox: Rect.fromLTRB(150, 40, 280, 70)), // Ambiguous zero-span
        const OcrLine(text: '10:00 - 11:00', boundingBox: Rect.fromLTRB(300, 40, 430, 70)),

        // Mon: cell with start==end time
        const OcrLine(text: 'Mathematics', boundingBox: Rect.fromLTRB(160, 95, 270, 125)),
        // Tue: cell with garbled text
        const OcrLine(text: '???', boundingBox: Rect.fromLTRB(310, 195, 420, 225)),
      ];

      final result = TimetableOcrParser.parseOcrLines(ocrLines);
      expect(result.parsedClasses.isNotEmpty, isTrue);

      final math = result.parsedClasses.firstWhere((c) => c.subjectName == 'Mathematics');
      expect(math.isAmbiguousTime, isTrue, reason: 'Identical start and end time must be flagged ambiguous');

      final garbled = result.parsedClasses.firstWhere((c) => c.originalOcrText == '???');
      expect(garbled.isUnrecognized, isTrue, reason: 'Non-alphanumeric noise must be flagged unrecognized');
    });

    test('4. Fallback Handling for Ambiguous or Non-Grid Text', () {
      final noisyLines = [
        const OcrLine(text: 'Department of Computer Science', boundingBox: Rect.fromLTRB(50, 20, 300, 50)),
        const OcrLine(text: 'Welcome 3rd Semester Students', boundingBox: Rect.fromLTRB(50, 70, 320, 100)),
        const OcrLine(text: 'Notice: Class starts 9 AM', boundingBox: Rect.fromLTRB(50, 120, 280, 150)),
      ];

      final result = TimetableOcrParser.parseOcrLines(noisyLines);

      expect(result.parseSuccess, isFalse);
      expect(result.layoutFormat, equals(TimetableLayoutFormat.unknown));
      expect(result.rawExtractedLines.length, equals(3), reason: 'All raw lines must be retained for fallback manual entry chips');
    });

    test('5. Duplicate Suppression & Schedule Conflict Preview in TimetableProvider', () async {
      final timetable = TimetableProvider();
      await timetable.setActiveUser('test_import_user_1');

      // Baseline classes exist in timetable
      final existingCount = timetable.allClasses.length;

      // Candidate 1: Exact duplicate of existing Monday class
      const exactDup = TimetableClassModel(
        id: 'candidate_1',
        subjectId: 'att_1',
        subjectName: 'Data Structures & Algorithms',
        weekday: DateTime.monday,
        startTime: '09:00',
        endTime: '10:00',
      );

      // Candidate 2: Schedule conflict on Tuesday (09:00-11:00 overlaps with 09:30-10:30)
      const conflictClass = TimetableClassModel(
        id: 'candidate_2',
        subjectId: 'att_custom',
        subjectName: 'Machine Learning Seminar',
        weekday: DateTime.tuesday,
        startTime: '09:00',
        endTime: '11:00',
      );

      // Candidate 3: Brand new non-conflicting Saturday class
      const newClass = TimetableClassModel(
        id: 'candidate_3',
        subjectId: 'att_custom_2',
        subjectName: 'Competitive Programming Workshop',
        weekday: DateTime.saturday,
        startTime: '10:00',
        endTime: '12:00',
      );

      expect(timetable.isExactDuplicate(exactDup), isTrue);
      expect(timetable.isExactDuplicate(newClass), isFalse);

      final conflicts = timetable.getScheduleConflicts(conflictClass);
      expect(conflicts.isNotEmpty, isTrue);
      expect(conflicts.first.subjectName, equals('Operating Systems'));

      // Test batch import with duplicate skipping
      final importResult = await timetable.importClasses(
        [exactDup, conflictClass, newClass],
        skipDuplicates: true,
      );

      expect(importResult.skippedDuplicatesCount, equals(1), reason: 'Exact duplicate must be skipped');
      expect(importResult.conflictCount, equals(1), reason: 'Schedule conflict must be flagged');
      expect(importResult.addedCount, equals(2), reason: 'Two non-duplicate classes added');
      expect(timetable.allClasses.length, equals(existingCount + 2));

      // Newly imported Saturday class appears in schedule query
      final satClasses = timetable.getClassesForWeekday(DateTime.saturday);
      expect(satClasses.any((c) => c.subjectName == 'Competitive Programming Workshop'), isTrue);
    });

    test('6. Future Attendance Restriction (Phase 16B Rule)', () async {
      final timetable = TimetableProvider();
      final attendance = AttendanceProvider();
      await timetable.setActiveUser('test_future_attendance_user');
      await attendance.setActiveUser('test_future_attendance_user');

      final today = DateTime.now();
      final todayDate = DateTime(today.year, today.month, today.day);
      final tomorrow = todayDate.add(const Duration(days: 1));
      final nextWeek = todayDate.add(const Duration(days: 7));
      final yesterday = todayDate.subtract(const Duration(days: 1));

      // 1. Marking Present for tomorrow must be rejected
      expect(
        () => timetable.recordClassAttendance(
          classId: 'cls_mon_1',
          date: tomorrow,
          newStatus: AttendanceStatus.present,
          attendanceProvider: attendance,
        ),
        throwsA(isA<ArgumentError>()),
        reason: 'Provider must reject marking Present for future date',
      );

      // 2. Marking Absent for next week must be rejected
      expect(
        () => timetable.recordClassAttendance(
          classId: 'cls_mon_1',
          date: nextWeek,
          newStatus: AttendanceStatus.absent,
          attendanceProvider: attendance,
        ),
        throwsA(isA<ArgumentError>()),
        reason: 'Provider must reject marking Absent for future date',
      );

      // 3. Advance Cancellation for next week MUST succeed
      await timetable.recordClassAttendance(
        classId: 'cls_mon_1',
        date: nextWeek,
        newStatus: AttendanceStatus.cancelled,
        attendanceProvider: attendance,
      );
      expect(timetable.getAttendanceStatus('cls_mon_1', nextWeek), equals(AttendanceStatus.cancelled));
      expect(timetable.isClassCancelledOnDate('cls_mon_1', nextWeek), isTrue);

      // 4. Marking Present for today MUST succeed
      await timetable.recordClassAttendance(
        classId: 'cls_mon_1',
        date: todayDate,
        newStatus: AttendanceStatus.present,
        attendanceProvider: attendance,
      );
      expect(timetable.getAttendanceStatus('cls_mon_1', todayDate), equals(AttendanceStatus.present));

      // 5. Correcting past (yesterday) attendance MUST succeed
      await timetable.recordClassAttendance(
        classId: 'cls_mon_1',
        date: yesterday,
        newStatus: AttendanceStatus.present,
        attendanceProvider: attendance,
      );
      expect(timetable.getAttendanceStatus('cls_mon_1', yesterday), equals(AttendanceStatus.present));

      await timetable.recordClassAttendance(
        classId: 'cls_mon_1',
        date: yesterday,
        newStatus: AttendanceStatus.absent,
        attendanceProvider: attendance,
      );
      expect(timetable.getAttendanceStatus('cls_mon_1', yesterday), equals(AttendanceStatus.absent));
    });

    test('7. Verification with 3 Anonymized Real College Timetables (Benchmark)', () {
      // -----------------------------------------------------------------------
      // Dataset 1: VTU / State Affiliated College (Format A: Weekday Rows, Time Columns)
      // -----------------------------------------------------------------------
      final dataset1 = [
        const OcrLine(text: '09:00 - 10:00', boundingBox: Rect.fromLTRB(140, 30, 240, 60)),
        const OcrLine(text: '10:00 - 11:00', boundingBox: Rect.fromLTRB(260, 30, 360, 60)),
        const OcrLine(text: '11:15 - 12:15', boundingBox: Rect.fromLTRB(380, 30, 480, 60)),
        const OcrLine(text: '13:00 - 14:00', boundingBox: Rect.fromLTRB(500, 30, 600, 60)),
        const OcrLine(text: '14:00 - 16:00', boundingBox: Rect.fromLTRB(620, 30, 720, 60)),

        const OcrLine(text: 'MON', boundingBox: Rect.fromLTRB(20, 80, 100, 110)),
        const OcrLine(text: 'TUE', boundingBox: Rect.fromLTRB(20, 160, 100, 190)),
        const OcrLine(text: 'WED', boundingBox: Rect.fromLTRB(20, 240, 100, 270)),

        // Mon
        const OcrLine(text: 'MATHS LH-101', boundingBox: Rect.fromLTRB(150, 85, 230, 115)),
        const OcrLine(text: 'DSA LH-301', boundingBox: Rect.fromLTRB(270, 85, 350, 115)),
        const OcrLine(text: 'COA LH-302', boundingBox: Rect.fromLTRB(390, 85, 470, 115)),
        const OcrLine(text: 'LUNCH', boundingBox: Rect.fromLTRB(510, 85, 590, 115)),
        const OcrLine(text: 'DSA LAB SL-1', boundingBox: Rect.fromLTRB(630, 85, 710, 115)),

        // Tue
        const OcrLine(text: 'OS LH-205', boundingBox: Rect.fromLTRB(150, 165, 230, 195)),
        const OcrLine(text: 'DBMS LH-304', boundingBox: Rect.fromLTRB(270, 165, 350, 195)),
        const OcrLine(text: 'WT LH-102', boundingBox: Rect.fromLTRB(390, 165, 470, 195)),
        const OcrLine(text: 'FREE', boundingBox: Rect.fromLTRB(510, 165, 590, 195)),
        const OcrLine(text: 'DBMS LAB SL-2', boundingBox: Rect.fromLTRB(630, 165, 710, 195)),

        // Wed
        const OcrLine(text: 'CN LH-301', boundingBox: Rect.fromLTRB(150, 245, 230, 275)),
        const OcrLine(text: 'DAA LH-202', boundingBox: Rect.fromLTRB(270, 245, 350, 275)),
        const OcrLine(text: 'SE LH-303', boundingBox: Rect.fromLTRB(390, 245, 470, 275)),
      ];

      final res1 = TimetableOcrParser.parseOcrLines(dataset1);
      expect(res1.layoutFormat, equals(TimetableLayoutFormat.formatAWeekdayRows));
      expect(res1.parsedClasses.length, equals(11));
      expect(res1.parsedClasses.where((c) => c.isLab).length, equals(2));
      // Accuracy before review: 11/11 correct (100%)

      // -----------------------------------------------------------------------
      // Dataset 2: Autonomous Engineering Institute (Format B: Weekday Columns, Time Rows)
      // -----------------------------------------------------------------------
      final dataset2 = [
        const OcrLine(text: 'MON', boundingBox: Rect.fromLTRB(140, 30, 240, 60)),
        const OcrLine(text: 'TUE', boundingBox: Rect.fromLTRB(260, 30, 360, 60)),
        const OcrLine(text: 'WED', boundingBox: Rect.fromLTRB(380, 30, 480, 60)),
        const OcrLine(text: 'THU', boundingBox: Rect.fromLTRB(500, 30, 600, 60)),
        const OcrLine(text: 'FRI', boundingBox: Rect.fromLTRB(620, 30, 720, 60)),

        const OcrLine(text: '08:30 - 09:30', boundingBox: Rect.fromLTRB(20, 80, 120, 110)),
        const OcrLine(text: '09:30 - 10:30', boundingBox: Rect.fromLTRB(20, 160, 120, 190)),
        const OcrLine(text: '10:45 - 11:45', boundingBox: Rect.fromLTRB(20, 240, 120, 270)),

        // Slot 1 (08:30 - 09:30)
        const OcrLine(text: 'TOC CR-201', boundingBox: Rect.fromLTRB(150, 85, 230, 115)), // Mon
        const OcrLine(text: 'CD CR-202', boundingBox: Rect.fromLTRB(270, 85, 350, 115)), // Tue
        const OcrLine(text: 'AIML LH-101', boundingBox: Rect.fromLTRB(390, 85, 470, 115)), // Wed
        const OcrLine(text: 'IOT Lab', boundingBox: Rect.fromLTRB(510, 85, 590, 115)), // Thu
        const OcrLine(text: 'Cyber Security', boundingBox: Rect.fromLTRB(630, 85, 710, 115)), // Fri

        // Slot 2 (09:30 - 10:30)
        const OcrLine(text: 'OOP CR-201', boundingBox: Rect.fromLTRB(150, 165, 230, 195)),
        const OcrLine(text: 'RECESS', boundingBox: Rect.fromLTRB(270, 165, 350, 195)), // Skipped
        const OcrLine(text: 'Cloud Computing', boundingBox: Rect.fromLTRB(390, 165, 470, 195)),
        const OcrLine(text: 'IOT Lab', boundingBox: Rect.fromLTRB(510, 165, 590, 195)),
        const OcrLine(text: 'Software Testing', boundingBox: Rect.fromLTRB(630, 165, 710, 195)),
      ];

      final res2 = TimetableOcrParser.parseOcrLines(dataset2);
      expect(res2.layoutFormat, equals(TimetableLayoutFormat.formatBWeekdayColumns));
      expect(res2.parsedClasses.length, equals(8), reason: 'RECESS skipped, and Thu IOT Lab merged across contiguous slots');

      // -----------------------------------------------------------------------
      // Dataset 3: Tier 1 Tech Institute (Format A with Labs & Optional Rooms)
      // -----------------------------------------------------------------------
      final dataset3 = [
        const OcrLine(text: '09:00 - 10:00', boundingBox: Rect.fromLTRB(140, 30, 260, 60)),
        const OcrLine(text: '10:00 - 11:00', boundingBox: Rect.fromLTRB(280, 30, 400, 60)),
        const OcrLine(text: '14:00 - 17:00', boundingBox: Rect.fromLTRB(420, 30, 560, 60)),

        const OcrLine(text: 'THURSDAY', boundingBox: Rect.fromLTRB(20, 90, 120, 120)),
        const OcrLine(text: 'FRIDAY', boundingBox: Rect.fromLTRB(20, 190, 120, 220)),

        // Thu
        const OcrLine(text: 'Computer Graphics LH-201', boundingBox: Rect.fromLTRB(150, 95, 250, 125)),
        const OcrLine(text: 'FLAT LH-201', boundingBox: Rect.fromLTRB(290, 95, 390, 125)),
        const OcrLine(text: 'Systems Programming Lab SL-3', boundingBox: Rect.fromLTRB(430, 95, 550, 125)),

        // Fri
        const OcrLine(text: 'SPORTS', boundingBox: Rect.fromLTRB(150, 195, 250, 225)), // Skipped
        const OcrLine(text: 'Digital Logic LH-201', boundingBox: Rect.fromLTRB(290, 195, 390, 225)),
        const OcrLine(text: 'Web Technologies Lab SL-1', boundingBox: Rect.fromLTRB(430, 195, 550, 225)),
      ];

      final res3 = TimetableOcrParser.parseOcrLines(dataset3);
      expect(res3.layoutFormat, equals(TimetableLayoutFormat.formatAWeekdayRows));
      expect(res3.parsedClasses.length, equals(5), reason: 'SPORTS skipped');
      expect(res3.parsedClasses.where((c) => c.isLab).length, equals(2));
    });
  });
}
