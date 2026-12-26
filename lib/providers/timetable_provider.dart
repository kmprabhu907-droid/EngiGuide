import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/timetable_model.dart';
import 'attendance_provider.dart';
import 'reminder_provider.dart';

class ImportResult {
  final int addedCount;
  final int skippedDuplicatesCount;
  final int conflictCount;

  const ImportResult({
    required this.addedCount,
    required this.skippedDuplicatesCount,
    required this.conflictCount,
  });
}

class TimetableProvider with ChangeNotifier {
  String _activeUserId = 'guest_user_1';
  bool _isPendingSave = false;
  bool _isOffline = false;
  ReminderProvider? _reminderProvider;
  Future<void>? _activeLoadFuture;

  List<TimetableClassModel> _classes;
  Map<String, ClassOverrideModel> _overrides = {};
  Map<String, ClassAttendanceRecordModel> _attendanceRecords = {};
  List<DeadlineModel> _deadlines;

  static List<TimetableClassModel> _createDefaultClasses() => [
    // Monday
    const TimetableClassModel(
      id: 'cls_mon_1',
      subjectId: 'att_1',
      subjectName: 'Data Structures & Algorithms',
      weekday: DateTime.monday,
      startTime: '09:00',
      endTime: '10:00',
      room: 'LH-301',
      instructor: 'Prof. Ananya Roy',
    ),
    const TimetableClassModel(
      id: 'cls_mon_2',
      subjectId: 'att_2',
      subjectName: 'Database Management Systems',
      weekday: DateTime.monday,
      startTime: '10:15',
      endTime: '11:15',
      room: 'LH-304',
      instructor: 'Dr. Vikram Patel',
    ),
    const TimetableClassModel(
      id: 'cls_mon_3',
      subjectId: 'att_5',
      subjectName: 'Software Engineering Lab',
      weekday: DateTime.monday,
      startTime: '14:00',
      endTime: '16:00',
      room: 'Software Lab 2',
      isLab: true,
      instructor: 'Prof. Ramesh Rao',
    ),
    // Tuesday
    const TimetableClassModel(
      id: 'cls_tue_1',
      subjectId: 'att_3',
      subjectName: 'Operating Systems',
      weekday: DateTime.tuesday,
      startTime: '09:30',
      endTime: '10:30',
      room: 'LH-205',
      instructor: 'Dr. Sunita Deshmukh',
    ),
    const TimetableClassModel(
      id: 'cls_tue_2',
      subjectId: 'att_4',
      subjectName: 'Computer Networks',
      weekday: DateTime.tuesday,
      startTime: '11:00',
      endTime: '12:00',
      room: 'LH-301',
      instructor: 'Prof. K. Venkatesh',
    ),
    // Wednesday
    const TimetableClassModel(
      id: 'cls_wed_1',
      subjectId: 'att_2',
      subjectName: 'Database Management Systems',
      weekday: DateTime.wednesday,
      startTime: '09:00',
      endTime: '10:00',
      room: 'LH-304',
      instructor: 'Dr. Vikram Patel',
    ),
    const TimetableClassModel(
      id: 'cls_wed_2',
      subjectId: 'att_2',
      subjectName: 'DBMS Lab',
      weekday: DateTime.wednesday,
      startTime: '11:00',
      endTime: '13:00',
      room: 'Database Lab 3',
      isLab: true,
      instructor: 'Dr. Vikram Patel',
    ),
    const TimetableClassModel(
      id: 'cls_wed_3',
      subjectId: 'att_1',
      subjectName: 'Data Structures & Algorithms',
      weekday: DateTime.wednesday,
      startTime: '14:00',
      endTime: '15:00',
      room: 'LH-301',
      instructor: 'Prof. Ananya Roy',
    ),
    // Thursday
    const TimetableClassModel(
      id: 'cls_thu_1',
      subjectId: 'att_3',
      subjectName: 'Operating Systems',
      weekday: DateTime.thursday,
      startTime: '10:00',
      endTime: '11:00',
      room: 'LH-205',
      instructor: 'Dr. Sunita Deshmukh',
    ),
    const TimetableClassModel(
      id: 'cls_thu_2',
      subjectId: 'att_4',
      subjectName: 'Computer Networks',
      weekday: DateTime.thursday,
      startTime: '11:15',
      endTime: '12:15',
      room: 'LH-301',
      instructor: 'Prof. K. Venkatesh',
    ),
    // Friday
    const TimetableClassModel(
      id: 'cls_fri_1',
      subjectId: 'att_1',
      subjectName: 'Data Structures & Algorithms',
      weekday: DateTime.friday,
      startTime: '09:00',
      endTime: '10:00',
      room: 'LH-301',
      instructor: 'Prof. Ananya Roy',
    ),
    const TimetableClassModel(
      id: 'cls_fri_2',
      subjectId: 'att_3',
      subjectName: 'Operating Systems Lab',
      weekday: DateTime.friday,
      startTime: '14:00',
      endTime: '16:00',
      room: 'Systems Lab 1',
      isLab: true,
      instructor: 'Dr. Sunita Deshmukh',
    ),
  ];

  static List<DeadlineModel> _createDefaultDeadlines() => [
    DeadlineModel(
      id: 'dl_1',
      title: 'DBMS Normalization & ER-Modeling Assignment',
      subjectName: 'Database Management Systems',
      dueDate: DateTime.now().add(const Duration(days: 2, hours: 4)),
      type: DeadlineType.assignment,
      priority: 'high',
    ),
    DeadlineModel(
      id: 'dl_2',
      title: 'OS Producer-Consumer Semaphore Lab Submission',
      subjectName: 'Operating Systems',
      dueDate: DateTime.now().add(const Duration(days: 4, hours: 2)),
      type: DeadlineType.lab,
      priority: 'medium',
    ),
    DeadlineModel(
      id: 'dl_3',
      title: 'Computer Networks Mid-Term Quiz',
      subjectName: 'Computer Networks',
      dueDate: DateTime.now().add(const Duration(days: 6)),
      type: DeadlineType.exam,
      priority: 'high',
    ),
  ];

  TimetableProvider({
    ReminderProvider? reminderProvider,
    List<TimetableClassModel>? initialClasses,
    List<DeadlineModel>? initialDeadlines,
    bool loadOnInit = true,
  })  : _reminderProvider = reminderProvider,
        _classes = initialClasses ?? _createDefaultClasses(),
        _deadlines = initialDeadlines ?? _createDefaultDeadlines() {
    _activeLoadFuture = loadOnInit ? loadFromStorage(_activeUserId) : Future.value();
  }

  Future<void> clearForBlankSetup() async {
    final oldDeadlines = List<DeadlineModel>.from(_deadlines);
    _classes = [];
    _overrides = {};
    _attendanceRecords = {};
    _deadlines = [];
    notifyListeners();
    await saveToStorage(_activeUserId);
    for (final d in oldDeadlines) {
      await _reminderProvider?.cancelDeadlineReminder(
        userId: _activeUserId,
        deadlineId: d.id,
      );
    }
  }

  Future<void> restoreDemoSchedule() async {
    _classes = _createDefaultClasses();
    _deadlines = _createDefaultDeadlines();
    _overrides = {};
    _attendanceRecords = {};
    notifyListeners();
    await saveToStorage(_activeUserId);
  }

  void attachReminderProvider(ReminderProvider? provider) {
    _reminderProvider = provider;
  }

  Future<void> ensureLoaded() => _activeLoadFuture ?? Future.value();

  // Getters
  String get activeUserId => _activeUserId;
  List<TimetableClassModel> get allClasses => List.unmodifiable(_classes);
  Map<String, ClassOverrideModel> get overrides => Map.unmodifiable(_overrides);
  Map<String, ClassAttendanceRecordModel> get attendanceRecords => Map.unmodifiable(_attendanceRecords);
  List<DeadlineModel> get allDeadlines => List.unmodifiable(_deadlines);
  bool get isPendingSave => _isPendingSave;
  bool get isOffline => _isOffline;

  static String toDateKey(DateTime dt) {
    return '${dt.year.toString().padLeft(4, '0')}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';
  }

  Future<void> setActiveUser(String uid) async {
    if (_activeUserId != uid) {
      _activeUserId = uid;
      _classes = _createDefaultClasses();
      _overrides = {};
      _attendanceRecords = {};
      _deadlines = _createDefaultDeadlines();
      _activeLoadFuture = loadFromStorage(uid);
      await _activeLoadFuture;
    } else {
      await ensureLoaded();
    }
  }

  // ===========================================================================
  // SCHEDULE & QUERY ENGINE
  // ===========================================================================

  List<TimetableClassModel> getClassesForWeekday(int weekday) {
    final list = _classes.where((c) => c.weekday == weekday).toList();
    list.sort((a, b) => a.startMinutes.compareTo(b.startMinutes));
    return list;
  }

  List<TimetableClassModel> getClassesForDate(DateTime date) {
    final weekdayClasses = getClassesForWeekday(date.weekday);
    final dateKey = toDateKey(date);

    return weekdayClasses.map((c) {
      final overrideKey = '${c.id}_$dateKey';
      final ov = _overrides[overrideKey];
      if (ov != null && ov.roomOverride != null && ov.roomOverride!.isNotEmpty) {
        return c.copyWith(room: ov.roomOverride);
      }
      return c;
    }).toList();
  }

  ClassOverrideModel? getOverrideForClass(String classId, DateTime date) {
    final dateKey = toDateKey(date);
    return _overrides['${classId}_$dateKey'];
  }

  bool isClassCancelledOnDate(String classId, DateTime date) {
    final ov = getOverrideForClass(classId, date);
    return ov?.isCancelled == true;
  }

  TimetableClassModel? getNextClass([DateTime? currentTime]) {
    final now = currentTime ?? DateTime.now();
    final todayClasses = getClassesForDate(now);
    final nowMinutes = now.hour * 60 + now.minute;

    for (final c in todayClasses) {
      if (c.endMinutes > nowMinutes) {
        return c;
      }
    }
    return null;
  }

  List<TimetableClassModel> getRemainingClassesToday([DateTime? currentTime]) {
    final now = currentTime ?? DateTime.now();
    final todayClasses = getClassesForDate(now);
    final nowMinutes = now.hour * 60 + now.minute;

    return todayClasses.where((c) => c.endMinutes > nowMinutes).toList();
  }

  List<DeadlineModel> getOverdueDeadlines([DateTime? now]) {
    final current = now ?? DateTime.now();
    final list = _deadlines.where((d) => d.isOverdue(current)).toList();
    list.sort((a, b) => a.dueDate.compareTo(b.dueDate));
    return list;
  }

  List<DeadlineModel> getUpcomingDeadlines([DateTime? now]) {
    final current = now ?? DateTime.now();
    final list = _deadlines.where((d) => !d.isCompleted && !d.isOverdue(current)).toList();
    list.sort((a, b) => a.dueDate.compareTo(b.dueDate));
    return list;
  }

  List<DeadlineModel> getCompletedDeadlines() {
    return _deadlines.where((d) => d.isCompleted).toList();
  }

  ClassAttendanceRecordModel? getAttendanceRecord(String classId, DateTime date) {
    final dateKey = toDateKey(date);
    return _attendanceRecords['${classId}_$dateKey'];
  }

  AttendanceStatus getAttendanceStatus(String classId, DateTime date) {
    return getAttendanceRecord(classId, date)?.status ?? AttendanceStatus.unrecorded;
  }

  /// Checks whether a class occurrence on [date] has started as of [currentTime].
  bool hasClassOccurrenceStarted(String classId, DateTime date, [DateTime? currentTime]) {
    final now = currentTime ?? DateTime.now();
    final index = _classes.indexWhere((c) => c.id == classId);
    if (index == -1) return true;
    final cls = _classes[index];
    final parts = cls.startTime.split(':');
    final h = parts.isNotEmpty ? (int.tryParse(parts[0]) ?? 0) : 0;
    final m = parts.length >= 2 ? (int.tryParse(parts[1]) ?? 0) : 0;
    final start = DateTime(date.year, date.month, date.day, h, m);
    return !now.isBefore(start);
  }

  // ===========================================================================
  // ONE-TAP ATTENDANCE & CORRECTION ENGINE
  // ===========================================================================

  /// Records attendance for a specific class occurrence.
  /// Idempotent for repeated taps. Corrects previous status accurately.
  /// Phase 16C: Present and Absent are available ONLY after the occurrence starts.
  /// Advance cancellation is allowed anytime.
  Future<void> recordClassAttendance({
    required String classId,
    required DateTime date,
    required AttendanceStatus newStatus,
    required AttendanceProvider attendanceProvider,
    DateTime? currentTime,
  }) async {
    final classIndex = _classes.indexWhere((c) => c.id == classId);
    final TimetableClassModel cls = classIndex != -1
        ? _classes[classIndex]
        : TimetableClassModel(
            id: classId,
            subjectId: '',
            subjectName: 'Class',
            weekday: date.weekday,
            startTime: '09:00',
            endTime: '10:00',
          );

    final now = currentTime ?? DateTime.now();
    final startParts = cls.startTime.split(':');
    final startHour = startParts.isNotEmpty ? (int.tryParse(startParts[0]) ?? 0) : 0;
    final startMin = startParts.length >= 2 ? (int.tryParse(startParts[1]) ?? 0) : 0;
    final occurrenceStart = DateTime(date.year, date.month, date.day, startHour, startMin);

    // Phase 16C Rule: Present and Absent are available ONLY after the occurrence starts.
    if (now.isBefore(occurrenceStart) &&
        (newStatus == AttendanceStatus.present || newStatus == AttendanceStatus.absent)) {
      throw ArgumentError(
        'Cannot mark Present or Absent before the class occurrence starts (${cls.formattedTime} on ${toDateKey(date)}). Only advance cancellation is permitted.',
      );
    }

    final dateKey = toDateKey(date);
    final recordKey = '${classId}_$dateKey';

    final currentRecord = _attendanceRecords[recordKey];
    final currentStatus = currentRecord?.status ?? AttendanceStatus.unrecorded;

    // Idempotency check: repeated taps on the exact same status produce zero duplicate changes
    if (newStatus == currentStatus) {
      return;
    }

    // Previous contribution to (attended, total)
    final int prevAttended = (currentStatus == AttendanceStatus.present) ? 1 : 0;
    final int prevTotal = (currentStatus == AttendanceStatus.present || currentStatus == AttendanceStatus.absent) ? 1 : 0;

    // New contribution to (attended, total)
    final int newAttended = (newStatus == AttendanceStatus.present) ? 1 : 0;
    final int newTotal = (newStatus == AttendanceStatus.present || newStatus == AttendanceStatus.absent) ? 1 : 0;

    // Net adjustments to apply to the linked subject
    final int deltaAttended = newAttended - prevAttended;
    final int deltaTotal = newTotal - prevTotal;

    // Link and update Subject in AttendanceProvider
    final subject = attendanceProvider.findOrCreateSubject(cls.subjectName);
    attendanceProvider.updateAttendance(subject.id, deltaAttended, deltaTotal);

    // Update Attendance Record
    _attendanceRecords[recordKey] = ClassAttendanceRecordModel(
      id: recordKey,
      classId: classId,
      subjectId: subject.id,
      subjectName: cls.subjectName,
      dateString: dateKey,
      status: newStatus,
      timestamp: DateTime.now(),
    );

    // If marked cancelled, also register date-specific cancellation
    if (newStatus == AttendanceStatus.cancelled) {
      setDateCancellation(classId, date, true, save: false);
    } else if (currentStatus == AttendanceStatus.cancelled && newStatus != AttendanceStatus.cancelled) {
      setDateCancellation(classId, date, false, save: false);
    }

    await saveToStorage(_activeUserId);
    notifyListeners();
  }

  /// Restores a previously cancelled class occurrence back to unrecorded status
  /// without affecting subject totals (since Cancelled contributed 0/0).
  Future<void> restoreCancelledClass({
    required String classId,
    required DateTime date,
  }) async {
    final dateKey = toDateKey(date);
    final recordKey = '${classId}_$dateKey';
    final existing = _attendanceRecords[recordKey];
    if (existing != null && existing.status == AttendanceStatus.cancelled) {
      _attendanceRecords.remove(recordKey);
    }
    setDateCancellation(classId, date, false, save: false);
    await saveToStorage(_activeUserId);
    notifyListeners();
  }

  // ===========================================================================
  // DATE-SPECIFIC OVERRIDES (CANCELLATIONS & ROOM CHANGES)
  // ===========================================================================

  void setDateCancellation(String classId, DateTime date, bool isCancelled, {bool save = true}) {
    final dateKey = toDateKey(date);
    final key = '${classId}_$dateKey';

    final existing = _overrides[key];
    _overrides[key] = ClassOverrideModel(
      classId: classId,
      dateString: dateKey,
      isCancelled: isCancelled,
      roomOverride: existing?.roomOverride,
      note: existing?.note,
    );

    if (save) {
      saveToStorage(_activeUserId);
      notifyListeners();
    }
  }

  void setDateRoomOverride(String classId, DateTime date, String? roomOverride, {String? note, bool save = true}) {
    final dateKey = toDateKey(date);
    final key = '${classId}_$dateKey';

    final existing = _overrides[key];
    _overrides[key] = ClassOverrideModel(
      classId: classId,
      dateString: dateKey,
      isCancelled: existing?.isCancelled ?? false,
      roomOverride: roomOverride,
      note: note ?? existing?.note,
    );

    if (save) {
      saveToStorage(_activeUserId);
      notifyListeners();
    }
  }

  // ===========================================================================
  // TIMETABLE CLASS CRUD
  // ===========================================================================

  void addClass(TimetableClassModel newClass) {
    _classes.add(newClass);
    saveToStorage(_activeUserId);
    notifyListeners();
  }

  void updateClass(TimetableClassModel updatedClass) {
    final index = _classes.indexWhere((c) => c.id == updatedClass.id);
    if (index != -1) {
      _classes[index] = updatedClass;
      saveToStorage(_activeUserId);
      notifyListeners();
    }
  }

  void deleteClass(String id) {
    _classes.removeWhere((c) => c.id == id);
    saveToStorage(_activeUserId);
    notifyListeners();
  }

  // ===========================================================================
  // BATCH IMPORT, DUPLICATE CHECK & SCHEDULE CONFLICTS (PHASE 16B)
  // ===========================================================================

  /// Checks if a candidate class is an exact duplicate of an existing class:
  /// Same weekday, same startTime, same endTime, and same subjectName (case-insensitive).
  bool isExactDuplicate(TimetableClassModel candidate) {
    return _classes.any((existing) =>
        existing.weekday == candidate.weekday &&
        existing.startTime == candidate.startTime &&
        existing.endTime == candidate.endTime &&
        existing.subjectName.trim().toLowerCase() == candidate.subjectName.trim().toLowerCase());
  }

  /// Finds existing classes that overlap with the candidate class's time span on the same weekday.
  List<TimetableClassModel> getScheduleConflicts(TimetableClassModel candidate) {
    return _classes.where((existing) {
      if (existing.id == candidate.id) return false;
      if (existing.weekday != candidate.weekday) return false;
      return candidate.startMinutes < existing.endMinutes && candidate.endMinutes > existing.startMinutes;
    }).toList();
  }

  /// Imports a batch of timetable classes with duplicate suppression and conflict detection.
  /// Preserves all existing classes and historical attendance records intact.
  Future<ImportResult> importClasses(
    List<TimetableClassModel> incomingClasses, {
    bool skipDuplicates = true,
  }) async {
    int added = 0;
    int skipped = 0;
    int conflicts = 0;

    for (final candidate in incomingClasses) {
      final isDup = isExactDuplicate(candidate);
      if (isDup && skipDuplicates) {
        skipped++;
        continue;
      }

      final conflictList = getScheduleConflicts(candidate);
      if (conflictList.isNotEmpty) {
        conflicts++;
      }

      _classes.add(candidate);
      added++;
    }

    if (added > 0) {
      await saveToStorage(_activeUserId);
      notifyListeners();
    }

    return ImportResult(
      addedCount: added,
      skippedDuplicatesCount: skipped,
      conflictCount: conflicts,
    );
  }

  // ===========================================================================
  // DEADLINE CRUD
  // ===========================================================================

  DeadlineModel? getDeadlineById(String id) {
    for (final d in _deadlines) {
      if (d.id == id) return d;
    }
    return null;
  }

  Future<void> addDeadline(DeadlineModel deadline) async {
    _deadlines.add(deadline);
    notifyListeners();
    await saveToStorage(_activeUserId);
    await _reminderProvider?.syncDeadlineReminder(
      userId: _activeUserId,
      deadline: deadline,
    );
  }

  Future<void> updateDeadline(DeadlineModel updated) async {
    final index = _deadlines.indexWhere((d) => d.id == updated.id);
    if (index != -1) {
      _deadlines[index] = updated;
      notifyListeners();
      await saveToStorage(_activeUserId);
      await _reminderProvider?.syncDeadlineReminder(
        userId: _activeUserId,
        deadline: updated,
      );
    }
  }

  Future<void> toggleDeadline(String id) async {
    final index = _deadlines.indexWhere((d) => d.id == id);
    if (index != -1) {
      final item = _deadlines[index];
      final newCompleted = !item.isCompleted;
      final updated = item.copyWith(
        isCompleted: newCompleted,
        completedAt: newCompleted ? DateTime.now() : null,
      );
      _deadlines[index] = updated;
      notifyListeners();
      await saveToStorage(_activeUserId);
      await _reminderProvider?.syncDeadlineReminder(
        userId: _activeUserId,
        deadline: updated,
      );
    }
  }

  Future<void> deleteDeadline(String id) async {
    _deadlines.removeWhere((d) => d.id == id);
    notifyListeners();
    await saveToStorage(_activeUserId);
    await _reminderProvider?.cancelDeadlineReminder(
      userId: _activeUserId,
      deadlineId: id,
    );
  }

  // ===========================================================================
  // STORAGE & OFFLINE PERSISTENCE
  // ===========================================================================

  Future<void> saveToStorage(String userId) async {
    _isPendingSave = true;
    try {
      final prefs = await SharedPreferences.getInstance();

      final classesJson = jsonEncode(_classes.map((c) => c.toMap()).toList());
      await prefs.setString('engiguide_timetable_$userId', classesJson);

      final overridesJson = jsonEncode(_overrides.map((k, v) => MapEntry(k, v.toMap())));
      await prefs.setString('engiguide_overrides_$userId', overridesJson);

      final deadlinesJson = jsonEncode(_deadlines.map((d) => d.toMap()).toList());
      await prefs.setString('engiguide_deadlines_$userId', deadlinesJson);

      final recordsJson = jsonEncode(_attendanceRecords.map((k, v) => MapEntry(k, v.toMap())));
      await prefs.setString('engiguide_attendance_records_$userId', recordsJson);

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
      if (_activeUserId != userId) return;

      final rawClasses = prefs.getString('engiguide_timetable_$userId');
      if (rawClasses != null && rawClasses.isNotEmpty) {
        final List decoded = jsonDecode(rawClasses);
        _classes = decoded.map((item) => TimetableClassModel.fromMap(Map<String, dynamic>.from(item))).toList();
      }

      final rawOverrides = prefs.getString('engiguide_overrides_$userId');
      if (rawOverrides != null && rawOverrides.isNotEmpty) {
        final Map decoded = jsonDecode(rawOverrides);
        _overrides = decoded.map(
          (k, v) => MapEntry(k.toString(), ClassOverrideModel.fromMap(Map<String, dynamic>.from(v))),
        );
      }

      final rawDeadlines = prefs.getString('engiguide_deadlines_$userId');
      if (rawDeadlines != null && rawDeadlines.isNotEmpty) {
        final List decoded = jsonDecode(rawDeadlines);
        _deadlines = decoded.map((item) => DeadlineModel.fromMap(Map<String, dynamic>.from(item))).toList();
      }

      final rawRecords = prefs.getString('engiguide_attendance_records_$userId');
      if (rawRecords != null && rawRecords.isNotEmpty) {
        final Map decoded = jsonDecode(rawRecords);
        _attendanceRecords = decoded.map(
          (k, v) => MapEntry(k.toString(), ClassAttendanceRecordModel.fromMap(Map<String, dynamic>.from(v))),
        );
      }

      notifyListeners();
    } catch (_) {
      // Keep defaults
    }
  }
}
