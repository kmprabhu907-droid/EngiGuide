import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:engiguide/models/timetable_model.dart';
import 'package:engiguide/models/exam_sprint_model.dart';
import 'package:engiguide/providers/exam_sprint_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Phase 16D — Exam Sprint Models & Calculations', () {
    test('Calculates total required minutes, days until exam, and shortfall correctly', () {
      final now = DateTime.now();
      final examDate = now.add(const Duration(days: 4));

      final topics = [
        const ExamRevisionTopic(id: 't1', name: 'Topic 1', estimatedMinutes: 60, priority: 'high', isSelected: true),
        const ExamRevisionTopic(id: 't2', name: 'Topic 2', estimatedMinutes: 60, priority: 'high', isSelected: true),
        const ExamRevisionTopic(id: 't3', name: 'Topic 3', estimatedMinutes: 60, priority: 'medium', isSelected: true),
        const ExamRevisionTopic(id: 't4', name: 'Topic 4', estimatedMinutes: 60, priority: 'low', isSelected: false), // Deselected
      ];

      final plan = ExamRevisionPlanModel(
        id: 'plan_1',
        deadlineId: 'dl_exam_1',
        subjectName: 'DBMS',
        examTitle: 'DBMS Final Exam',
        examDate: examDate,
        createdAt: now,
        availableMinutesPerDay: 40, // 4 days * 40m = 160m available
        topics: topics,
        tasks: [],
      );

      // Selected topics: 60 + 60 + 60 = 180 min
      expect(plan.totalRequiredMinutes, 180);
      expect(plan.daysUntilExam, 4);
      expect(plan.totalAvailableMinutes, 160);
      // Shortfall: 180 - 160 = 20 min
      expect(plan.hasShortfall, true);
      expect(plan.shortfallMinutes, 20);
    });

    test('Shortfall is 0 when available study time meets or exceeds required time', () {
      final now = DateTime.now();
      final examDate = now.add(const Duration(days: 5));

      final topics = [
        const ExamRevisionTopic(id: 't1', name: 'Topic 1', estimatedMinutes: 45, priority: 'high'),
        const ExamRevisionTopic(id: 't2', name: 'Topic 2', estimatedMinutes: 45, priority: 'medium'),
      ];

      final plan = ExamRevisionPlanModel(
        id: 'plan_2',
        deadlineId: 'dl_exam_2',
        subjectName: 'Operating Systems',
        examTitle: 'OS Mid-Term',
        examDate: examDate,
        createdAt: now,
        availableMinutesPerDay: 60, // 5 days * 60m = 300m available
        topics: topics,
        tasks: [],
      );

      expect(plan.totalRequiredMinutes, 90);
      expect(plan.totalAvailableMinutes, 300);
      expect(plan.hasShortfall, false);
      expect(plan.shortfallMinutes, 0);
    });

    test('Completion percentage and getNextPendingTask work correctly', () {
      final now = DateTime.now();
      final todayKey = ExamSprintProvider.toDateKey(now);
      final tomorrowKey = ExamSprintProvider.toDateKey(now.add(const Duration(days: 1)));

      final tasks = [
        RevisionTaskItem(
          id: 'tsk_1',
          planId: 'p1',
          examDeadlineId: 'd1',
          subjectName: 'DBMS',
          topicName: 'Normalization',
          estimatedMinutes: 45,
          scheduledDateKey: todayKey,
          isCompleted: true,
          completedAt: now,
        ),
        RevisionTaskItem(
          id: 'tsk_2',
          planId: 'p1',
          examDeadlineId: 'd1',
          subjectName: 'DBMS',
          topicName: 'Indexing & B-Trees',
          estimatedMinutes: 45,
          scheduledDateKey: todayKey,
          isCompleted: false,
        ),
        RevisionTaskItem(
          id: 'tsk_3',
          planId: 'p1',
          examDeadlineId: 'd1',
          subjectName: 'DBMS',
          topicName: 'Transactions & ACID',
          estimatedMinutes: 60,
          scheduledDateKey: tomorrowKey,
          isCompleted: false,
        ),
      ];

      final plan = ExamRevisionPlanModel(
        id: 'p1',
        deadlineId: 'd1',
        subjectName: 'DBMS',
        examTitle: 'DBMS Exam',
        examDate: now.add(const Duration(days: 3)),
        createdAt: now,
        tasks: tasks,
      );

      expect(plan.completedTasksCount, 1);
      expect(plan.totalTasksCount, 3);
      expect(plan.completionPercentage, closeTo(1 / 3, 0.01));

      // Next pending task should be tsk_2 (due today and not completed)
      final nextTask = plan.getNextPendingTask(now);
      expect(nextTask, isNotNull);
      expect(nextTask!.id, 'tsk_2');
      expect(nextTask.topicName, 'Indexing & B-Trees');
    });
  });

  group('Phase 16D — ExamSprintProvider Planning, Distribution & Persistence', () {
    late ExamSprintProvider provider;

    setUp(() async {
      provider = ExamSprintProvider();
      await provider.setActiveUser('test_student_1');
    });

    test('Creates revision plan and links learning resources', () async {
      final now = DateTime(2026, 11, 22, 9, 0);
      final examDate = DateTime(2026, 11, 26, 10, 0); // 4 days later

      final examDeadline = DeadlineModel(
        id: 'dl_dbms_final',
        title: 'DBMS End-Semester Exam',
        subjectName: 'Database Management Systems',
        dueDate: examDate,
        type: DeadlineType.exam,
      );

      final topics = [
        const ExamRevisionTopic(id: 'top_1', name: 'SQL', estimatedMinutes: 60, priority: 'high'),
        const ExamRevisionTopic(id: 'top_2', name: 'Relational Algebra', estimatedMinutes: 45, priority: 'medium'),
        const ExamRevisionTopic(id: 'top_3', name: 'Transactions', estimatedMinutes: 45, priority: 'high'),
      ];

      final plan = await provider.createPlan(
        deadline: examDeadline,
        topics: topics,
        availableMinutesPerDay: 90,
        currentTime: now,
      );

      expect(plan.deadlineId, 'dl_dbms_final');
      expect(plan.subjectName, 'Database Management Systems');
      expect(plan.tasks.length, 3);
      expect(provider.allPlans.length, 1);

      // Verify that ResourceService found resource URLs
      expect(plan.topics.any((t) => t.matchedResourceUrl != null), isTrue);

      // Verify day distribution:
      // High priority topics (SQL 60m, Transactions 45m) and medium (Relational Algebra 45m)
      // Day 1 can take up to 90m: SQL (60m) fits, next topic (45m) would be 105m > 90m, so spills to Day 2!
      final taskDay1 = plan.tasks.where((t) => t.dayNumber == 1).toList();
      final taskDay2 = plan.tasks.where((t) => t.dayNumber == 2).toList();
      expect(taskDay1.isNotEmpty, isTrue);
      expect(taskDay2.isNotEmpty, isTrue);
    });

    test('Marks task Done and calculates next pending task across plans', () async {
      final now = DateTime(2026, 11, 22, 9, 0);
      final examDate = DateTime(2026, 11, 25, 10, 0);

      final examDeadline = DeadlineModel(
        id: 'dl_os_quiz',
        title: 'OS Quiz',
        subjectName: 'Operating Systems',
        dueDate: examDate,
        type: DeadlineType.exam,
      );

      final topics = [
        const ExamRevisionTopic(id: 't_os_1', name: 'Processes', estimatedMinutes: 45, priority: 'high'),
        const ExamRevisionTopic(id: 't_os_2', name: 'Deadlocks', estimatedMinutes: 45, priority: 'medium'),
      ];

      final plan = await provider.createPlan(
        deadline: examDeadline,
        topics: topics,
        availableMinutesPerDay: 90,
        currentTime: now,
      );

      final firstTaskId = plan.tasks.first.id;
      final secondTaskId = plan.tasks[1].id;

      // Before completing, next pending task is the first task
      expect(provider.getNextPendingRevisionTask(now)?.id, firstTaskId);

      // Complete first task
      await provider.completeTask(plan.id, firstTaskId);

      final updatedPlan = provider.getPlanById(plan.id)!;
      expect(updatedPlan.tasks.first.isCompleted, isTrue);
      expect(updatedPlan.completedTasksCount, 1);

      // Next pending task is now the second task
      expect(provider.getNextPendingRevisionTask(now)?.id, secondTaskId);

      // Complete second task -> plan should now be completed
      await provider.completeTask(plan.id, secondTaskId);
      expect(provider.getPlanById(plan.id)!.isCompleted, isTrue);
      expect(provider.getNextPendingRevisionTask(now), isNull);
    });

    test('Reschedules an individual task forward without affecting completed tasks', () async {
      final now = DateTime(2026, 11, 22, 9, 0);
      final examDate = DateTime(2026, 11, 26, 10, 0);

      final examDeadline = DeadlineModel(
        id: 'dl_dsa_exam',
        title: 'DSA Final Exam',
        subjectName: 'Data Structures & Algorithms',
        dueDate: examDate,
        type: DeadlineType.exam,
      );

      final topics = [
        const ExamRevisionTopic(id: 't_dsa_1', name: 'Trees', estimatedMinutes: 45, priority: 'high'),
        const ExamRevisionTopic(id: 't_dsa_2', name: 'Graphs', estimatedMinutes: 45, priority: 'high'),
      ];

      final plan = await provider.createPlan(
        deadline: examDeadline,
        topics: topics,
        availableMinutesPerDay: 90,
        currentTime: now,
      );

      final taskId = plan.tasks.first.id;
      final initialDateKey = plan.tasks.first.scheduledDateKey;

      await provider.rescheduleTask(plan.id, taskId);

      final updatedTask = provider.getPlanById(plan.id)!.tasks.first;
      expect(updatedTask.scheduledDateKey, isNot(initialDateKey));
    });

    test('Redistributes missed tasks across remaining days and strictly preserves completed tasks', () async {
      // Simulate Day 1: Nov 22. Exam: Nov 25 (3 days later)
      final day1 = DateTime(2026, 11, 22, 9, 0);
      final examDate = DateTime(2026, 11, 26, 9, 0);

      final examDeadline = DeadlineModel(
        id: 'dl_cn_exam',
        title: 'Computer Networks Exam',
        subjectName: 'Computer Networks',
        dueDate: examDate,
        type: DeadlineType.exam,
      );

      final topics = [
        const ExamRevisionTopic(id: 'cn_1', name: 'TCP/IP', estimatedMinutes: 45, priority: 'high'),
        const ExamRevisionTopic(id: 'cn_2', name: 'Routing', estimatedMinutes: 45, priority: 'medium'),
        const ExamRevisionTopic(id: 'cn_3', name: 'DNS & HTTP', estimatedMinutes: 45, priority: 'low'),
      ];

      final plan = await provider.createPlan(
        deadline: examDeadline,
        topics: topics,
        availableMinutesPerDay: 45, // 1 task per day
        currentTime: day1,
      );

      // Student completes task 1 on Day 1
      final task1Id = plan.tasks[0].id;
      final task2Id = plan.tasks[1].id;
      final task3Id = plan.tasks[2].id;
      await provider.completeTask(plan.id, task1Id);

      // Simulate student missed Day 2 (Nov 23), and it is now Day 3 (Nov 24)
      final day3 = DateTime(2026, 11, 24, 10, 0);

      // Verify that provider detects missed tasks on Day 3
      expect(provider.hasMissedTasks(day3), isTrue);

      // Call redistributeMissedTasks
      await provider.redistributeMissedTasks(plan.id, day3);

      final redistributedPlan = provider.getPlanById(plan.id)!;

      // 1. Task 1 MUST still be completed with its original scheduled date
      final t1 = redistributedPlan.tasks.firstWhere((t) => t.id == task1Id);
      expect(t1.isCompleted, isTrue);
      expect(t1.scheduledDateKey, ExamSprintProvider.toDateKey(day1));

      // 2. Uncompleted tasks (task 2 and task 3) must be rescheduled to day3 (today) or later
      final t2 = redistributedPlan.tasks.firstWhere((t) => t.id == task2Id);
      final t3 = redistributedPlan.tasks.firstWhere((t) => t.id == task3Id);
      expect(t2.isCompleted, isFalse);
      expect(t3.isCompleted, isFalse);

      expect(t2.scheduledDateKey.compareTo(ExamSprintProvider.toDateKey(day3)) >= 0, isTrue);
      expect(t3.scheduledDateKey.compareTo(ExamSprintProvider.toDateKey(day3)) >= 0, isTrue);

      // After redistribution, no tasks are scheduled in the past relative to day3
      final anyPast = redistributedPlan.tasks.any(
        (t) => !t.isCompleted && t.scheduledDateKey.compareTo(ExamSprintProvider.toDateKey(day3)) < 0,
      );
      expect(anyPast, isFalse);
    });

    test('Updating exam date recalculates task timeline while keeping completed tasks intact', () async {
      final now = DateTime(2026, 11, 22, 9, 0);
      final initialExamDate = DateTime(2026, 11, 24, 9, 0);

      final examDeadline = DeadlineModel(
        id: 'dl_date_shift',
        title: 'Midterm',
        subjectName: 'Operating Systems',
        dueDate: initialExamDate,
        type: DeadlineType.exam,
      );

      final topics = [
        const ExamRevisionTopic(id: 't_m1', name: 'Module 1', estimatedMinutes: 60, priority: 'high'),
        const ExamRevisionTopic(id: 't_m2', name: 'Module 2', estimatedMinutes: 60, priority: 'high'),
      ];

      final plan = await provider.createPlan(
        deadline: examDeadline,
        topics: topics,
        availableMinutesPerDay: 60,
        currentTime: now,
      );

      // Complete module 1
      await provider.completeTask(plan.id, plan.tasks.first.id);

      // Exam is postponed to Dec 5
      final postponedDate = DateTime(2026, 12, 5, 9, 0);
      await provider.updateExamDate(examDeadline.id, postponedDate, now);

      final updatedPlan = provider.getPlanById(plan.id)!;
      expect(updatedPlan.examDate, postponedDate);

      // Completed task remains completed
      expect(updatedPlan.tasks.first.isCompleted, isTrue);
      expect(updatedPlan.tasks.length, 2);
    });

    test('User isolation & Offline persistence across sessions', () async {
      final now = DateTime.now();
      final examDeadline = DeadlineModel(
        id: 'dl_user1_exam',
        title: 'User 1 Exam',
        subjectName: 'DBMS',
        dueDate: now.add(const Duration(days: 5)),
        type: DeadlineType.exam,
      );

      final topics = [
        const ExamRevisionTopic(id: 'u1_top', name: 'Normalization', estimatedMinutes: 45, priority: 'high'),
      ];

      await provider.setActiveUser('student_alice');
      await provider.createPlan(
        deadline: examDeadline,
        topics: topics,
        availableMinutesPerDay: 60,
      );
      expect(provider.allPlans.length, 1);
      expect(provider.allPlans.first.examTitle, 'User 1 Exam');

      // Switch to student_bob -> bob should see empty plans
      await provider.setActiveUser('student_bob');
      expect(provider.allPlans.isEmpty, isTrue);

      // Switch back to student_alice -> alice's plan is restored
      await provider.setActiveUser('student_alice');
      expect(provider.allPlans.length, 1);
      expect(provider.allPlans.first.examTitle, 'User 1 Exam');
    });
  });
}
