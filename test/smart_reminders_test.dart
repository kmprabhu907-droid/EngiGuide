import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:engiguide/models/exam_sprint_model.dart';
import 'package:engiguide/models/reminder_model.dart';
import 'package:engiguide/models/timetable_model.dart';
import 'package:engiguide/providers/attendance_provider.dart';
import 'package:engiguide/providers/career_os_provider.dart';
import 'package:engiguide/providers/career_provider.dart';
import 'package:engiguide/providers/cgpa_provider.dart';
import 'package:engiguide/providers/college_provider.dart';
import 'package:engiguide/providers/dsa_provider.dart';
import 'package:engiguide/providers/exam_sprint_provider.dart';
import 'package:engiguide/providers/learning_provider.dart';
import 'package:engiguide/providers/planner_provider.dart';
import 'package:engiguide/providers/project_provider.dart';
import 'package:engiguide/providers/quiz_provider.dart';
import 'package:engiguide/providers/reminder_provider.dart';
import 'package:engiguide/providers/resume_provider.dart';
import 'package:engiguide/providers/skill_provider.dart';
import 'package:engiguide/providers/theme_provider.dart';
import 'package:engiguide/providers/timetable_provider.dart';
import 'package:engiguide/providers/user_provider.dart';
import 'package:engiguide/services/local_reminder_service.dart';
import 'package:engiguide/views/home/home_dashboard.dart';
import 'package:engiguide/views/main_navigation.dart';
import 'package:engiguide/views/tools/deadlines_manager_screen.dart';
import 'package:engiguide/views/tools/exam_sprint_detail_screen.dart';
import 'package:engiguide/views/tools/exam_sprint_wizard_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Phase 16E — Reminder Models & Stable ID Generation', () {
    test('DeadlineModel and RevisionTaskItem serialize optional reminder fields with backward compatibility', () {
      final now = DateTime.now();
      final remindAt = now.add(const Duration(hours: 3));

      final deadline = DeadlineModel(
        id: 'dl_101',
        title: 'OS Semaphore Lab',
        subjectName: 'Operating Systems',
        dueDate: now.add(const Duration(days: 2)),
        type: DeadlineType.lab,
        reminderEnabled: true,
        reminderAt: remindAt,
      );

      final roundtrip = DeadlineModel.fromMap(deadline.toMap());
      expect(roundtrip.reminderEnabled, isTrue);
      expect(roundtrip.reminderAt?.toIso8601String(), remindAt.toIso8601String());

      // Legacy map without reminder keys defaults safely to disabled/null
      final legacyDeadline = DeadlineModel.fromMap({
        'id': 'dl_legacy',
        'title': 'Legacy Assignment',
        'dueDate': now.add(const Duration(days: 1)).toIso8601String(),
        'type': 'assignment',
      });
      expect(legacyDeadline.reminderEnabled, isFalse);
      expect(legacyDeadline.reminderAt, isNull);

      final task = RevisionTaskItem(
        id: 'tsk_101',
        planId: 'plan_101',
        examDeadlineId: 'dl_exam',
        subjectName: 'DBMS',
        topicName: 'B+ Trees',
        estimatedMinutes: 45,
        scheduledDateKey: '2026-12-01',
        reminderEnabled: true,
        reminderAt: remindAt,
      );
      final taskRoundtrip = RevisionTaskItem.fromMap(task.toMap());
      expect(taskRoundtrip.reminderEnabled, isTrue);
      expect(taskRoundtrip.reminderAt?.toIso8601String(), remindAt.toIso8601String());
    });

    test('ReminderIdGenerator produces deterministic positive 32-bit Android IDs', () {
      final idA1 = ReminderIdGenerator.stableId(
        userId: 'alice',
        targetType: ReminderTargetType.deadline,
        itemId: 'dl_1',
      );
      final idA2 = ReminderIdGenerator.stableId(
        userId: 'alice',
        targetType: ReminderTargetType.deadline,
        itemId: 'dl_1',
      );
      final idB = ReminderIdGenerator.stableId(
        userId: 'bob',
        targetType: ReminderTargetType.deadline,
        itemId: 'dl_1',
      );
      final idTask = ReminderIdGenerator.stableId(
        userId: 'alice',
        targetType: ReminderTargetType.revisionTask,
        itemId: 'dl_1',
      );

      expect(idA1, equals(idA2));
      expect(idA1, greaterThan(0));
      expect(idA1, lessThanOrEqualTo(0x7FFFFFFF));
      expect(idB, isNot(equals(idA1)));
      expect(idTask, isNot(equals(idA1)));
    });

    test('ReminderPayload JSON encoding and malformed payload safety', () {
      const payload = ReminderPayload(
        userId: 'student_1',
        targetType: ReminderTargetType.revisionTask,
        itemId: 'task_9',
        planId: 'plan_3',
      );

      final parsed = ReminderPayload.fromJson(payload.toJson());
      expect(parsed, isNotNull);
      expect(parsed!.userId, 'student_1');
      expect(parsed.targetType, ReminderTargetType.revisionTask);
      expect(parsed.itemId, 'task_9');
      expect(parsed.planId, 'plan_3');

      expect(ReminderPayload.fromJson(null), isNull);
      expect(ReminderPayload.fromJson('{invalid_json'), isNull);
      expect(ReminderPayload.fromJson('{"userId": "", "itemId": "x"}'), isNull);
    });
  });

  group('Phase 16E — Scheduling, Permission Fallback & Lifecycle Rules', () {
    late InMemoryNotificationBackend backend;
    late ReminderProvider reminderProvider;
    late TimetableProvider timetableProvider;
    late ExamSprintProvider examSprintProvider;

    setUp(() async {
      backend = InMemoryNotificationBackend(permissionGranted: false);
      reminderProvider = ReminderProvider(backend: backend);
      await reminderProvider.initialize();
      timetableProvider = TimetableProvider(reminderProvider: reminderProvider);
      examSprintProvider = ExamSprintProvider(reminderProvider: reminderProvider);
      await timetableProvider.setActiveUser('alice');
      await examSprintProvider.setActiveUser('alice');
      await reminderProvider.switchUserAndRestore(
        newUserId: 'alice',
        deadlines: timetableProvider.allDeadlines,
        plans: examSprintProvider.allPlans,
      );
    });

    test('Does not prompt permission at init; requests on first reminder enable and keeps planner usable when denied', () async {
      // Permission must not have been requested during initialization
      expect(backend.permissionRequestCount, 0);
      expect(reminderProvider.permissionGranted, isFalse);

      // Student tries to enable reminder while OS permission is denied
      final deniedResult = await reminderProvider.ensurePermissionForUserAction();
      expect(backend.permissionRequestCount, 1);
      expect(deniedResult, isFalse);
      expect(reminderProvider.permissionGranted, isFalse);

      // Planner MUST remain completely usable when permission is denied
      final deadline = DeadlineModel(
        id: 'dl_denied_ok',
        title: 'CN Socket Programming Assignment',
        subjectName: 'Computer Networks',
        dueDate: DateTime.now().add(const Duration(days: 3)),
        type: DeadlineType.assignment,
        reminderEnabled: false,
      );
      await timetableProvider.addDeadline(deadline);
      expect(timetableProvider.getDeadlineById('dl_denied_ok'), isNotNull);

      final plan = await examSprintProvider.createPlan(
        deadline: deadline.copyWith(type: DeadlineType.exam),
        topics: const [
          ExamRevisionTopic(id: 'top_denied', name: 'Sockets', estimatedMinutes: 45),
        ],
        availableMinutesPerDay: 60,
      );
      expect(examSprintProvider.getPlanById(plan.id), isNotNull);
      expect(backend.scheduled.isEmpty, isTrue);
    });

    test('Editing a deadline reminder uses the exact same stable ID and replaces old notification', () async {
      backend.permissionGranted = true;
      await reminderProvider.ensurePermissionForUserAction();

      final t1 = DateTime.now().add(const Duration(hours: 4));
      final t2 = DateTime.now().add(const Duration(hours: 9));

      final deadline = DeadlineModel(
        id: 'dl_edit_1',
        title: 'DBMS Normalization Assignment',
        subjectName: 'DBMS',
        dueDate: DateTime.now().add(const Duration(days: 2)),
        type: DeadlineType.assignment,
        reminderEnabled: true,
        reminderAt: t1,
      );

      await timetableProvider.addDeadline(deadline);

      final expectedId = ReminderIdGenerator.stableId(
        userId: 'alice',
        targetType: ReminderTargetType.deadline,
        itemId: 'dl_edit_1',
      );
      expect(backend.scheduled.length, 1);
      expect(backend.scheduled.containsKey(expectedId), isTrue);
      expect(backend.scheduled[expectedId]!.scheduledAt, t1);

      // Edit reminder time -> same ID must cancel old & replace with new trigger time
      await timetableProvider.updateDeadline(
        deadline.copyWith(title: 'DBMS ER & Normalization', reminderAt: t2),
      );

      expect(backend.scheduled.length, 1);
      expect(backend.scheduled.containsKey(expectedId), isTrue);
      expect(backend.scheduled[expectedId]!.scheduledAt, t2);
      expect(backend.scheduled[expectedId]!.title, contains('DBMS ER & Normalization'));
      expect(backend.cancelledIds, contains(expectedId));
    });

    test('Completing or deleting a deadline or Exam Sprint session cancels pending reminder', () async {
      backend.permissionGranted = true;
      await reminderProvider.ensurePermissionForUserAction();

      final remindAt = DateTime.now().add(const Duration(hours: 6));
      final labDeadline = DeadlineModel(
        id: 'dl_lab_cancel',
        title: 'OS Semaphore Lab',
        subjectName: 'Operating Systems',
        dueDate: DateTime.now().add(const Duration(days: 1)),
        type: DeadlineType.lab,
        reminderEnabled: true,
        reminderAt: remindAt,
      );
      await timetableProvider.addDeadline(labDeadline);
      expect(backend.scheduled.length, 1);

      // Complete deadline -> cancels pending reminder
      await timetableProvider.toggleDeadline('dl_lab_cancel');
      expect(backend.scheduled.isEmpty, isTrue);

      // Uncomplete deadline -> restores pending reminder
      await timetableProvider.toggleDeadline('dl_lab_cancel');
      expect(backend.scheduled.length, 1);

      // Delete deadline -> cancels pending reminder permanently
      await timetableProvider.deleteDeadline('dl_lab_cancel');
      expect(backend.scheduled.isEmpty, isTrue);

      // Now test Exam Sprint session reminder creation, edit, completion, and plan delete
      final examDeadline = DeadlineModel(
        id: 'dl_exam_sprint',
        title: 'DBMS End-Sem',
        subjectName: 'DBMS',
        dueDate: DateTime.now().add(const Duration(days: 4)),
        type: DeadlineType.exam,
      );
      final plan = await examSprintProvider.createPlan(
        deadline: examDeadline,
        topics: const [
          ExamRevisionTopic(id: 't_sql', name: 'SQL Joins', estimatedMinutes: 45, priority: 'high'),
          ExamRevisionTopic(id: 't_acid', name: 'ACID Properties', estimatedMinutes: 45, priority: 'medium'),
        ],
        availableMinutesPerDay: 90,
      );

      final task1 = plan.tasks[0];
      final task2 = plan.tasks[1];
      final t1Time = DateTime.now().add(const Duration(hours: 3));
      final t2Time = DateTime.now().add(const Duration(hours: 27));

      await examSprintProvider.updateTaskReminder(
        planId: plan.id,
        taskId: task1.id,
        reminderEnabled: true,
        reminderAt: t1Time,
      );
      await examSprintProvider.updateTaskReminder(
        planId: plan.id,
        taskId: task2.id,
        reminderEnabled: true,
        reminderAt: t2Time,
      );
      expect(backend.scheduled.length, 2);

      // Completing task1 cancels ONLY task1's reminder; task2 stays scheduled
      await examSprintProvider.completeTask(plan.id, task1.id);
      final task1NotifId = ReminderIdGenerator.stableId(
        userId: 'alice',
        targetType: ReminderTargetType.revisionTask,
        itemId: task1.id,
      );
      final task2NotifId = ReminderIdGenerator.stableId(
        userId: 'alice',
        targetType: ReminderTargetType.revisionTask,
        itemId: task2.id,
      );
      expect(backend.scheduled.containsKey(task1NotifId), isFalse);
      expect(backend.scheduled.containsKey(task2NotifId), isTrue);

      // Rescheduling task2 moves & replaces its notification using same stable ID
      final shiftedTarget = DateTime.now().add(const Duration(days: 2));
      await examSprintProvider.rescheduleTask(plan.id, task2.id, targetDate: shiftedTarget);
      expect(backend.scheduled.containsKey(task2NotifId), isTrue);
      expect(backend.scheduled[task2NotifId]!.scheduledAt!.day, shiftedTarget.day);

      // Deleting plan cancels remaining plan reminders
      await examSprintProvider.deletePlan(plan.id);
      expect(backend.scheduled.isEmpty, isTrue);
    });

    test('Account switch cancels previous user reminders and restores current user reminders', () async {
      backend.permissionGranted = true;
      await reminderProvider.ensurePermissionForUserAction();

      // Alice schedules an assignment reminder and an exam sprint session reminder
      final aliceRemindAt = DateTime.now().add(const Duration(hours: 5));
      await timetableProvider.addDeadline(
        DeadlineModel(
          id: 'shared_dl_id',
          title: 'Alice Lab Report',
          subjectName: 'CN',
          dueDate: DateTime.now().add(const Duration(days: 2)),
          type: DeadlineType.lab,
          reminderEnabled: true,
          reminderAt: aliceRemindAt,
        ),
      );
      expect(backend.scheduled.length, 1);
      final aliceNotifId = ReminderIdGenerator.stableId(
        userId: 'alice',
        targetType: ReminderTargetType.deadline,
        itemId: 'shared_dl_id',
      );
      expect(backend.scheduled.containsKey(aliceNotifId), isTrue);

      // Switch to Bob (Bob has a different future exam reminder saved later)
      await timetableProvider.setActiveUser('bob');
      await examSprintProvider.setActiveUser('bob');
      await reminderProvider.switchUserAndRestore(
        newUserId: 'bob',
        deadlines: timetableProvider.allDeadlines,
        plans: examSprintProvider.allPlans,
      );

      // Alice's notification MUST be cancelled immediately upon switch
      expect(backend.scheduled.containsKey(aliceNotifId), isFalse);
      expect(backend.scheduled.isEmpty, isTrue);

      // Bob creates his own exam reminder
      final bobRemindAt = DateTime.now().add(const Duration(hours: 8));
      await timetableProvider.addDeadline(
        DeadlineModel(
          id: 'bob_exam_1',
          title: 'Bob Algorithms Midterm',
          subjectName: 'DSA',
          dueDate: DateTime.now().add(const Duration(days: 3)),
          type: DeadlineType.exam,
          reminderEnabled: true,
          reminderAt: bobRemindAt,
        ),
      );
      final bobNotifId = ReminderIdGenerator.stableId(
        userId: 'bob',
        targetType: ReminderTargetType.deadline,
        itemId: 'bob_exam_1',
      );
      expect(backend.scheduled.length, 1);
      expect(backend.scheduled.containsKey(bobNotifId), isTrue);

      // Switch back to Alice -> Bob's reminder MUST be cancelled & Alice's restored!
      await timetableProvider.setActiveUser('alice');
      await examSprintProvider.setActiveUser('alice');
      await reminderProvider.switchUserAndRestore(
        newUserId: 'alice',
        deadlines: timetableProvider.allDeadlines,
        plans: examSprintProvider.allPlans,
      );

      expect(backend.scheduled.containsKey(bobNotifId), isFalse);
      expect(backend.scheduled.containsKey(aliceNotifId), isTrue);
      expect(backend.scheduled.length, 1);
    });
  });

  group('Phase 16E — Notification Tap Navigation & Missing Item Fallback (Widget)', () {
    Future<void> pumpShell(
      WidgetTester tester, {
      required ReminderProvider reminderProvider,
      required TimetableProvider timetableProvider,
      required ExamSprintProvider examSprintProvider,
    }) async {
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider(create: (_) => ThemeProvider()),
            ChangeNotifierProvider<ReminderProvider>.value(value: reminderProvider),
            ChangeNotifierProvider(create: (_) => UserProvider()),
            ChangeNotifierProvider(create: (_) => LearningProvider()),
            ChangeNotifierProvider(create: (_) => DsaProvider()),
            ChangeNotifierProvider(create: (_) => QuizProvider()),
            ChangeNotifierProvider(create: (_) => CgpaProvider()),
            ChangeNotifierProvider(create: (_) => AttendanceProvider()),
            ChangeNotifierProvider(create: (_) => CareerProvider()),
            ChangeNotifierProvider(create: (_) => ResumeProvider()),
            ChangeNotifierProvider(create: (_) => PlannerProvider()),
            ChangeNotifierProvider(create: (_) => SkillProvider()),
            ChangeNotifierProvider(create: (_) => CollegeProvider()),
            ChangeNotifierProvider(create: (_) => ProjectProvider()),
            ChangeNotifierProvider(create: (_) => CareerOSProvider()),
            ChangeNotifierProvider<TimetableProvider>.value(value: timetableProvider),
            ChangeNotifierProvider<ExamSprintProvider>.value(value: examSprintProvider),
          ],
          child: const MaterialApp(
            home: MainNavigationShell(isUserSessionReady: true),
          ),
        ),
      );
    }

    testWidgets('Tapping a deadline notification opens DeadlinesManagerScreen focused on that deadline', (tester) async {
      final backend = InMemoryNotificationBackend(permissionGranted: true);
      final reminderProvider = ReminderProvider(backend: backend);
      await reminderProvider.initialize();
      final timetableProvider = TimetableProvider(reminderProvider: reminderProvider);
      final examSprintProvider = ExamSprintProvider(reminderProvider: reminderProvider);
      await timetableProvider.ensureLoaded();
      await examSprintProvider.ensureLoaded();

      final deadline = DeadlineModel(
        id: 'dl_tap_target',
        title: 'VLSI Timing Assignment',
        subjectName: 'VLSI',
        dueDate: DateTime.now().add(const Duration(days: 2)),
        type: DeadlineType.assignment,
        reminderEnabled: true,
        reminderAt: DateTime.now().add(const Duration(hours: 4)),
      );
      await timetableProvider.addDeadline(deadline);

      await pumpShell(
        tester,
        reminderProvider: reminderProvider,
        timetableProvider: timetableProvider,
        examSprintProvider: examSprintProvider,
      );
      await tester.pump();

      final notifId = ReminderIdGenerator.stableId(
        userId: 'guest_user_1',
        targetType: ReminderTargetType.deadline,
        itemId: 'dl_tap_target',
      );
      backend.simulateNotificationTap(notifId);
      await tester.pumpAndSettle();

      expect(find.byType(DeadlinesManagerScreen), findsOneWidget);
      expect(find.text('VLSI Timing Assignment'), findsOneWidget);
      expect(find.text('From Reminder'), findsOneWidget);
    });

    testWidgets('Tapping a revision-task notification opens ExamSprintDetailScreen focused on that session', (tester) async {
      final backend = InMemoryNotificationBackend(permissionGranted: true);
      final reminderProvider = ReminderProvider(backend: backend);
      await reminderProvider.initialize();
      final timetableProvider = TimetableProvider(reminderProvider: reminderProvider);
      final examSprintProvider = ExamSprintProvider(reminderProvider: reminderProvider);
      await timetableProvider.ensureLoaded();
      await examSprintProvider.ensureLoaded();

      final plan = await examSprintProvider.createPlan(
        deadline: DeadlineModel(
          id: 'dl_tap_exam',
          title: 'Compiler Design Final',
          subjectName: 'Compilers',
          dueDate: DateTime.now().add(const Duration(days: 3)),
          type: DeadlineType.exam,
        ),
        topics: const [
          ExamRevisionTopic(id: 't_lr', name: 'LR(1) Parsing Tables', estimatedMinutes: 60, priority: 'high'),
        ],
        availableMinutesPerDay: 90,
      );

      final task = plan.tasks.first;
      await examSprintProvider.updateTaskReminder(
        planId: plan.id,
        taskId: task.id,
        reminderEnabled: true,
        reminderAt: DateTime.now().add(const Duration(hours: 2)),
      );

      await pumpShell(
        tester,
        reminderProvider: reminderProvider,
        timetableProvider: timetableProvider,
        examSprintProvider: examSprintProvider,
      );
      await tester.pump();

      final notifId = ReminderIdGenerator.stableId(
        userId: 'guest_user_1',
        targetType: ReminderTargetType.revisionTask,
        itemId: task.id,
      );
      backend.simulateNotificationTap(notifId);
      await tester.pumpAndSettle();

      expect(find.byType(ExamSprintDetailScreen), findsOneWidget);
      expect(find.text('LR(1) Parsing Tables'), findsOneWidget);
      expect(find.text('Opened from Reminder'), findsOneWidget);
    });

    testWidgets('Tapping notification whose item was deleted falls back cleanly to Today', (tester) async {
      final payload = const ReminderPayload(
        userId: 'guest_user_1',
        targetType: ReminderTargetType.deadline,
        itemId: 'deleted_dl_999',
      ).toJson();

      final backend = InMemoryNotificationBackend(
        permissionGranted: true,
        launchPayload: payload,
      );
      final reminderProvider = ReminderProvider(backend: backend);
      await reminderProvider.initialize();
      final timetableProvider = TimetableProvider(reminderProvider: reminderProvider);
      final examSprintProvider = ExamSprintProvider(reminderProvider: reminderProvider);
      await timetableProvider.ensureLoaded();
      await examSprintProvider.ensureLoaded();

      await pumpShell(
        tester,
        reminderProvider: reminderProvider,
        timetableProvider: timetableProvider,
        examSprintProvider: examSprintProvider,
      );
      await tester.pumpAndSettle();

      // Should remain on Today without pushing DeadlinesManagerScreen
      expect(find.byType(DeadlinesManagerScreen), findsNothing);
      expect(find.byType(HomeDashboard), findsOneWidget);
      expect(find.text('Opened Today — that reminder item no longer exists.'), findsOneWidget);
    });

    testWidgets('Denied notification permission keeps Deadlines & Exam Sprint UI usable', (tester) async {
      final backend = InMemoryNotificationBackend(permissionGranted: false);
      final reminderProvider = ReminderProvider(backend: backend);
      await reminderProvider.initialize();
      final timetableProvider = TimetableProvider(reminderProvider: reminderProvider);
      final examSprintProvider = ExamSprintProvider(reminderProvider: reminderProvider);
      await timetableProvider.ensureLoaded();
      await examSprintProvider.ensureLoaded();

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider(create: (_) => ThemeProvider()),
            ChangeNotifierProvider<ReminderProvider>.value(value: reminderProvider),
            ChangeNotifierProvider<TimetableProvider>.value(value: timetableProvider),
            ChangeNotifierProvider<ExamSprintProvider>.value(value: examSprintProvider),
          ],
          child: const MaterialApp(home: DeadlinesManagerScreen()),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(FloatingActionButton, 'Add Deadline'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField).first, 'DSP FFT Assignment');
      await tester.tap(find.text('Local Reminder'));
      await tester.pumpAndSettle();

      expect(backend.permissionRequestCount, 1);
      expect(
        find.text('Notification permission was denied. You can still save and manage deadlines in the planner without reminders.'),
        findsOneWidget,
      );

      // Student can STILL save the deadline normally
      await tester.tap(find.widgetWithText(ElevatedButton, 'Add Deadline'));
      await tester.pumpAndSettle();

      expect(find.text('DSP FFT Assignment'), findsOneWidget);
      expect(timetableProvider.allDeadlines.any((d) => d.title == 'DSP FFT Assignment'), isTrue);
      expect(backend.scheduled.isEmpty, isTrue);

      // Now verify ExamSprintWizardScreen keeps plan creation usable if permission is denied
      final examDeadline = DeadlineModel(
        id: 'dl_wiz_denied',
        title: 'DSP Midterm Exam',
        subjectName: 'DSP',
        dueDate: DateTime.now().add(const Duration(days: 5)),
        type: DeadlineType.exam,
      );
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider(create: (_) => ThemeProvider()),
            ChangeNotifierProvider<ReminderProvider>.value(value: reminderProvider),
            ChangeNotifierProvider<ExamSprintProvider>.value(value: examSprintProvider),
          ],
          child: MaterialApp(home: ExamSprintWizardScreen(deadline: examDeadline)),
        ),
      );
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('Study Session Reminders'),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Study Session Reminders'));
      await tester.pumpAndSettle();

      expect(backend.permissionRequestCount, 2);
      expect(
        find.text('Notification permission was denied. You can still generate and track your Exam Sprint plan without alerts.'),
        findsOneWidget,
      );

      await tester.scrollUntilVisible(
        find.text('Generate Revision Sprint Plan'),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Generate Revision Sprint Plan'));
      await tester.pumpAndSettle();

      expect(examSprintProvider.allPlans.length, 1);
      expect(find.byType(ExamSprintDetailScreen), findsOneWidget);
    });
  });
}
