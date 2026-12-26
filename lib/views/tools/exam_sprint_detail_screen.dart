import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../app/app_theme.dart';
import '../../models/exam_sprint_model.dart';
import '../../providers/exam_sprint_provider.dart';
import '../../widgets/reminder_controls.dart';

class ExamSprintDetailScreen extends StatefulWidget {
  final String planId;
  final String? highlightedTaskId;

  const ExamSprintDetailScreen({
    super.key,
    required this.planId,
    this.highlightedTaskId,
  });

  @override
  State<ExamSprintDetailScreen> createState() => _ExamSprintDetailScreenState();
}

class _ExamSprintDetailScreenState extends State<ExamSprintDetailScreen> {
  final GlobalKey _highlightedTaskKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    if (widget.highlightedTaskId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Future.delayed(const Duration(milliseconds: 220), () {
          final ctx = _highlightedTaskKey.currentContext;
          if (ctx != null && ctx.mounted) {
            Scrollable.ensureVisible(
              ctx,
              duration: const Duration(milliseconds: 300),
              alignment: 0.2,
            );
          }
        });
      });
    }
  }

  Future<void> _launchResourceUrl(BuildContext context, String? urlString) async {
    if (urlString == null || urlString.isEmpty) return;
    try {
      final uri = Uri.parse(urlString);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Could not open resource: $urlString')),
          );
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error launching resource: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final sprintProvider = context.watch<ExamSprintProvider>();
    final plan = sprintProvider.getPlanById(widget.planId);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (plan == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Revision Plan')),
        body: const Center(
          child: Text('Revision plan not found or deleted.'),
        ),
      );
    }

    final now = DateTime.now();
    final todayKey = DateFormat('yyyy-MM-dd').format(now);
    final hasMissedTasks =
        plan.tasks.any((t) => !t.isCompleted && t.scheduledDateKey.compareTo(todayKey) < 0);

    // Group tasks by scheduledDateKey
    final Map<String, List<RevisionTaskItem>> groupedTasks = {};
    for (final task in plan.tasks) {
      groupedTasks.putIfAbsent(task.scheduledDateKey, () => []).add(task);
    }
    final sortedDateKeys = groupedTasks.keys.toList()..sort();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Exam Revision Sprint'),
        actions: [
          IconButton(
            icon: const Icon(Icons.sync_rounded),
            tooltip: 'Redistribute Missed Tasks',
            onPressed: () async {
              await sprintProvider.redistributeMissedTasks(plan.id);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Unfinished tasks redistributed across remaining days!')),
                );
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded),
            tooltip: 'Delete Sprint Plan',
            onPressed: () => _confirmDelete(context, sprintProvider, plan.id),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. SPRINT SUMMARY CARD
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.primaryBlue.withValues(alpha: isDark ? 0.35 : 0.15),
                    Colors.purple.withValues(alpha: isDark ? 0.25 : 0.08),
                  ],
                ),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.primaryBlue.withValues(alpha: 0.35)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.purple.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          plan.subjectName,
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.purple),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.amber.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${plan.daysUntilExam} days to exam',
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.amber),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    plan.examTitle,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Target Exam Date: ${DateFormat('EEE, MMM d, yyyy').format(plan.examDate)}',
                    style: TextStyle(fontSize: 12, color: isDark ? Colors.white70 : Colors.black87),
                  ),
                  const SizedBox(height: 14),

                  // Progress Bar
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Sprint Progress: ${plan.completedTasksCount}/${plan.totalTasksCount} tasks',
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        '${(plan.completionPercentage * 100).toInt()}%',
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primaryBlue),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: plan.completionPercentage,
                      minHeight: 8,
                      backgroundColor: isDark ? Colors.white12 : Colors.black12,
                      valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primaryBlue),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Daily Pace: ${plan.availableMinutesPerDay} min/day',
                        style: const TextStyle(fontSize: 11, color: Colors.grey),
                      ),
                      Text(
                        'Total: ${(plan.totalRequiredMinutes / 60).toStringAsFixed(1)} hrs',
                        style: const TextStyle(fontSize: 11, color: Colors.grey),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 2. MISSED TASKS REDISTRIBUTION ALERT (IF BEHIND SCHEDULE)
            if (hasMissedTasks) ...[
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF3D1F1F) : const Color(0xFFFEF2F2),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.red.withValues(alpha: 0.5)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.warning_amber_rounded, color: Colors.red, size: 24),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Missed Revision Detected',
                            style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.red),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'You missed earlier scheduled revision tasks. Tap to redistribute across remaining days without losing completed work.',
                            style: TextStyle(fontSize: 11, color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                        visualDensity: VisualDensity.compact,
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                      ),
                      onPressed: () async {
                        await sprintProvider.redistributeMissedTasks(plan.id);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Redistributed unfinished topics across remaining days!')),
                          );
                        }
                      },
                      child: const Text('Redistribute', style: TextStyle(fontSize: 11)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],

            // 3. DAILY REVISION TIMELINE
            const Text(
              'Revision Schedule & Learning Resources',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),

            ...sortedDateKeys.map((dateKey) {
              final tasksForDay = groupedTasks[dateKey] ?? [];
              final parsedDate = DateTime.tryParse(dateKey) ?? DateTime.now();
              final isToday = dateKey == todayKey;
              final isPast = dateKey.compareTo(todayKey) < 0;

              String dayLabel;
              if (isToday) {
                dayLabel = 'Today (${DateFormat('MMM d').format(parsedDate)})';
              } else if (parsedDate.difference(now).inDays == 0 && parsedDate.day == now.day + 1) {
                dayLabel = 'Tomorrow (${DateFormat('MMM d').format(parsedDate)})';
              } else if (isPast) {
                dayLabel = '${DateFormat('EEEE, MMM d').format(parsedDate)} (Past)';
              } else {
                dayLabel = DateFormat('EEEE, MMM d').format(parsedDate);
              }

              return Container(
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkSurface : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isToday
                        ? AppColors.primaryBlue
                        : (isDark ? Colors.white12 : Colors.black12),
                    width: isToday ? 1.5 : 1.0,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Day Header
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: isToday
                            ? AppColors.primaryBlue.withValues(alpha: 0.12)
                            : (isDark ? Colors.white.withValues(alpha: 0.05) : Colors.grey.withValues(alpha: 0.1)),
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(15),
                          topRight: Radius.circular(15),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Icon(
                                isToday ? Icons.stars_rounded : Icons.calendar_today_rounded,
                                size: 14,
                                color: isToday ? AppColors.primaryBlue : Colors.grey,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                dayLabel,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: isToday ? AppColors.primaryBlue : (isDark ? Colors.white : Colors.black87),
                                ),
                              ),
                            ],
                          ),
                          Text(
                            '${tasksForDay.fold<int>(0, (s, t) => s + t.estimatedMinutes)} mins',
                            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.grey),
                          ),
                        ],
                      ),
                    ),

                    // Tasks inside this day
                    ...tasksForDay.map((task) {
                      final isHighlighted = widget.highlightedTaskId == task.id;
                      Color priorityColor;
                      if (task.priority == 'high') {
                        priorityColor = Colors.red;
                      } else if (task.priority == 'medium') {
                        priorityColor = Colors.orange;
                      } else {
                        priorityColor = Colors.green;
                      }

                      return Container(
                        key: isHighlighted ? _highlightedTaskKey : null,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: isHighlighted
                              ? Colors.purple.withValues(alpha: isDark ? 0.2 : 0.07)
                              : null,
                          border: isHighlighted
                              ? Border.all(color: Colors.purple, width: 1.8)
                              : Border(
                                  bottom: BorderSide(
                                    color: isDark ? Colors.white10 : Colors.black12.withValues(alpha: 0.4),
                                  ),
                                ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (isHighlighted)
                              Padding(
                                padding: const EdgeInsets.only(left: 12, bottom: 4),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: Colors.purple.withValues(alpha: 0.18),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: const Text(
                                    'Opened from Reminder',
                                    style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.purple),
                                  ),
                                ),
                              ),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Checkbox(
                                  value: task.isCompleted,
                                  activeColor: Colors.green,
                                  onChanged: (_) {
                                    sprintProvider.toggleTaskCompleted(plan.id, task.id);
                                  },
                                ),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        task.topicName,
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          decoration: task.isCompleted ? TextDecoration.lineThrough : null,
                                          color: task.isCompleted ? Colors.grey : null,
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                      Row(
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                                            decoration: BoxDecoration(
                                              color: priorityColor.withValues(alpha: 0.15),
                                              borderRadius: BorderRadius.circular(4),
                                            ),
                                            child: Text(
                                              task.priority.toUpperCase(),
                                              style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: priorityColor),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Text(
                                            '${task.estimatedMinutes} mins revision',
                                            style: const TextStyle(fontSize: 11, color: Colors.grey),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                if (!task.isCompleted)
                                  IconButton(
                                    icon: Icon(
                                      task.reminderEnabled
                                          ? Icons.notifications_active_rounded
                                          : Icons.notifications_none_rounded,
                                      size: 19,
                                      color: task.reminderEnabled ? AppColors.primaryBlue : Colors.grey,
                                    ),
                                    tooltip: task.reminderEnabled ? 'Edit Session Reminder' : 'Set Session Reminder',
                                    onPressed: () {
                                      showRevisionTaskReminderDialog(
                                        context: context,
                                        planId: plan.id,
                                        task: task,
                                      );
                                    },
                                  ),
                                PopupMenuButton<String>(
                                  icon: const Icon(Icons.more_vert, size: 18),
                                  onSelected: (val) {
                                    if (val == 'done') {
                                      sprintProvider.toggleTaskCompleted(plan.id, task.id);
                                    } else if (val == 'reschedule') {
                                      sprintProvider.rescheduleTask(plan.id, task.id);
                                    } else if (val == 'reminder') {
                                      showRevisionTaskReminderDialog(
                                        context: context,
                                        planId: plan.id,
                                        task: task,
                                      );
                                    }
                                  },
                                  itemBuilder: (ctx) => [
                                    PopupMenuItem(
                                      value: 'done',
                                      child: Text(task.isCompleted ? 'Mark Pending' : 'Mark Done'),
                                    ),
                                    if (!task.isCompleted)
                                      PopupMenuItem(
                                        value: 'reminder',
                                        child: Text(task.reminderEnabled ? 'Edit Reminder' : 'Set Reminder'),
                                      ),
                                    const PopupMenuItem(
                                      value: 'reschedule',
                                      child: Text('Reschedule (+1 Day)'),
                                    ),
                                  ],
                                ),
                              ],
                            ),

                            if (task.reminderEnabled && task.reminderAt != null && !task.isCompleted)
                              Padding(
                                padding: const EdgeInsets.only(left: 48, top: 4, bottom: 2),
                                child: ReminderBadgeChip(
                                  reminderAt: task.reminderAt!,
                                  onTap: () {
                                    showRevisionTaskReminderDialog(
                                      context: context,
                                      planId: plan.id,
                                      task: task,
                                    );
                                  },
                                ),
                              ),

                            // Matched Resource Link Chip
                            if (task.resourceUrl != null && task.resourceUrl!.isNotEmpty) ...[
                              Padding(
                                padding: const EdgeInsets.only(left: 48, top: 4, bottom: 4),
                                child: InkWell(
                                  onTap: () => _launchResourceUrl(context, task.resourceUrl),
                                  borderRadius: BorderRadius.circular(8),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: AppColors.primaryBlue.withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(color: AppColors.primaryBlue.withValues(alpha: 0.25)),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(Icons.menu_book_rounded, size: 13, color: AppColors.primaryBlue),
                                        const SizedBox(width: 5),
                                        Flexible(
                                          child: Text(
                                            task.resourceTitle ?? 'Study Resource',
                                            style: const TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.bold,
                                              color: AppColors.primaryBlue,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                        const SizedBox(width: 4),
                                        const Icon(Icons.open_in_new_rounded, size: 11, color: AppColors.primaryBlue),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context, ExamSprintProvider provider, String planId) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Sprint Plan?'),
        content: const Text('Are you sure you want to delete this revision plan? Your exam deadline will remain saved.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
            onPressed: () {
              provider.deletePlan(planId);
              Navigator.pop(ctx);
              Navigator.pop(context);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
