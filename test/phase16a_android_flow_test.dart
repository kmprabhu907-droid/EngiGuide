import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:engiguide/models/timetable_model.dart';
import 'package:engiguide/providers/timetable_provider.dart';
import 'package:engiguide/providers/attendance_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Phase 16A Android Verification & Student Account Flow', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('Full End-to-End Flow: Baseline, Absent twice, Correct to Present, Cancelled, Next Week, Offline & Second Account Isolation', () async {
      // -----------------------------------------------------------------------
      // 1. Existing student account setup with manually entered attendance totals
      // -----------------------------------------------------------------------
      const student1Uid = 'student_account_rahul_123';
      final timetable1 = TimetableProvider();
      final attendance1 = AttendanceProvider();
      await timetable1.setActiveUser(student1Uid);
      await attendance1.setActiveUser(student1Uid);

      // Student enters manual baseline attendance for DBMS: 20 attended out of 24 conducted
      final dbmsSubject = attendance1.findOrCreateSubject('Database Management Systems');
      dbmsSubject.attendedClasses = 20;
      dbmsSubject.totalClasses = 24;
      await attendance1.saveToStorage(student1Uid);

      expect(dbmsSubject.attendedClasses, equals(20));
      expect(dbmsSubject.totalClasses, equals(24));
      expect(dbmsSubject.percentage, closeTo(83.33, 0.05));

      // -----------------------------------------------------------------------
      // 2. Add a weekly recurring class and a deadline
      // -----------------------------------------------------------------------
      const weeklyClass = TimetableClassModel(
        id: 'cls_dbms_wed_lab',
        subjectId: 'att_dbms',
        subjectName: 'Database Management Systems',
        weekday: DateTime.wednesday,
        startTime: '10:00',
        endTime: '12:00',
        room: 'Lab-402',
        isLab: true,
        instructor: 'Dr. Vikram Patel',
      );
      timetable1.addClass(weeklyClass);

      final labDeadline = DeadlineModel(
        id: 'dl_dbms_phase1',
        title: 'DBMS Normalization Schema Submission',
        subjectName: 'Database Management Systems',
        dueDate: DateTime.now().add(const Duration(days: 3)),
        type: DeadlineType.lab,
        priority: 'high',
      );
      timetable1.addDeadline(labDeadline);

      // Verify class and deadline are registered
      final wedClasses = timetable1.getClassesForWeekday(DateTime.wednesday);
      expect(wedClasses.any((c) => c.id == 'cls_dbms_wed_lab'), isTrue);
      expect(timetable1.allDeadlines.any((d) => d.id == 'dl_dbms_phase1'), isTrue);

      // Determine test occurrence dates:
      // Use current/today's date for marking attendance and corrections
      final today = DateTime.now();
      final thisWednesday = DateTime(today.year, today.month, today.day);
      final nextWednesday = thisWednesday.add(const Duration(days: 7));

      // -----------------------------------------------------------------------
      // 3. Mark the same class Absent TWICE (Test Idempotency)
      // -----------------------------------------------------------------------
      // First tap: Absent
      await timetable1.recordClassAttendance(
        classId: 'cls_dbms_wed_lab',
        date: thisWednesday,
        newStatus: AttendanceStatus.absent,
        attendanceProvider: attendance1,
      );

      // Attended: 20 (no change), Conducted: 24 + 1 = 25
      expect(dbmsSubject.attendedClasses, equals(20), reason: 'Absent must not increment attended');
      expect(dbmsSubject.totalClasses, equals(25), reason: 'Absent must increment conducted classes by 1');
      expect(timetable1.getAttendanceStatus('cls_dbms_wed_lab', thisWednesday), equals(AttendanceStatus.absent));

      // Second tap: Absent (idempotent repeated tap)
      await timetable1.recordClassAttendance(
        classId: 'cls_dbms_wed_lab',
        date: thisWednesday,
        newStatus: AttendanceStatus.absent,
        attendanceProvider: attendance1,
      );

      // Verification: totals must remain EXACTLY 20 and 25 (zero duplication)
      expect(dbmsSubject.attendedClasses, equals(20), reason: 'Repeated Absent tap must produce no duplicate changes');
      expect(dbmsSubject.totalClasses, equals(25), reason: 'Repeated Absent tap must produce no duplicate changes');

      // -----------------------------------------------------------------------
      // 4. Correct from Absent to Present
      // -----------------------------------------------------------------------
      await timetable1.recordClassAttendance(
        classId: 'cls_dbms_wed_lab',
        date: thisWednesday,
        newStatus: AttendanceStatus.present,
        attendanceProvider: attendance1,
      );

      // Verification: Attended increments by 1 (20 -> 21), Conducted stays 25
      expect(dbmsSubject.attendedClasses, equals(21), reason: 'Correcting Absent to Present must increment attended classes by 1');
      expect(dbmsSubject.totalClasses, equals(25), reason: 'Conducted total must not change when correcting Absent to Present');
      expect(timetable1.getAttendanceStatus('cls_dbms_wed_lab', thisWednesday), equals(AttendanceStatus.present));

      // -----------------------------------------------------------------------
      // 5. Change from Present to Cancelled
      // -----------------------------------------------------------------------
      await timetable1.recordClassAttendance(
        classId: 'cls_dbms_wed_lab',
        date: thisWednesday,
        newStatus: AttendanceStatus.cancelled,
        attendanceProvider: attendance1,
      );

      // Verification: Clean deduction back to baseline (20 attended, 24 total)
      expect(dbmsSubject.attendedClasses, equals(20), reason: 'Cancelled status must cleanly deduct previously recorded attended class');
      expect(dbmsSubject.totalClasses, equals(24), reason: 'Cancelled status must cleanly deduct previously recorded conducted class');
      expect(timetable1.getAttendanceStatus('cls_dbms_wed_lab', thisWednesday), equals(AttendanceStatus.cancelled));
      expect(timetable1.isClassCancelledOnDate('cls_dbms_wed_lab', thisWednesday), isTrue);

      // -----------------------------------------------------------------------
      // 6. Confirm next weekly occurrence is unaffected
      // -----------------------------------------------------------------------
      expect(timetable1.isClassCancelledOnDate('cls_dbms_wed_lab', nextWednesday), isFalse,
          reason: 'Cancelling this week must NOT affect next week recurring schedule');
      expect(timetable1.getAttendanceStatus('cls_dbms_wed_lab', nextWednesday), equals(AttendanceStatus.unrecorded),
          reason: 'Next week occurrence must remain unrecorded');

      // -----------------------------------------------------------------------
      // 7. Check future occurrence restrictions & advance cancellation (Phase 16B)
      // -----------------------------------------------------------------------
      // Rule: Future occurrences CANNOT be marked Present or Absent
      expect(
        () => timetable1.recordClassAttendance(
          classId: 'cls_dbms_wed_lab',
          date: nextWednesday,
          newStatus: AttendanceStatus.present,
          attendanceProvider: attendance1,
        ),
        throwsA(isA<ArgumentError>()),
        reason: 'Future class occurrences cannot be marked Present',
      );

      expect(
        () => timetable1.recordClassAttendance(
          classId: 'cls_dbms_wed_lab',
          date: nextWednesday,
          newStatus: AttendanceStatus.absent,
          attendanceProvider: attendance1,
        ),
        throwsA(isA<ArgumentError>()),
        reason: 'Future class occurrences cannot be marked Absent',
      );

      // But advance cancellation IS permitted:
      await timetable1.recordClassAttendance(
        classId: 'cls_dbms_wed_lab',
        date: nextWednesday,
        newStatus: AttendanceStatus.cancelled,
        attendanceProvider: attendance1,
      );

      // Next week's class is successfully logged as cancelled in advance
      expect(timetable1.getAttendanceStatus('cls_dbms_wed_lab', nextWednesday), equals(AttendanceStatus.cancelled));
      expect(timetable1.isClassCancelledOnDate('cls_dbms_wed_lab', nextWednesday), isTrue);

      // Total attendance remains baseline (20 attended, 24 conducted) since cancelled contributes 0
      expect(dbmsSubject.attendedClasses, equals(20));
      expect(dbmsSubject.totalClasses, equals(24));

      // Today's class occurrence still retains its cancelled status
      expect(timetable1.getAttendanceStatus('cls_dbms_wed_lab', thisWednesday), equals(AttendanceStatus.cancelled));

      // -----------------------------------------------------------------------
      // 8. Force-stop, persist, and reopen check (Offline Resilience)
      // -----------------------------------------------------------------------
      await timetable1.saveToStorage(student1Uid);
      await attendance1.saveToStorage(student1Uid);

      // Simulate app restart / cold reboot
      final restartedTimetable = TimetableProvider();
      final restartedAttendance = AttendanceProvider();
      await restartedTimetable.setActiveUser(student1Uid);
      await restartedAttendance.setActiveUser(student1Uid);

      // Verify all data persisted across restarts
      expect(restartedTimetable.allClasses.any((c) => c.id == 'cls_dbms_wed_lab'), isTrue);
      expect(restartedTimetable.allDeadlines.any((d) => d.id == 'dl_dbms_phase1'), isTrue);
      expect(restartedTimetable.getAttendanceStatus('cls_dbms_wed_lab', thisWednesday), equals(AttendanceStatus.cancelled));
      expect(restartedTimetable.getAttendanceStatus('cls_dbms_wed_lab', nextWednesday), equals(AttendanceStatus.cancelled));

      final restartedSub = restartedAttendance.findOrCreateSubject('Database Management Systems');
      expect(restartedSub.attendedClasses, equals(20));
      expect(restartedSub.totalClasses, equals(24));

      // -----------------------------------------------------------------------
      // 9. Switch to a second account on the same device (Isolation Check)
      // -----------------------------------------------------------------------
      const student2Uid = 'student_account_priya_456';
      await restartedTimetable.setActiveUser(student2Uid);
      await restartedAttendance.setActiveUser(student2Uid);

      // Account 2 must NOT see Account 1's custom classes, custom deadlines, or overrides
      expect(restartedTimetable.allClasses.any((c) => c.id == 'cls_dbms_wed_lab'), isFalse,
          reason: 'Second account must not see Account 1 custom classes');
      expect(restartedTimetable.allDeadlines.any((d) => d.id == 'dl_dbms_phase1'), isFalse,
          reason: 'Second account must not see Account 1 custom deadlines');
      expect(restartedTimetable.getAttendanceStatus('cls_dbms_wed_lab', thisWednesday), equals(AttendanceStatus.unrecorded),
          reason: 'Second account must have independent unrecorded status');

      // Account 2 adds their own deadline
      restartedTimetable.addDeadline(DeadlineModel(
        id: 'dl_priya_ai',
        title: 'Neural Networks Phase 2',
        subjectName: 'Artificial Intelligence',
        dueDate: DateTime.now().add(const Duration(days: 4)),
        type: DeadlineType.assignment,
      ));
      await restartedTimetable.saveToStorage(student2Uid);

      // Switch BACK to Account 1
      await restartedTimetable.setActiveUser(student1Uid);
      await restartedAttendance.setActiveUser(student1Uid);

      // Account 1's custom data is fully intact and cannot see Account 2's deadline
      expect(restartedTimetable.allClasses.any((c) => c.id == 'cls_dbms_wed_lab'), isTrue);
      expect(restartedTimetable.allDeadlines.any((d) => d.id == 'dl_dbms_phase1'), isTrue);
      expect(restartedTimetable.allDeadlines.any((d) => d.id == 'dl_priya_ai'), isFalse,
          reason: 'Account 1 must not see Account 2 deadline');
    });
  });
}
