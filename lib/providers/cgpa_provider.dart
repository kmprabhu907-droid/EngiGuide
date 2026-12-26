import 'package:flutter/material.dart';
import '../models/cgpa_model.dart';

class CgpaProvider with ChangeNotifier {
  final List<CgpaSubjectItem> _subjects = [
    CgpaSubjectItem(name: 'Data Structures & Algorithms', credits: 4, gradePoint: 10.0),
    CgpaSubjectItem(name: 'Database Management Systems', credits: 4, gradePoint: 9.0),
    CgpaSubjectItem(name: 'Operating Systems', credits: 3, gradePoint: 8.0),
    CgpaSubjectItem(name: 'Computer Networks', credits: 3, gradePoint: 9.0),
    CgpaSubjectItem(name: 'Software Engineering Lab', credits: 2, gradePoint: 10.0),
  ];

  final List<SemesterSgpaRecord> _history = [];

  List<CgpaSubjectItem> get subjects => _subjects;
  List<SemesterSgpaRecord> get history => _history;

  void addSubject() {
    _subjects.add(CgpaSubjectItem(
      name: 'Subject ${_subjects.length + 1}',
      credits: 3,
      gradePoint: 8.0,
    ));
    notifyListeners();
  }

  void removeSubject(int index) {
    if (_subjects.length > 1) {
      _subjects.removeAt(index);
      notifyListeners();
    }
  }

  void updateSubject(int index, String name, int credits, double gradePoint) {
    if (index >= 0 && index < _subjects.length) {
      _subjects[index].name = name;
      _subjects[index].credits = credits;
      _subjects[index].gradePoint = gradePoint;
      notifyListeners();
    }
  }

  // Pure Mathematical Calculation of SGPA
  double get calculatedSgpa {
    int totalCredits = 0;
    double weightedPoints = 0.0;
    for (var s in _subjects) {
      totalCredits += s.credits;
      weightedPoints += (s.credits * s.gradePoint);
    }
    if (totalCredits == 0) return 0.0;
    return double.parse((weightedPoints / totalCredits).toStringAsFixed(2));
  }

  int get totalCreditsSum {
    return _subjects.fold(0, (sum, item) => sum + item.credits);
  }

  // Pure Mathematical Percentage Conversion: CGPA * 9.5
  double get calculatedPercentage {
    return double.parse((calculatedSgpa * 9.5).toStringAsFixed(2));
  }

  void saveCurrentSemester(int semNumber) {
    _history.add(SemesterSgpaRecord(
      semester: semNumber,
      sgpa: calculatedSgpa,
      totalCredits: totalCreditsSum,
      subjects: List.from(_subjects),
    ));
    notifyListeners();
  }

  double get overallCgpa {
    if (_history.isEmpty) return calculatedSgpa;
    double totalSgpa = 0.0;
    for (var h in _history) {
      totalSgpa += h.sgpa;
    }
    return double.parse((totalSgpa / _history.length).toStringAsFixed(2));
  }

  static const List<double> _orderedGradeSteps = [0.0, 4.0, 5.0, 6.0, 7.0, 8.0, 9.0, 10.0];

  /// Computes the required SGPA in the upcoming semester (default 20 credits)
  /// to move from `currentCgpa` across `completedCredits` to `targetCgpa`.
  double calculateRequiredNextSemSgpa({
    required double targetCgpa,
    required double currentCgpa,
    required int completedCredits,
    int plannedNextCredits = 20,
  }) {
    if (plannedNextCredits <= 0) return targetCgpa;
    final totalTargetPoints = targetCgpa * (completedCredits + plannedNextCredits);
    final earnedPoints = currentCgpa * completedCredits;
    final req = (totalTargetPoints - earnedPoints) / plannedNextCredits;
    return double.parse(req.toStringAsFixed(2));
  }

  /// Identifies the subject where bumping one grade step upward yields
  /// the single largest SGPA improvement for the active semester.
  Map<String, dynamic>? findHighestImpactSubjectBoost() {
    if (_subjects.isEmpty || totalCreditsSum == 0) return null;
    final baselineSgpa = calculatedSgpa;
    int? bestIndex;
    double bestNextGrade = 0.0;
    double bestDelta = 0.0;
    double bestNewSgpa = baselineSgpa;

    for (int i = 0; i < _subjects.length; i++) {
      final sub = _subjects[i];
      if (sub.gradePoint >= 10.0) continue;
      final nextGrade = _orderedGradeSteps.firstWhere(
        (g) => g > sub.gradePoint,
        orElse: () => 10.0,
      );
      final deltaPoints = sub.credits * (nextGrade - sub.gradePoint);
      final deltaSgpa = deltaPoints / totalCreditsSum;
      if (deltaSgpa > bestDelta) {
        bestDelta = deltaSgpa;
        bestIndex = i;
        bestNextGrade = nextGrade;
        bestNewSgpa = double.parse((baselineSgpa + deltaSgpa).toStringAsFixed(2));
      }
    }

    if (bestIndex == null) return null;
    final target = _subjects[bestIndex];
    return {
      'index': bestIndex,
      'subjectName': target.name,
      'credits': target.credits,
      'currentGrade': target.gradePoint,
      'nextGrade': bestNextGrade,
      'newSgpa': bestNewSgpa.clamp(0.0, 10.0),
      'delta': double.parse(bestDelta.toStringAsFixed(2)),
    };
  }

  /// Applies the single highest-impact +1 grade boost and notifies listeners.
  bool applyHighestImpactBoost() {
    final boost = findHighestImpactSubjectBoost();
    if (boost == null) return false;
    final idx = boost['index'] as int;
    final nextGrade = boost['nextGrade'] as double;
    final sub = _subjects[idx];
    updateSubject(idx, sub.name, sub.credits, nextGrade);
    return true;
  }
}
