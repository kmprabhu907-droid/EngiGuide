import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../app/app_theme.dart';
import '../models/exam_sprint_model.dart';
import '../providers/exam_sprint_provider.dart';
import '../providers/reminder_provider.dart';

/// Compact badge displaying a scheduled reminder timestamp or quick trigger.
class ReminderBadgeChip extends StatelessWidget {
  final DateTime reminderAt;
  final VoidCallback? onTap;

  const ReminderBadgeChip({
    super.key,
    required this.reminderAt,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final label = DateFormat('MMM d • h:mm a').format(reminderAt);
    final isPast = !reminderAt.isAfter(DateTime.now());
    final color = isPast ? Colors.grey : AppColors.primaryBlue;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withValues(alpha: 0.25)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isPast ? Icons.notifications_paused_outlined : Icons.notifications_active_outlined,
              size: 12,
              color: color,
            ),
            const SizedBox(width: 4),
            Text(
              isPast ? 'Passed ($label)' : 'Reminder: $label',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Shared modal dialog for enabling/editing a local reminder on an Exam Sprint session.
Future<void> showRevisionTaskReminderDialog({
  required BuildContext context,
  required String planId,
  required RevisionTaskItem task,
}) async {
  final sprintProvider = context.read<ExamSprintProvider>();
  final reminderProvider = context.read<ReminderProvider>();

  final taskDate = DateTime.tryParse(task.scheduledDateKey) ?? DateTime.now();
  final defaultAt = DateTime(taskDate.year, taskDate.month, taskDate.day, 19, 0);
  DateTime selectedAt = task.reminderAt ??
      (defaultAt.isAfter(DateTime.now())
          ? defaultAt
          : DateTime.now().add(const Duration(minutes: 15)));
  bool enabled = task.reminderEnabled;
  bool permissionDenied = false;

  await showDialog<void>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (dialogCtx, setDialogState) {
        final isFuture = selectedAt.isAfter(DateTime.now());

        return AlertDialog(
          title: const Text('Session Reminder'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  task.topicName,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
                const SizedBox(height: 12),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Enable Local Reminder', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                  subtitle: Text(
                    enabled ? 'Scheduled on this device' : 'No notification scheduled',
                    style: const TextStyle(fontSize: 11),
                  ),
                  value: enabled,
                  onChanged: (val) async {
                    if (val) {
                      final granted = await reminderProvider.ensurePermissionForUserAction();
                      if (!dialogCtx.mounted) return;
                      if (!granted) {
                        setDialogState(() {
                          enabled = false;
                          permissionDenied = true;
                        });
                        return;
                      }
                      if (!selectedAt.isAfter(DateTime.now())) {
                        selectedAt = DateTime.now().add(const Duration(minutes: 10));
                      }
                    }
                    setDialogState(() {
                      enabled = val;
                      permissionDenied = false;
                    });
                  },
                ),
                if (permissionDenied) ...[
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.amber.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.amber.withValues(alpha: 0.4)),
                    ),
                    child: const Text(
                      'Notification permission was denied. Your Exam Sprint stays active without reminders, or you can enable permission in Settings.',
                      style: TextStyle(fontSize: 11, color: Colors.orange),
                    ),
                  ),
                ],
                if (enabled) ...[
                  const Divider(),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.alarm_rounded, color: AppColors.primaryBlue),
                    title: Text(
                      DateFormat('EEE, MMM d • h:mm a').format(selectedAt),
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                    ),
                    trailing: const Text('Change', style: TextStyle(color: AppColors.primaryBlue, fontSize: 12, fontWeight: FontWeight.bold)),
                    onTap: () async {
                      final pickedDate = await showDatePicker(
                        context: dialogCtx,
                        initialDate: selectedAt,
                        firstDate: DateTime.now().subtract(const Duration(days: 1)),
                        lastDate: DateTime.now().add(const Duration(days: 365)),
                      );
                      if (pickedDate == null || !dialogCtx.mounted) return;
                      final pickedTime = await showTimePicker(
                        context: dialogCtx,
                        initialTime: TimeOfDay.fromDateTime(selectedAt),
                      );
                      if (pickedTime == null || !dialogCtx.mounted) return;
                      setDialogState(() {
                        selectedAt = DateTime(
                          pickedDate.year,
                          pickedDate.month,
                          pickedDate.day,
                          pickedTime.hour,
                          pickedTime.minute,
                        );
                      });
                    },
                  ),
                  if (!isFuture)
                    const Padding(
                      padding: EdgeInsets.only(top: 4),
                      child: Text(
                        'Pick a future time for this notification to fire.',
                        style: TextStyle(fontSize: 11, color: Colors.red),
                      ),
                    ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (enabled && !selectedAt.isAfter(DateTime.now())) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Please pick a future date & time for the reminder.')),
                  );
                  return;
                }
                await sprintProvider.updateTaskReminder(
                  planId: planId,
                  taskId: task.id,
                  reminderEnabled: enabled,
                  reminderAt: enabled ? selectedAt : null,
                );
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    ),
  );
}
