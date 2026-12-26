import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/attendance_model.dart';

class AttendanceProvider with ChangeNotifier {
  double _targetPercentage = 75.0;
  String _activeUserId = 'guest_user_1';

  List<SubjectAttendanceModel> _subjectAttendances;

  static List<SubjectAttendanceModel> _createDefaultSubjects() => [
    SubjectAttendanceModel(id: 'att_1', subjectName: 'Data Structures & Algorithms', attendedClasses: 32, totalClasses: 36),
    SubjectAttendanceModel(id: 'att_2', subjectName: 'Database Management Systems', attendedClasses: 28, totalClasses: 36),
    SubjectAttendanceModel(id: 'att_3', subjectName: 'Operating Systems', attendedClasses: 22, totalClasses: 30),
    SubjectAttendanceModel(id: 'att_4', subjectName: 'Computer Networks', attendedClasses: 26, totalClasses: 32),
    SubjectAttendanceModel(id: 'att_5', subjectName: 'Software Engineering Lab', attendedClasses: 18, totalClasses: 20),
  ];

  AttendanceProvider({
    List<SubjectAttendanceModel>? initialSubjects,
    bool loadOnInit = true,
  }) : _subjectAttendances = initialSubjects ?? _createDefaultSubjects() {
    if (loadOnInit) {
      loadFromStorage(_activeUserId);
    }
  }

  Future<void> clearForBlankSetup() async {
    _subjectAttendances = [];
    notifyListeners();
    await saveToStorage(_activeUserId);
  }

  double get targetPercentage => _targetPercentage;
  List<SubjectAttendanceModel> get subjectAttendances => _subjectAttendances;

  Future<void> setActiveUser(String uid) async {
    if (_activeUserId != uid) {
      _activeUserId = uid;
      _subjectAttendances = _createDefaultSubjects();
      await loadFromStorage(uid);
    }
  }

  void setTargetPercentage(double target) {
    _targetPercentage = target;
    saveToStorage(_activeUserId);
    notifyListeners();
  }

  void updateAttendance(String id, int deltaAttended, int deltaTotal) {
    final index = _subjectAttendances.indexWhere((s) => s.id == id);
    if (index != -1) {
      final sub = _subjectAttendances[index];
      sub.attendedClasses = (sub.attendedClasses + deltaAttended).clamp(0, 999);
      sub.totalClasses = (sub.totalClasses + deltaTotal).clamp(sub.attendedClasses, 999);
      saveToStorage(_activeUserId);
      notifyListeners();
    }
  }

  SubjectAttendanceModel findOrCreateSubject(String name) {
    final trimmed = name.trim();
    final existingIndex = _subjectAttendances.indexWhere(
      (s) => s.subjectName.toLowerCase().trim() == trimmed.toLowerCase(),
    );
    if (existingIndex != -1) {
      return _subjectAttendances[existingIndex];
    }

    final newSub = SubjectAttendanceModel(
      id: 'att_${DateTime.now().millisecondsSinceEpoch}',
      subjectName: trimmed,
      attendedClasses: 0,
      totalClasses: 0,
      baselineAttended: 0,
      baselineTotal: 0,
    );
    _subjectAttendances.add(newSub);
    saveToStorage(_activeUserId);
    notifyListeners();
    return newSub;
  }

  SubjectAttendanceModel? getSubjectById(String id) {
    final index = _subjectAttendances.indexWhere((s) => s.id == id);
    if (index != -1) return _subjectAttendances[index];
    return null;
  }

  void addSubject(String name, int attended, int total) {
    _subjectAttendances.add(SubjectAttendanceModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      subjectName: name,
      attendedClasses: attended,
      totalClasses: total,
      baselineAttended: attended,
      baselineTotal: total,
    ));
    saveToStorage(_activeUserId);
    notifyListeners();
  }

  void removeSubject(String id) {
    _subjectAttendances.removeWhere((s) => s.id == id);
    saveToStorage(_activeUserId);
    notifyListeners();
  }

  // Persistence via SharedPreferences
  Future<void> saveToStorage(String userId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = jsonEncode(_subjectAttendances.map((s) => s.toMap()).toList());
      await prefs.setString('engiguide_subjects_$userId', encoded);
      await prefs.setDouble('engiguide_attendance_target_$userId', _targetPercentage);
    } catch (_) {
      // Offline fallback
    }
  }

  Future<void> loadFromStorage(String userId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final target = prefs.getDouble('engiguide_attendance_target_$userId');
      if (target != null) {
        _targetPercentage = target;
      }

      final raw = prefs.getString('engiguide_subjects_$userId');
      if (raw != null && raw.isNotEmpty) {
        final List decoded = jsonDecode(raw);
        _subjectAttendances = decoded.map((item) => SubjectAttendanceModel.fromMap(Map<String, dynamic>.from(item))).toList();
        notifyListeners();
      }
    } catch (_) {
      // Default initial data preserved
    }
  }

  // Mathematical Calculation of Overall Attendance
  int get totalAttendedSum => _subjectAttendances.fold(0, (sum, item) => sum + item.attendedClasses);
  int get totalClassesSum => _subjectAttendances.fold(0, (sum, item) => sum + item.totalClasses);

  double get overallPercentage {
    if (totalClassesSum == 0) return 100.0;
    return double.parse(((totalAttendedSum / totalClassesSum) * 100.0).toStringAsFixed(1));
  }

  int get overallClassesNeeded {
    if (overallPercentage >= _targetPercentage) return 0;
    final numNeeded = (_targetPercentage * totalClassesSum - 100 * totalAttendedSum) / (100 - _targetPercentage);
    return numNeeded.ceil();
  }

  int get overallClassesCanMiss {
    if (overallPercentage < _targetPercentage) return 0;
    final numCanMiss = (100 * totalAttendedSum - _targetPercentage * totalClassesSum) / _targetPercentage;
    return numCanMiss.floor();
  }
}
