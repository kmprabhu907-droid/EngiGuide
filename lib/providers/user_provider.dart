import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/firestore_service.dart';

class UserProvider with ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();

  static UserModel _createGuestDefaultProfile() => UserModel(
        uid: 'guest_user_1',
        name: 'Rahul Sharma',
        email: 'rahul.sharma@engiguide.app',
        branch: 'Computer Science & Engineering (CSE)',
        semester: 5,
        cgpa: 8.85,
        attendanceTarget: 75.0,
        studyStreak: 7,
        xp: 450,
        level: 3,
        badges: ['Welcome Engineer', '7-Day Streak', 'DSA Beginner', 'Quiz Master'],
        isPremium: false,
        isAdmin: true, // Enables Admin Dashboard access
      );

  UserModel _userProfile = _createGuestDefaultProfile();
  String? _pendingRegisteredUid;

  UserModel get userProfile => _userProfile;

  void resetForSignOut() {
    _pendingRegisteredUid = null;
    _userProfile = _createGuestDefaultProfile();
    notifyListeners();
  }

  Future<void> initializeRegisteredProfile({
    required String uid,
    required String name,
    required String email,
    required String branch,
    required int semester,
    double cgpa = 8.5,
  }) async {
    _pendingRegisteredUid = uid;
    _userProfile = UserModel(
      uid: uid,
      name: name.trim().isNotEmpty ? name.trim() : 'Engineering Student',
      email: email.trim(),
      branch: branch,
      semester: semester,
      cgpa: cgpa,
      attendanceTarget: 75.0,
      studyStreak: 1,
      xp: 120,
      level: 1,
      badges: ['Welcome Engineer'],
      isPremium: false,
      isAdmin: false,
    );
    notifyListeners();
    await _firestoreService.createUserProfile(_userProfile);
  }

  Future<void> fetchUserProfile(String uid, {String? email, String? name}) async {
    if (_pendingRegisteredUid == uid && _userProfile.uid == uid) {
      return;
    }
    final fetched = await _firestoreService.getUserProfile(uid);
    if (fetched != null) {
      _userProfile = fetched;
    } else if (uid == 'guest_user_1') {
      _userProfile = _createGuestDefaultProfile();
    } else {
      _userProfile = UserModel(
        uid: uid,
        name: (name != null && name.trim().isNotEmpty) ? name.trim() : 'Engineering Student',
        email: email ?? '',
        branch: 'Computer Science & Engineering (CSE)',
        semester: 5,
        cgpa: 8.5,
        attendanceTarget: 75.0,
        studyStreak: 1,
        xp: 120,
        level: 1,
        badges: ['Welcome Engineer'],
        isPremium: false,
        isAdmin: false,
      );
      await _firestoreService.createUserProfile(_userProfile);
    }

    final bookmarks = await _firestoreService.getBookmarks(uid);
    if (bookmarks.isNotEmpty) {
      _userProfile = _userProfile.copyWith(bookmarks: bookmarks);
    }
    notifyListeners();
  }

  void updateProfile({String? name, String? branch, int? semester, double? cgpa}) {
    _userProfile = _userProfile.copyWith(
      name: name ?? _userProfile.name,
      branch: branch ?? _userProfile.branch,
      semester: semester ?? _userProfile.semester,
      cgpa: cgpa ?? _userProfile.cgpa,
    );
    _firestoreService.updateUserProfile(_userProfile);
    notifyListeners();
  }

  void updateAcademicInfo(String newBranch, int newSemester, double newCgpa) {
    _userProfile = _userProfile.copyWith(
      branch: newBranch,
      semester: newSemester,
      cgpa: newCgpa,
    );
    _firestoreService.updateUserProfile(_userProfile);
    notifyListeners();
  }

  void updateAttendanceTarget(double newTarget) {
    _userProfile = _userProfile.copyWith(attendanceTarget: newTarget);
    _firestoreService.updateUserProfile(_userProfile);
    notifyListeners();
  }

  DateTime? _lastXpAdd;

  void addXp(int points) {
    if (points <= 0) return;
    final now = DateTime.now();
    if (_lastXpAdd != null && now.difference(_lastXpAdd!).inMilliseconds < 500) {
      return; // Debounce rapid duplicate calls
    }
    _lastXpAdd = now;

    int newXp = _userProfile.xp + points;
    int newLevel = (newXp / 150).floor() + 1;

    List<String> currentBadges = List.from(_userProfile.badges);
    if (newLevel >= 3 && !currentBadges.contains('Level 3 Scholar')) {
      currentBadges.add('Level 3 Scholar');
    }

    _userProfile = _userProfile.copyWith(
      xp: newXp,
      level: newLevel,
      badges: currentBadges,
    );
    _firestoreService.updateUserProfile(_userProfile);
    notifyListeners();
  }

  void toggleBookmark(String itemId) {
    List<String> currentBookmarks = List.from(_userProfile.bookmarks);
    if (currentBookmarks.contains(itemId)) {
      currentBookmarks.remove(itemId);
    } else {
      currentBookmarks.add(itemId);
    }
    _userProfile = _userProfile.copyWith(bookmarks: currentBookmarks);
    _firestoreService.updateUserProfile(_userProfile);
    _firestoreService.saveBookmarks(_userProfile.uid, currentBookmarks);
    notifyListeners();
  }

  void upgradeToPremium() {
    _userProfile = _userProfile.copyWith(isPremium: true);
    _firestoreService.updateUserProfile(_userProfile);
    notifyListeners();
  }

  void updateFullProfile(UserModel updated) {
    _userProfile = updated;
    _firestoreService.updateUserProfile(_userProfile);
    notifyListeners();
  }

  void updateCollegeInfo({
    required String collegeId,
    required String collegeName,
    String? university,
  }) {
    _userProfile = _userProfile.copyWith(
      collegeId: collegeId,
      collegeName: collegeName,
      university: university ?? _userProfile.university,
    );
    _firestoreService.updateUserProfile(_userProfile);
    notifyListeners();
  }

  void updateCareerGoals({
    required String targetCareer,
    String? targetDomain,
    String? careerGoal,
    String? preferredRole,
    String? careerPursuitType,
  }) {
    _userProfile = _userProfile.copyWith(
      targetCareer: targetCareer,
      targetDomain: targetDomain ?? _userProfile.targetDomain,
      careerGoal: careerGoal ?? _userProfile.careerGoal,
      preferredRole: preferredRole ?? _userProfile.preferredRole,
      careerPursuitType: careerPursuitType ?? _userProfile.careerPursuitType,
    );
    _firestoreService.updateUserProfile(_userProfile);
    notifyListeners();
  }

  void updateSkills(Map<String, List<String>> skillsByCategory) {
    _userProfile = _userProfile.copyWith(skillsByCategory: skillsByCategory);
    _firestoreService.updateUserProfile(_userProfile);
    notifyListeners();
  }

  void addProfileProject(Map<String, dynamic> project) {
    final updated = List<Map<String, dynamic>>.from(_userProfile.profileProjects)..add(project);
    _userProfile = _userProfile.copyWith(profileProjects: updated);
    _firestoreService.updateUserProfile(_userProfile);
    notifyListeners();
  }

  void removeProfileProject(int index) {
    if (index >= 0 && index < _userProfile.profileProjects.length) {
      final updated = List<Map<String, dynamic>>.from(_userProfile.profileProjects)..removeAt(index);
      _userProfile = _userProfile.copyWith(profileProjects: updated);
      _firestoreService.updateUserProfile(_userProfile);
      notifyListeners();
    }
  }

  void setCollegeMembership({
    required String status,
    required String role,
  }) {
    _userProfile = _userProfile.copyWith(
      collegeMembershipStatus: status,
      collegeRole: role,
    );
    _firestoreService.updateUserProfile(_userProfile);
    notifyListeners();
  }
}
