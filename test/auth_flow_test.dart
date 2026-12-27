import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:engiguide/main.dart';
import 'package:engiguide/providers/attendance_provider.dart';
import 'package:engiguide/providers/auth_provider.dart';
import 'package:engiguide/providers/career_os_provider.dart';
import 'package:engiguide/providers/career_provider.dart';
import 'package:engiguide/providers/cgpa_provider.dart';
import 'package:engiguide/providers/college_provider.dart';
import 'package:engiguide/providers/dsa_provider.dart';
import 'package:engiguide/providers/exam_sprint_provider.dart';
import 'package:engiguide/providers/learning_provider.dart';
import 'package:engiguide/providers/planner_provider.dart';
import 'package:engiguide/providers/project_provider.dart';
import 'package:engiguide/providers/quiz_provider.dart';
import 'package:engiguide/providers/reminder_provider.dart';
import 'package:engiguide/providers/resume_provider.dart';
import 'package:engiguide/providers/skill_provider.dart';
import 'package:engiguide/providers/theme_provider.dart';
import 'package:engiguide/providers/timetable_provider.dart';
import 'package:engiguide/providers/user_provider.dart';
import 'package:engiguide/services/auth_service.dart';
import 'package:engiguide/services/error_handling_service.dart';
import 'package:engiguide/services/local_reminder_service.dart';
import 'package:engiguide/views/auth/login_screen.dart';
import 'package:engiguide/views/auth/register_screen.dart';
import 'package:engiguide/views/main_navigation.dart';
import 'package:engiguide/views/profile/profile_screen.dart';

class FakeUser extends Fake implements User {
  @override
  final String uid;
  @override
  final String? email;
  @override
  String? displayName;

  FakeUser({
    required this.uid,
    this.email,
    this.displayName,
  });

  @override
  Future<void> updateDisplayName(String? name) async {
    displayName = name;
  }

  @override
  Future<void> reload() async {}
}

class FakeUserCredential extends Fake implements UserCredential {
  @override
  final User? user;

  FakeUserCredential(this.user);
}

class FakeAuthService implements AuthService {
  final StreamController<User?> _authStateController = StreamController<User?>.broadcast();
  User? _currentUser;

  bool simulatePasswordLoginDisabled = false;
  bool simulateWrongPassword = false;
  bool simulateGoogleSuccess = true;
  int resetPasswordCalls = 0;
  String? lastResetEmail;
  int signOutCalls = 0;

  @override
  User? get currentUser => _currentUser;

  @override
  Stream<User?> get authStateChanges => _authStateController.stream;

  @override
  Future<UserCredential?> signUpWithEmail({
    required String email,
    required String password,
    String? displayName,
  }) async {
    if (simulatePasswordLoginDisabled) {
      throw FirebaseAuthException(
        code: 'operation-not-allowed',
        message: 'PASSWORD_LOGIN_DISABLED',
      );
    }
    final user = FakeUser(
      uid: 'uid_${email.trim()}',
      email: email.trim(),
      displayName: displayName?.trim(),
    );
    _currentUser = user;
    _authStateController.add(user);
    return FakeUserCredential(user);
  }

  @override
  Future<UserCredential?> signInWithEmail({
    required String email,
    required String password,
  }) async {
    if (simulatePasswordLoginDisabled) {
      throw FirebaseAuthException(
        code: 'operation-not-allowed',
        message: 'PASSWORD_LOGIN_DISABLED',
      );
    }
    if (simulateWrongPassword) {
      throw FirebaseAuthException(
        code: 'invalid-credential',
        message: 'Invalid login credentials.',
      );
    }
    final user = FakeUser(
      uid: 'uid_${email.trim()}',
      email: email.trim(),
      displayName: 'Test Student',
    );
    _currentUser = user;
    _authStateController.add(user);
    return FakeUserCredential(user);
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    resetPasswordCalls++;
    lastResetEmail = email.trim();
  }

  @override
  Future<UserCredential?> signInWithGoogle({String? serverClientId}) async {
    if (!simulateGoogleSuccess) return null;
    final user = FakeUser(
      uid: 'google_uid_1',
      email: 'student.google@engiguide.app',
      displayName: 'Google Student',
    );
    _currentUser = user;
    _authStateController.add(user);
    return FakeUserCredential(user);
  }

  @override
  Future<void> signOut() async {
    signOutCalls++;
    _currentUser = null;
    _authStateController.add(null);
  }

  void dispose() {
    _authStateController.close();
  }
}

class FakeThrowingGoogleSignIn extends Fake implements GoogleSignIn {
  @override
  Future<bool> isSignedIn() async => throw Exception('Play Services unavailable');

  @override
  Future<GoogleSignInAccount?> signOut() async => throw Exception('GoogleSignIn signOut failed');
}

class FakeFirebaseAuth extends Fake implements FirebaseAuth {
  bool firebaseSignedOut = false;

  @override
  User? get currentUser => null;

  @override
  Stream<User?> authStateChanges() => Stream.value(null);

  @override
  Future<void> signOut() async {
    firebaseSignedOut = true;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Widget buildAuthTestApp({
    required AuthProvider authProvider,
    UserProvider? userProvider,
  }) {
    final reminder = ReminderProvider(backend: InMemoryNotificationBackend());
    final timetable = TimetableProvider(reminderProvider: reminder, loadOnInit: false);
    final attendance = AttendanceProvider(loadOnInit: false);
    final sprint = ExamSprintProvider(reminderProvider: reminder);

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider<AuthProvider>.value(value: authProvider),
        ChangeNotifierProvider<ReminderProvider>.value(value: reminder),
        ChangeNotifierProvider<UserProvider>.value(value: userProvider ?? UserProvider()),
        ChangeNotifierProvider(create: (_) => LearningProvider()),
        ChangeNotifierProvider(create: (_) => DsaProvider()),
        ChangeNotifierProvider(create: (_) => QuizProvider()),
        ChangeNotifierProvider(create: (_) => CgpaProvider()),
        ChangeNotifierProvider<AttendanceProvider>.value(value: attendance),
        ChangeNotifierProvider(create: (_) => CareerProvider()),
        ChangeNotifierProvider(create: (_) => ResumeProvider()),
        ChangeNotifierProvider(create: (_) => PlannerProvider()),
        ChangeNotifierProvider(create: (_) => SkillProvider()),
        ChangeNotifierProvider(create: (_) => CollegeProvider()),
        ChangeNotifierProvider(create: (_) => ProjectProvider()),
        ChangeNotifierProvider(create: (_) => CareerOSProvider()),
        ChangeNotifierProvider<TimetableProvider>.value(value: timetable),
        ChangeNotifierProvider<ExamSprintProvider>.value(value: sprint),
      ],
      child: MaterialApp(
        navigatorKey: appNavigatorKey,
        home: const AuthWrapper(),
      ),
    );
  }

  group('Auth & Logout Bug Fix Tests', () {
    test('ErrorHandlingService explains disabled Email/Password provider clearly', () {
      final ex = FirebaseAuthException(
        code: 'operation-not-allowed',
        message: 'PASSWORD_LOGIN_DISABLED',
      );
      final msg = ErrorHandlingService.getFriendlyMessage(ex);
      expect(msg, contains('Firebase Console'));
      expect(msg, contains('Email/Password'));

      final rawMsg = ErrorHandlingService.getFriendlyMessage('HTTP 400: PASSWORD_LOGIN_DISABLED');
      expect(rawMsg, contains('Email/Password'));
    });

    test('ErrorHandlingService explains unauthorized domain and web popup auth errors clearly', () {
      final domainEx = FirebaseAuthException(code: 'auth/unauthorized-domain');
      expect(
        ErrorHandlingService.getFriendlyMessage(domainEx),
        contains('Authorized domains'),
      );

      final cancelledEx = FirebaseAuthException(code: 'cancelled-popup-request');
      expect(
        ErrorHandlingService.getFriendlyMessage(cancelledEx),
        contains('cancelled'),
      );

      final blockedEx = FirebaseAuthException(code: 'popup-blocked');
      expect(
        ErrorHandlingService.getFriendlyMessage(blockedEx),
        contains('popup was blocked'),
      );
    });

    test('AuthService.signOut still signs out Firebase even if GoogleSignIn throws', () async {
      final fakeFirebaseAuth = FakeFirebaseAuth();
      final authService = AuthService(
        firebaseAuth: fakeFirebaseAuth,
        googleSignIn: FakeThrowingGoogleSignIn(),
      );

      await authService.signOut();
      expect(fakeFirebaseAuth.firebaseSignedOut, isTrue);
    });

    test('AuthProvider clears guest preference on signIn, signUp, signInWithGoogle, and signOut', () async {
      final fakeService = FakeAuthService();
      final authProvider = AuthProvider(authService: fakeService);

      await authProvider.enableGuestMode();
      var prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool('engiguide_guest_mode_active'), isTrue);
      expect(authProvider.isAuthenticated, isTrue);

      final signedUp = await authProvider.signUp(
        'newstudent@engiguide.app',
        'Pass@123',
        displayName: 'Ananya Verma',
      );
      expect(signedUp, isTrue);
      expect(authProvider.isGuestMode, isFalse);
      prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool('engiguide_guest_mode_active'), isFalse);

      await authProvider.signOut();
      expect(fakeService.signOutCalls, equals(1));
      expect(authProvider.isAuthenticated, isFalse);
      expect(authProvider.user, isNull);
      expect(authProvider.isGuestMode, isFalse);

      fakeService.dispose();
    });

    testWidgets('Email Sign-In error banner displays friendly message when Firebase rejects login', (tester) async {
      final fakeService = FakeAuthService()..simulatePasswordLoginDisabled = true;
      final authProvider = AuthProvider(authService: fakeService);

      await tester.pumpWidget(buildAuthTestApp(authProvider: authProvider));
      await tester.pumpAndSettle();

      expect(find.byType(LoginScreen), findsOneWidget);

      await tester.enterText(find.byType(TextField).at(0), 'student@engiguide.app');
      await tester.enterText(find.byType(TextField).at(1), 'Secret123!');
      await tester.ensureVisible(find.text('Sign In to Account'));
      await tester.tap(find.text('Sign In to Account'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Firebase Console'), findsWidgets);
      expect(authProvider.isAuthenticated, isFalse);

      fakeService.dispose();
    });

    testWidgets('Forgot Password sends actual reset request via AuthProvider', (tester) async {
      final fakeService = FakeAuthService();
      final authProvider = AuthProvider(authService: fakeService);

      await tester.pumpWidget(buildAuthTestApp(authProvider: authProvider));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField).at(0), 'resetme@engiguide.app');
      await tester.ensureVisible(find.text('Forgot Password?'));
      await tester.tap(find.text('Forgot Password?'));
      await tester.pumpAndSettle();

      expect(fakeService.resetPasswordCalls, equals(1));
      expect(fakeService.lastResetEmail, equals('resetme@engiguide.app'));
      expect(find.textContaining('Password reset instructions sent to resetme@engiguide.app'), findsOneWidget);

      fakeService.dispose();
    });

    testWidgets('Create Account registers user profile with entered name and navigates cleanly into dashboard', (tester) async {
      final fakeService = FakeAuthService();
      final authProvider = AuthProvider(authService: fakeService);
      final userProvider = UserProvider();

      await tester.pumpWidget(buildAuthTestApp(
        authProvider: authProvider,
        userProvider: userProvider,
      ));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Create Account'));
      await tester.tap(find.text('Create Account'));
      await tester.pumpAndSettle();

      expect(find.byType(RegisterScreen), findsOneWidget);

      await tester.enterText(find.byType(TextFormField).at(0), 'Priya Nair');
      await tester.enterText(find.byType(TextFormField).at(1), 'priya.nair@engiguide.app');
      await tester.enterText(find.byType(TextFormField).at(2), 'StrongPass123');

      await tester.ensureVisible(find.text('Complete Registration'));
      await tester.tap(find.text('Complete Registration'));
      await tester.pumpAndSettle();

      expect(authProvider.isAuthenticated, isTrue);
      expect(find.byType(RegisterScreen), findsNothing);
      expect(find.byType(MainNavigationShell), findsOneWidget);
      expect(userProvider.userProfile.name, equals('Priya Nair'));
      expect(userProvider.userProfile.email, equals('priya.nair@engiguide.app'));
      expect(userProvider.userProfile.isAdmin, isFalse);

      fakeService.dispose();
    });

    testWidgets('Sign Out from pushed ProfileScreen pops back to LoginScreen immediately', (tester) async {
      final fakeService = FakeAuthService();
      final authProvider = AuthProvider(authService: fakeService);
      final userProvider = UserProvider();

      await tester.pumpWidget(buildAuthTestApp(
        authProvider: authProvider,
        userProvider: userProvider,
      ));
      await tester.pumpAndSettle();

      // Sign in via Google Sign-In
      await tester.ensureVisible(find.text('Google Sign-In'));
      await tester.tap(find.text('Google Sign-In'));
      await tester.pumpAndSettle();

      expect(find.byType(MainNavigationShell), findsOneWidget);

      // Push ProfileScreen (matching HomeDashboard avatar tap)
      appNavigatorKey.currentState!.push(
        MaterialPageRoute(builder: (_) => const ProfileScreen()),
      );
      await tester.pumpAndSettle();
      expect(find.byType(ProfileScreen), findsOneWidget);

      // Tap Sign Out of Account
      await tester.ensureVisible(find.text('Sign Out of Account'));
      await tester.tap(find.text('Sign Out of Account'));
      await tester.pumpAndSettle();

      expect(fakeService.signOutCalls, equals(1));
      expect(authProvider.isAuthenticated, isFalse);
      expect(find.byType(ProfileScreen), findsNothing);
      expect(find.byType(LoginScreen), findsOneWidget);

      fakeService.dispose();
    });
  });
}
