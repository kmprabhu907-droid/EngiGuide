class CollegeMembership {
  final String userId;
  final String collegeId;
  final String collegeName;
  final String role; // 'STUDENT', 'COLLEGE_ADMIN', 'FACULTY', 'SUPER_ADMIN'
  final String status; // 'none', 'pending', 'approved', 'rejected'
  final String usn;
  final String department;
  final DateTime joinedDate;

  CollegeMembership({
    required this.userId,
    required this.collegeId,
    required this.collegeName,
    this.role = 'STUDENT',
    this.status = 'none',
    this.usn = '',
    this.department = '',
    DateTime? joinedDate,
  }) : joinedDate = joinedDate ?? DateTime.now();

  bool get isApproved => status == 'approved';
  bool get isPending => status == 'pending';
  bool get canEditCollegeData => isApproved && (role == 'COLLEGE_ADMIN' || role == 'SUPER_ADMIN');

  factory CollegeMembership.fromMap(Map<String, dynamic> map) {
    return CollegeMembership(
      userId: map['userId'] ?? '',
      collegeId: map['collegeId'] ?? '',
      collegeName: map['collegeName'] ?? '',
      role: map['role'] ?? 'STUDENT',
      status: map['status'] ?? 'none',
      usn: map['usn'] ?? '',
      department: map['department'] ?? '',
      joinedDate: map['joinedDate'] != null ? DateTime.parse(map['joinedDate']) : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'collegeId': collegeId,
      'collegeName': collegeName,
      'role': role,
      'status': status,
      'usn': usn,
      'department': department,
      'joinedDate': joinedDate.toIso8601String(),
    };
  }
}

class CollegeDepartmentInfo {
  final String id;
  final String name;
  final String headOfDept;
  final int intake;
  final List<String> courses;

  const CollegeDepartmentInfo({
    required this.id,
    required this.name,
    this.headOfDept = '',
    this.intake = 60,
    this.courses = const [],
  });

  factory CollegeDepartmentInfo.fromMap(Map<String, dynamic> map) {
    return CollegeDepartmentInfo(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      headOfDept: map['headOfDept'] ?? '',
      intake: map['intake'] ?? 60,
      courses: List<String>.from(map['courses'] ?? []),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'headOfDept': headOfDept,
      'intake': intake,
      'courses': courses,
    };
  }
}

class CollegeAnnouncement {
  final String id;
  final String collegeId;
  final String title;
  final String content;
  final DateTime publishedAt;
  final bool isOfficial;

  CollegeAnnouncement({
    required this.id,
    required this.collegeId,
    required this.title,
    required this.content,
    DateTime? publishedAt,
    this.isOfficial = true,
  }) : publishedAt = publishedAt ?? DateTime.now();

  factory CollegeAnnouncement.fromMap(Map<String, dynamic> map) {
    return CollegeAnnouncement(
      id: map['id'] ?? '',
      collegeId: map['collegeId'] ?? '',
      title: map['title'] ?? '',
      content: map['content'] ?? '',
      publishedAt: map['publishedAt'] != null ? DateTime.parse(map['publishedAt']) : DateTime.now(),
      isOfficial: map['isOfficial'] ?? true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'collegeId': collegeId,
      'title': title,
      'content': content,
      'publishedAt': publishedAt.toIso8601String(),
      'isOfficial': isOfficial,
    };
  }
}
