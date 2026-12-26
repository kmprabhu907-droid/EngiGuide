import 'dart:async';
import 'package:flutter/material.dart';

enum PomodoroPreset {
  classic25('Classic 25/5', 25, 5),
  deepWork50('Deep Work 50/10', 50, 10),
  quickSprint15('Quick Sprint 15/3', 15, 3);

  final String label;
  final int workMinutes;
  final int breakMinutes;

  const PomodoroPreset(this.label, this.workMinutes, this.breakMinutes);
}

class DailyTaskItem {
  final String id;
  final String title;
  bool isCompleted;

  DailyTaskItem({required this.id, required this.title, this.isCompleted = false});
}

class PlannerProvider with ChangeNotifier {
  final List<DailyTaskItem> _tasks = [
    DailyTaskItem(id: 't1', title: 'Solve 2 LeetCode Medium Array Problems', isCompleted: true),
    DailyTaskItem(id: 't2', title: 'Review Operating Systems Process Scheduling Notes', isCompleted: false),
    DailyTaskItem(id: 't3', title: 'Complete DBMS Normalization Quiz on EngiGuide', isCompleted: false),
  ];

  List<DailyTaskItem> get tasks => _tasks;

  void addTask(String title) {
    if (title.trim().isNotEmpty) {
      _tasks.add(DailyTaskItem(id: DateTime.now().toString(), title: title.trim()));
      notifyListeners();
    }
  }

  void toggleTask(String id) {
    final index = _tasks.indexWhere((t) => t.id == id);
    if (index != -1) {
      _tasks[index].isCompleted = !_tasks[index].isCompleted;
      notifyListeners();
    }
  }

  void deleteTask(String id) {
    _tasks.removeWhere((t) => t.id == id);
    notifyListeners();
  }

  // Pomodoro Timer
  PomodoroPreset _preset = PomodoroPreset.classic25;
  int _pomodoroSeconds = 25 * 60; // 25 minutes default
  bool _isPomodoroRunning = false;
  bool _isBreakTime = false;
  int _completedSessionsCount = 0;
  String? _linkedFocusTopic;
  Timer? _pomodoroTimer;

  int get pomodoroSeconds => _pomodoroSeconds;
  bool get isPomodoroRunning => _isPomodoroRunning;
  bool get isBreakTime => _isBreakTime;
  PomodoroPreset get preset => _preset;
  int get completedSessionsCount => _completedSessionsCount;
  String? get linkedFocusTopic => _linkedFocusTopic;

  double get pomodoroProgress {
    final total = (_isBreakTime ? _preset.breakMinutes : _preset.workMinutes) * 60;
    if (total <= 0) return 0.0;
    return (1.0 - (_pomodoroSeconds / total)).clamp(0.0, 1.0);
  }

  void setLinkedFocusTopic(String? topic) {
    _linkedFocusTopic = (topic == null || topic.trim().isEmpty) ? null : topic.trim();
    notifyListeners();
  }

  void selectPreset(PomodoroPreset nextPreset) {
    _pomodoroTimer?.cancel();
    _preset = nextPreset;
    _isPomodoroRunning = false;
    _isBreakTime = false;
    _pomodoroSeconds = nextPreset.workMinutes * 60;
    notifyListeners();
  }

  String get formattedPomodoroTime {
    final minutes = (_pomodoroSeconds / 60).floor().toString().padLeft(2, '0');
    final seconds = (_pomodoroSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  void togglePomodoro() {
    if (_isPomodoroRunning) {
      _pomodoroTimer?.cancel();
      _isPomodoroRunning = false;
    } else {
      _isPomodoroRunning = true;
      _pomodoroTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (_pomodoroSeconds > 0) {
          _pomodoroSeconds -= 1;
          notifyListeners();
        } else {
          timer.cancel();
          _isPomodoroRunning = false;
          if (!_isBreakTime) {
            _completedSessionsCount += 1;
          }
          _isBreakTime = !_isBreakTime;
          _pomodoroSeconds =
              (_isBreakTime ? _preset.breakMinutes : _preset.workMinutes) * 60;
          notifyListeners();
        }
      });
    }
    notifyListeners();
  }

  void resetPomodoro() {
    _pomodoroTimer?.cancel();
    _isPomodoroRunning = false;
    _isBreakTime = false;
    _pomodoroSeconds = _preset.workMinutes * 60;
    notifyListeners();
  }

  @override
  void dispose() {
    _pomodoroTimer?.cancel();
    super.dispose();
  }
}
