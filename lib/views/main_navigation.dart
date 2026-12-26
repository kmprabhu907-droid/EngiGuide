import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../app/app_theme.dart';
import '../models/reminder_model.dart';
import '../providers/exam_sprint_provider.dart';
import '../providers/reminder_provider.dart';
import '../providers/timetable_provider.dart';
import 'career/career_hub_screen.dart';
import 'college/college_explorer_screen.dart';
import 'home/home_dashboard.dart';
import 'learn/learn_hub_screen.dart';
import 'planner/planner_hub_screen.dart';
import 'tools/deadlines_manager_screen.dart';
import 'tools/exam_sprint_detail_screen.dart';

class MainNavigationShell extends StatefulWidget {
  final int initialIndex;
  final bool isUserSessionReady;

  const MainNavigationShell({
    super.key,
    this.initialIndex = 0,
    this.isUserSessionReady = true,
  });

  @override
  State<MainNavigationShell> createState() => _MainNavigationShellState();
}

class _MainNavigationShellState extends State<MainNavigationShell> {
  static const double _railBreakpoint = 720.0;

  late int _currentIndex;
  bool _isDispatchingReminder = false;

  final List<Widget> _screens = const [
    HomeDashboard(),
    PlannerHubScreen(),
    CollegeExplorerScreen(),
    LearnHubScreen(),
    CareerHubScreen(),
  ];

  static const List<NavigationDestination> _destinations = [
    NavigationDestination(
      icon: Icon(Icons.today_outlined),
      selectedIcon: Icon(Icons.today_rounded),
      label: 'Today',
    ),
    NavigationDestination(
      icon: Icon(Icons.calendar_month_outlined),
      selectedIcon: Icon(Icons.calendar_month_rounded),
      label: 'Planner',
    ),
    NavigationDestination(
      icon: Icon(Icons.account_balance_outlined),
      selectedIcon: Icon(Icons.account_balance_rounded),
      label: 'Colleges',
    ),
    NavigationDestination(
      icon: Icon(Icons.menu_book_outlined),
      selectedIcon: Icon(Icons.menu_book_rounded),
      label: 'Learn',
    ),
    NavigationDestination(
      icon: Icon(Icons.work_outline_rounded),
      selectedIcon: Icon(Icons.work_rounded),
      label: 'Career',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex.clamp(0, _screens.length - 1);
  }

  Future<void> _handlePendingReminderNavigation() async {
    if (!mounted || !widget.isUserSessionReady || _isDispatchingReminder) return;

    final reminderProvider = context.read<ReminderProvider>();
    if (!reminderProvider.hasPendingNavigation) return;

    _isDispatchingReminder = true;
    try {
      final payload = reminderProvider.consumePendingNavigation();
      final timetableProvider = context.read<TimetableProvider>();
      final examSprintProvider = context.read<ExamSprintProvider>();

      await timetableProvider.ensureLoaded();
      await examSprintProvider.ensureLoaded();

      if (!mounted) return;

      // Always land on Today tab and unwind any pushed dialogs/screens first.
      setState(() => _currentIndex = 0);
      Navigator.of(context).popUntil((route) => route.isFirst);

      if (payload == null) {
        return;
      }

      if (payload.userId != timetableProvider.activeUserId) {
        return;
      }

      if (payload.targetType == ReminderTargetType.deadline) {
        final deadline = timetableProvider.getDeadlineById(payload.itemId);
        if (deadline != null && mounted) {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => DeadlinesManagerScreen(
                highlightedDeadlineId: deadline.id,
              ),
            ),
          );
        } else if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Opened Today — that reminder item no longer exists.'),
            ),
          );
        }
      } else if (payload.targetType == ReminderTargetType.revisionTask) {
        final planId = payload.planId;
        final plan = planId != null ? examSprintProvider.getPlanById(planId) : null;
        final task = plan != null
            ? examSprintProvider.getTaskById(plan.id, payload.itemId)
            : null;

        if (plan != null && task != null && mounted) {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => ExamSprintDetailScreen(
                planId: plan.id,
                highlightedTaskId: task.id,
              ),
            ),
          );
        } else if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Opened Today — that revision session no longer exists.'),
            ),
          );
        }
      }
    } finally {
      _isDispatchingReminder = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = EngiPalette.of(context);
    final reminderProvider = context.watch<ReminderProvider>();

    if (widget.isUserSessionReady &&
        reminderProvider.hasPendingNavigation &&
        !_isDispatchingReminder) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _handlePendingReminderNavigation();
      });
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final useRail = constraints.maxWidth >= _railBreakpoint;
        final body = IndexedStack(
          index: _currentIndex,
          children: _screens,
        );

        if (useRail) {
          return Scaffold(
            body: Row(
              children: [
                NavigationRail(
                  selectedIndex: _currentIndex,
                  onDestinationSelected: (idx) => setState(() => _currentIndex = idx),
                  labelType: NavigationRailLabelType.all,
                  leading: Padding(
                    padding: const EdgeInsets.only(top: 12, bottom: 16),
                    child: Semantics(
                      label: 'EngiGuide',
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: palette.forest,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: palette.forestBorder),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          'E',
                          style: EGTypography.serif(
                            color: palette.lime,
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                  destinations: _destinations
                      .map(
                        (d) => NavigationRailDestination(
                          icon: d.icon,
                          selectedIcon: d.selectedIcon,
                          label: Text(d.label),
                        ),
                      )
                      .toList(),
                ),
                VerticalDivider(width: 1, thickness: 1, color: palette.border),
                Expanded(child: body),
              ],
            ),
          );
        }

        return Scaffold(
          body: body,
          bottomNavigationBar: Container(
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: palette.border, width: 1)),
            ),
            child: NavigationBar(
              selectedIndex: _currentIndex,
              onDestinationSelected: (idx) => setState(() => _currentIndex = idx),
              labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
              destinations: _destinations,
            ),
          ),
        );
      },
    );
  }
}
