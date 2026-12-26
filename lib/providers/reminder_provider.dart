import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/exam_sprint_model.dart';
import '../models/reminder_model.dart';
import '../models/timetable_model.dart';
import '../services/local_reminder_service.dart';

class ReminderProvider with ChangeNotifier {
  final NotificationBackend _backend;
  final DateTime Function() _now;

  String _activeUserId = 'guest_user_1';
  bool _initialized = false;
  bool _permissionGranted = false;
  bool _hasRequestedPermission = false;
  bool _exactAlarmsAllowed = false;
  ReminderPayload? _pendingNavigationPayload;
  bool _pendingFallbackToToday = false;
  Set<int> _trackedIds = {};

  ReminderProvider({
    NotificationBackend? backend,
    DateTime Function()? nowProvider,
  })  : _backend = backend ?? FlutterLocalNotificationBackend(),
        _now = nowProvider ?? DateTime.now;

  NotificationBackend get backend => _backend;
  String get activeUserId => _activeUserId;
  bool get isInitialized => _initialized;
  bool get permissionGranted => _permissionGranted;
  bool get hasRequestedPermission => _hasRequestedPermission;
  bool get exactAlarmsAllowed => _exactAlarmsAllowed;
  ReminderPayload? get pendingNavigationPayload => _pendingNavigationPayload;
  bool get hasPendingNavigation => _pendingNavigationPayload != null || _pendingFallbackToToday;
  Set<int> get trackedNotificationIds => Set.unmodifiable(_trackedIds);

  /// Initializes the underlying notification plugin, restores permission state,
  /// and captures any cold-launch notification tap payload.
  Future<void> initialize() async {
    if (_initialized) return;
    await _backend.initialize(onNotificationTap: _handleNotificationTap);
    _permissionGranted = await _backend.areNotificationsEnabled();
    _exactAlarmsAllowed = await _backend.canScheduleExactAlarms();

    try {
      final prefs = await SharedPreferences.getInstance();
      _hasRequestedPermission = prefs.getBool('engiguide_notif_permission_requested') ?? false;
    } catch (_) {}

    final launchPayload = await _backend.getLaunchNotificationPayload();
    if (launchPayload != null) {
      _handleNotificationTap(launchPayload);
    }

    _initialized = true;
    notifyListeners();
  }

  void _handleNotificationTap(String? rawPayload) {
    final parsed = ReminderPayload.fromJson(rawPayload);
    if (parsed != null) {
      _pendingNavigationPayload = parsed;
      _pendingFallbackToToday = false;
    } else if (rawPayload != null) {
      _pendingNavigationPayload = null;
      _pendingFallbackToToday = true;
    }
    notifyListeners();
  }

  /// Triggered right after initialization / navigation shell consumption.
  ReminderPayload? consumePendingNavigation() {
    final payload = _pendingNavigationPayload;
    _pendingNavigationPayload = null;
    _pendingFallbackToToday = false;
    return payload;
  }

  /// Requests OS notification permission the first time the student enables a
  /// reminder. Keeps the planner usable even when denied.
  Future<bool> ensurePermissionForUserAction() async {
    if (!_initialized) {
      await initialize();
    }

    final currentlyEnabled = await _backend.areNotificationsEnabled();
    if (currentlyEnabled) {
      _permissionGranted = true;
      _exactAlarmsAllowed = await _backend.canScheduleExactAlarms();
      notifyListeners();
      return true;
    }

    final granted = await _backend.requestPermission();
    _hasRequestedPermission = true;
    _permissionGranted = granted;
    _exactAlarmsAllowed = granted ? await _backend.canScheduleExactAlarms() : false;

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('engiguide_notif_permission_requested', true);
    } catch (_) {}

    notifyListeners();
    return granted;
  }

  Future<bool> requestExactAlarmsIfSupported() async {
    final granted = await _backend.requestExactAlarmsPermission();
    _exactAlarmsAllowed = granted;
    notifyListeners();
    return granted;
  }

  Future<void> refreshPermissionStatus() async {
    _permissionGranted = await _backend.areNotificationsEnabled();
    _exactAlarmsAllowed = await _backend.canScheduleExactAlarms();
    notifyListeners();
  }

  /// Schedules or updates (replacing by stable ID) or cancels a deadline's local reminder.
  Future<bool> syncDeadlineReminder({
    required String userId,
    required DeadlineModel deadline,
  }) async {
    if (userId != _activeUserId) return false;
    if (!_initialized) await initialize();

    final stableId = ReminderIdGenerator.stableId(
      userId: userId,
      targetType: ReminderTargetType.deadline,
      itemId: deadline.id,
    );

    final now = _now();
    final reminderAt = deadline.reminderAt;
    final shouldSchedule = deadline.reminderEnabled &&
        !deadline.isCompleted &&
        reminderAt != null &&
        reminderAt.isAfter(now);

    if (!shouldSchedule) {
      await _cancelNotificationById(stableId);
      return false;
    }

    final payload = ReminderPayload(
      userId: userId,
      targetType: ReminderTargetType.deadline,
      itemId: deadline.id,
    ).toJson();

    final subjectPrefix =
        deadline.subjectName.trim().isNotEmpty ? '${deadline.subjectName} • ' : '';
    final title = '${deadline.type.displayName} Reminder: ${deadline.title}';
    final body = '${subjectPrefix}Due ${deadline.formattedDueDate}';

    // Cancel old alarm first, then schedule replacement with identical stable ID.
    await _backend.cancelNotification(stableId);
    final scheduled = await _backend.scheduleNotification(
      id: stableId,
      title: title,
      body: body,
      scheduledAt: reminderAt,
      payload: payload,
    );

    if (scheduled) {
      _trackedIds.add(stableId);
      await _saveTrackedIds(userId);
      notifyListeners();
    }
    return scheduled;
  }

  Future<void> cancelDeadlineReminder({
    required String userId,
    required String deadlineId,
  }) async {
    final stableId = ReminderIdGenerator.stableId(
      userId: userId,
      targetType: ReminderTargetType.deadline,
      itemId: deadlineId,
    );
    await _cancelNotificationById(stableId);
  }

  /// Schedules or updates (replacing by stable ID) or cancels a revision task reminder.
  Future<bool> syncRevisionTaskReminder({
    required String userId,
    required ExamRevisionPlanModel plan,
    required RevisionTaskItem task,
  }) async {
    if (userId != _activeUserId) return false;
    if (!_initialized) await initialize();

    final stableId = ReminderIdGenerator.stableId(
      userId: userId,
      targetType: ReminderTargetType.revisionTask,
      itemId: task.id,
    );

    final now = _now();
    final reminderAt = task.reminderAt;
    final shouldSchedule = !plan.isCompleted &&
        task.reminderEnabled &&
        !task.isCompleted &&
        reminderAt != null &&
        reminderAt.isAfter(now);

    if (!shouldSchedule) {
      await _cancelNotificationById(stableId);
      return false;
    }

    final payload = ReminderPayload(
      userId: userId,
      targetType: ReminderTargetType.revisionTask,
      itemId: task.id,
      planId: plan.id,
    ).toJson();

    final title = 'Exam Sprint: ${task.topicName}';
    final body = '${task.subjectName} (${plan.examTitle}) • ${task.estimatedMinutes} min study session';

    await _backend.cancelNotification(stableId);
    final scheduled = await _backend.scheduleNotification(
      id: stableId,
      title: title,
      body: body,
      scheduledAt: reminderAt,
      payload: payload,
    );

    if (scheduled) {
      _trackedIds.add(stableId);
      await _saveTrackedIds(userId);
      notifyListeners();
    }
    return scheduled;
  }

  Future<void> cancelRevisionTaskReminder({
    required String userId,
    required String taskId,
  }) async {
    final stableId = ReminderIdGenerator.stableId(
      userId: userId,
      targetType: ReminderTargetType.revisionTask,
      itemId: taskId,
    );
    await _cancelNotificationById(stableId);
  }

  Future<void> syncPlanReminders({
    required String userId,
    required ExamRevisionPlanModel plan,
  }) async {
    for (final task in plan.tasks) {
      await syncRevisionTaskReminder(
        userId: userId,
        plan: plan,
        task: task,
      );
    }
  }

  Future<void> cancelPlanReminders({
    required String userId,
    required ExamRevisionPlanModel plan,
  }) async {
    for (final task in plan.tasks) {
      await cancelRevisionTaskReminder(userId: userId, taskId: task.id);
    }
  }

  /// Cancels all active OS reminders on sign-out without deleting stored
  /// preferences for the signing-out user so they can be restored on re-login.
  Future<void> onUserSignedOut() async {
    if (!_initialized) await initialize();
    await _cancelAllTrackedAndPlatform();
    _pendingNavigationPayload = null;
    _pendingFallbackToToday = false;
    notifyListeners();
  }

  /// Cancels the previous user's pending OS notifications and restores future
  /// uncompleted reminders belonging to [newUserId].
  Future<void> switchUserAndRestore({
    required String newUserId,
    required List<DeadlineModel> deadlines,
    required List<ExamRevisionPlanModel> plans,
  }) async {
    if (!_initialized) await initialize();

    // 1. Cancel previous user's pending reminders cleanly.
    await _cancelAllTrackedAndPlatform();

    // 2. Switch active scope & load tracked ID list for new user.
    _activeUserId = newUserId;
    await _loadTrackedIds(newUserId);

    // Cancel any leftover tracked IDs from previous runs of this user before restoring.
    final previousIds = Set<int>.from(_trackedIds);
    for (final id in previousIds) {
      await _backend.cancelNotification(id);
    }
    _trackedIds.clear();

    // 3. Restore future, uncompleted reminders belonging ONLY to newUserId.
    for (final deadline in deadlines) {
      if (deadline.hasActiveReminder) {
        await syncDeadlineReminder(userId: newUserId, deadline: deadline);
      }
    }
    for (final plan in plans) {
      if (!plan.isCompleted) {
        await syncPlanReminders(userId: newUserId, plan: plan);
      }
    }

    await _saveTrackedIds(newUserId);
    notifyListeners();
  }

  Future<List<PendingReminderInfo>> getPendingNotifications() async {
    return _backend.getPendingNotifications();
  }

  Future<void> _cancelNotificationById(int id) async {
    await _backend.cancelNotification(id);
    if (_trackedIds.remove(id)) {
      await _saveTrackedIds(_activeUserId);
      notifyListeners();
    }
  }

  Future<void> _cancelAllTrackedAndPlatform() async {
    for (final id in _trackedIds) {
      await _backend.cancelNotification(id);
    }
    _trackedIds.clear();
    await _backend.cancelAllNotifications();
  }

  Future<void> _saveTrackedIds(String userId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        'engiguide_reminder_ids_$userId',
        jsonEncode(_trackedIds.toList()),
      );
    } catch (_) {}
  }

  Future<void> _loadTrackedIds(String userId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString('engiguide_reminder_ids_$userId');
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw) as List;
        _trackedIds = decoded.map((e) => int.tryParse(e.toString()) ?? -1).where((e) => e > 0).toSet();
      } else {
        _trackedIds = {};
      }
    } catch (_) {
      _trackedIds = {};
    }
  }
}
