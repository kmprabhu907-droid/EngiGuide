import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../app/app_theme.dart';
import '../../models/timetable_model.dart';
import '../../providers/attendance_provider.dart';
import '../../providers/cgpa_provider.dart';
import '../../providers/exam_sprint_provider.dart';
import '../../providers/planner_provider.dart';
import '../../providers/reminder_provider.dart';
import '../../providers/timetable_provider.dart';
import '../../providers/user_provider.dart';
import '../../services/timetable_sharing_service.dart';
import '../../widgets/editorial_panel.dart';
import '../../widgets/hub_destination_tile.dart';
import '../planner/study_planner_screen.dart';
import '../profile/settings_screen.dart';
import '../tools/attendance_history_screen.dart';
import '../tools/attendance_tracker_screen.dart';
import '../tools/cgpa_calculator_screen.dart';
import '../tools/deadlines_manager_screen.dart';
import '../tools/exam_sprint_detail_screen.dart';
import '../tools/exam_sprint_wizard_screen.dart';
import '../tools/timetable_manager_screen.dart';

/// Editorial Planner Command Dashboard consolidating Timetable, Weekly Density,
/// Embedded Pomodoro Focus, Import/Share, Attendance, Deadlines, CGPA Simulator,
/// Exam Sprints, and Local Reminders.
class PlannerHubScreen extends StatelessWidget {
  const PlannerHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = EngiPalette.of(context);
    final timetable = context.watch<TimetableProvider>();
    final attendance = context.watch<AttendanceProvider>();
    final sprintProvider = context.watch<ExamSprintProvider>();
    final reminderProvider = context.watch<ReminderProvider>();
    final cgpa = context.watch<CgpaProvider>();
    final planner = context.watch<PlannerProvider>();
    final user = context.watch<UserProvider>().userProfile;

    final now = DateTime.now();
    final overdueDeadlines = timetable.getOverdueDeadlines(now);
    final upcomingDeadlines = timetable.getUpcomingDeadlines(now);
    final unfinishedDeadlines = [...overdueDeadlines, ...upcomingDeadlines];

    final activeReminders =
        timetable.allDeadlines.where((d) => d.hasActiveReminder).length +
            sprintProvider.allPlans.fold<int>(
              0,
              (sum, p) =>
                  sum + p.tasks.where((t) => !t.isCompleted && t.reminderEnabled).length,
            );
    final upcomingExams = timetable
        .getUpcomingDeadlines(now)
        .where((d) =>
            d.type == DeadlineType.exam &&
            sprintProvider.getPlanForDeadline(d.id) == null)
        .toList();

    final currentCgpa = cgpa.overallCgpa > 0 ? cgpa.overallCgpa : user.cgpa;
    final hasAttendance = attendance.totalClassesSum > 0;
    final attPct = hasAttendance ? attendance.overallPercentage : 0.0;
    final attMet = hasAttendance && attPct >= attendance.targetPercentage;
    final labsCount = timetable.allClasses.where((c) => c.isLab).length;

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWideDesktop = constraints.maxWidth >= 820;
            final isTwoColumnGrid = constraints.maxWidth >= 700;

            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1200),
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(
                    isWideDesktop ? 28 : 16,
                    isWideDesktop ? 20 : 12,
                    isWideDesktop ? 28 : 16,
                    28,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      EditorialTabHeader(
                        title: 'Planner',
                        pillText: reminderProvider.permissionGranted
                            ? '$activeReminders alerts active'
                            : 'Local-first',
                        subtitle:
                            'Weekly timetable, deadlines, attendance logs, CGPA simulator, and Exam Sprints',
                        isWideDesktop: isWideDesktop,
                        trailing: Semantics(
                          button: true,
                          label: 'Open Focus Timer',
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(48, 42),
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                            ),
                            onPressed: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const StudyPlannerScreen(),
                              ),
                            ),
                            icon: Icon(
                              planner.isPomodoroRunning
                                  ? Icons.pause_circle_outline_rounded
                                  : Icons.timer_outlined,
                              size: 18,
                            ),
                            label: Text(
                              planner.isPomodoroRunning
                                  ? planner.formattedPomodoroTime
                                  : 'Focus Timer',
                              style: const TextStyle(
                                fontFeatures: [FontFeature.tabularFigures()],
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Top Forest Command Cockpit + Embedded Pomodoro Focus Cardlet
                      EditorialHeroShell(
                        padding: EdgeInsets.all(isWideDesktop ? 22 : 16),
                        child: isWideDesktop
                            ? Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    flex: 7,
                                    child: _buildPlannerHeroOverview(
                                      context: context,
                                      palette: palette,
                                      weeklyCount: timetable.allClasses.length,
                                      labsCount: labsCount,
                                      pendingCount: unfinishedDeadlines.length,
                                      sprintsCount: sprintProvider.allPlans.length,
                                      hasAttendance: hasAttendance,
                                      attPct: attPct,
                                      attMet: attMet,
                                    ),
                                  ),
                                  const SizedBox(width: 20),
                                  Expanded(
                                    flex: 5,
                                    child: _buildEmbeddedFocusCockpit(
                                      context: context,
                                      palette: palette,
                                      planner: planner,
                                    ),
                                  ),
                                ],
                              )
                            : Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  _buildPlannerHeroOverview(
                                    context: context,
                                    palette: palette,
                                    weeklyCount: timetable.allClasses.length,
                                    labsCount: labsCount,
                                    pendingCount: unfinishedDeadlines.length,
                                    sprintsCount: sprintProvider.allPlans.length,
                                    hasAttendance: hasAttendance,
                                    attPct: attPct,
                                    attMet: attMet,
                                  ),
                                  const SizedBox(height: 14),
                                  _buildEmbeddedFocusCockpit(
                                    context: context,
                                    palette: palette,
                                    planner: planner,
                                  ),
                                ],
                              ),
                      ),
                      const SizedBox(height: 18),

                      // 7-Day Interactive Weekly Schedule Load Strip
                      _buildWeeklyDensityMatrix(
                        context: context,
                        palette: palette,
                        timetable: timetable,
                        todayWeekday: now.weekday,
                      ),
                      const SizedBox(height: 18),

                      // Core Planner Tools Grid
                      _buildDestinationGrid(
                        context: context,
                        palette: palette,
                        isTwoColumnGrid: isTwoColumnGrid,
                        timetable: timetable,
                        attendance: attendance,
                        sprintProvider: sprintProvider,
                        reminderProvider: reminderProvider,
                        planner: planner,
                        pendingDeadlines: unfinishedDeadlines.length,
                        activeReminders: activeReminders,
                        currentCgpa: currentCgpa,
                      ),
                      const SizedBox(height: 20),

                      // Split Lower Row on Desktop: Upcoming Deadlines Quick-Check + Import/Share
                      if (isWideDesktop)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 6,
                              child: _buildUpcomingDeadlinesQuickCard(
                                context: context,
                                palette: palette,
                                timetable: timetable,
                                deadlines: unfinishedDeadlines.take(3).toList(),
                              ),
                            ),
                            const SizedBox(width: 18),
                            Expanded(
                              flex: 5,
                              child: _buildImportShareCard(
                                context: context,
                                palette: palette,
                                timetable: timetable,
                              ),
                            ),
                          ],
                        )
                      else ...[
                        _buildUpcomingDeadlinesQuickCard(
                          context: context,
                          palette: palette,
                          timetable: timetable,
                          deadlines: unfinishedDeadlines.take(3).toList(),
                        ),
                        const SizedBox(height: 16),
                        _buildImportShareCard(
                          context: context,
                          palette: palette,
                          timetable: timetable,
                        ),
                      ],
                      const SizedBox(height: 22),

                      // Exam Sprint Revision Plans
                      _buildExamSprintsSection(
                        context: context,
                        palette: palette,
                        sprintProvider: sprintProvider,
                        upcomingExams: upcomingExams,
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildPlannerHeroOverview({
    required BuildContext context,
    required EngiPalette palette,
    required int weeklyCount,
    required int labsCount,
    required int pendingCount,
    required int sprintsCount,
    required bool hasAttendance,
    required double attPct,
    required bool attMet,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            EditorialHeroBadge(
              dotColor: palette.lime,
              textColor: palette.lime,
              bgColor: const Color(0xFF08241E).withValues(alpha: 0.72),
              borderColor: palette.lime.withValues(alpha: 0.35),
              label: 'Academic Cockpit',
            ),
            if (sprintsCount > 0)
              EditorialHeroBadge(
                dotColor: palette.onForest,
                textColor: palette.onForest,
                bgColor: const Color(0xFF08241E).withValues(alpha: 0.45),
                borderColor: palette.forestBorder,
                showDot: false,
                icon: Icons.bolt_rounded,
                label: '$sprintsCount Active Sprint${sprintsCount == 1 ? '' : 's'}',
              ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          weeklyCount == 0
              ? 'Design your semester week'
              : '$weeklyCount classes • ${pendingCount == 0 ? 'all deadlines clear' : '$pendingCount due'}',
          style: EGTypography.serif(
            fontSize: 25,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.3,
            height: 1.15,
            color: palette.onForest,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          weeklyCount == 0
              ? 'Import your timetable photo, upload a shared schedule, or add classes manually.'
              : '$labsCount practical labs scheduled weekly${hasAttendance ? ' • Overall attendance ${attPct.toStringAsFixed(1)}% (${attMet ? 'On target' : 'Below target'})' : ''}.',
          style: TextStyle(
            fontSize: 13,
            height: 1.38,
            color: palette.onForestMuted,
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: palette.lime,
                foregroundColor: palette.onLime,
                minimumSize: const Size(48, 46),
              ),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const TimetableManagerScreen()),
              ),
              icon: const Icon(Icons.calendar_month_rounded, size: 18),
              label: const Text('Open Timetable'),
            ),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: palette.onForest,
                side: BorderSide(color: palette.forestBorder),
                backgroundColor: const Color(0xFF08241E).withValues(alpha: 0.4),
                minimumSize: const Size(48, 46),
              ),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const DeadlinesManagerScreen()),
              ),
              icon: const Icon(Icons.assignment_turned_in_rounded, size: 18),
              label: const Text('Manage Deadlines'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildEmbeddedFocusCockpit({
    required BuildContext context,
    required EngiPalette palette,
    required PlannerProvider planner,
  }) {
    final completedTasks = planner.tasks.where((t) => t.isCompleted).length;
    return EditorialGlassCardlet(
      eyebrow: planner.isBreakTime ? 'BREAK SESSION' : 'FOCUS POMODORO',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              EditorialRingGauge(
                size: 56,
                fraction: planner.pomodoroProgress,
                activeColor:
                    planner.isBreakTime ? palette.amberOnForest : palette.lime,
                trackColor: palette.onForest.withValues(alpha: 0.16),
                strokeWidth: 5,
                center: Icon(
                  planner.isPomodoroRunning
                      ? Icons.local_fire_department_rounded
                      : Icons.timer_outlined,
                  color: palette.lime,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      planner.formattedPomodoroTime,
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.8,
                        height: 1.0,
                        color: palette.onForest,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${planner.preset.label} • $completedTasks/${planner.tasks.length} tasks done',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: palette.onForestMuted,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton.tonalIcon(
                style: FilledButton.styleFrom(
                  backgroundColor: palette.lime,
                  foregroundColor: palette.onLime,
                  minimumSize: const Size(44, 38),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                ),
                onPressed: () =>
                    context.read<PlannerProvider>().togglePomodoro(),
                icon: Icon(
                  planner.isPomodoroRunning
                      ? Icons.pause_rounded
                      : Icons.play_arrow_rounded,
                  size: 18,
                ),
                label: Text(planner.isPomodoroRunning ? 'Pause' : 'Start'),
              ),
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: palette.onForest,
                  side: BorderSide(color: palette.forestBorder),
                  minimumSize: const Size(44, 38),
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                ),
                onPressed: () =>
                    context.read<PlannerProvider>().resetPomodoro(),
                child: const Text('Reset'),
              ),
              TextButton(
                style: TextButton.styleFrom(
                  foregroundColor: palette.lime,
                  minimumSize: const Size(44, 38),
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                ),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const StudyPlannerScreen()),
                ),
                child: const Text('Presets →'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildWeeklyDensityMatrix({
    required BuildContext context,
    required EngiPalette palette,
    required TimetableProvider timetable,
    required int todayWeekday,
  }) {
    const dayLabels = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: palette.border),
        boxShadow: EGShadows.subtle(context),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 10,
            runSpacing: 4,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                'Weekly Class Load',
                style: EGTypography.serif(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: palette.ink,
                ),
              ),
              Text(
                'Tap any day to inspect or edit',
                style: TextStyle(fontSize: 11.5, color: palette.inkMuted),
              ),
            ],
          ),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, constraints) {
              return Wrap(
                spacing: 8,
                runSpacing: 8,
                children: List.generate(7, (idx) {
                  final day = idx + 1;
                  final classes = timetable.getClassesForWeekday(day);
                  final isToday = day == todayWeekday;
                  final hasLab = classes.any((c) => c.isLab);

                  return InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            TimetableManagerScreen(initialWeekday: day),
                      ),
                    ),
                    child: Container(
                      width: (constraints.maxWidth >= 660)
                          ? (constraints.maxWidth - 48) / 7
                          : 92,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: isToday ? palette.forest : palette.surfaceSubtle,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isToday ? palette.forestBorder : palette.border,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                dayLabels[idx],
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: isToday
                                      ? palette.lime
                                      : palette.inkMuted,
                                ),
                              ),
                              if (hasLab)
                                Icon(
                                  Icons.science_outlined,
                                  size: 13,
                                  color: isToday
                                      ? palette.lime
                                      : palette.emerald,
                                ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '${classes.length} ${classes.length == 1 ? 'class' : 'classes'}',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color:
                                  isToday ? palette.onForest : palette.ink,
                              fontFeatures: const [FontFeature.tabularFigures()],
                            ),
                          ),
                          const SizedBox(height: 5),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(999),
                            child: LinearProgressIndicator(
                              value: (classes.length / 5.0).clamp(0.0, 1.0),
                              minHeight: 4,
                              backgroundColor: isToday
                                  ? palette.onForest.withValues(alpha: 0.16)
                                  : palette.border,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                isToday ? palette.lime : palette.emerald,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildDestinationGrid({
    required BuildContext context,
    required EngiPalette palette,
    required bool isTwoColumnGrid,
    required TimetableProvider timetable,
    required AttendanceProvider attendance,
    required ExamSprintProvider sprintProvider,
    required ReminderProvider reminderProvider,
    required PlannerProvider planner,
    required int pendingDeadlines,
    required int activeReminders,
    required double currentCgpa,
  }) {
    final cards = [
      HubDestinationTile(
        icon: Icons.calendar_month_rounded,
        iconBg: palette.emeraldSoft,
        iconColor: palette.onEmeraldSoft,
        title: 'Full Timetable',
        badgeLabel: '${timetable.allClasses.length} classes',
        badgeBg: palette.surfaceSubtle,
        subtitle: timetable.allClasses.isEmpty
            ? 'Add recurring weekly classes'
            : 'Recurring weekly slots, room changes & date overrides',
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const TimetableManagerScreen()),
        ),
      ),
      HubDestinationTile(
        icon: Icons.fact_check_rounded,
        iconBg: palette.emeraldSoft,
        iconColor: palette.onEmeraldSoft,
        title: 'Subject Attendance',
        badgeLabel: attendance.totalClassesSum == 0
            ? 'Target ${attendance.targetPercentage.toInt()}%'
            : '${attendance.overallPercentage.toStringAsFixed(1)}%',
        badgeBg: attendance.totalClassesSum > 0 &&
                attendance.overallPercentage >= attendance.targetPercentage
            ? palette.emeraldSoft
            : palette.amberSoft,
        badgeTextColor: attendance.totalClassesSum > 0 &&
                attendance.overallPercentage >= attendance.targetPercentage
            ? palette.onEmeraldSoft
            : palette.amber,
        progress: attendance.totalClassesSum == 0
            ? null
            : (attendance.overallPercentage / 100.0).clamp(0.0, 1.0),
        subtitle: attendance.totalClassesSum == 0
            ? 'No attendance recorded yet'
            : '${attendance.totalAttendedSum}/${attendance.totalClassesSum} attended across ${attendance.subjectAttendances.length} subjects',
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AttendanceTrackerScreen()),
        ),
      ),
      HubDestinationTile(
        icon: Icons.history_rounded,
        iconBg: palette.surfaceSubtle,
        iconColor: palette.ink,
        title: 'Attendance History',
        badgeLabel: '${timetable.attendanceRecords.length} logs',
        subtitle: timetable.attendanceRecords.isEmpty
            ? 'No session logs recorded yet'
            : 'Audit dated Present, Absent & Cancelled records',
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AttendanceHistoryScreen()),
        ),
      ),
      HubDestinationTile(
        icon: Icons.assignment_turned_in_rounded,
        iconBg: palette.amberSoft,
        iconColor: palette.amber,
        title: 'Deadlines & Exams',
        badgeLabel: pendingDeadlines == 0 ? 'Caught up' : '$pendingDeadlines due',
        badgeBg: pendingDeadlines == 0 ? palette.emeraldSoft : palette.amberSoft,
        badgeTextColor:
            pendingDeadlines == 0 ? palette.onEmeraldSoft : palette.amber,
        subtitle: pendingDeadlines == 0
            ? 'Add assignment, lab submission, or exam'
            : 'Assignments, lab submissions & exam sprint wizards',
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const DeadlinesManagerScreen()),
        ),
      ),
      HubDestinationTile(
        icon: Icons.calculate_outlined,
        iconBg: palette.emeraldSoft,
        iconColor: palette.onEmeraldSoft,
        title: 'CGPA Simulator & Calculator',
        badgeLabel: '${currentCgpa.toStringAsFixed(2)} CGPA',
        badgeBg: palette.emeraldSoft,
        badgeTextColor: palette.onEmeraldSoft,
        progress: (currentCgpa / 10.0).clamp(0.0, 1.0),
        subtitle: 'Target CGPA solver & highest-impact grade boost advisor',
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const CgpaCalculatorScreen()),
        ),
      ),
      HubDestinationTile(
        icon: Icons.notifications_active_outlined,
        iconBg: palette.emeraldSoft,
        iconColor: palette.onEmeraldSoft,
        title: 'Smart Reminders',
        badgeLabel: reminderProvider.permissionGranted
            ? '$activeReminders scheduled'
            : 'Setup',
        subtitle: reminderProvider.permissionGranted
            ? 'On-device deadline & revision session notifications active'
            : 'Enable on-device deadline & study alerts',
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const SettingsScreen()),
        ),
      ),
      HubDestinationTile(
        icon: Icons.timer_outlined,
        iconBg: palette.surfaceSubtle,
        iconColor: palette.ink,
        title: 'Study Planner & Timer',
        badgeLabel: '${planner.preset.workMinutes}m preset',
        subtitle: 'Pomodoro presets, subject-linked focus & custom tasks',
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const StudyPlannerScreen()),
        ),
      ),
    ];

    if (!isTwoColumnGrid) {
      return Column(
        children: cards
            .map((c) => Padding(padding: const EdgeInsets.only(bottom: 10), child: c))
            .toList(),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final tileWidth = (constraints.maxWidth - 12) / 2;
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: cards.map((c) => SizedBox(width: tileWidth, child: c)).toList(),
        );
      },
    );
  }

  Widget _buildUpcomingDeadlinesQuickCard({
    required BuildContext context,
    required EngiPalette palette,
    required TimetableProvider timetable,
    required List<DeadlineModel> deadlines,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: palette.border),
        boxShadow: EGShadows.subtle(context),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Upcoming Queue',
                  style: EGTypography.serif(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: palette.ink,
                  ),
                ),
              ),
              TextButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const DeadlinesManagerScreen()),
                ),
                child: const Text('All deadlines →'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (deadlines.isEmpty)
            Text(
              'No pending deadlines right now. Add an assignment, lab, or exam when needed.',
              style: TextStyle(fontSize: 13, color: palette.inkMuted),
            )
          else
            ...deadlines.map((d) {
              final isOverdue = d.dueDate.isBefore(DateTime.now());
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  color: palette.surfaceSubtle,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isOverdue
                        ? palette.crimson.withValues(alpha: 0.4)
                        : palette.border,
                  ),
                ),
                child: Row(
                  children: [
                    Checkbox(
                      value: d.isCompleted,
                      activeColor: palette.emerald,
                      onChanged: (_) =>
                          timetable.toggleDeadline(d.id),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            d.title,
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: palette.ink,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${d.subjectName} • ${d.formattedDueDate}',
                            style: TextStyle(
                              fontSize: 11.5,
                              color: isOverdue ? palette.crimson : palette.inkMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    EditorialStatusChip(
                      label: d.type.displayName,
                      bg: d.type == DeadlineType.exam
                          ? palette.amberSoft
                          : palette.emeraldSoft,
                      fg: d.type == DeadlineType.exam
                          ? palette.amber
                          : palette.onEmeraldSoft,
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }

  Widget _buildImportShareCard({
    required BuildContext context,
    required EngiPalette palette,
    required TimetableProvider timetable,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: palette.border),
        boxShadow: EGShadows.subtle(context),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Import & Share Timetable',
            style: EGTypography.serif(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: palette.ink,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Scan college schedule screenshots on-device or exchange JSON files.',
            style: TextStyle(fontSize: 12.5, color: palette.inkMuted),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              if (!kIsWeb)
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(minimumSize: const Size(48, 46)),
                  icon: const Icon(Icons.document_scanner_outlined, size: 18),
                  label: const Text('Scan Screenshot (OCR)'),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const TimetableManagerScreen(
                          initialAction: TimetableInitialAction.importScreenshot,
                        ),
                      ),
                    );
                  },
                ),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(minimumSize: const Size(48, 46)),
                icon: const Icon(Icons.upload_file_rounded, size: 18),
                label: const Text('Import Shared File (.json)'),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const TimetableManagerScreen(
                        initialAction: TimetableInitialAction.importSharedFile,
                      ),
                    ),
                  );
                },
              ),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(minimumSize: const Size(48, 46)),
                icon: const Icon(Icons.share_outlined, size: 18),
                label: const Text('Share Weekly Schedule'),
                onPressed: () async {
                  if (timetable.allClasses.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Add at least one class before sharing.'),
                      ),
                    );
                    return;
                  }
                  try {
                    await TimetableSharingService.shareTimetable(timetable.allClasses);
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Unable to share timetable: $e')),
                      );
                    }
                  }
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildExamSprintsSection({
    required BuildContext context,
    required EngiPalette palette,
    required ExamSprintProvider sprintProvider,
    required List<DeadlineModel> upcomingExams,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: palette.border),
        boxShadow: EGShadows.subtle(context),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Exam Sprint Revision Plans',
                  style: EGTypography.serif(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: palette.ink,
                  ),
                ),
              ),
              TextButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const DeadlinesManagerScreen()),
                ),
                child: const Text('Open Exams →'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (sprintProvider.allPlans.isEmpty && upcomingExams.isEmpty)
            Row(
              children: [
                Icon(Icons.bolt_rounded, color: palette.emerald),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Add an Exam deadline in Deadlines & Exams to generate a personalized Exam Sprint.',
                    style: TextStyle(fontSize: 13, color: palette.inkMuted),
                  ),
                ),
              ],
            )
          else ...[
            ...sprintProvider.allPlans.map((plan) {
              final progress = plan.totalTasksCount == 0
                  ? 0.0
                  : (plan.completedTasksCount / plan.totalTasksCount).clamp(0.0, 1.0);
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Material(
                  color: palette.surfaceSubtle,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(color: palette.border),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: ListTile(
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    leading: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: palette.emeraldSoft,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(Icons.bolt_rounded, color: palette.onEmeraldSoft),
                    ),
                    title: Text(
                      plan.examTitle,
                      style: TextStyle(fontWeight: FontWeight.bold, color: palette.ink),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 2),
                        Text(
                          '${plan.subjectName} • ${plan.completedTasksCount}/${plan.totalTasksCount} sessions • Exam ${DateFormat('MMM d').format(plan.examDate)}',
                          style: TextStyle(fontSize: 12, color: palette.inkMuted),
                        ),
                        const SizedBox(height: 6),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(999),
                          child: LinearProgressIndicator(
                            value: progress,
                            minHeight: 5,
                            backgroundColor: palette.border,
                            valueColor: AlwaysStoppedAnimation<Color>(palette.emerald),
                          ),
                        ),
                      ],
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ExamSprintDetailScreen(planId: plan.id),
                      ),
                    ),
                  ),
                ),
              );
            }),
            ...upcomingExams.map((exam) {
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: palette.surfaceSubtle,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: palette.amber.withValues(alpha: 0.45)),
                ),
                child: Wrap(
                  spacing: 12,
                  runSpacing: 10,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.school_outlined, color: palette.amber),
                        const SizedBox(width: 10),
                        Flexible(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                exam.title,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: palette.ink,
                                ),
                              ),
                              Text(
                                '${exam.subjectName} • Due ${exam.formattedDueDate}',
                                style: TextStyle(fontSize: 12, color: palette.inkMuted),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: palette.forest,
                        foregroundColor: palette.lime,
                      ),
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ExamSprintWizardScreen(deadline: exam),
                        ),
                      ),
                      child: const Text('Plan Sprint'),
                    ),
                  ],
                ),
              );
            }),
          ],
        ],
      ),
    );
  }
}
