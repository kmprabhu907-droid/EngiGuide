class SubjectAttendanceModel {
  final String id;
  final String subjectName;
  int attendedClasses;
  int totalClasses;
  final int baselineAttended;
  final int baselineTotal;

  SubjectAttendanceModel({
    required this.id,
    required this.subjectName,
    required this.attendedClasses,
    required this.totalClasses,
    int? baselineAttended,
    int? baselineTotal,
  })  : baselineAttended = baselineAttended ?? attendedClasses,
        baselineTotal = baselineTotal ?? totalClasses;

  double get percentage {
    if (totalClasses == 0) return 100.0;
    return (attendedClasses / totalClasses) * 100.0;
  }

  // Calculate classes needed to reach target percentage
  int classesNeededToReach(double targetPercentage) {
    if (percentage >= targetPercentage) return 0;
    // Formula: (target * total - 100 * attended) / (100 - target)
    final numNeeded = (targetPercentage * totalClasses - 100 * attendedClasses) / (100 - targetPercentage);
    return numNeeded.ceil();
  }

  // Calculate classes that can be missed safely while staying >= target percentage
  int classesCanMiss(double targetPercentage) {
    if (percentage < targetPercentage) return 0;
    // Formula: (100 * attended - target * total) / target
    final numCanMiss = (100 * attendedClasses - targetPercentage * totalClasses) / targetPercentage;
    return numCanMiss.floor();
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'subjectName': subjectName,
      'attendedClasses': attendedClasses,
      'totalClasses': totalClasses,
      'baselineAttended': baselineAttended,
      'baselineTotal': baselineTotal,
    };
  }

  factory SubjectAttendanceModel.fromMap(Map<String, dynamic> map) {
    final attended = map['attendedClasses'] is int ? map['attendedClasses'] : (int.tryParse(map['attendedClasses']?.toString() ?? '0') ?? 0);
    final total = map['totalClasses'] is int ? map['totalClasses'] : (int.tryParse(map['totalClasses']?.toString() ?? '0') ?? 0);
    final baseAtt = map['baselineAttended'] is int ? map['baselineAttended'] : (int.tryParse(map['baselineAttended']?.toString() ?? '') ?? attended);
    final baseTot = map['baselineTotal'] is int ? map['baselineTotal'] : (int.tryParse(map['baselineTotal']?.toString() ?? '') ?? total);

    return SubjectAttendanceModel(
      id: map['id']?.toString() ?? '',
      subjectName: map['subjectName']?.toString() ?? '',
      attendedClasses: attended,
      totalClasses: total,
      baselineAttended: baseAtt,
      baselineTotal: baseTot,
    );
  }

  SubjectAttendanceModel copyWith({
    String? id,
    String? subjectName,
    int? attendedClasses,
    int? totalClasses,
    int? baselineAttended,
    int? baselineTotal,
  }) {
    return SubjectAttendanceModel(
      id: id ?? this.id,
      subjectName: subjectName ?? this.subjectName,
      attendedClasses: attendedClasses ?? this.attendedClasses,
      totalClasses: totalClasses ?? this.totalClasses,
      baselineAttended: baselineAttended ?? this.baselineAttended,
      baselineTotal: baselineTotal ?? this.baselineTotal,
    );
  }
}
