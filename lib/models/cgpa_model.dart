class CgpaSubjectItem {
  String name;
  int credits;
  double gradePoint;

  CgpaSubjectItem({
    required this.name,
    required this.credits,
    required this.gradePoint,
  });
}

class SemesterSgpaRecord {
  final int semester;
  final double sgpa;
  final int totalCredits;
  final List<CgpaSubjectItem> subjects;

  SemesterSgpaRecord({
    required this.semester,
    required this.sgpa,
    required this.totalCredits,
    required this.subjects,
  });
}
