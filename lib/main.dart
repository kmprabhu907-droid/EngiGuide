import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'app/app_theme.dart';
import 'app/constants.dart';
import 'providers/auth_provider.dart';
import 'providers/user_provider.dart';
import 'providers/learning_provider.dart';
import 'providers/dsa_provider.dart';
import 'providers/quiz_provider.dart';
import 'providers/cgpa_provider.dart';
import 'providers/attendance_provider.dart';
import 'providers/career_provider.dart';
import 'providers/resume_provider.dart';
import 'providers/planner_provider.dart';
import 'providers/theme_provider.dart';
import 'providers/skill_provider.dart';
import 'providers/college_provider.dart';
import 'providers/project_provider.dart';
import 'providers/career_os_provider.dart';
import 'providers/timetable_provider.dart';
import 'providers/exam_sprint_provider.dart';
import 'providers/reminder_provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'services/monetization_service.dart';
import 'views/auth/login_screen.dart';
import 'views/main_navigation.dart';
import 'views/splash_screen.dart';

final GlobalKey<NavigatorState> appNavigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    if (kIsWeb) {
      await Firebase.initializeApp(
        options: const FirebaseOptions(
          apiKey: "AIzaSyB-e0gS2SFCTpn5Q5Lax1H6FNauQePZzEQ",
          appId: "1:163030657361:web:43626c7c36dd61dbd44b70",
          messagingSenderId: "163030657361",
          projectId: "engiguide-65e61",
          authDomain: "engiguide-65e61.firebaseapp.com",
          storageBucket: "engiguide-65e61.firebasestorage.app",
        ),
      );
    } else {
      await Firebase.initializeApp();
    }
  } catch (e) {
    debugPrint('Firebase Core native init failed ($e). Using explicit FirebaseOptions fallback.');
    try {
      await Firebase.initializeApp(
        options: const FirebaseOptions(
          apiKey: "AIzaSyB-e0gS2SFCTpn5Q5Lax1H6FNauQePZzEQ",
          appId: "1:163030657361:android:43626c7c36dd61dbd44b70",
          messagingSenderId: "163030657361",
          projectId: "engiguide-65e61",
          authDomain: "engiguide-65e61.firebaseapp.com",
          storageBucket: "engiguide-65e61.firebasestorage.app",
        ),
      );
    } catch (e2) {
      debugPrint('Firebase options fallback error: $e2');
    }
  }

  // Initialize Google AdMob Service safely on mobile platforms only
  if (!kIsWeb) {
    try {
      await MonetizationService().initializeAdMob();
    } catch (e) {
      debugPrint('AdMob Init error: $e');
    }
  }

  final authProvider = AuthProvider();
  await authProvider.loadSavedSession();

  final reminderProvider = ReminderProvider();
  await reminderProvider.initialize();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider<AuthProvider>.value(value: authProvider),
        ChangeNotifierProvider<ReminderProvider>.value(value: reminderProvider),
        ChangeNotifierProvider(create: (_) => UserProvider()),
        ChangeNotifierProvider(create: (_) => LearningProvider()),
        ChangeNotifierProvider(create: (_) => DsaProvider()),
        ChangeNotifierProvider(create: (_) => QuizProvider()),
        ChangeNotifierProvider(create: (_) => CgpaProvider()),
        ChangeNotifierProvider(create: (_) => AttendanceProvider()),
        ChangeNotifierProvider(create: (_) => CareerProvider()),
        ChangeNotifierProvider(create: (_) => ResumeProvider()),
        ChangeNotifierProvider(create: (_) => PlannerProvider()),
        ChangeNotifierProvider(create: (_) => SkillProvider()),
        ChangeNotifierProvider(create: (_) => CollegeProvider()),
        ChangeNotifierProvider(create: (_) => ProjectProvider()),
        ChangeNotifierProvider(create: (_) => CareerOSProvider()),
        ChangeNotifierProvider(
          create: (_) => TimetableProvider(reminderProvider: reminderProvider),
        ),
        ChangeNotifierProvider(
          create: (_) => ExamSprintProvider(reminderProvider: reminderProvider),
        ),
      ],
      child: const EngiGuideApp(),
    ),
  );
}

class EngiGuideApp extends StatelessWidget {
  const EngiGuideApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();

    return MaterialApp(
      navigatorKey: appNavigatorKey,
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeProvider.themeMode,
      home: const SplashScreen(nextScreen: AuthWrapper()),
    );
  }
}

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  String? _lastUid;
  bool _userDataReady = false;

  Future<void> _activateUserSession(String currentUid, dynamic user) async {
    if (!mounted) return;
    final userProvider = context.read<UserProvider>();
    final learningProvider = context.read<LearningProvider>();
    final quizProvider = context.read<QuizProvider>();
    final resumeProvider = context.read<ResumeProvider>();
    final attendanceProvider = context.read<AttendanceProvider>();
    final timetableProvider = context.read<TimetableProvider>();
    final examSprintProvider = context.read<ExamSprintProvider>();
    final reminderProvider = context.read<ReminderProvider>();

    if (user != null) {
      userProvider.fetchUserProfile(user.uid, email: user.email, name: user.displayName);
      learningProvider.fetchUserProgress(user.uid);
      quizProvider.fetchQuizHistory(user.uid);
      resumeProvider.fetchResumeData(user.uid);
    }

    await attendanceProvider.setActiveUser(currentUid);
    await timetableProvider.setActiveUser(currentUid);
    await examSprintProvider.setActiveUser(currentUid);
    await reminderProvider.switchUserAndRestore(
      newUserId: currentUid,
      deadlines: timetableProvider.allDeadlines,
      plans: examSprintProvider.allPlans,
    );

    if (mounted && _lastUid == currentUid) {
      setState(() {
        _userDataReady = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();

    if (authProvider.isAuthenticated) {
      final user = authProvider.user;
      final currentUid = user?.uid ?? (authProvider.isGuestMode ? 'guest_user_1' : null);
      if (currentUid != null && currentUid != _lastUid) {
        _lastUid = currentUid;
        _userDataReady = false;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _activateUserSession(currentUid, user);
        });
      }
      return MainNavigationShell(isUserSessionReady: _userDataReady);
    }

    if (_lastUid != null) {
      _lastUid = null;
      _userDataReady = false;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          context.read<ReminderProvider>().onUserSignedOut();
          context.read<UserProvider>().resetForSignOut();
        }
        appNavigatorKey.currentState?.popUntil((route) => route.isFirst);
      });
    }
    return const LoginScreen();
  }
}
