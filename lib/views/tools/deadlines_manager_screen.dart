import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../app/app_theme.dart';
import '../../models/timetable_model.dart';
import '../../providers/exam_sprint_provider.dart';
import '../../providers/reminder_provider.dart';
import '../../providers/timetable_provider.dart';
import '../../widgets/reminder_controls.dart';
import 'exam_sprint_detail_screen.dart';
import 'exam_sprint_wizard_screen.dart';

class DeadlinesManagerScreen extends StatefulWidget {
  final String? highlightedDeadlineId;

  const DeadlinesManagerScreen({
    super.key,
    this.highlightedDeadlineId,
  });

  @override
  State<DeadlinesManagerScreen> createState() => _DeadlinesManagerScreenState();
}

class _DeadlinesManagerScreenState extends State<DeadlinesManagerScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final GlobalKey _highlightedItemKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    if (widget.highlightedDeadlineId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _focusHighlightedDeadline());
    }
  }

  void _focusHighlightedDeadline() {
    if (!mounted || widget.highlightedDeadlineId == null) return;
    final deadline =
        context.read<TimetableProvider>().getDeadlineById(widget.highlightedDeadlineId!);
    if (deadline == null) return;

    int targetTab = 0;
    if (deadline.isCompleted) {
      targetTab = 2;
    } else if (deadline.isOverdue(DateTime.now())) {
      targetTab = 1;
    }

    if (_tabController.index != targetTab) {
      _tabController.animateTo(targetTab);
    }

    Future.delayed(const Duration(milliseconds: 220), () {
      final ctx = _highlightedItemKey.currentContext;
      if (ctx != null && ctx.mounted) {
        Scrollable.ensureVisible(
          ctx,
          duration: const Duration(milliseconds: 300),
          alignment: 0.2,
        );
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  DateTime _defaultReminderTime(DateTime dueDate) {
    final now = DateTime.now();
    final oneHourBefore = dueDate.subtract(const Duration(hours: 1));
    if (oneHourBefore.isAfter(now)) return oneHourBefore;
    final fifteenMinsBefore = dueDate.subtract(const Duration(minutes: 15));
    if (fifteenMinsBefore.isAfter(now)) return fifteenMinsBefore;
    return now.add(const Duration(minutes: 10));
  }

  @override
  Widget build(BuildContext context) {
    final timetable = context.watch<TimetableProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final upcoming = timetable.getUpcomingDeadlines();
    final overdue = timetable.getOverdueDeadlines();
    final completed = timetable.getCompletedDeadlines();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Academic Deadlines & Exams'),
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(text: 'Upcoming (${upcoming.length})'),
            Tab(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Overdue'),
                  if (overdue.isNotEmpty) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(10)),
                      child: Text(
                        '${overdue.length}',
                        style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Tab(text: 'Completed (${completed.length})'),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline_rounded),
            tooltip: 'Add Deadline',
            onPressed: () => _showAddDeadlineDialog(context, timetable),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddDeadlineDialog(context, timetable),
        icon: const Icon(Icons.add_task_rounded),
        label: const Text('Add Deadline'),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildDeadlineList(
            context,
            upcoming,
            timetable,
            isDark,
            emptyMsg: 'No upcoming deadlines. You are all caught up!',
          ),
          _buildDeadlineList(
            context,
            overdue,
            timetable,
            isDark,
            emptyMsg: 'Great job! No overdue assignments or tasks.',
            isOverdueList: true,
          ),
          _buildDeadlineList(
            context,
            completed,
            timetable,
            isDark,
            emptyMsg: 'No completed deadlines yet.',
          ),
        ],
      ),
    );
  }

  Widget _buildDeadlineList(
    BuildContext context,
    List<DeadlineModel> list,
    TimetableProvider timetable,
    bool isDark, {
    required String emptyMsg,
    bool isOverdueList = false,
  }) {
    if (list.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                isOverdueList ? Icons.verified_rounded : Icons.task_alt_rounded,
                size: 56,
                color: isOverdueList ? Colors.green : AppColors.primaryBlue,
              ),
              const SizedBox(height: 16),
              Text(
                emptyMsg,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: () => _showAddDeadlineDialog(context, timetable),
                icon: const Icon(Icons.add_rounded),
                label: const Text('Add New Deadline'),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: list.length,
      itemBuilder: (context, index) {
        final d = list[index];
        final isOverdue = d.isOverdue(DateTime.now());
        final isHighlighted = widget.highlightedDeadlineId == d.id;

        Color typeColor;
        switch (d.type) {
          case DeadlineType.exam:
            typeColor = Colors.purple;
            break;
          case DeadlineType.lab:
            typeColor = AppColors.accentCyan;
            break;
          case DeadlineType.assignment:
            typeColor = AppColors.primaryBlue;
            break;
          case DeadlineType.project:
            typeColor = Colors.orange;
            break;
          case DeadlineType.other:
            typeColor = Colors.grey;
            break;
        }

        return Container(
          key: isHighlighted ? _highlightedItemKey : null,
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: isHighlighted
                ? AppColors.primaryBlue.withValues(alpha: isDark ? 0.16 : 0.06)
                : (isDark ? AppColors.darkSurface : Colors.white),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isHighlighted
                  ? AppColors.primaryBlue
                  : (isOverdue
                      ? Colors.red.withValues(alpha: 0.5)
                      : (d.isCompleted
                          ? Colors.green.withValues(alpha: 0.3)
                          : (isDark ? Colors.white12 : Colors.black12))),
              width: isHighlighted ? 2.0 : 1.0,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.04),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Checkbox(
                  value: d.isCompleted,
                  activeColor: Colors.green,
                  onChanged: (_) => timetable.toggleDeadline(d.id),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Wrap(
                            spacing: 6,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: typeColor.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  d.type.displayName,
                                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: typeColor),
                                ),
                              ),
                              if (isHighlighted)
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: AppColors.primaryBlue.withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: const Text(
                                    'From Reminder',
                                    style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.primaryBlue),
                                  ),
                                ),
                            ],
                          ),
                          if (isOverdue)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: Colors.red.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Text(
                                'Overdue',
                                style: TextStyle(color: Colors.red, fontSize: 10, fontWeight: FontWeight.bold),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        d.title,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          decoration: d.isCompleted ? TextDecoration.lineThrough : null,
                        ),
                      ),
                      if (d.subjectName.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          d.subjectName,
                          style: TextStyle(fontSize: 12, color: isDark ? Colors.white70 : Colors.black87),
                        ),
                      ],
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Icon(
                            Icons.calendar_today_rounded,
                            size: 12,
                            color: isOverdue ? Colors.red : (isDark ? Colors.white60 : Colors.black54),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            d.formattedDueDate,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: isOverdue ? FontWeight.bold : FontWeight.normal,
                              color: isOverdue ? Colors.red : (isDark ? Colors.white60 : Colors.black54),
                            ),
                          ),
                        ],
                      ),
                      if (d.reminderEnabled && d.reminderAt != null && !d.isCompleted) ...[
                        const SizedBox(height: 8),
                        ReminderBadgeChip(
                          reminderAt: d.reminderAt!,
                          onTap: () => _showAddDeadlineDialog(context, timetable, existing: d),
                        ),
                      ],
                      if (d.type == DeadlineType.exam) ...[
                        Builder(
                          builder: (btnCtx) {
                            final sprintProvider = btnCtx.watch<ExamSprintProvider>();
                            final plan = sprintProvider.getPlanForDeadline(d.id);

                            if (plan == null) {
                              return Padding(
                                padding: const EdgeInsets.only(top: 8.0),
                                child: InkWell(
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(builder: (_) => ExamSprintWizardScreen(deadline: d)),
                                    );
                                  },
                                  borderRadius: BorderRadius.circular(8),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                    decoration: BoxDecoration(
                                      color: Colors.purple.withValues(alpha: 0.12),
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(color: Colors.purple.withValues(alpha: 0.3)),
                                    ),
                                    child: const Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(Icons.rocket_launch_rounded, size: 13, color: Colors.purple),
                                        SizedBox(width: 6),
                                        Text(
                                          'Create revision plan',
                                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.purple),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            }

                            return Padding(
                              padding: const EdgeInsets.only(top: 8.0),
                              child: InkWell(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(builder: (_) => ExamSprintDetailScreen(planId: plan.id)),
                                  );
                                },
                                borderRadius: BorderRadius.circular(8),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: Colors.purple.withValues(alpha: 0.14),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: Colors.purple.withValues(alpha: 0.35)),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(Icons.bolt_rounded, size: 14, color: Colors.purple),
                                      const SizedBox(width: 5),
                                      Text(
                                        'Sprint: ${plan.completedTasksCount}/${plan.totalTasksCount} done (${(plan.completionPercentage * 100).toInt()}%)',
                                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.purple),
                                      ),
                                      const SizedBox(width: 4),
                                      const Icon(Icons.chevron_right, size: 13, color: Colors.purple),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  icon: const Icon(Icons.more_vert, size: 18),
                  onSelected: (val) {
                    if (val == 'edit' || val == 'reminder') {
                      _showAddDeadlineDialog(context, timetable, existing: d);
                    } else if (val == 'delete') {
                      timetable.deleteDeadline(d.id);
                    }
                  },
                  itemBuilder: (ctx) => [
                    const PopupMenuItem(value: 'edit', child: Text('Edit')),
                    PopupMenuItem(
                      value: 'reminder',
                      child: Text(d.reminderEnabled ? 'Edit Reminder' : 'Set Reminder'),
                    ),
                    const PopupMenuItem(value: 'delete', child: Text('Delete', style: TextStyle(color: Colors.red))),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showAddDeadlineDialog(
    BuildContext context,
    TimetableProvider timetable, {
    DeadlineModel? existing,
  }) {
    final titleCtrl = TextEditingController(text: existing?.title ?? '');
    final subjectCtrl = TextEditingController(text: existing?.subjectName ?? '');
    DateTime dueDate = existing?.dueDate ?? DateTime.now().add(const Duration(days: 3, hours: 2));
    DeadlineType type = existing?.type ?? DeadlineType.assignment;
    final String priority = existing?.priority ?? 'medium';
    bool reminderEnabled = existing?.reminderEnabled ?? false;
    DateTime reminderAt = existing?.reminderAt ?? _defaultReminderTime(dueDate);
    bool permissionDenied = false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (dialogCtx, setDialogState) {
          final isFutureReminder = reminderAt.isAfter(DateTime.now());

          return AlertDialog(
            title: Text(existing == null ? 'Add Deadline' : 'Edit Deadline'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: titleCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Title',
                      hintText: 'e.g. DBMS Lab Assignment 2',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: subjectCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Course / Subject',
                      hintText: 'e.g. DBMS',
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<DeadlineType>(
                    initialValue: type,
                    decoration: const InputDecoration(labelText: 'Deadline Category'),
                    items: DeadlineType.values
                        .map((t) => DropdownMenuItem(value: t, child: Text(t.displayName)))
                        .toList(),
                    onChanged: (val) {
                      if (val != null) setDialogState(() => type = val);
                    },
                  ),
                  const SizedBox(height: 12),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.calendar_today_rounded),
                    title: Text(
                      DateFormat('EEE, MMM d, y • h:mm a').format(dueDate),
                      style: const TextStyle(fontSize: 13),
                    ),
                    trailing: const Text('Pick Date', style: TextStyle(fontSize: 12, color: AppColors.primaryBlue)),
                    onTap: () async {
                      final pickedDate = await showDatePicker(
                        context: dialogCtx,
                        initialDate: dueDate,
                        firstDate: DateTime.now().subtract(const Duration(days: 30)),
                        lastDate: DateTime.now().add(const Duration(days: 365)),
                      );
                      if (pickedDate != null && dialogCtx.mounted) {
                        final pickedTime = await showTimePicker(
                          context: dialogCtx,
                          initialTime: TimeOfDay.fromDateTime(dueDate),
                        );
                        if (pickedTime != null && dialogCtx.mounted) {
                          setDialogState(() {
                            dueDate = DateTime(
                              pickedDate.year,
                              pickedDate.month,
                              pickedDate.day,
                              pickedTime.hour,
                              pickedTime.minute,
                            );
                          });
                        }
                      }
                    },
                  ),
                  const Divider(),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Local Reminder', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                    subtitle: Text(
                      reminderEnabled
                          ? 'Notify at scheduled reminder time'
                          : 'Optional alert before due date',
                      style: const TextStyle(fontSize: 11),
                    ),
                    value: reminderEnabled,
                    onChanged: (val) async {
                      if (val) {
                        final granted =
                            await dialogCtx.read<ReminderProvider>().ensurePermissionForUserAction();
                        if (!dialogCtx.mounted) return;
                        if (!granted) {
                          setDialogState(() {
                            reminderEnabled = false;
                            permissionDenied = true;
                          });
                          return;
                        }
                        if (!reminderAt.isAfter(DateTime.now())) {
                          reminderAt = _defaultReminderTime(dueDate);
                        }
                      }
                      setDialogState(() {
                        reminderEnabled = val;
                        permissionDenied = false;
                      });
                    },
                  ),
                  if (permissionDenied) ...[
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.amber.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.amber.withValues(alpha: 0.4)),
                      ),
                      child: const Text(
                        'Notification permission was denied. You can still save and manage deadlines in the planner without reminders.',
                        style: TextStyle(fontSize: 11, color: Colors.orange),
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                  if (reminderEnabled) ...[
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.notifications_active_outlined, color: AppColors.primaryBlue),
                      title: Text(
                        DateFormat('EEE, MMM d • h:mm a').format(reminderAt),
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                      ),
                      trailing: const Text('Pick Time', style: TextStyle(fontSize: 12, color: AppColors.primaryBlue)),
                      onTap: () async {
                        final pickedDate = await showDatePicker(
                          context: dialogCtx,
                          initialDate: reminderAt,
                          firstDate: DateTime.now().subtract(const Duration(days: 1)),
                          lastDate: DateTime.now().add(const Duration(days: 365)),
                        );
                        if (pickedDate == null || !dialogCtx.mounted) return;
                        final pickedTime = await showTimePicker(
                          context: dialogCtx,
                          initialTime: TimeOfDay.fromDateTime(reminderAt),
                        );
                        if (pickedTime == null || !dialogCtx.mounted) return;
                        setDialogState(() {
                          reminderAt = DateTime(
                            pickedDate.year,
                            pickedDate.month,
                            pickedDate.day,
                            pickedTime.hour,
                            pickedTime.minute,
                          );
                        });
                      },
                    ),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final preset in [
                          ('15m before', dueDate.subtract(const Duration(minutes: 15))),
                          ('1h before', dueDate.subtract(const Duration(hours: 1))),
                          ('1d before', dueDate.subtract(const Duration(days: 1))),
                        ])
                          if (preset.$2.isAfter(DateTime.now()))
                            ActionChip(
                              label: Text(preset.$1, style: const TextStyle(fontSize: 11)),
                              visualDensity: VisualDensity.compact,
                              onPressed: () {
                                setDialogState(() => reminderAt = preset.$2);
                              },
                            ),
                      ],
                    ),
                    if (!isFutureReminder)
                      const Padding(
                        padding: EdgeInsets.only(top: 6),
                        child: Text(
                          'Reminder time must be in the future.',
                          style: TextStyle(fontSize: 11, color: Colors.red),
                        ),
                      ),
                  ],
                ],
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
              ElevatedButton(
                onPressed: () {
                  final title = titleCtrl.text.trim();
                  if (title.isEmpty) return;

                  if (reminderEnabled && !reminderAt.isAfter(DateTime.now())) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Please pick a future reminder time or turn off reminder.')),
                    );
                    return;
                  }

                  final item = DeadlineModel(
                    id: existing?.id ?? 'dl_${DateTime.now().millisecondsSinceEpoch}',
                    title: title,
                    subjectName: subjectCtrl.text.trim(),
                    dueDate: dueDate,
                    type: type,
                    priority: priority,
                    isCompleted: existing?.isCompleted ?? false,
                    completedAt: existing?.completedAt,
                    reminderEnabled: reminderEnabled,
                    reminderAt: reminderEnabled ? reminderAt : null,
                  );

                  if (existing == null) {
                    timetable.addDeadline(item);
                  } else {
                    timetable.updateDeadline(item);
                    if (existing.type == DeadlineType.exam || item.type == DeadlineType.exam) {
                      context.read<ExamSprintProvider>().updateExamDate(item.id, item.dueDate);
                    }
                  }
                  Navigator.pop(ctx);
                },
                child: Text(existing == null ? 'Add Deadline' : 'Save Changes'),
              ),
            ],
          );
        },
      ),
    );
  }
}
