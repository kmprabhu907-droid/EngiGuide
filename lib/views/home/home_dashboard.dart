import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../app/app_theme.dart';
import '../../models/attendance_model.dart';
import '../../models/exam_sprint_model.dart';
import '../../models/subject_model.dart';
import '../../models/timetable_model.dart';
import '../../models/user_model.dart';
import '../../providers/attendance_provider.dart';
import '../../providers/cgpa_provider.dart';
import '../../providers/college_provider.dart';
import '../../providers/exam_sprint_provider.dart';
import '../../providers/learning_provider.dart';
import '../../providers/timetable_provider.dart';
import '../../providers/user_provider.dart';
import '../../services/college_repository.dart';
import '../../services/college_service.dart';
import '../ai/ai_assistant_screen.dart';
import '../college/college_explorer_screen.dart';
import '../dsa/dsa_learning_screen.dart';
import '../learn/subject_detail_screen.dart';
import '../learn/topic_detail_screen.dart';
import '../profile/profile_screen.dart';
import '../search/global_search_delegate.dart';
import '../tools/attendance_tracker_screen.dart';
import '../tools/cgpa_calculator_screen.dart';
import '../tools/deadlines_manager_screen.dart';
import '../tools/exam_sprint_detail_screen.dart';
import '../tools/timetable_manager_screen.dart';

class HomeDashboard extends StatelessWidget {
  /// Optional clock injection for deterministic tests across times of day.
  final DateTime Function()? nowProvider;

  const HomeDashboard({super.key, this.nowProvider});

  static const double _wideLayoutBreakpoint = 960.0;

  double _timeColumnWidth(BuildContext context, {required bool isCompact}) {
    final scale = MediaQuery.textScalerOf(context).scale(1.0).clamp(1.0, 1.35);
    return (isCompact ? 62.0 : 72.0) * scale;
  }

  String _shortBranchLabel(String branch) {
    final match = RegExp(r'\(([^)]+)\)').firstMatch(branch);
    if (match != null && match.group(1) != null) {
      return match.group(1)!;
    }
    final words = branch.trim().split(RegExp(r'\s+'));
    if (words.isEmpty || branch.trim().isEmpty) return 'B.Tech';
    return words.length == 1
        ? words.first
        : words.map((w) => w.isNotEmpty ? w[0].toUpperCase() : '').join();
  }

  void _openTimetable(
    BuildContext context, [
    TimetableInitialAction initialAction = TimetableInitialAction.none,
  ]) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TimetableManagerScreen(initialAction: initialAction),
      ),
    );
  }

  void _openAttendance(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AttendanceTrackerScreen()),
    );
  }

  void _openCollegeExplorer(BuildContext context, {String? instituteType}) {
    final collegeProv = context.read<CollegeProvider>();
    if (instituteType != null) {
      collegeProv.resetFilters();
      collegeProv.setInstituteTypeFilter(instituteType);
    }
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const CollegeExplorerScreen()),
    );
  }

  void _openDeadlines(BuildContext context, {String? highlightedId}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DeadlinesManagerScreen(highlightedDeadlineId: highlightedId),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = EngiPalette.of(context);
    final now = (nowProvider ?? DateTime.now)();
    final user = context.watch<UserProvider>().userProfile;
    final attendance = context.watch<AttendanceProvider>();
    final timetable = context.watch<TimetableProvider>();
    final sprintProvider = context.watch<ExamSprintProvider>();
    final learning = context.watch<LearningProvider>();
    final cgpa = context.watch<CgpaProvider>();

    final todayClasses = timetable.getClassesForDate(now);
    final nextClass = timetable.getNextClass(now);

    final overdueDeadlines = timetable.getOverdueDeadlines(now);
    final upcomingDeadlines = timetable.getUpcomingDeadlines(now);
    final allUnfinishedDeadlines = [...overdueDeadlines, ...upcomingDeadlines];

    final pendingSprintTask = sprintProvider.getNextPendingRevisionTask(now);
    final todayKey = TimetableProvider.toDateKey(now);

    DeadlineModel? heroDeadline;
    RevisionTaskItem? heroTask;
    if (timetable.allClasses.isNotEmpty && nextClass == null) {
      if (overdueDeadlines.isNotEmpty) {
        heroDeadline = overdueDeadlines.first;
      } else if (pendingSprintTask != null &&
          pendingSprintTask.scheduledDateKey.compareTo(todayKey) <= 0) {
        heroTask = pendingSprintTask;
      } else if (upcomingDeadlines.isNotEmpty) {
        heroDeadline = upcomingDeadlines.first;
      } else if (pendingSprintTask != null) {
        heroTask = pendingSprintTask;
      }
    }

    final remainingDeadlines = allUnfinishedDeadlines
        .where((d) => d.id != heroDeadline?.id)
        .take(3)
        .toList();

    final nextScheduledMeeting = (timetable.allClasses.isNotEmpty && nextClass == null)
        ? _findNextScheduledMeeting(timetable, now)
        : null;

    final pulseStudyChoice = _pickStudyChoice(
      sprintProvider: sprintProvider,
      learning: learning,
      excludedTaskId: heroTask?.id,
    );

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWideDesktop = constraints.maxWidth >= _wideLayoutBreakpoint;
            final timeColWidth = _timeColumnWidth(context, isCompact: !isWideDesktop);

            final heroPanel = _buildHeroPanel(
              context: context,
              palette: palette,
              now: now,
              isWideDesktop: isWideDesktop,
              timetable: timetable,
              attendance: attendance,
              sprintProvider: sprintProvider,
              nextClass: nextClass,
              todayClasses: todayClasses,
              heroDeadline: heroDeadline,
              heroTask: heroTask,
              nextMeeting: nextScheduledMeeting,
            );

            final collegeExplorerPanel = _buildCollegeExplorerPanel(
              context: context,
              palette: palette,
              isWideDesktop: isWideDesktop,
            );

            final timetablePanel = _buildTimetableAgendaCard(
              context: context,
              palette: palette,
              now: now,
              timeColWidth: timeColWidth,
              todayClasses: todayClasses,
              nextClass: nextClass,
              nextMeeting: nextScheduledMeeting,
              timetable: timetable,
              attendance: attendance,
              isWideDesktop: isWideDesktop,
            );

            final attendancePanel = _buildAttendanceSummaryCard(
              context: context,
              palette: palette,
              attendance: attendance,
              isCompact: !isWideDesktop,
            );

            final deadlinesPanel = _buildDeadlinesCard(
              context: context,
              palette: palette,
              now: now,
              timetable: timetable,
              deadlines: remainingDeadlines,
              hasHeroDeadline: heroDeadline != null,
              hasAnyDeadlines: allUnfinishedDeadlines.isNotEmpty,
            );

            final academicPulsePanel = _buildAcademicPulseCard(
              context: context,
              palette: palette,
              learning: learning,
              sprintProvider: sprintProvider,
              cgpa: cgpa,
              choice: pulseStudyChoice,
              isWideDesktop: isWideDesktop,
            );

            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1200),
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(
                    isWideDesktop ? 28 : 16,
                    isWideDesktop ? 20 : 6,
                    isWideDesktop ? 28 : 16,
                    24,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildHeader(
                        context: context,
                        palette: palette,
                        now: now,
                        user: user,
                        timetable: timetable,
                        todayCount: todayClasses.length,
                        deadlineCount: allUnfinishedDeadlines.length,
                        isWideDesktop: isWideDesktop,
                      ),
                      SizedBox(height: isWideDesktop ? 16 : 6),
                      if (isWideDesktop) ...[
                        // Desktop Top Row: Forest Next-Class Hero + Photo-Led College Explorer
                        IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(flex: 7, child: heroPanel),
                              const SizedBox(width: 20),
                              Expanded(flex: 5, child: collegeExplorerPanel),
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),
                        // Desktop Lower Split:
                        // Left column: Aligned Timetable + Study Momentum & Quick Tools
                        // Right column: Attendance (Gauge + Subject Strips) + Deadlines
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 7,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  timetablePanel,
                                  const SizedBox(height: 16),
                                  academicPulsePanel,
                                ],
                              ),
                            ),
                            const SizedBox(width: 20),
                            Expanded(
                              flex: 5,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  attendancePanel,
                                  const SizedBox(height: 16),
                                  deadlinesPanel,
                                ],
                              ),
                            ),
                          ],
                        ),
                      ] else ...[
                        // Phone 390x844 composition:
                        // Hero (+ View timetable), Compact Attendance (+ View attendance),
                        // Short Landscape Colleges (+ Explore colleges) fit above the 5-tab bottom bar;
                        // Timetable, Deadlines, and Study Momentum flow cleanly below.
                        heroPanel,
                        const SizedBox(height: 6),
                        attendancePanel,
                        const SizedBox(height: 6),
                        collegeExplorerPanel,
                        const SizedBox(height: 10),
                        timetablePanel,
                        const SizedBox(height: 10),
                        deadlinesPanel,
                        const SizedBox(height: 10),
                        academicPulsePanel,
                      ],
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

  Widget _buildHeader({
    required BuildContext context,
    required EngiPalette palette,
    required DateTime now,
    required UserModel user,
    required TimetableProvider timetable,
    required int todayCount,
    required int deadlineCount,
    required bool isWideDesktop,
  }) {
    final dateLabel = DateFormat('EEEE, MMM d').format(now);
    final shortDateLabel = DateFormat('EEE, MMM d').format(now);
    final branchTag = _shortBranchLabel(user.branch);
    final initial = user.name.trim().isNotEmpty
        ? user.name.trim().substring(0, 1).toUpperCase()
        : 'S';
    final firstName = user.name.trim().split(RegExp(r'\s+')).first;

    final streakBadge = Semantics(
      button: true,
      label: '${user.studyStreak} day study streak, level ${user.level}',
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const ProfileScreen()),
          );
        },
        child: Container(
          height: isWideDesktop ? 40 : 34,
          padding: EdgeInsets.symmetric(horizontal: isWideDesktop ? 12 : 9),
          decoration: BoxDecoration(
            color: palette.surface,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: palette.border),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.local_fire_department_rounded, size: 15, color: palette.amber),
              const SizedBox(width: 4),
              Text(
                isWideDesktop
                    ? '${user.studyStreak}d streak • Lv ${user.level}'
                    : '${user.studyStreak}d',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: palette.ink,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ),
      ),
    );

    final searchButton = Semantics(
      button: true,
      label: 'Search subjects, topics, and roadmaps',
      child: Tooltip(
        message: 'Search',
        child: InkWell(
          borderRadius: BorderRadius.circular(999),
          onTap: () {
            showSearch(context: context, delegate: EngiGuideSearchDelegate());
          },
          child: Container(
            height: isWideDesktop ? 40 : 36,
            width: isWideDesktop ? null : 36,
            padding: isWideDesktop
                ? const EdgeInsets.symmetric(horizontal: 12)
                : EdgeInsets.zero,
            decoration: BoxDecoration(
              color: palette.surface,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: palette.border),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.search_rounded, size: 17, color: palette.ink),
                if (isWideDesktop) ...[
                  const SizedBox(width: 6),
                  Text(
                    'Search',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: palette.ink,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );

    final avatarButton = Semantics(
      button: true,
      label: 'Open profile for ${user.name}',
      excludeSemantics: true,
      child: Tooltip(
        message: 'Profile & achievements',
        child: InkWell(
          borderRadius: BorderRadius.circular(999),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ProfileScreen()),
            );
          },
          child: Container(
            height: isWideDesktop ? 44 : 40,
            padding: EdgeInsets.only(
              left: 3,
              right: isWideDesktop ? 12 : 3,
              top: 3,
              bottom: 3,
            ),
            decoration: isWideDesktop
                ? BoxDecoration(
                    color: palette.surface,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: palette.border),
                  )
                : null,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: isWideDesktop ? 38 : 34,
                  height: isWideDesktop ? 38 : 34,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: palette.forest,
                    border: Border.all(color: palette.lime, width: 1.5),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    initial,
                    style: TextStyle(
                      color: palette.lime,
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                if (isWideDesktop && firstName.isNotEmpty) ...[
                  const SizedBox(width: 8),
                  Text(
                    firstName,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: palette.ink,
                    ),
                  ),
                  const SizedBox(width: 2),
                  Icon(Icons.keyboard_arrow_down_rounded, size: 16, color: palette.inkMuted),
                ],
              ],
            ),
          ),
        ),
      ),
    );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    'Today',
                    style: EGTypography.serif(
                      fontSize: isWideDesktop ? 36 : 25,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.7,
                      height: 1.06,
                      color: palette.ink,
                    ),
                  ),
                  if (isWideDesktop)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: palette.emeraldSoft,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: palette.border),
                      ),
                      child: Text(
                        '$branchTag • Sem ${user.semester}',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: palette.onEmeraldSoft,
                        ),
                      ),
                    ),
                  if (timetable.isPendingSave || timetable.isOffline)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                      decoration: BoxDecoration(
                        color: palette.amberSoft,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        timetable.isOffline ? 'Saved locally' : 'Saving...',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: palette.amber,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                isWideDesktop
                    ? '$dateLabel • $todayCount ${todayCount == 1 ? 'class' : 'classes'} today • $deadlineCount unfinished ${deadlineCount == 1 ? 'deadline' : 'deadlines'}'
                    : '$shortDateLabel • $branchTag S${user.semester}',
                style: TextStyle(
                  fontSize: isWideDesktop ? 13.5 : 12.5,
                  fontWeight: FontWeight.w500,
                  color: palette.inkMuted,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Wrap(
          spacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            streakBadge,
            searchButton,
            if (isWideDesktop)
              Semantics(
                button: true,
                label: 'Open AI Engineering Tutor',
                child: FilledButton.tonalIcon(
                  style: FilledButton.styleFrom(
                    backgroundColor: palette.forest,
                    foregroundColor: palette.lime,
                    minimumSize: const Size(48, 40),
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const AiAssistantScreen()),
                    );
                  },
                  icon: const Icon(Icons.auto_awesome_rounded, size: 16),
                  label: const Text(
                    'AI Tutor',
                    style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            avatarButton,
          ],
        ),
      ],
    );
  }

  Widget _buildHeroPanel({
    required BuildContext context,
    required EngiPalette palette,
    required DateTime now,
    required bool isWideDesktop,
    required TimetableProvider timetable,
    required AttendanceProvider attendance,
    required ExamSprintProvider sprintProvider,
    required TimetableClassModel? nextClass,
    required List<TimetableClassModel> todayClasses,
    required DeadlineModel? heroDeadline,
    required RevisionTaskItem? heroTask,
    required _NextScheduledMeeting? nextMeeting,
  }) {
    final Widget inner;
    final bool highlightBorder;

    if (timetable.allClasses.isEmpty) {
      highlightBorder = false;
      inner = _buildNewStudentHeroContent(
        context: context,
        palette: palette,
        isWideDesktop: isWideDesktop,
      );
    } else if (nextClass != null) {
      final isOngoing = _isClassOngoingAt(nextClass, now);
      final isCancelled = timetable.isClassCancelledOnDate(nextClass.id, now);
      highlightBorder = isOngoing && !isCancelled;
      inner = _buildClassHeroContent(
        context: context,
        palette: palette,
        now: now,
        isWideDesktop: isWideDesktop,
        cls: nextClass,
        todayClasses: todayClasses,
        timetable: timetable,
        attendance: attendance,
      );
    } else if (heroDeadline != null) {
      highlightBorder = false;
      inner = _buildDeadlineHeroContent(
        context: context,
        palette: palette,
        now: now,
        isWideDesktop: isWideDesktop,
        deadline: heroDeadline,
        timetable: timetable,
        nextMeeting: nextMeeting,
      );
    } else if (heroTask != null) {
      highlightBorder = false;
      inner = _buildRevisionHeroContent(
        context: context,
        palette: palette,
        isWideDesktop: isWideDesktop,
        task: heroTask,
        sprintProvider: sprintProvider,
        nextMeeting: nextMeeting,
      );
    } else {
      highlightBorder = false;
      inner = _buildClearDayHeroContent(
        context: context,
        palette: palette,
        now: now,
        isWideDesktop: isWideDesktop,
        todayCount: todayClasses.length,
        nextMeeting: nextMeeting,
      );
    }

    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          stops: [0.0, 0.55, 1.0],
          colors: [
            Color(0xFF13483D),
            Color(0xFF103C33),
            Color(0xFF09251F),
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: highlightBorder
              ? palette.lime.withValues(alpha: 0.78)
              : palette.forestBorder,
          width: highlightBorder ? 1.6 : 1.1,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF103C33).withValues(alpha: palette.isDark ? 0.42 : 0.16),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: _ArchitecturalBlueprintPainter(
                  lineColor: palette.lime.withValues(alpha: 0.13),
                  accentColor: palette.onForest.withValues(alpha: 0.065),
                ),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.all(isWideDesktop ? 22 : 11),
            child: inner,
          ),
        ],
      ),
    );
  }

  Widget _buildHeroTopRow({
    required BuildContext context,
    required EngiPalette palette,
    required bool isWideDesktop,
    required List<Widget> badges,
  }) {
    final badgeWrap = Wrap(
      spacing: 6,
      runSpacing: 6,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: badges,
    );
    if (isWideDesktop) {
      return badgeWrap;
    }
    return SizedBox(
      width: double.infinity,
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 8,
        runSpacing: 6,
        children: [
          badgeWrap,
          Semantics(
            button: true,
            label: 'View timetable',
            child: TextButton.icon(
              style: TextButton.styleFrom(
                foregroundColor: palette.lime,
                backgroundColor: const Color(0xFF08241E).withValues(alpha: 0.58),
                minimumSize: const Size(44, 34),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                  side: BorderSide(color: palette.lime.withValues(alpha: 0.36)),
                ),
              ),
              icon: const Icon(Icons.calendar_month_rounded, size: 15),
              label: const Text(
                'View timetable',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
              ),
              onPressed: () => _openTimetable(context),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildViewTimetableHeroButton({
    required BuildContext context,
    required EngiPalette palette,
    bool compact = false,
  }) {
    return Semantics(
      button: true,
      label: 'View timetable',
      child: OutlinedButton.icon(
        style: OutlinedButton.styleFrom(
          foregroundColor: palette.onForest,
          side: BorderSide(color: palette.onForest.withValues(alpha: 0.36)),
          backgroundColor: const Color(0xFF08241E).withValues(alpha: 0.45),
          minimumSize: Size(48, compact ? 42 : 46),
          padding: EdgeInsets.symmetric(horizontal: compact ? 12 : 14, vertical: 8),
        ),
        icon: const Icon(Icons.calendar_month_rounded, size: 17),
        label: const Text('View timetable'),
        onPressed: () => _openTimetable(context),
      ),
    );
  }

  Widget _buildNewStudentHeroContent({
    required BuildContext context,
    required EngiPalette palette,
    required bool isWideDesktop,
  }) {
    final mainCol = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeroTopRow(
              context: context,
              palette: palette,
              isWideDesktop: isWideDesktop,
              badges: [
                _HeroStatusBadge(
                  dotColor: palette.lime,
                  textColor: palette.lime,
                  bgColor: const Color(0xFF08241E).withValues(alpha: 0.65),
                  borderColor: palette.lime.withValues(alpha: 0.32),
                  label: 'New schedule',
                ),
              ],
            ),
            SizedBox(height: isWideDesktop ? 14 : 8),
            Text(
              'Build your weekly timetable',
              style: EGTypography.serif(
                fontSize: isWideDesktop ? 27 : 19,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.3,
                height: 1.15,
                color: palette.onForest,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              'Add classes manually, scan a timetable photo, or import a shared schedule to track attendance from Today.',
              style: TextStyle(
                fontSize: 12.5,
                height: 1.4,
                color: palette.onForestMuted,
              ),
            ),
          ],
        ),
        SizedBox(height: isWideDesktop ? 18 : 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: palette.lime,
                foregroundColor: palette.onLime,
                minimumSize: Size(48, isWideDesktop ? 46 : 42),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              ),
              icon: const Icon(Icons.add_rounded, size: 17),
              label: const Text('Add first class'),
              onPressed: () => _openTimetable(context, TimetableInitialAction.addClass),
            ),
            if (!kIsWeb)
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: palette.onForest,
                  side: BorderSide(color: palette.forestBorder),
                  backgroundColor: const Color(0xFF08241E).withValues(alpha: 0.35),
                  minimumSize: Size(48, isWideDesktop ? 46 : 42),
                  padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
                ),
                icon: const Icon(Icons.document_scanner_outlined, size: 16),
                label: const Text('Scan screenshot'),
                onPressed: () =>
                    _openTimetable(context, TimetableInitialAction.importScreenshot),
              ),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: palette.onForest,
                side: BorderSide(color: palette.forestBorder),
                backgroundColor: const Color(0xFF08241E).withValues(alpha: 0.35),
                minimumSize: Size(48, isWideDesktop ? 46 : 42),
                padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
              ),
              icon: const Icon(Icons.upload_file_rounded, size: 16),
              label: const Text('Import shared file'),
              onPressed: () =>
                  _openTimetable(context, TimetableInitialAction.importSharedFile),
            ),
            if (isWideDesktop)
              _buildViewTimetableHeroButton(
                context: context,
                palette: palette,
                compact: false,
              ),
          ],
        ),
      ],
    );

    if (!isWideDesktop) return mainCol;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(flex: 7, child: mainCol),
        const SizedBox(width: 18),
        Expanded(
          flex: 4,
          child: _HeroTelemetryGlassCard(
            palette: palette,
            eyebrow: 'QUICK SETUP',
            title: '3 ways to start',
            subtitle:
                '1. Add recurring lectures & labs\n2. One-tap Present or Absent daily\n3. Automatic room & cancel overrides',
            progress: 0.2,
            progressLabel: 'Ready to configure',
          ),
        ),
      ],
    );
  }

  Widget _buildClassHeroContent({
    required BuildContext context,
    required EngiPalette palette,
    required DateTime now,
    required bool isWideDesktop,
    required TimetableClassModel cls,
    required List<TimetableClassModel> todayClasses,
    required TimetableProvider timetable,
    required AttendanceProvider attendance,
  }) {
    final isOngoing = _isClassOngoingAt(cls, now);
    final hasStarted = timetable.hasClassOccurrenceStarted(cls.id, now, now);
    final isCancelled = timetable.isClassCancelledOnDate(cls.id, now);
    final override = timetable.getOverrideForClass(cls.id, now);
    final status = timetable.getAttendanceStatus(cls.id, now);
    final hasRoomOverride =
        override?.roomOverride != null && override!.roomOverride!.isNotEmpty;
    final displayRoom = override?.roomOverride ?? cls.room;

    final nowMin = now.hour * 60 + now.minute;
    final startMin = cls.startMinutes;
    final endMin = cls.endMinutes;
    final totalDuration = math.max(1, endMin - startMin);
    final elapsedFraction = isOngoing
        ? ((nowMin - startMin) / totalDuration).clamp(0.05, 1.0)
        : 0.0;

    final String timingHint;
    if (isCancelled) {
      timingHint = 'Cancelled today';
    } else if (isOngoing) {
      final rem = math.max(0, endMin - nowMin);
      timingHint = '${rem}m remaining';
    } else {
      final diff = startMin - nowMin;
      if (diff <= 0) {
        timingHint = 'Starting now';
      } else if (diff < 60) {
        timingHint = 'Starts in ${diff}m';
      } else {
        final h = diff ~/ 60;
        final m = diff % 60;
        timingHint = m > 0 ? 'In ${h}h ${m}m' : 'In ${h}h';
      }
    }

    final String statusText;
    final Color statusColor;
    if (isCancelled) {
      statusText = 'Cancelled';
      statusColor = palette.amberOnForest;
    } else if (isOngoing) {
      statusText = 'In progress';
      statusColor = palette.lime;
    } else {
      statusText = 'Up next';
      statusColor = palette.lime;
    }

    final clsIndex = todayClasses.indexWhere((c) => c.id == cls.id);
    final sessionPos = clsIndex >= 0 ? clsIndex + 1 : 1;
    final afterCls =
        (clsIndex >= 0 && clsIndex + 1 < todayClasses.length)
            ? todayClasses[clsIndex + 1]
            : null;

    final mainColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeroTopRow(
              context: context,
              palette: palette,
              isWideDesktop: isWideDesktop,
              badges: [
                _HeroStatusBadge(
                  dotColor: statusColor,
                  textColor: statusColor,
                  bgColor: const Color(0xFF08241E).withValues(alpha: 0.65),
                  borderColor: statusColor.withValues(alpha: 0.35),
                  label: statusText,
                ),
                if (cls.isLab)
                  _HeroStatusBadge(
                    dotColor: palette.onForestMuted,
                    textColor: palette.onForestMuted,
                    bgColor: const Color(0xFF08241E).withValues(alpha: 0.5),
                    borderColor: palette.forestBorder,
                    label: 'Lab',
                    showDot: false,
                  ),
                if (status != AttendanceStatus.unrecorded)
                  _buildRecordedStatusPill(palette: palette, status: status),
              ],
            ),
            SizedBox(height: isWideDesktop ? 12 : 4),
            // Class start time is the largest visual anchor
            Wrap(
              spacing: 10,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: cls.startTime,
                        style: TextStyle(
                          fontSize: isWideDesktop ? 46 : 31,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -1.3,
                          height: 1.0,
                          color: palette.onForest,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      TextSpan(
                        text: '  – ${cls.endTime}',
                        style: TextStyle(
                          fontSize: isWideDesktop ? 16 : 14,
                          fontWeight: FontWeight.w500,
                          color: palette.onForestMuted,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                  decoration: BoxDecoration(
                    color: palette.lime.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: palette.lime.withValues(alpha: 0.28)),
                  ),
                  child: Text(
                    timingHint,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: isCancelled ? palette.amberOnForest : palette.lime,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: isWideDesktop ? 8 : 3),
            Text(
              cls.subjectName,
              style: EGTypography.serif(
                fontSize: isWideDesktop ? 24 : 18.5,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.2,
                height: 1.15,
                color: palette.onForest,
              ).copyWith(
                decoration: isCancelled ? TextDecoration.lineThrough : null,
                decorationColor: palette.onForestMuted,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            if ((displayRoom != null && displayRoom.isNotEmpty) ||
                (cls.instructor != null && cls.instructor!.isNotEmpty)) ...[
              SizedBox(height: isWideDesktop ? 6 : 4),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (displayRoom != null && displayRoom.isNotEmpty)
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: isWideDesktop ? 4 : 3,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF08241E).withValues(alpha: 0.45),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: palette.forestBorder),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.location_on_outlined,
                            size: 14,
                            color: hasRoomOverride
                                ? palette.amberOnForest
                                : palette.lime,
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              hasRoomOverride ? '$displayRoom (Changed)' : displayRoom,
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: hasRoomOverride
                                    ? palette.amberOnForest
                                    : palette.onForest,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (cls.instructor != null && cls.instructor!.isNotEmpty)
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: isWideDesktop ? 4 : 3,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF08241E).withValues(alpha: 0.35),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.person_outline_rounded,
                            size: 14,
                            color: palette.onForestMuted,
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              cls.instructor!,
                              style: TextStyle(
                                fontSize: 12.5,
                                color: palette.onForestMuted,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ],
          ],
        ),
        SizedBox(height: isWideDesktop ? 14 : 6),
        Divider(height: 1, color: palette.forestBorder),
        SizedBox(height: isWideDesktop ? 12 : 6),
        if (hasStarted)
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              _HeroAttendanceButton(
                label: 'Present',
                icon: Icons.check_rounded,
                selected: status == AttendanceStatus.present,
                activeBg: palette.lime,
                activeFg: palette.onLime,
                inactiveBg: const Color(0xFF08241E).withValues(alpha: 0.55),
                inactiveFg: palette.onForest,
                borderColor: palette.forestBorder,
                compact: !isWideDesktop,
                semanticsLabel: 'Mark ${cls.subjectName} Present',
                onTap: () => _handleClassAttendance(
                  context: context,
                  cls: cls,
                  now: now,
                  newStatus: AttendanceStatus.present,
                  timetable: timetable,
                  attendance: attendance,
                ),
              ),
              _HeroAttendanceButton(
                label: 'Absent',
                icon: Icons.close_rounded,
                selected: status == AttendanceStatus.absent,
                activeBg: const Color(0xFFFCA5A5),
                activeFg: const Color(0xFF450A0A),
                inactiveBg: const Color(0xFF08241E).withValues(alpha: 0.55),
                inactiveFg: palette.onForest,
                borderColor: palette.forestBorder,
                compact: !isWideDesktop,
                semanticsLabel: 'Mark ${cls.subjectName} Absent',
                onTap: () => _handleClassAttendance(
                  context: context,
                  cls: cls,
                  now: now,
                  newStatus: AttendanceStatus.absent,
                  timetable: timetable,
                  attendance: attendance,
                ),
              ),
              _HeroAttendanceButton(
                label: isCancelled ? 'Restore' : 'Cancel class',
                icon: isCancelled
                    ? Icons.restore_rounded
                    : Icons.event_busy_outlined,
                selected: isCancelled,
                activeBg: palette.amberOnForest,
                activeFg: const Color(0xFF1F1600),
                inactiveBg: Colors.transparent,
                inactiveFg: palette.onForestMuted,
                borderColor: palette.forestBorder,
                compact: !isWideDesktop,
                semanticsLabel: isCancelled
                    ? 'Restore ${cls.subjectName}'
                    : 'Cancel ${cls.subjectName} for today',
                onTap: () async {
                  if (isCancelled) {
                    await timetable.restoreCancelledClass(classId: cls.id, date: now);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Restored ${cls.subjectName} for today')),
                      );
                    }
                  } else {
                    await _handleClassAttendance(
                      context: context,
                      cls: cls,
                      now: now,
                      newStatus: AttendanceStatus.cancelled,
                      timetable: timetable,
                      attendance: attendance,
                    );
                  }
                },
              ),
              if (isWideDesktop)
                _buildViewTimetableHeroButton(
                  context: context,
                  palette: palette,
                  compact: false,
                ),
            ],
          )
        else
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                isCancelled
                    ? 'Marked cancelled today.'
                    : 'Attendance opens at ${cls.startTime}.',
                style: TextStyle(fontSize: 12.5, color: palette.onForestMuted),
              ),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: isCancelled ? palette.lime : palette.onForest,
                  side: BorderSide(color: palette.forestBorder),
                  backgroundColor: const Color(0xFF08241E).withValues(alpha: 0.35),
                  minimumSize: Size(48, isWideDesktop ? 44 : 40),
                ),
                icon: Icon(
                  isCancelled ? Icons.restore_rounded : Icons.event_busy_rounded,
                  size: 16,
                ),
                label: Text(isCancelled ? 'Restore' : 'Cancel today'),
                onPressed: () async {
                  if (isCancelled) {
                    await timetable.restoreCancelledClass(classId: cls.id, date: now);
                  } else {
                    await timetable.recordClassAttendance(
                      classId: cls.id,
                      date: now,
                      newStatus: AttendanceStatus.cancelled,
                      attendanceProvider: attendance,
                      currentTime: now,
                    );
                  }
                },
              ),
              if (isWideDesktop)
                _buildViewTimetableHeroButton(
                  context: context,
                  palette: palette,
                  compact: false,
                ),
            ],
          ),
      ],
    );

    if (!isWideDesktop) return mainColumn;

    final double telemetryProgress = isOngoing
        ? elapsedFraction
        : (todayClasses.isEmpty
            ? 0.0
            : (sessionPos / todayClasses.length).clamp(0.1, 1.0));
    final telemetryLabel = isOngoing
        ? '${(elapsedFraction * 100).round()}% elapsed • Ends at ${cls.endTime}'
        : 'Class $sessionPos of ${todayClasses.length} today';
    final telemetrySub = afterCls != null
        ? 'Following: ${afterCls.startTime} • ${afterCls.subjectName}${afterCls.room != null ? ' (${afterCls.room})' : ''}'
        : 'Final scheduled session for today';

    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(flex: 7, child: mainColumn),
        const SizedBox(width: 18),
        Expanded(
          flex: 4,
          child: _HeroTelemetryGlassCard(
            palette: palette,
            eyebrow: isOngoing ? 'LIVE SESSION' : 'DAY PACING',
            title: isOngoing ? timingHint : 'Session $sessionPos of ${todayClasses.length}',
            subtitle: telemetrySub,
            progress: telemetryProgress,
            progressLabel: telemetryLabel,
          ),
        ),
      ],
    );
  }

  Widget _buildDeadlineHeroContent({
    required BuildContext context,
    required EngiPalette palette,
    required DateTime now,
    required bool isWideDesktop,
    required DeadlineModel deadline,
    required TimetableProvider timetable,
    required _NextScheduledMeeting? nextMeeting,
  }) {
    final isOverdue = deadline.isOverdue(now);
    final isDueSoon = !isOverdue && deadline.dueDate.difference(now).inHours <= 48;
    final dueDay = DateFormat('MMM d').format(deadline.dueDate);
    final dueTime = DateFormat('h:mm a').format(deadline.dueDate);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeroTopRow(
              context: context,
              palette: palette,
              isWideDesktop: isWideDesktop,
              badges: [
                _HeroStatusBadge(
                  dotColor: isOverdue
                      ? const Color(0xFFFCA5A5)
                      : (isDueSoon ? palette.amberOnForest : palette.lime),
                  textColor: isOverdue
                      ? const Color(0xFFFCA5A5)
                      : (isDueSoon ? palette.amberOnForest : palette.lime),
                  bgColor: const Color(0xFF08241E).withValues(alpha: 0.65),
                  borderColor: palette.forestBorder,
                  label: isOverdue
                      ? 'Overdue priority'
                      : (isDueSoon ? 'Approaching deadline' : 'Next deadline'),
                ),
                _HeroStatusBadge(
                  dotColor: palette.onForestMuted,
                  textColor: palette.onForestMuted,
                  bgColor: const Color(0xFF08241E).withValues(alpha: 0.5),
                  borderColor: palette.forestBorder,
                  label: deadline.type.displayName,
                  showDot: false,
                ),
              ],
            ),
            SizedBox(height: isWideDesktop ? 10 : 6),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  dueDay,
                  style: TextStyle(
                    fontSize: isWideDesktop ? 40 : 30,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.9,
                    color: palette.onForest,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  dueTime,
                  style: TextStyle(
                    fontSize: isWideDesktop ? 15 : 13,
                    fontWeight: FontWeight.w500,
                    color: palette.onForestMuted,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 5),
            Text(
              deadline.title,
              style: EGTypography.serif(
                fontSize: isWideDesktop ? 22 : 18,
                fontWeight: FontWeight.w700,
                height: 1.2,
                color: palette.onForest,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 3),
            Text(
              deadline.subjectName.isNotEmpty
                  ? deadline.subjectName
                  : 'General academic task',
              style: TextStyle(fontSize: 13, color: palette.onForestMuted),
            ),
            if (nextMeeting != null) ...[
              const SizedBox(height: 8),
              _buildNextMeetingStrip(palette: palette, nextMeeting: nextMeeting),
            ],
          ],
        ),
        SizedBox(height: isWideDesktop ? 14 : 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: palette.lime,
                foregroundColor: palette.onLime,
                minimumSize: Size(48, isWideDesktop ? 46 : 42),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              ),
              icon: const Icon(Icons.check_rounded, size: 17),
              label: const Text('Mark complete'),
              onPressed: () => timetable.toggleDeadline(deadline.id),
            ),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: palette.onForest,
                side: BorderSide(color: palette.forestBorder),
                minimumSize: Size(48, isWideDesktop ? 46 : 42),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
              icon: const Icon(Icons.open_in_new_rounded, size: 16),
              label: const Text('View deadline'),
              onPressed: () => _openDeadlines(context, highlightedId: deadline.id),
            ),
            if (isWideDesktop)
              _buildViewTimetableHeroButton(
                context: context,
                palette: palette,
                compact: false,
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildRevisionHeroContent({
    required BuildContext context,
    required EngiPalette palette,
    required bool isWideDesktop,
    required RevisionTaskItem task,
    required ExamSprintProvider sprintProvider,
    required _NextScheduledMeeting? nextMeeting,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeroTopRow(
              context: context,
              palette: palette,
              isWideDesktop: isWideDesktop,
              badges: [
                _HeroStatusBadge(
                  dotColor: palette.lime,
                  textColor: palette.lime,
                  bgColor: const Color(0xFF08241E).withValues(alpha: 0.65),
                  borderColor: palette.forestBorder,
                  label: 'Revision sprint',
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '${task.estimatedMinutes} min',
              style: TextStyle(
                fontSize: isWideDesktop ? 40 : 30,
                fontWeight: FontWeight.w800,
                color: palette.onForest,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            const SizedBox(height: 4),
            Text(
              task.topicName,
              style: EGTypography.serif(
                fontSize: isWideDesktop ? 22 : 18,
                fontWeight: FontWeight.w700,
                color: palette.onForest,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              '${task.subjectName} • ${task.priority.toUpperCase()} priority',
              style: TextStyle(fontSize: 13, color: palette.onForestMuted),
            ),
            if (nextMeeting != null) ...[
              const SizedBox(height: 8),
              _buildNextMeetingStrip(palette: palette, nextMeeting: nextMeeting),
            ],
          ],
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: palette.lime,
                foregroundColor: palette.onLime,
                minimumSize: Size(48, isWideDesktop ? 46 : 42),
              ),
              icon: const Icon(Icons.check_rounded, size: 17),
              label: const Text('Mark done'),
              onPressed: () => sprintProvider.completeTask(task.planId, task.id),
            ),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: palette.onForest,
                side: BorderSide(color: palette.forestBorder),
                minimumSize: Size(48, isWideDesktop ? 46 : 42),
              ),
              icon: const Icon(Icons.bolt_rounded, size: 16),
              label: const Text('Open sprint'),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ExamSprintDetailScreen(planId: task.planId),
                  ),
                );
              },
            ),
            if (isWideDesktop)
              _buildViewTimetableHeroButton(
                context: context,
                palette: palette,
                compact: false,
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildClearDayHeroContent({
    required BuildContext context,
    required EngiPalette palette,
    required DateTime now,
    required bool isWideDesktop,
    required int todayCount,
    required _NextScheduledMeeting? nextMeeting,
  }) {
    final headline = todayCount > 0
        ? 'All classes finished for today'
        : 'No classes scheduled today';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeroTopRow(
              context: context,
              palette: palette,
              isWideDesktop: isWideDesktop,
              badges: [
                _HeroStatusBadge(
                  dotColor: palette.lime,
                  textColor: palette.lime,
                  bgColor: const Color(0xFF08241E).withValues(alpha: 0.65),
                  borderColor: palette.forestBorder,
                  label: todayCount > 0 ? 'Schedule complete' : 'Free day',
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              DateFormat('EEEE').format(now),
              style: TextStyle(
                fontSize: isWideDesktop ? 38 : 28,
                fontWeight: FontWeight.w800,
                color: palette.onForest,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              headline,
              style: EGTypography.serif(
                fontSize: isWideDesktop ? 22 : 18,
                fontWeight: FontWeight.w700,
                color: palette.onForest,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'No unfinished deadlines or classes remaining right now.',
              style: TextStyle(fontSize: 13, color: palette.onForestMuted),
            ),
            if (nextMeeting != null) ...[
              const SizedBox(height: 8),
              _buildNextMeetingStrip(palette: palette, nextMeeting: nextMeeting),
            ],
          ],
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            if (isWideDesktop)
              _buildViewTimetableHeroButton(
                context: context,
                palette: palette,
                compact: false,
              ),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: palette.onForest,
                side: BorderSide(color: palette.forestBorder),
                minimumSize: Size(48, isWideDesktop ? 46 : 42),
              ),
              icon: const Icon(Icons.add_task_rounded, size: 17),
              label: const Text('Add deadline'),
              onPressed: () => _openDeadlines(context),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildNextMeetingStrip({
    required EngiPalette palette,
    required _NextScheduledMeeting nextMeeting,
  }) {
    final dayLabel = DateFormat('EEEE, MMM d').format(nextMeeting.date);
    final room = nextMeeting.cls.room;
    final roomPart = (room != null && room.isNotEmpty) ? ' • $room' : '';
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF08241E).withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: palette.forestBorder),
      ),
      child: Row(
        children: [
          Icon(Icons.event_repeat_rounded, size: 16, color: palette.lime),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Next class: $dayLabel • ${nextMeeting.cls.startTime} ${nextMeeting.cls.subjectName}$roomPart',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: palette.onForest,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  /// Photo-led College Explorer panel with bundled campus photography, high-contrast
  /// forest gradient scrim, quick category chips on desktop, and crisp lime CTA.
  Widget _buildCollegeExplorerPanel({
    required BuildContext context,
    required EngiPalette palette,
    required bool isWideDesktop,
  }) {
    final collegeCount = CollegeRepository().totalCount;
    final stats = CollegeService.getStatistics();
    final iitCount = stats['iitCount'] ?? 23;
    final nitCount = stats['nitCount'] ?? 31;
    final iiitCount = stats['iiitCount'] ?? 26;

    final exploreCta = Semantics(
      button: true,
      label: 'Explore colleges',
      child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          backgroundColor: palette.lime,
          foregroundColor: palette.onLime,
          minimumSize: Size(48, isWideDesktop ? 46 : 38),
          padding: EdgeInsets.symmetric(
            horizontal: isWideDesktop ? 14 : 11,
            vertical: isWideDesktop ? 8 : 6,
          ),
          elevation: 0,
        ),
        icon: Icon(Icons.explore_rounded, size: isWideDesktop ? 17 : 15),
        label: Text(
          'Explore colleges',
          style: TextStyle(
            fontSize: isWideDesktop ? 14 : 13,
            fontWeight: FontWeight.w700,
          ),
        ),
        onPressed: () => _openCollegeExplorer(context),
      ),
    );

    return Container(
      decoration: BoxDecoration(
        color: palette.forest,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: palette.forestBorder),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF103C33).withValues(alpha: palette.isDark ? 0.35 : 0.12),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _openCollegeExplorer(context),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: isWideDesktop ? 210 : 76,
            ),
            child: Stack(
              children: [
                Positioned.fill(
                  child: Image.asset(
                    'assets/images/campus_explorer.jpg',
                    fit: BoxFit.cover,
                    alignment: isWideDesktop
                        ? Alignment.centerRight
                        : const Alignment(0, -0.15),
                    errorBuilder: (_, __, ___) => Container(color: palette.forest),
                  ),
                ),
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.bottomLeft,
                        end: Alignment.topRight,
                        stops: const [0.0, 0.56, 1.0],
                        colors: [
                          const Color(0xFF071D18).withValues(alpha: 0.94),
                          const Color(0xFF103C33).withValues(alpha: 0.76),
                          const Color(0xFF103C33).withValues(alpha: 0.34),
                        ],
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.all(isWideDesktop ? 22 : 10),
                  child: Builder(
                    builder: (context) {
                      final textScale = MediaQuery.textScalerOf(context).scale(1.0);
                      final stackCompact = !isWideDesktop && textScale > 1.15;

                      if (isWideDesktop || stackCompact) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Flexible(
                                  child: _HeroStatusBadge(
                                    dotColor: palette.lime,
                                    textColor: palette.lime,
                                    bgColor: const Color(0xFF08241E).withValues(alpha: 0.78),
                                    borderColor: palette.lime.withValues(alpha: 0.35),
                                    label: '$collegeCount+ Campuses • 35 States',
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: isWideDesktop ? 16 : 10),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'College Explorer',
                                  style: EGTypography.serif(
                                    fontSize: isWideDesktop ? 26 : 19,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: -0.3,
                                    color: const Color(0xFFF8F6EF),
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  isWideDesktop
                                      ? 'Compare NIRF rankings, placements, cutoffs & state colleges across India.'
                                      : 'IITs, NITs, IIITs & state engineering colleges.',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    height: 1.35,
                                    color: Color(0xFFE2ECE8),
                                  ),
                                ),
                                if (isWideDesktop) ...[
                                  const SizedBox(height: 12),
                                  Wrap(
                                    spacing: 6,
                                    runSpacing: 6,
                                    children: [
                                      _CollegeQuickFilterChip(
                                        label: 'IITs ($iitCount)',
                                        onTap: () => _openCollegeExplorer(
                                          context,
                                          instituteType: 'IIT',
                                        ),
                                      ),
                                      _CollegeQuickFilterChip(
                                        label: 'NITs ($nitCount)',
                                        onTap: () => _openCollegeExplorer(
                                          context,
                                          instituteType: 'NIT',
                                        ),
                                      ),
                                      _CollegeQuickFilterChip(
                                        label: 'IIITs ($iiitCount)',
                                        onTap: () => _openCollegeExplorer(
                                          context,
                                          instituteType: 'IIIT',
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                                SizedBox(height: isWideDesktop ? 14 : 12),
                                exploreCta,
                              ],
                            ),
                          ],
                        );
                      }

                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'COLLEGE EXPLORER',
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.7,
                                    color: palette.lime,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Discover Campuses',
                                  style: EGTypography.serif(
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: -0.2,
                                    color: const Color(0xFFF8F6EF),
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '$collegeCount+ Indian campuses',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFFDCE7E2),
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          exploreCta,
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Timetable card aligned down the left with connected vertical timeline
  /// indicator nodes and narrow tabular time column beside subjects and rooms.
  Widget _buildTimetableAgendaCard({
    required BuildContext context,
    required EngiPalette palette,
    required DateTime now,
    required double timeColWidth,
    required List<TimetableClassModel> todayClasses,
    required TimetableClassModel? nextClass,
    required _NextScheduledMeeting? nextMeeting,
    required TimetableProvider timetable,
    required AttendanceProvider attendance,
    required bool isWideDesktop,
  }) {
    final bool hasSchedule = timetable.allClasses.isNotEmpty;
    final nowMinutes = now.hour * 60 + now.minute;

    return Container(
      padding: EdgeInsets.all(isWideDesktop ? 18 : 16),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: palette.border),
        boxShadow: EGShadows.subtle(context),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: double.infinity,
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 4,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 2,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      'Timetable',
                      style: EGTypography.serif(
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                        color: palette.ink,
                      ),
                    ),
                    if (todayClasses.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: palette.surfaceSubtle,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '${todayClasses.length} today',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: palette.inkMuted,
                          ),
                        ),
                      ),
                  ],
                ),
                TextButton.icon(
                  style: TextButton.styleFrom(
                    minimumSize: const Size(48, 42),
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                  ),
                  onPressed: () => _openTimetable(context),
                  icon: const Icon(Icons.edit_calendar_outlined, size: 16),
                  label: Text(hasSchedule ? 'Full schedule' : 'Add class'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          if (todayClasses.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Text(
                !hasSchedule
                    ? 'Your weekly classes will appear here in chronological order.'
                    : (nextMeeting != null
                        ? 'No sessions today. Next scheduled class meets ${DateFormat('EEEE, MMM d').format(nextMeeting.date)} at ${nextMeeting.cls.startTime}.'
                        : 'No classes scheduled today.'),
                style: TextStyle(fontSize: 13, color: palette.inkMuted, height: 1.35),
              ),
            )
          else
            ...List.generate(todayClasses.length, (i) {
              final cls = todayClasses[i];
              final isLast = i == todayClasses.length - 1;
              final isOngoing = _isClassOngoingAt(cls, now);
              final hasEnded = nowMinutes >= cls.endMinutes;
              final isCurrentFocus = nextClass?.id == cls.id;
              final isCancelled = timetable.isClassCancelledOnDate(cls.id, now);
              final status = timetable.getAttendanceStatus(cls.id, now);
              final override = timetable.getOverrideForClass(cls.id, now);
              final hasRoomOverride =
                  override?.roomOverride != null && override!.roomOverride!.isNotEmpty;
              final room = override?.roomOverride ?? cls.room;
              final canRestoreOrCancel =
                  isCancelled || !timetable.hasClassOccurrenceStarted(cls.id, now, now);

              final Color nodeColor;
              if (isCancelled) {
                nodeColor = palette.amber;
              } else if (isCurrentFocus || isOngoing) {
                nodeColor = palette.emerald;
              } else if (hasEnded || status == AttendanceStatus.present) {
                nodeColor = palette.forest;
              } else {
                nodeColor = palette.border;
              }

              return IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Aligned Narrow Left Time Column
                    SizedBox(
                      width: timeColWidth,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              cls.startTime,
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                color: isCurrentFocus ? palette.emerald : palette.ink,
                                fontFeatures: const [FontFeature.tabularFigures()],
                              ),
                            ),
                            Text(
                              'to ${cls.endTime}',
                              style: TextStyle(
                                fontSize: 11,
                                color: palette.inkMuted,
                                fontFeatures: const [FontFeature.tabularFigures()],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Vertical Timeline Rail & Node
                    SizedBox(
                      width: 24,
                      child: Column(
                        children: [
                          Expanded(
                            child: i == 0
                                ? const SizedBox.shrink()
                                : Container(width: 1.5, color: palette.border),
                          ),
                          Container(
                            width: isCurrentFocus ? 13 : 10,
                            height: isCurrentFocus ? 13 : 10,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: (isCurrentFocus || hasEnded || isCancelled)
                                  ? nodeColor
                                  : palette.surface,
                              border: Border.all(
                                color: isCurrentFocus ? palette.lime : nodeColor,
                                width: isCurrentFocus ? 2.5 : 2,
                              ),
                            ),
                          ),
                          Expanded(
                            child: isLast
                                ? const SizedBox.shrink()
                                : Container(width: 1.5, color: palette.border),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                    // Subject + Room Card
                    Expanded(
                      child: Container(
                        margin: EdgeInsets.only(bottom: isLast ? 0 : 8),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        decoration: BoxDecoration(
                          color: isCurrentFocus
                              ? (palette.isDark
                                  ? palette.forestElevated.withValues(alpha: 0.45)
                                  : const Color(0xFFF3F8E4))
                              : palette.surfaceSubtle.withValues(alpha: 0.55),
                          borderRadius: BorderRadius.circular(13),
                          border: Border.all(
                            color: isCurrentFocus
                                ? (palette.isDark
                                    ? palette.lime.withValues(alpha: 0.38)
                                    : const Color(0xFFCBE384))
                                : palette.border,
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    cls.subjectName,
                                    style: TextStyle(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w700,
                                      color: palette.ink,
                                      decoration:
                                          isCancelled ? TextDecoration.lineThrough : null,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 4,
                                    crossAxisAlignment: WrapCrossAlignment.center,
                                    children: [
                                      if (room != null && room.isNotEmpty)
                                        Text.rich(
                                          TextSpan(
                                            children: [
                                              WidgetSpan(
                                                alignment: PlaceholderAlignment.middle,
                                                child: Padding(
                                                  padding: const EdgeInsets.only(right: 3),
                                                  child: Icon(
                                                    Icons.room_outlined,
                                                    size: 13,
                                                    color: hasRoomOverride
                                                        ? palette.amber
                                                        : palette.inkMuted,
                                                  ),
                                                ),
                                              ),
                                              TextSpan(
                                                text: hasRoomOverride
                                                    ? '$room (Changed)'
                                                    : room,
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  color: hasRoomOverride
                                                      ? palette.amber
                                                      : palette.inkMuted,
                                                  fontWeight: hasRoomOverride
                                                      ? FontWeight.w700
                                                      : FontWeight.w500,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      if (isCancelled)
                                        _WordStatusBadge(
                                          label: 'Cancelled',
                                          bg: palette.amberSoft,
                                          fg: palette.amber,
                                        )
                                      else if (isOngoing)
                                        _WordStatusBadge(
                                          label: 'In progress',
                                          bg: palette.emeraldSoft,
                                          fg: palette.onEmeraldSoft,
                                        )
                                      else if (isCurrentFocus)
                                        _WordStatusBadge(
                                          label: 'Up next',
                                          bg: palette.emeraldSoft,
                                          fg: palette.onEmeraldSoft,
                                        )
                                      else if (status == AttendanceStatus.present)
                                        _WordStatusBadge(
                                          label: 'Present',
                                          bg: palette.emeraldSoft,
                                          fg: palette.onEmeraldSoft,
                                        )
                                      else if (status == AttendanceStatus.absent)
                                        _WordStatusBadge(
                                          label: 'Absent',
                                          bg: palette.crimsonSoft,
                                          fg: palette.crimson,
                                        )
                                      else if (hasEnded)
                                        _WordStatusBadge(
                                          label: 'Ended',
                                          bg: palette.surface,
                                          fg: palette.inkMuted,
                                        ),
                                      if (cls.isLab)
                                        _WordStatusBadge(
                                          label: 'Lab',
                                          bg: palette.surface,
                                          fg: palette.inkMuted,
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            if (canRestoreOrCancel) ...[
                              const SizedBox(width: 4),
                              Semantics(
                                button: true,
                                label: isCancelled
                                    ? 'Restore ${cls.subjectName}'
                                    : 'Cancel ${cls.subjectName} for today',
                                child: IconButton(
                                  constraints:
                                      const BoxConstraints(minWidth: 42, minHeight: 42),
                                  tooltip: isCancelled ? 'Restore class' : 'Cancel today',
                                  icon: Icon(
                                    isCancelled
                                        ? Icons.restore_rounded
                                        : Icons.event_busy_outlined,
                                    size: 18,
                                    color:
                                        isCancelled ? palette.emerald : palette.inkMuted,
                                  ),
                                  onPressed: () async {
                                    if (isCancelled) {
                                      await timetable.restoreCancelledClass(
                                          classId: cls.id, date: now);
                                    } else {
                                      await timetable.recordClassAttendance(
                                        classId: cls.id,
                                        date: now,
                                        newStatus: AttendanceStatus.cancelled,
                                        attendanceProvider: attendance,
                                        currentTime: now,
                                      );
                                    }
                                  },
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }

  /// Attendance summary card with custom radial gauge ring + recorded subject bars
  /// on desktop and compact horizontal gauge strip on 390x844 phone. No forecasting.
  Widget _buildAttendanceSummaryCard({
    required BuildContext context,
    required EngiPalette palette,
    required AttendanceProvider attendance,
    required bool isCompact,
  }) {
    final totalAttended = attendance.totalAttendedSum;
    final totalConducted = attendance.totalClassesSum;
    final hasRecords = totalConducted > 0;
    final pct = hasRecords ? attendance.overallPercentage : 0.0;
    final pctLabel = pct == pct.roundToDouble()
        ? '${pct.round()}%'
        : '${pct.toStringAsFixed(1)}%';
    final metTarget = attendance.overallPercentage >= attendance.targetPercentage;
    final List<SubjectAttendanceModel> subjectsPreview = attendance.subjectAttendances
        .where((s) => s.totalClasses > 0)
        .take(3)
        .toList();

    final viewAttendanceBtn = Semantics(
      button: true,
      label: 'View attendance',
      child: TextButton.icon(
        style: TextButton.styleFrom(
          minimumSize: Size(48, isCompact ? 30 : 42),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        ),
        onPressed: () => _openAttendance(context),
        icon: const Icon(Icons.arrow_forward_rounded, size: 15),
        label: const Text('View attendance'),
      ),
    );

    final gaugeColor = !hasRecords
        ? palette.inkMuted
        : (metTarget ? palette.emerald : palette.crimson);

    final ringGauge = SizedBox(
      width: isCompact ? 38 : 74,
      height: isCompact ? 38 : 74,
      child: CustomPaint(
        painter: _AttendanceArcPainter(
          fraction: hasRecords ? (pct / 100.0).clamp(0.0, 1.0) : 0.0,
          targetFraction: (attendance.targetPercentage / 100.0).clamp(0.0, 1.0),
          activeColor: gaugeColor,
          trackColor: palette.surfaceSubtle,
          targetTickColor: palette.inkMuted.withValues(alpha: 0.45),
          strokeWidth: isCompact ? 4.5 : 7.0,
        ),
        child: Center(
          child: !hasRecords
              ? Text(
                  '–',
                  style: TextStyle(
                    fontSize: isCompact ? 13 : 16,
                    fontWeight: FontWeight.w800,
                    color: palette.inkMuted,
                  ),
                )
              : isCompact
                  ? Icon(
                      metTarget
                          ? Icons.check_rounded
                          : Icons.priority_high_rounded,
                      size: 17,
                      color: gaugeColor,
                    )
                  : Text(
                      pctLabel,
                      style: TextStyle(
                        fontSize: 16.5,
                        fontWeight: FontWeight.w800,
                        color: palette.ink,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
        ),
      ),
    );

    return Container(
      padding: EdgeInsets.all(isCompact ? 9 : 18),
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
                  'Attendance',
                  style: EGTypography.serif(
                    fontSize: isCompact ? 15.5 : 19,
                    fontWeight: FontWeight.w700,
                    color: palette.ink,
                  ),
                ),
              ),
              viewAttendanceBtn,
            ],
          ),
          if (!hasRecords) ...[
            const SizedBox(height: 4),
            Row(
              children: [
                ringGauge,
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    isCompact
                        ? 'No attendance recorded yet • Target ${attendance.targetPercentage.toInt()}%'
                        : 'No attendance recorded yet — add your subjects or record Today’s classes to track your ${attendance.targetPercentage.toInt()}% target.',
                    style: TextStyle(
                      fontSize: 12.5,
                      color: palette.inkMuted,
                      height: 1.35,
                    ),
                  ),
                ),
              ],
            ),
          ] else ...[
            SizedBox(height: isCompact ? 2 : 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                ringGauge,
                SizedBox(width: isCompact ? 10 : 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          if (isCompact) ...[
                            Text(
                              pctLabel,
                              style: TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.6,
                                color: palette.ink,
                                fontFeatures: const [FontFeature.tabularFigures()],
                              ),
                            ),
                            Text(
                              '$totalAttended/$totalConducted',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: palette.inkMuted,
                                fontFeatures: const [FontFeature.tabularFigures()],
                              ),
                            ),
                          ] else ...[
                            Text(
                              '$totalAttended / $totalConducted classes',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.5,
                                color: palette.ink,
                                fontFeatures: const [FontFeature.tabularFigures()],
                              ),
                            ),
                          ],
                          _WordStatusBadge(
                            label: metTarget
                                ? (isCompact
                                    ? 'On target'
                                    : 'On target (${attendance.targetPercentage.toInt()}%)')
                                : 'Below ${attendance.targetPercentage.toInt()}%',
                            bg: metTarget ? palette.emeraldSoft : palette.crimsonSoft,
                            fg: metTarget ? palette.onEmeraldSoft : palette.crimson,
                          ),
                        ],
                      ),
                      if (!isCompact) ...[
                        const SizedBox(height: 4),
                        Text(
                          'Student-entered recorded totals across ${attendance.subjectAttendances.length} subjects',
                          style: TextStyle(fontSize: 11.5, color: palette.inkMuted),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            if (!isCompact && subjectsPreview.isNotEmpty) ...[
              const SizedBox(height: 12),
              Divider(height: 1, color: palette.border),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: subjectsPreview.map((sub) {
                  final subPct = sub.percentage;
                  final subOk = subPct >= attendance.targetPercentage;
                  final shortSub = sub.subjectName.split(' ').take(2).join(' ');
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: palette.surfaceSubtle,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: palette.border),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 7,
                          height: 7,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: subOk ? palette.emerald : palette.amber,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          shortSub,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: palette.ink,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '${subPct.toStringAsFixed(0)}%',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                            color: subOk ? palette.emerald : palette.amber,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ],
          ],
        ],
      ),
    );
  }

  Widget _buildDeadlinesCard({
    required BuildContext context,
    required EngiPalette palette,
    required DateTime now,
    required TimetableProvider timetable,
    required List<DeadlineModel> deadlines,
    required bool hasHeroDeadline,
    required bool hasAnyDeadlines,
  }) {
    final heading = hasHeroDeadline ? 'More Deadlines' : 'Deadlines';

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
          Row(
            children: [
              Expanded(
                child: Text(
                  heading,
                  style: EGTypography.serif(
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                    color: palette.ink,
                  ),
                ),
              ),
              TextButton.icon(
                style: TextButton.styleFrom(
                  minimumSize: const Size(48, 42),
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                ),
                onPressed: () => _openDeadlines(context),
                icon: const Icon(Icons.add_rounded, size: 17),
                label: const Text('Manage'),
              ),
            ],
          ),
          const SizedBox(height: 6),
          if (deadlines.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      hasAnyDeadlines
                          ? 'Your next deadline is highlighted at the top.'
                          : 'No unfinished deadlines.',
                      style: TextStyle(fontSize: 13, color: palette.inkMuted),
                    ),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton(
                    style: OutlinedButton.styleFrom(minimumSize: const Size(48, 42)),
                    onPressed: () => _openDeadlines(context),
                    child: const Text('Add deadline'),
                  ),
                ],
              ),
            )
          else
            ...List.generate(deadlines.length, (i) {
              final d = deadlines[i];
              final isOverdue = d.isOverdue(now);
              final hoursLeft = d.dueDate.difference(now).inHours;
              final isApproaching = !isOverdue && hoursLeft <= 48;
              final IconData typeIcon = switch (d.type) {
                DeadlineType.lab => Icons.science_outlined,
                DeadlineType.exam => Icons.quiz_outlined,
                DeadlineType.project => Icons.layers_outlined,
                DeadlineType.assignment || DeadlineType.other =>
                  Icons.assignment_outlined,
              };
              final Color badgeTint = d.type == DeadlineType.exam
                  ? palette.amber
                  : (d.type == DeadlineType.lab ? palette.emerald : palette.forest);
              final Color badgeBg = d.type == DeadlineType.exam
                  ? palette.amberSoft
                  : palette.emeraldSoft;

              return Container(
                margin: EdgeInsets.only(bottom: i == deadlines.length - 1 ? 0 : 8),
                decoration: BoxDecoration(
                  color: palette.surfaceSubtle.withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(13),
                  border: Border.all(
                    color: isOverdue
                        ? palette.crimson.withValues(alpha: 0.35)
                        : (isApproaching
                            ? palette.amber.withValues(alpha: 0.35)
                            : palette.border),
                  ),
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(13),
                  onTap: () => _openDeadlines(context, highlightedId: d.id),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Semantics(
                          label: 'Mark ${d.title} completed',
                          checked: d.isCompleted,
                          child: SizedBox(
                            width: 40,
                            height: 40,
                            child: Center(
                              child: Checkbox(
                                value: d.isCompleted,
                                activeColor: palette.forest,
                                onChanged: (_) => timetable.toggleDeadline(d.id),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 2),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      d.title,
                                      style: TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w700,
                                        color: palette.ink,
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  if (d.hasActiveReminder) ...[
                                    const SizedBox(width: 6),
                                    Icon(
                                      Icons.notifications_active_outlined,
                                      size: 14,
                                      color: palette.emerald,
                                    ),
                                  ],
                                ],
                              ),
                              const SizedBox(height: 5),
                              Wrap(
                                spacing: 6,
                                runSpacing: 4,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 7, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: badgeBg,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(typeIcon, size: 11, color: badgeTint),
                                        const SizedBox(width: 4),
                                        Text(
                                          d.type.displayName,
                                          style: TextStyle(
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.w700,
                                            color: badgeTint,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (d.subjectName.isNotEmpty)
                                    Text(
                                      d.subjectName,
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w600,
                                        color: palette.inkMuted,
                                      ),
                                    ),
                                  Text(
                                    d.formattedDueDate,
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      color: isOverdue
                                          ? palette.crimson
                                          : (isApproaching
                                              ? palette.amber
                                              : palette.inkMuted),
                                      fontWeight: (isOverdue || isApproaching)
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                    ),
                                  ),
                                  if (isOverdue)
                                    _WordStatusBadge(
                                      label: 'Overdue',
                                      bg: palette.crimsonSoft,
                                      fg: palette.crimson,
                                    )
                                  else if (isApproaching)
                                    _WordStatusBadge(
                                      label: 'Due soon',
                                      bg: palette.amberSoft,
                                      fg: palette.amber,
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }

  /// Cohesive Study & Academic Pulse card giving students next study recommendation
  /// + direct 1-tap access to CGPA, AI Tutor, and DSA Track.
  Widget _buildAcademicPulseCard({
    required BuildContext context,
    required EngiPalette palette,
    required LearningProvider learning,
    required ExamSprintProvider sprintProvider,
    required CgpaProvider cgpa,
    required _StudyPulseChoice? choice,
    required bool isWideDesktop,
  }) {
    final task = choice?.revisionTask;
    final subject = choice?.subject;
    final topic = choice?.topic;

    return Container(
      padding: EdgeInsets.all(isWideDesktop ? 18 : 16),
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
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 6,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: palette.emeraldSoft,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  task != null ? 'REVISION SPRINT' : 'NEXT TO STUDY',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.6,
                    color: palette.onEmeraldSoft,
                  ),
                ),
              ),
              if (task == null)
                Text(
                  '${(learning.overallProgress * 100).round()}% syllabus',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: palette.inkMuted,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          if (task != null)
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        task.topicName,
                        style: EGTypography.serif(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: palette.ink,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${task.subjectName} • ${task.estimatedMinutes} min revision',
                        style: TextStyle(fontSize: 12.5, color: palette.inkMuted),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: palette.forest,
                    foregroundColor: palette.lime,
                    minimumSize: const Size(48, 42),
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                  ),
                  icon: const Icon(Icons.bolt_rounded, size: 16),
                  label: const Text('Open sprint'),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ExamSprintDetailScreen(planId: task.planId),
                      ),
                    );
                  },
                ),
              ],
            )
          else if (subject != null)
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        topic != null ? topic.title : subject.name,
                        style: EGTypography.serif(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: palette.ink,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        topic != null
                            ? '${subject.name} • Next curriculum topic'
                            : '${subject.code} • Continue module',
                        style: TextStyle(fontSize: 12.5, color: palette.inkMuted),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: palette.forest,
                    foregroundColor: palette.lime,
                    minimumSize: const Size(48, 42),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => topic != null
                            ? TopicDetailScreen(subjectId: subject.id, topic: topic)
                            : SubjectDetailScreen(subject: subject),
                      ),
                    );
                  },
                  child: const Text('Study now'),
                ),
              ],
            )
          else
            Text(
              'Explore subjects, DSA tracks, and AI Tutor shortcuts below.',
              style: TextStyle(fontSize: 13, color: palette.inkMuted),
            ),
          const SizedBox(height: 12),
          Divider(height: 1, color: palette.border),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _QuickToolChip(
                palette: palette,
                icon: Icons.calculate_outlined,
                label: 'CGPA ${cgpa.overallCgpa.toStringAsFixed(2)}',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const CgpaCalculatorScreen()),
                ),
              ),
              _QuickToolChip(
                palette: palette,
                icon: Icons.psychology_outlined,
                label: 'AI Tutor',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AiAssistantScreen()),
                ),
              ),
              _QuickToolChip(
                palette: palette,
                icon: Icons.code_rounded,
                label: 'DSA Track',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const DsaLearningScreen()),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _handleClassAttendance({
    required BuildContext context,
    required TimetableClassModel cls,
    required DateTime now,
    required AttendanceStatus newStatus,
    required TimetableProvider timetable,
    required AttendanceProvider attendance,
  }) async {
    try {
      await timetable.recordClassAttendance(
        classId: cls.id,
        date: now,
        newStatus: newStatus,
        attendanceProvider: attendance,
        currentTime: now,
      );
      if (!context.mounted) return;
      final label = switch (newStatus) {
        AttendanceStatus.present => 'Recorded Present for ${cls.subjectName}',
        AttendanceStatus.absent => 'Recorded Absent for ${cls.subjectName}',
        AttendanceStatus.cancelled =>
          'Marked ${cls.subjectName} cancelled for today',
        AttendanceStatus.unrecorded => 'Cleared status for ${cls.subjectName}',
      };
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(label), duration: const Duration(seconds: 2)),
      );
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString().replaceAll('ArgumentError: ', '')),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  bool _isClassOngoingAt(TimetableClassModel cls, DateTime now) {
    if (now.weekday != cls.weekday) return false;
    final nowMinutes = now.hour * 60 + now.minute;
    return nowMinutes >= cls.startMinutes && nowMinutes < cls.endMinutes;
  }

  _NextScheduledMeeting? _findNextScheduledMeeting(
    TimetableProvider timetable,
    DateTime from,
  ) {
    final baseDay = DateTime(from.year, from.month, from.day);
    for (int offset = 1; offset <= 7; offset++) {
      final candidateDate = baseDay.add(Duration(days: offset));
      final classes = timetable.getClassesForDate(candidateDate);
      for (final cls in classes) {
        if (!timetable.isClassCancelledOnDate(cls.id, candidateDate)) {
          return _NextScheduledMeeting(date: candidateDate, cls: cls);
        }
      }
    }
    return null;
  }

  _StudyPulseChoice? _pickStudyChoice({
    required ExamSprintProvider sprintProvider,
    required LearningProvider learning,
    required String? excludedTaskId,
  }) {
    RevisionTaskItem? unusedTask;
    DateTime? earliestExam;
    for (final plan in sprintProvider.allPlans) {
      if (plan.isCompleted) continue;
      for (final task in plan.tasks) {
        if (!task.isCompleted && task.id != excludedTaskId) {
          if (earliestExam == null || plan.examDate.isBefore(earliestExam)) {
            earliestExam = plan.examDate;
            unusedTask = task;
          }
          break;
        }
      }
    }
    if (unusedTask != null) {
      return _StudyPulseChoice(revisionTask: unusedTask);
    }
    for (final subject in learning.subjects) {
      for (final topic in subject.topics) {
        if (!topic.isCompleted) {
          return _StudyPulseChoice(subject: subject, topic: topic);
        }
      }
    }
    if (learning.subjects.isNotEmpty) {
      return _StudyPulseChoice(subject: learning.subjects.first);
    }
    return null;
  }

  Widget _buildRecordedStatusPill({
    required EngiPalette palette,
    required AttendanceStatus status,
  }) {
    final String label;
    final Color bg;
    final Color fg;
    switch (status) {
      case AttendanceStatus.present:
        label = 'Recorded: Present';
        bg = palette.lime;
        fg = palette.onLime;
        break;
      case AttendanceStatus.absent:
        label = 'Recorded: Absent';
        bg = const Color(0xFFFCA5A5);
        fg = const Color(0xFF450A0A);
        break;
      case AttendanceStatus.cancelled:
        label = 'Cancelled today';
        bg = palette.amberSoft;
        fg = palette.amber;
        break;
      case AttendanceStatus.unrecorded:
        return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: fg),
      ),
    );
  }
}

class _HeroTelemetryGlassCard extends StatelessWidget {
  final EngiPalette palette;
  final String eyebrow;
  final String title;
  final String subtitle;
  final double progress;
  final String progressLabel;

  const _HeroTelemetryGlassCard({
    required this.palette,
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    required this.progress,
    required this.progressLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0xFF09251F).withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: palette.lime.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                eyebrow,
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.8,
                  color: palette.lime,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                title,
                style: EGTypography.serif(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: palette.onForest,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 12,
                  height: 1.4,
                  color: palette.onForestMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: progress.clamp(0.0, 1.0),
                  minHeight: 6,
                  backgroundColor: palette.forestBorder.withValues(alpha: 0.55),
                  valueColor: AlwaysStoppedAnimation<Color>(palette.lime),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                progressLabel,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: palette.onForestMuted,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CollegeQuickFilterChip extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _CollegeQuickFilterChip({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFF08241E).withValues(alpha: 0.72),
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: const Color(0xFFDDF396).withValues(alpha: 0.3)),
          ),
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: Color(0xFFF8F6EF),
            ),
          ),
        ),
      ),
    );
  }
}

class _QuickToolChip extends StatelessWidget {
  final EngiPalette palette;
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _QuickToolChip({
    required this.palette,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: palette.surfaceSubtle,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: palette.border),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 15, color: palette.forest),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: palette.ink,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AttendanceArcPainter extends CustomPainter {
  final double fraction;
  final double targetFraction;
  final Color activeColor;
  final Color trackColor;
  final Color targetTickColor;
  final double strokeWidth;

  const _AttendanceArcPainter({
    required this.fraction,
    required this.targetFraction,
    required this.activeColor,
    required this.trackColor,
    required this.targetTickColor,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final activePaint = Paint()
      ..color = activeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(rect, -math.pi / 2, math.pi * 2, false, trackPaint);
    if (fraction > 0) {
      canvas.drawArc(
        rect,
        -math.pi / 2,
        math.pi * 2 * fraction.clamp(0.0, 1.0),
        false,
        activePaint,
      );
    }

    // Subtle target threshold tick mark
    final angle = -math.pi / 2 + math.pi * 2 * targetFraction.clamp(0.0, 1.0);
    final inner = Offset(
      center.dx + (radius - strokeWidth * 0.7) * math.cos(angle),
      center.dy + (radius - strokeWidth * 0.7) * math.sin(angle),
    );
    final outer = Offset(
      center.dx + (radius + strokeWidth * 0.7) * math.cos(angle),
      center.dy + (radius + strokeWidth * 0.7) * math.sin(angle),
    );
    canvas.drawLine(
      inner,
      outer,
      Paint()
        ..color = targetTickColor
        ..strokeWidth = 1.6
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _AttendanceArcPainter oldDelegate) {
    return fraction != oldDelegate.fraction ||
        targetFraction != oldDelegate.targetFraction ||
        activeColor != oldDelegate.activeColor ||
        trackColor != oldDelegate.trackColor;
  }
}

class _ArchitecturalBlueprintPainter extends CustomPainter {
  final Color lineColor;
  final Color accentColor;

  const _ArchitecturalBlueprintPainter({
    required this.lineColor,
    required this.accentColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = lineColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.05;

    final subtleStroke = Paint()
      ..color = accentColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;

    const step = 26.0;
    final gridLeft = size.width * 0.42;
    for (double x = gridLeft; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height * 0.75), subtleStroke);
    }
    for (double y = step; y < size.height * 0.75; y += step) {
      canvas.drawLine(Offset(gridLeft, y), Offset(size.width, y), subtleStroke);
    }

    final archCenter = Offset(size.width * 0.84, size.height * 0.38);
    canvas.drawCircle(archCenter, 78, stroke);
    canvas.drawCircle(archCenter, 50, subtleStroke);
    canvas.drawCircle(archCenter, 22, subtleStroke);
    canvas.drawArc(
      Rect.fromCircle(center: archCenter, radius: 112),
      math.pi * 0.6,
      math.pi * 0.95,
      false,
      stroke,
    );

    canvas.drawLine(
      Offset(archCenter.dx - 125, archCenter.dy),
      Offset(size.width, archCenter.dy),
      stroke,
    );
    canvas.drawLine(
      Offset(archCenter.dx, 0),
      Offset(archCenter.dx, size.height),
      subtleStroke,
    );
  }

  @override
  bool shouldRepaint(covariant _ArchitecturalBlueprintPainter oldDelegate) {
    return lineColor != oldDelegate.lineColor ||
        accentColor != oldDelegate.accentColor;
  }
}

class _HeroStatusBadge extends StatelessWidget {
  final Color dotColor;
  final Color textColor;
  final Color bgColor;
  final Color borderColor;
  final String label;
  final bool showDot;

  const _HeroStatusBadge({
    required this.dotColor,
    required this.textColor,
    required this.bgColor,
    required this.borderColor,
    required this.label,
    this.showDot = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showDot) ...[
            Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(shape: BoxShape.circle, color: dotColor),
            ),
            const SizedBox(width: 6),
          ],
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: textColor,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroAttendanceButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final Color activeBg;
  final Color activeFg;
  final Color inactiveBg;
  final Color inactiveFg;
  final Color borderColor;
  final bool compact;
  final String semanticsLabel;
  final VoidCallback onTap;

  const _HeroAttendanceButton({
    required this.label,
    required this.icon,
    required this.selected,
    required this.activeBg,
    required this.activeFg,
    required this.inactiveBg,
    required this.inactiveFg,
    required this.borderColor,
    required this.compact,
    required this.semanticsLabel,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bg = selected ? activeBg : inactiveBg;
    final fg = selected ? activeFg : inactiveFg;

    return Semantics(
      button: true,
      selected: selected,
      label: semanticsLabel,
      child: Material(
        color: bg,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onTap,
          child: Container(
            constraints: BoxConstraints(
              minHeight: compact ? 38 : 46,
              minWidth: 44,
            ),
            padding: EdgeInsets.symmetric(
              horizontal: compact ? 10 : 14,
              vertical: compact ? 5 : 8,
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: selected ? bg : borderColor),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: compact ? 15 : 17, color: fg),
                const SizedBox(width: 5),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: compact ? 12 : 13,
                    fontWeight: FontWeight.w700,
                    color: fg,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _WordStatusBadge extends StatelessWidget {
  final String label;
  final Color bg;
  final Color fg;

  const _WordStatusBadge({
    required this.label,
    required this.bg,
    required this.fg,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: fg),
      ),
    );
  }
}

class _NextScheduledMeeting {
  final DateTime date;
  final TimetableClassModel cls;

  const _NextScheduledMeeting({required this.date, required this.cls});
}

class _StudyPulseChoice {
  final RevisionTaskItem? revisionTask;
  final SubjectModel? subject;
  final TopicModel? topic;

  const _StudyPulseChoice({this.revisionTask, this.subject, this.topic});
}
