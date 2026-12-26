import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:engiguide/app/app_theme.dart';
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
import 'package:engiguide/services/local_reminder_service.dart';
import 'package:engiguide/views/college/college_detail_screen.dart';
import 'package:engiguide/views/college/college_explorer_screen.dart';
import 'package:engiguide/views/home/home_dashboard.dart';
import 'package:engiguide/views/main_navigation.dart';
import 'package:engiguide/views/profile/profile_screen.dart';
import 'package:engiguide/views/tools/attendance_tracker_screen.dart';
import 'package:engiguide/views/tools/timetable_manager_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Widget wrapWithProviders({
    required Widget child,
    TimetableProvider? timetable,
    AttendanceProvider? attendance,
    ExamSprintProvider? sprint,
    bool darkMode = false,
  }) {
    final reminder = ReminderProvider(backend: InMemoryNotificationBackend());
    final tt = timetable ?? TimetableProvider(reminderProvider: reminder, loadOnInit: false);
    final att = attendance ?? AttendanceProvider(loadOnInit: false);
    final sp = sprint ?? ExamSprintProvider(reminderProvider: reminder);

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider<ReminderProvider>.value(value: reminder),
        ChangeNotifierProvider(create: (_) => UserProvider()),
        ChangeNotifierProvider(create: (_) => LearningProvider()),
        ChangeNotifierProvider(create: (_) => DsaProvider()),
        ChangeNotifierProvider(create: (_) => QuizProvider()),
        ChangeNotifierProvider(create: (_) => CgpaProvider()),
        ChangeNotifierProvider(create: (_) => CollegeProvider()),
        ChangeNotifierProvider<AttendanceProvider>.value(value: att),
        ChangeNotifierProvider(create: (_) => CareerProvider()),
        ChangeNotifierProvider(create: (_) => ResumeProvider()),
        ChangeNotifierProvider(create: (_) => PlannerProvider()),
        ChangeNotifierProvider(create: (_) => SkillProvider()),
        ChangeNotifierProvider(create: (_) => ProjectProvider()),
        ChangeNotifierProvider(create: (_) => CareerOSProvider()),
        ChangeNotifierProvider<TimetableProvider>.value(value: tt),
        ChangeNotifierProvider<ExamSprintProvider>.value(value: sp),
      ],
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: darkMode ? ThemeMode.dark : ThemeMode.light,
        home: child,
      ),
    );
  }

  group('Dashboard Redesign — 5-Tab Navigation & Colleges Destination', () {
    testWidgets(
        'Uses 5 always-labeled bottom destinations in exact order (Today, Planner, Colleges, Learn, Career) on 390x844 phone',
        (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        wrapWithProviders(child: const MainNavigationShell(isUserSessionReady: true)),
      );
      await tester.pumpAndSettle();

      final navBar = tester.widget<NavigationBar>(find.byType(NavigationBar));
      final labels = navBar.destinations
          .map((w) => (w as NavigationDestination).label)
          .toList();
      expect(labels, ['Today', 'Planner', 'Colleges', 'Learn', 'Career']);
      expect(find.byType(NavigationRail), findsNothing);

      await tester.tap(find.text('Planner'));
      await tester.pumpAndSettle();
      expect(find.text('Attendance History'), findsOneWidget);

      await tester.tap(find.text('Colleges'));
      await tester.pumpAndSettle();
      expect(find.byType(CollegeExplorerScreen), findsOneWidget);

      await tester.tap(find.text('Learn'));
      await tester.pumpAndSettle();
      expect(find.text('Open AI Tutor'), findsOneWidget);

      await tester.tap(find.text('Career'));
      await tester.pumpAndSettle();
      expect(find.text('Resume Studio'), findsOneWidget);
    });

    testWidgets('Uses labeled left NavigationRail on 1440x900 desktop and 768x1024 tablet',
        (tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        wrapWithProviders(child: const MainNavigationShell(isUserSessionReady: true)),
      );
      await tester.pumpAndSettle();

      expect(find.byType(NavigationRail), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);

      tester.view.physicalSize = const Size(768, 1024);
      await tester.pumpAndSettle();
      expect(find.byType(NavigationRail), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);
    });

    testWidgets('Avatar opens Profile with credit Designed by K.M. Prabhu and preserves Back navigation',
        (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        wrapWithProviders(child: const MainNavigationShell(isUserSessionReady: true)),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.bySemanticsLabel('Open profile for Rahul Sharma'));
      await tester.pumpAndSettle();

      expect(find.byType(ProfileScreen), findsOneWidget);
      expect(find.text('Explore College Directory'), findsOneWidget);
      expect(find.text('Designed by K.M. Prabhu'), findsOneWidget);

      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byType(HomeDashboard), findsOneWidget);
    });
  });

  group('Dashboard Redesign — Desktop & Phone Today Compositions', () {
    testWidgets(
        'Phone 390x844 populated class day: class hero + View timetable + Attendance + Explore colleges fit above bottom bar, agenda & deadlines below',
        (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final mondayMorning = DateTime(2026, 11, 30, 9, 30);
      final timetable = TimetableProvider(loadOnInit: false);
      final attendance = AttendanceProvider(loadOnInit: false);
      timetable.setDateRoomOverride('cls_mon_1', mondayMorning, 'Auditorium 2');

      await tester.pumpWidget(
        wrapWithProviders(
          timetable: timetable,
          attendance: attendance,
          child: Scaffold(
            body: HomeDashboard(nowProvider: () => mondayMorning),
            bottomNavigationBar: NavigationBar(
              destinations: const [
                NavigationDestination(icon: Icon(Icons.today), label: 'Today'),
                NavigationDestination(icon: Icon(Icons.calendar_month), label: 'Planner'),
                NavigationDestination(icon: Icon(Icons.account_balance), label: 'Colleges'),
                NavigationDestination(icon: Icon(Icons.menu_book), label: 'Learn'),
                NavigationDestination(icon: Icon(Icons.work), label: 'Career'),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('In progress'), findsWidgets);
      expect(find.text('Auditorium 2 (Changed)'), findsWidgets);
      expect(find.text('View timetable'), findsOneWidget);
      expect(find.text('View attendance'), findsOneWidget);
      expect(find.text('Explore colleges'), findsOneWidget);

      // Above-fold visibility before bottom bar (~764px bottom bound)
      expect(tester.getBottomLeft(find.text('View timetable')).dy, lessThan(764));
      expect(tester.getBottomLeft(find.text('View attendance')).dy, lessThan(764));
      expect(tester.getBottomLeft(find.text('Explore colleges')).dy, lessThan(764));

      // Tap Present -> recorded immediately + subject count incremented; Absent corrects cleanly
      final beforeTotal = attendance.totalClassesSum;
      await tester.tap(find.text('Present').first);
      await tester.pumpAndSettle();
      expect(find.text('Recorded: Present'), findsOneWidget);
      expect(attendance.totalClassesSum, beforeTotal + 1);

      await tester.tap(find.text('Absent').first);
      await tester.pumpAndSettle();
      expect(find.text('Recorded: Absent'), findsOneWidget);
      expect(attendance.totalClassesSum, beforeTotal + 1);
    });

    testWidgets(
        'Desktop 1440x900 pairs forest next-class/priority hero with photo-led College Explorer panel above Timetable + Attendance + Deadlines',
        (tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final saturday = DateTime(2026, 11, 28, 15, 0);
      final timetable = TimetableProvider(loadOnInit: false);
      final attendance = AttendanceProvider(loadOnInit: false);

      await tester.pumpWidget(
        wrapWithProviders(
          timetable: timetable,
          attendance: attendance,
          child: HomeDashboard(nowProvider: () => saturday),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Next deadline'), findsOneWidget);
      expect(find.textContaining('Next class: Monday, Nov 30'), findsOneWidget);
      expect(find.text('College Explorer'), findsOneWidget);
      expect(find.text('Explore colleges'), findsOneWidget);
      expect(find.text('View timetable'), findsOneWidget);
      expect(find.text('View attendance'), findsOneWidget);

      // Top pair alignment: View timetable on left (<750px), Explore colleges on right (>750px)
      final viewTimetablePos = tester.getTopLeft(find.text('View timetable'));
      final exploreCollegesPos = tester.getTopLeft(find.text('Explore colleges'));
      expect(exploreCollegesPos.dx, greaterThan(viewTimetablePos.dx + 400));

      // Lower split alignment: Timetable on left, Attendance on right
      final timetableSectionPos = tester.getTopLeft(find.text('Timetable'));
      final attendancePos = tester.getTopLeft(find.text('View attendance'));
      expect(attendancePos.dx, greaterThan(timetableSectionPos.dx + 400));

      // Visual craft upgrades on desktop header & lower cards
      expect(find.textContaining('d streak'), findsOneWidget);
      expect(find.text('Search'), findsOneWidget);
      expect(find.text('AI Tutor'), findsWidgets);
      expect(find.textContaining('CGPA'), findsOneWidget);
      expect(find.textContaining('DSA Track'), findsOneWidget);

      // Tapping quick IITs filter pill opens filtered CollegeExplorerScreen
      final iitsChip = find.byWidgetPredicate(
        (w) => w is Text && (w.data ?? '').startsWith('IITs ('),
      );
      expect(iitsChip, findsOneWidget);
      await tester.tap(iitsChip);
      await tester.pumpAndSettle();
      expect(find.byType(CollegeExplorerScreen), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byType(HomeDashboard), findsOneWidget);
    });

    testWidgets(
        'Desktop 1440x900 live class hero displays telemetry pacing card and subject attendance breakdown',
        (tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final mondayMorning = DateTime(2026, 11, 30, 9, 30);
      await tester.pumpWidget(
        wrapWithProviders(
          child: HomeDashboard(nowProvider: () => mondayMorning),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('In progress'), findsWidgets);
      expect(find.text('LIVE SESSION'), findsOneWidget);
      expect(find.textContaining('% elapsed'), findsOneWidget);
      expect(find.textContaining('Student-entered recorded totals'), findsOneWidget);
    });

    testWidgets(
        'New student account without selected college offers Add first class, View timetable, and Explore colleges into searchable explorer & detail page',
        (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final blankTimetable = TimetableProvider(
        initialClasses: const [],
        initialDeadlines: const [],
        loadOnInit: false,
      );
      final blankAttendance = AttendanceProvider(
        initialSubjects: const [],
        loadOnInit: false,
      );

      await tester.pumpWidget(
        wrapWithProviders(
          timetable: blankTimetable,
          attendance: blankAttendance,
          child: const HomeDashboard(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Add first class'), findsOneWidget);
      expect(find.text('View timetable'), findsOneWidget);
      expect(find.text('Explore colleges'), findsOneWidget);
      expect(find.textContaining('No attendance recorded yet'), findsOneWidget);

      // Open Explore colleges from blank account
      await tester.tap(find.text('Explore colleges'));
      await tester.pumpAndSettle();
      expect(find.byType(CollegeExplorerScreen), findsOneWidget);

      // Search for a specific institution and open detail page
      await tester.enterText(find.byType(TextField), 'Bombay');
      await tester.pumpAndSettle();
      expect(find.textContaining('Bombay'), findsWidgets);

      await tester.tap(find.text('Explore College').first);
      await tester.pumpAndSettle();
      expect(find.byType(CollegeDetailScreen), findsOneWidget);

      // Return cleanly to Explorer, then back to Today
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byType(CollegeExplorerScreen), findsOneWidget);

      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byType(HomeDashboard), findsOneWidget);

      // Verify View timetable and View attendance also navigate cleanly
      await tester.tap(find.text('View attendance'));
      await tester.pumpAndSettle();
      expect(find.byType(AttendanceTrackerScreen), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();

      await tester.tap(find.text('View timetable'));
      await tester.pumpAndSettle();
      expect(find.byType(TimetableManagerScreen), findsOneWidget);
    });

    testWidgets('Dark theme and 1.35x accessibility text scaling scroll cleanly without overflow errors',
        (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final mondayMorning = DateTime(2026, 11, 30, 9, 30);
      await tester.pumpWidget(
        wrapWithProviders(
          darkMode: true,
          child: MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(1.35)),
            child: HomeDashboard(nowProvider: () => mondayMorning),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Today'), findsOneWidget);
      expect(find.text('In progress'), findsWidgets);
      expect(find.text('Explore colleges'), findsOneWidget);
    });
  });
}
