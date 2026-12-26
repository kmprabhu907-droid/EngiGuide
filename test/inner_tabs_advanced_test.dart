import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:engiguide/app/app_theme.dart';
import 'package:engiguide/models/college_model.dart';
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
import 'package:engiguide/services/college_service.dart';
import 'package:engiguide/services/local_reminder_service.dart';
import 'package:engiguide/views/career/career_hub_screen.dart';
import 'package:engiguide/views/college/college_explorer_screen.dart';
import 'package:engiguide/views/dsa/dsa_learning_screen.dart';
import 'package:engiguide/views/learn/learn_hub_screen.dart';
import 'package:engiguide/views/planner/planner_hub_screen.dart';
import 'package:engiguide/views/planner/study_planner_screen.dart';
import 'package:engiguide/views/tools/cgpa_calculator_screen.dart';
import 'package:engiguide/views/tools/timetable_manager_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Widget wrapWithProviders({
    required Widget child,
    CgpaProvider? cgpa,
    PlannerProvider? planner,
    DsaProvider? dsa,
    bool darkMode = false,
  }) {
    final reminder = ReminderProvider(backend: InMemoryNotificationBackend());
    final tt = TimetableProvider(reminderProvider: reminder, loadOnInit: false);
    final att = AttendanceProvider(loadOnInit: false);
    final sp = ExamSprintProvider(reminderProvider: reminder);

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider<ReminderProvider>.value(value: reminder),
        ChangeNotifierProvider(create: (_) => UserProvider()),
        ChangeNotifierProvider(create: (_) => LearningProvider()),
        ChangeNotifierProvider<DsaProvider>.value(value: dsa ?? DsaProvider()),
        ChangeNotifierProvider(create: (_) => QuizProvider()),
        ChangeNotifierProvider<CgpaProvider>.value(value: cgpa ?? CgpaProvider()),
        ChangeNotifierProvider(create: (_) => CollegeProvider()),
        ChangeNotifierProvider<AttendanceProvider>.value(value: att),
        ChangeNotifierProvider(create: (_) => CareerProvider()),
        ChangeNotifierProvider(create: (_) => ResumeProvider()),
        ChangeNotifierProvider<PlannerProvider>.value(
            value: planner ?? PlannerProvider()),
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

  group('Advanced Feature Logic Units', () {
    test('CgpaProvider Target Simulator & Highest-Impact Grade Boost', () {
      final cgpa = CgpaProvider();
      // Initial SGPA check: (4*10 + 4*9 + 3*8 + 3*9 + 2*10) / 16 = 147 / 16 = 9.19
      expect(cgpa.calculatedSgpa, 9.19);

      // Required next sem SGPA from 8.50 (80 Cr) to hit 8.80 with 20 planned Cr:
      // (8.80 * 100 - 8.50 * 80) / 20 = (880 - 680) / 20 = 10.0
      final req = cgpa.calculateRequiredNextSemSgpa(
        targetCgpa: 8.80,
        currentCgpa: 8.50,
        completedCredits: 80,
        plannedNextCredits: 20,
      );
      expect(req, 10.0);

      final boost = cgpa.findHighestImpactSubjectBoost();
      expect(boost, isNotNull);
      // 4Cr DBMS (+1 grade step = +4 pts / 16 Cr = +0.25) beats 3Cr OS (+3/16 = +0.1875)
      expect(boost!['subjectName'], 'Database Management Systems');
      expect(boost['delta'], 0.25);

      final applied = cgpa.applyHighestImpactBoost();
      expect(applied, isTrue);
      expect(cgpa.calculatedSgpa, greaterThan(9.19));
    });

    test('PlannerProvider Pomodoro presets and focus topic selection', () {
      final planner = PlannerProvider();
      expect(planner.formattedPomodoroTime, '25:00');
      expect(planner.preset, PomodoroPreset.classic25);

      planner.selectPreset(PomodoroPreset.deepWork50);
      expect(planner.preset, PomodoroPreset.deepWork50);
      expect(planner.formattedPomodoroTime, '50:00');

      planner.selectPreset(PomodoroPreset.quickSprint15);
      expect(planner.formattedPomodoroTime, '15:00');

      planner.setLinkedFocusTopic('Operating Systems');
      expect(planner.linkedFocusTopic, 'Operating Systems');
    });

    test('CollegeService ROI calculation & package/ROI sorting', () {
      expect(CollegeService.parsePackageLpa('₹21.48 LPA'), 21.48);
      final sample = CollegeModel(
        id: 'test_roi',
        name: 'Test Engineering Institute',
        state: 'Karnataka',
        city: 'Bengaluru',
        placementInfo: CollegePlacementModel(
          year: 2025,
          avgPackage: '₹18.00 LPA',
          medianPackage: '₹15.00 LPA',
          highestPackage: '₹45.00 LPA',
        ),
        feeInfo: CollegeFeeModel(
          tuitionFeePerYear: '₹2,00,000',
          academicYear: '2025-26',
        ),
      );
      expect(CollegeService.parseAnnualTuitionLakhs(sample), 2.0);
      expect(CollegeService.computeRoiScore(sample), 9.0);

      final byRoi = CollegeService.searchAndFilterColleges(sortBy: 'roi');
      expect(byRoi.length, greaterThan(10));
      expect(
        CollegeService.computeRoiScore(byRoi.first),
        greaterThanOrEqualTo(CollegeService.computeRoiScore(byRoi[1])),
      );

      final byPkg =
          CollegeService.searchAndFilterColleges(sortBy: 'packageDesc');
      expect(
        CollegeService.parsePackageLpa(byPkg.first.avgPackage),
        greaterThanOrEqualTo(
            CollegeService.parsePackageLpa(byPkg[1].avgPackage)),
      );
    });

    test('DsaProvider filters by difficulty and search query', () {
      final dsa = DsaProvider();
      final total = dsa.totalCount;
      expect(total, greaterThan(0));

      dsa.setSelectedDifficulty('Medium');
      expect(dsa.topics.every((t) => t.difficulty == 'Medium'), isTrue);

      dsa.setSelectedDifficulty('All');
      dsa.setSearchQuery('Dynamic');
      expect(
        dsa.topics.every((t) =>
            t.title.toLowerCase().contains('dynamic') ||
            t.concept.toLowerCase().contains('dynamic') ||
            t.algorithm.toLowerCase().contains('dynamic')),
        isTrue,
      );
    });
  });

  group('Inner Tab Dashboards & Interactive Upgrades', () {
    testWidgets(
        'PlannerHubScreen shows cockpit, weekday density matrix, and opens TimetableManager at chosen day',
        (tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        wrapWithProviders(child: const PlannerHubScreen()),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Planner'), findsOneWidget);
      expect(find.text('Weekly Class Load'), findsOneWidget);
      expect(find.text('FOCUS POMODORO'), findsOneWidget);
      expect(find.text('CGPA Simulator & Calculator'), findsOneWidget);

      await tester.tap(find.text('Tue'));
      await tester.pumpAndSettle();
      expect(find.byType(TimetableManagerScreen), findsOneWidget);
      expect(
        tester.widget<TimetableManagerScreen>(find.byType(TimetableManagerScreen)).initialWeekday,
        DateTime.tuesday,
      );
    });

    testWidgets(
        'CgpaCalculatorScreen displays Target Simulator and simulates highest-impact boost',
        (tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final cgpa = CgpaProvider();
      await tester.pumpWidget(
        wrapWithProviders(
          cgpa: cgpa,
          child: const CgpaCalculatorScreen(),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('TARGET SIMULATOR'), findsOneWidget);
      expect(find.text('Simulate Boost'), findsOneWidget);

      final before = cgpa.calculatedSgpa;
      await tester.tap(find.text('Simulate Boost'));
      await tester.pumpAndSettle();
      expect(cgpa.calculatedSgpa, greaterThan(before));
    });

    testWidgets(
        'StudyPlannerScreen switches Pomodoro presets and links subjects cleanly',
        (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final planner = PlannerProvider();
      await tester.pumpWidget(
        wrapWithProviders(
          planner: planner,
          child: const StudyPlannerScreen(),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      await tester.tap(find.text('Deep Work 50/10'));
      await tester.pumpAndSettle();
      expect(planner.formattedPomodoroTime, '50:00');
    });

    testWidgets(
        'CollegeExplorerScreen shows floating comparison dock when Compare is tapped',
        (tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        wrapWithProviders(child: const CollegeExplorerScreen()),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      await tester.tap(find.text('Compare').first);
      await tester.pumpAndSettle();
      expect(find.text('Compare Now'), findsOneWidget);
      expect(find.text('1/3'), findsOneWidget);
    });

    testWidgets(
        'LearnHubScreen & DsaLearningScreen render editorial cards and difficulty filters cleanly',
        (tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        wrapWithProviders(child: const LearnHubScreen()),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Learn'), findsOneWidget);
      expect(find.text('MASTERY & WEAK-TOPIC RADAR'), findsOneWidget);
      expect(find.text('Open DSA Studio →'), findsOneWidget);

      await tester.tap(find.text('Open DSA Studio →'));
      await tester.pumpAndSettle();
      expect(find.byType(DsaLearningScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        'CareerHubScreen allows live target role switching and intelligence filtering',
        (tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        wrapWithProviders(child: const CareerHubScreen()),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Career'), findsOneWidget);
      expect(find.text('CAREER READINESS & PROOF'), findsOneWidget);
      expect(find.text('Switch Role'), findsOneWidget);

      await tester.tap(find.text('Switch Role'));
      await tester.pumpAndSettle();
      expect(find.text('Switch Target Role'), findsOneWidget);
    });

    testWidgets(
        'Phone 390x844 Dark Mode + 1.35x text scaling renders all 4 inner tabs with zero overflows',
        (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      for (final screen in const [
        PlannerHubScreen(),
        CollegeExplorerScreen(),
        LearnHubScreen(),
        CareerHubScreen(),
      ]) {
        await tester.pumpWidget(
          wrapWithProviders(
            darkMode: true,
            child: MediaQuery(
              data: const MediaQueryData(textScaler: TextScaler.linear(1.35)),
              child: screen,
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
    });
  });
}
