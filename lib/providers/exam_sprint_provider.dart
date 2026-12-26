import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/exam_sprint_model.dart';
import '../models/timetable_model.dart';
import '../services/resource_service.dart';
import 'reminder_provider.dart';

class ExamSprintProvider with ChangeNotifier {
  String _activeUserId = 'guest_user_1';
  bool _isPendingSave = false;
  bool _isOffline = false;
  ReminderProvider? _reminderProvider;
  Future<void>? _activeLoadFuture;

  Map<String, ExamRevisionPlanModel> _plans = {};

  ExamSprintProvider({ReminderProvider? reminderProvider})
      : _reminderProvider = reminderProvider {
    _activeLoadFuture = loadFromStorage(_activeUserId);
  }

  void attachReminderProvider(ReminderProvider? provider) {
    _reminderProvider = provider;
  }

  Future<void> ensureLoaded() => _activeLoadFuture ?? Future.value();

  // Getters
  String get activeUserId => _activeUserId;
  Map<String, ExamRevisionPlanModel> get plans => Map.unmodifiable(_plans);
  List<ExamRevisionPlanModel> get allPlans => _plans.values.toList();
  bool get isPendingSave => _isPendingSave;
  bool get isOffline => _isOffline;

  static String toDateKey(DateTime dt) {
    return DateFormat('yyyy-MM-dd').format(dt);
  }

  Future<void> setActiveUser(String uid) async {
    if (_activeUserId != uid) {
      _activeUserId = uid;
      _plans = {};
      _activeLoadFuture = loadFromStorage(uid);
      await _activeLoadFuture;
      notifyListeners();
    } else {
      await ensureLoaded();
    }
  }

  Future<void> clearForBlankSetup() async {
    final oldPlans = _plans.values.toList();
    _plans = {};
    notifyListeners();
    await saveToStorage(_activeUserId);
    for (final p in oldPlans) {
      await _reminderProvider?.cancelPlanReminders(userId: _activeUserId, plan: p);
    }
  }

  ExamRevisionPlanModel? getPlanForDeadline(String deadlineId) {
    for (final plan in _plans.values) {
      if (plan.deadlineId == deadlineId) {
        return plan;
      }
    }
    return null;
  }

  ExamRevisionPlanModel? getPlanById(String planId) {
    return _plans[planId];
  }

  RevisionTaskItem? getTaskById(String planId, String taskId) {
    final plan = _plans[planId];
    if (plan == null) return null;
    for (final task in plan.tasks) {
      if (task.id == taskId) return task;
    }
    return null;
  }

  /// Returns the single most urgent pending revision task across all active plans.
  RevisionTaskItem? getNextPendingRevisionTask([DateTime? currentTime]) {
    final now = currentTime ?? DateTime.now();
    RevisionTaskItem? bestTask;
    DateTime? earliestExamDate;

    for (final plan in _plans.values) {
      if (plan.isCompleted) continue;
      final task = plan.getNextPendingTask(now);
      if (task != null) {
        if (earliestExamDate == null || plan.examDate.isBefore(earliestExamDate)) {
          earliestExamDate = plan.examDate;
          bestTask = task;
        }
      }
    }
    return bestTask;
  }

  /// Checks if any active plan has missed tasks (uncompleted tasks with scheduledDateKey < today).
  bool hasMissedTasks([DateTime? currentTime]) {
    final now = currentTime ?? DateTime.now();
    final todayKey = toDateKey(now);

    for (final plan in _plans.values) {
      if (plan.isCompleted) continue;
      final hasMissed = plan.tasks.any((t) => !t.isCompleted && t.scheduledDateKey.compareTo(todayKey) < 0);
      if (hasMissed) return true;
    }
    return false;
  }

  /// Creates a new revision sprint plan for an exam deadline.
  /// Automatically matches topics with existing learning resources and distributes
  /// topics across available calendar days before the exam.
  Future<ExamRevisionPlanModel> createPlan({
    required DeadlineModel deadline,
    required List<ExamRevisionTopic> topics,
    required int availableMinutesPerDay,
    DateTime? currentTime,
    bool enableReminders = false,
    int reminderHour = 19,
    int reminderMinute = 0,
  }) async {
    final now = currentTime ?? DateTime.now();
    final planId = 'sprint_${deadline.id}_${DateTime.now().millisecondsSinceEpoch}';

    // 1. Enrich topics with matched learning resources from ResourceService
    final enrichedTopics = topics.map((t) {
      if (t.matchedResourceUrl != null && t.matchedResourceUrl!.isNotEmpty) {
        return t;
      }
      final matched = _findResourceForTopic(t.name, deadline.subjectName);
      if (matched != null) {
        return t.copyWith(
          matchedResourceTitle: matched.title,
          matchedResourceUrl: matched.url,
        );
      }
      return t;
    }).toList();

    // 2. Distribute tasks across available days before exam
    final tasks = _distributeTopicsToTasks(
      planId: planId,
      deadlineId: deadline.id,
      subjectName: deadline.subjectName,
      examDate: deadline.dueDate,
      availableMinutesPerDay: availableMinutesPerDay,
      topics: enrichedTopics.where((t) => t.isSelected).toList(),
      startDate: now,
      enableReminders: enableReminders,
      reminderHour: reminderHour,
      reminderMinute: reminderMinute,
    );

    final plan = ExamRevisionPlanModel(
      id: planId,
      deadlineId: deadline.id,
      subjectName: deadline.subjectName,
      examTitle: deadline.title,
      examDate: deadline.dueDate,
      createdAt: now,
      availableMinutesPerDay: availableMinutesPerDay,
      topics: enrichedTopics,
      tasks: tasks,
      isCompleted: false,
      remindersEnabled: enableReminders,
      reminderHour: reminderHour,
      reminderMinute: reminderMinute,
    );

    _plans[planId] = plan;
    await saveToStorage(_activeUserId);
    await _reminderProvider?.syncPlanReminders(userId: _activeUserId, plan: plan);
    notifyListeners();
    return plan;
  }

  /// Configures or updates a local reminder on an individual Exam Sprint task.
  Future<void> updateTaskReminder({
    required String planId,
    required String taskId,
    required bool reminderEnabled,
    DateTime? reminderAt,
  }) async {
    final plan = _plans[planId];
    if (plan == null) return;

    RevisionTaskItem? updatedTask;
    final updatedTasks = plan.tasks.map((t) {
      if (t.id == taskId) {
        updatedTask = t.copyWith(
          reminderEnabled: reminderEnabled,
          reminderAt: reminderEnabled ? reminderAt : null,
          clearReminderAt: !reminderEnabled,
        );
        return updatedTask!;
      }
      return t;
    }).toList();

    if (updatedTask == null) return;

    final updatedPlan = plan.copyWith(tasks: updatedTasks);
    _plans[planId] = updatedPlan;
    notifyListeners();
    await saveToStorage(_activeUserId);
    await _reminderProvider?.syncRevisionTaskReminder(
      userId: _activeUserId,
      plan: updatedPlan,
      task: updatedTask!,
    );
  }

  /// Toggles completion status of an individual revision task.
  Future<void> toggleTaskCompleted(String planId, String taskId) async {
    final plan = _plans[planId];
    if (plan == null) return;

    RevisionTaskItem? updatedTask;
    final updatedTasks = plan.tasks.map((t) {
      if (t.id == taskId) {
        final newCompleted = !t.isCompleted;
        updatedTask = t.copyWith(
          isCompleted: newCompleted,
          completedAt: newCompleted ? DateTime.now() : null,
        );
        return updatedTask!;
      }
      return t;
    }).toList();

    final allDone = updatedTasks.isNotEmpty && updatedTasks.every((t) => t.isCompleted);

    final updatedPlan = plan.copyWith(
      tasks: updatedTasks,
      isCompleted: allDone,
    );
    _plans[planId] = updatedPlan;

    notifyListeners();
    await saveToStorage(_activeUserId);
    if (updatedTask != null) {
      await _reminderProvider?.syncRevisionTaskReminder(
        userId: _activeUserId,
        plan: updatedPlan,
        task: updatedTask!,
      );
    }
  }

  /// Marks a task completed.
  Future<void> completeTask(String planId, String taskId) async {
    final plan = _plans[planId];
    if (plan == null) return;

    RevisionTaskItem? updatedTask;
    final updatedTasks = plan.tasks.map((t) {
      if (t.id == taskId) {
        updatedTask = t.copyWith(
          isCompleted: true,
          completedAt: DateTime.now(),
        );
        return updatedTask!;
      }
      return t;
    }).toList();

    final allDone = updatedTasks.isNotEmpty && updatedTasks.every((t) => t.isCompleted);

    final updatedPlan = plan.copyWith(
      tasks: updatedTasks,
      isCompleted: allDone,
    );
    _plans[planId] = updatedPlan;

    notifyListeners();
    await saveToStorage(_activeUserId);
    if (updatedTask != null) {
      await _reminderProvider?.syncRevisionTaskReminder(
        userId: _activeUserId,
        plan: updatedPlan,
        task: updatedTask!,
      );
    }
  }

  /// Reschedules an individual task forward (defaults to tomorrow or +1 day).
  Future<void> rescheduleTask(String planId, String taskId, {DateTime? targetDate}) async {
    final plan = _plans[planId];
    if (plan == null) return;

    final index = plan.tasks.indexWhere((t) => t.id == taskId);
    if (index == -1) return;

    final existingTask = plan.tasks[index];
    DateTime newDate;

    if (targetDate != null) {
      newDate = targetDate;
    } else {
      // Default: move by 1 day forward, capped at exam date
      final currentDate = DateTime.tryParse(existingTask.scheduledDateKey) ?? DateTime.now();
      final candidate = currentDate.add(const Duration(days: 1));
      newDate = candidate.isAfter(plan.examDate) ? plan.examDate : candidate;
    }

    DateTime? shiftedReminderAt;
    if (existingTask.reminderEnabled && existingTask.reminderAt != null) {
      shiftedReminderAt = DateTime(
        newDate.year,
        newDate.month,
        newDate.day,
        existingTask.reminderAt!.hour,
        existingTask.reminderAt!.minute,
      );
    }

    final updatedTask = existingTask.copyWith(
      scheduledDateKey: toDateKey(newDate),
      reminderAt: shiftedReminderAt,
    );

    final updatedTasks = List<RevisionTaskItem>.from(plan.tasks);
    updatedTasks[index] = updatedTask;

    final updatedPlan = plan.copyWith(tasks: updatedTasks);
    _plans[planId] = updatedPlan;
    notifyListeners();
    await saveToStorage(_activeUserId);
    await _reminderProvider?.syncRevisionTaskReminder(
      userId: _activeUserId,
      plan: updatedPlan,
      task: updatedTask,
    );
  }

  /// Redistributes uncompleted tasks when a day was missed or behind schedule.
  /// Strictly preserves all completed tasks and their recorded dates.
  Future<void> redistributeMissedTasks(String planId, [DateTime? currentTime]) async {
    final plan = _plans[planId];
    if (plan == null) return;

    final now = currentTime ?? DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    // Keep completed tasks exactly as they are
    final completedTasks = plan.tasks.where((t) => t.isCompleted).toList();

    // Collect all uncompleted tasks (both overdue and upcoming)
    final uncompletedTasks = plan.tasks.where((t) => !t.isCompleted).toList();
    if (uncompletedTasks.isEmpty) return;

    // Calculate remaining days from today to examDate
    final examDay = DateTime(plan.examDate.year, plan.examDate.month, plan.examDate.day);
    var remainingDaysCount = examDay.difference(today).inDays;
    if (remainingDaysCount < 1) remainingDaysCount = 1;

    // Re-allocate uncompleted tasks across remaining days
    final reallocatedUncompletedTasks = <RevisionTaskItem>[];
    int currentDayOffset = 0;
    int currentDayMinutes = 0;

    for (int i = 0; i < uncompletedTasks.length; i++) {
      final task = uncompletedTasks[i];
      if (currentDayMinutes + task.estimatedMinutes > plan.availableMinutesPerDay &&
          currentDayOffset < remainingDaysCount - 1) {
        currentDayOffset++;
        currentDayMinutes = 0;
      }

      final taskDate = today.add(Duration(days: currentDayOffset));
      currentDayMinutes += task.estimatedMinutes;

      DateTime? shiftedReminder;
      if (task.reminderEnabled && task.reminderAt != null) {
        shiftedReminder = DateTime(
          taskDate.year,
          taskDate.month,
          taskDate.day,
          task.reminderAt!.hour,
          task.reminderAt!.minute,
        );
      }

      reallocatedUncompletedTasks.add(task.copyWith(
        scheduledDateKey: toDateKey(taskDate),
        dayNumber: currentDayOffset + 1,
        reminderAt: shiftedReminder,
      ));
    }

    // Combine completed tasks and reallocated uncompleted tasks
    final allTasks = [...completedTasks, ...reallocatedUncompletedTasks];
    allTasks.sort((a, b) => a.scheduledDateKey.compareTo(b.scheduledDateKey));

    final updatedPlan = plan.copyWith(tasks: allTasks);
    _plans[planId] = updatedPlan;
    notifyListeners();
    await saveToStorage(_activeUserId);
    await _reminderProvider?.syncPlanReminders(userId: _activeUserId, plan: updatedPlan);
  }

  /// Updates the exam date for a deadline, recalculating task distribution for
  /// remaining uncompleted tasks while strictly preserving completed tasks.
  Future<void> updateExamDate(String deadlineId, DateTime newExamDate, [DateTime? currentTime]) async {
    final plan = getPlanForDeadline(deadlineId);
    if (plan == null) return;

    final now = currentTime ?? DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final completedTasks = plan.tasks.where((t) => t.isCompleted).toList();
    final uncompletedTasks = plan.tasks.where((t) => !t.isCompleted).toList();

    final examDay = DateTime(newExamDate.year, newExamDate.month, newExamDate.day);
    var remainingDaysCount = examDay.difference(today).inDays;
    if (remainingDaysCount < 1) remainingDaysCount = 1;

    final reallocatedTasks = <RevisionTaskItem>[];
    int currentDayOffset = 0;
    int currentDayMinutes = 0;

    for (final task in uncompletedTasks) {
      if (currentDayMinutes + task.estimatedMinutes > plan.availableMinutesPerDay &&
          currentDayOffset < remainingDaysCount - 1) {
        currentDayOffset++;
        currentDayMinutes = 0;
      }

      final taskDate = today.add(Duration(days: currentDayOffset));
      currentDayMinutes += task.estimatedMinutes;

      DateTime? shiftedReminder;
      if (task.reminderEnabled && task.reminderAt != null) {
        shiftedReminder = DateTime(
          taskDate.year,
          taskDate.month,
          taskDate.day,
          task.reminderAt!.hour,
          task.reminderAt!.minute,
        );
      }

      reallocatedTasks.add(task.copyWith(
        scheduledDateKey: toDateKey(taskDate),
        dayNumber: currentDayOffset + 1,
        reminderAt: shiftedReminder,
      ));
    }

    final allTasks = [...completedTasks, ...reallocatedTasks];
    allTasks.sort((a, b) => a.scheduledDateKey.compareTo(b.scheduledDateKey));

    final updatedPlan = plan.copyWith(
      examDate: newExamDate,
      tasks: allTasks,
    );
    _plans[plan.id] = updatedPlan;

    notifyListeners();
    await saveToStorage(_activeUserId);
    await _reminderProvider?.syncPlanReminders(userId: _activeUserId, plan: updatedPlan);
  }

  /// Deletes a revision sprint plan and cancels all pending reminders for it.
  Future<void> deletePlan(String planId) async {
    final removed = _plans.remove(planId);
    notifyListeners();
    await saveToStorage(_activeUserId);
    if (removed != null) {
      await _reminderProvider?.cancelPlanReminders(userId: _activeUserId, plan: removed);
    }
  }

  // ===========================================================================
  // INTERNAL HELPERS & DISTRIBUTION ENGINE
  // ===========================================================================

  static dynamic _findResourceForTopic(String topicName, String subjectName) {
    // 1. Try topic specific search
    var searchResults = ResourceService.searchResources(topicName);
    if (searchResults.isNotEmpty) {
      return searchResults.first;
    }
    // 2. Fallback to subject search
    searchResults = ResourceService.searchResources(subjectName);
    if (searchResults.isNotEmpty) {
      return searchResults.first;
    }
    return null;
  }

  static List<RevisionTaskItem> _distributeTopicsToTasks({
    required String planId,
    required String deadlineId,
    required String subjectName,
    required DateTime examDate,
    required int availableMinutesPerDay,
    required List<ExamRevisionTopic> topics,
    required DateTime startDate,
    bool enableReminders = false,
    int reminderHour = 19,
    int reminderMinute = 0,
  }) {
    if (topics.isEmpty) return [];

    final start = DateTime(startDate.year, startDate.month, startDate.day);
    final exam = DateTime(examDate.year, examDate.month, examDate.day);
    var totalDays = exam.difference(start).inDays;
    if (totalDays < 1) totalDays = 1;

    // Sort topics by priority: high -> medium -> low
    final sortedTopics = List<ExamRevisionTopic>.from(topics);
    sortedTopics.sort((a, b) {
      const priorityOrder = {'high': 0, 'medium': 1, 'low': 2};
      final pA = priorityOrder[a.priority.toLowerCase()] ?? 1;
      final pB = priorityOrder[b.priority.toLowerCase()] ?? 1;
      return pA.compareTo(pB);
    });

    final taskItems = <RevisionTaskItem>[];
    int currentDayOffset = 0;
    int currentDayMinutes = 0;

    for (int i = 0; i < sortedTopics.length; i++) {
      final topic = sortedTopics[i];

      // If adding this topic exceeds the day's capacity and we haven't reached the final available day,
      // spill over to the next day.
      if (currentDayMinutes + topic.estimatedMinutes > availableMinutesPerDay &&
          currentDayOffset < totalDays - 1) {
        currentDayOffset++;
        currentDayMinutes = 0;
      }

      final scheduledDate = start.add(Duration(days: currentDayOffset));
      currentDayMinutes += topic.estimatedMinutes;

      final reminderAt = enableReminders
          ? DateTime(scheduledDate.year, scheduledDate.month, scheduledDate.day, reminderHour, reminderMinute)
          : null;

      taskItems.add(RevisionTaskItem(
        id: 'task_${planId}_${i + 1}',
        planId: planId,
        examDeadlineId: deadlineId,
        subjectName: subjectName,
        topicName: topic.name,
        estimatedMinutes: topic.estimatedMinutes,
        scheduledDateKey: toDateKey(scheduledDate),
        dayNumber: currentDayOffset + 1,
        isCompleted: false,
        resourceTitle: topic.matchedResourceTitle,
        resourceUrl: topic.matchedResourceUrl,
        priority: topic.priority,
        reminderEnabled: enableReminders,
        reminderAt: reminderAt,
      ));
    }

    return taskItems;
  }

  // ===========================================================================
  // PERSISTENCE (USER-SCOPED LOCAL STORAGE)
  // ===========================================================================

  Future<void> saveToStorage(String userId) async {
    _isPendingSave = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      final plansJson = jsonEncode(_plans.map((k, v) => MapEntry(k, v.toMap())));
      await prefs.setString('engiguide_revision_plans_$userId', plansJson);
      _isPendingSave = false;
      _isOffline = false;
    } catch (e) {
      _isPendingSave = true;
      _isOffline = true;
    }
  }

  Future<void> loadFromStorage(String userId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final rawPlans = prefs.getString('engiguide_revision_plans_$userId');

      if (rawPlans != null && rawPlans.isNotEmpty) {
        if (_activeUserId == userId) {
          final decoded = jsonDecode(rawPlans) as Map<String, dynamic>;
          _plans = decoded.map((k, v) => MapEntry(k, ExamRevisionPlanModel.fromMap(Map<String, dynamic>.from(v))));
        }
      }
      _isOffline = false;
      _isPendingSave = false;
    } catch (e) {
      _isOffline = true;
      _isPendingSave = false;
    }
    notifyListeners();
  }
}
