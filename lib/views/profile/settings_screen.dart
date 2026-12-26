import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/app_theme.dart';
import '../../providers/attendance_provider.dart';
import '../../providers/exam_sprint_provider.dart';
import '../../providers/reminder_provider.dart';
import '../../providers/theme_provider.dart';
import '../../providers/timetable_provider.dart';
import '../../widgets/custom_card.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<ReminderProvider>().refreshPermissionStatus();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final reminderProvider = context.watch<ReminderProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('App Settings'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            CustomCard(
              child: SwitchListTile(
                title: const Text('Dark Mode Theme', style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle: const Text('Toggle between Light and Dark Material 3 visual modes'),
                secondary: const Icon(Icons.dark_mode_outlined),
                value: themeProvider.isDarkMode,
                onChanged: (val) {
                  context.read<ThemeProvider>().toggleTheme(val);
                },
              ),
            ),
            const SizedBox(height: 12),
            CustomCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ListTile(
                    leading: Icon(
                      reminderProvider.permissionGranted
                          ? Icons.notifications_active_outlined
                          : Icons.notifications_off_outlined,
                      color: reminderProvider.permissionGranted ? Colors.green : Colors.orange,
                    ),
                    title: const Text(
                      'Smart Study & Deadline Reminders',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      reminderProvider.permissionGranted
                          ? 'On-device notifications enabled • ${reminderProvider.trackedNotificationIds.length} active reminder(s)'
                          : 'Notifications disabled • Deadlines & Exam Sprint remain usable',
                    ),
                    trailing: TextButton(
                      onPressed: () async {
                        final granted = await context
                            .read<ReminderProvider>()
                            .ensurePermissionForUserAction();
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              granted
                                  ? 'Notifications enabled on this device.'
                                  : 'Notifications remain denied. Open Android app settings to allow them.',
                            ),
                          ),
                        );
                      },
                      child: Text(reminderProvider.permissionGranted ? 'Refresh' : 'Enable'),
                    ),
                  ),
                  if (reminderProvider.permissionGranted && !reminderProvider.exactAlarmsAllowed)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                      child: Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Allow exact alarms for down-to-the-minute delivery.',
                              style: TextStyle(fontSize: 11, color: AppColors.accentAmber),
                            ),
                          ),
                          TextButton(
                            onPressed: () =>
                                context.read<ReminderProvider>().requestExactAlarmsIfSupported(),
                            child: const Text('Allow Exact', style: TextStyle(fontSize: 11)),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            const CustomCard(
              child: ListTile(
                leading: Icon(Icons.privacy_tip_outlined),
                title: Text('Privacy Policy & Data Security', style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text('User-scoped local reminder storage & Firebase Auth isolation'),
              ),
            ),
            const SizedBox(height: 12),
            CustomCard(
              child: ListTile(
                leading: const Icon(Icons.restart_alt_rounded),
                title: const Text('Start Blank Planner', style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle: const Text('Clear sample timetable, attendance & deadlines to set up from scratch'),
                trailing: TextButton(
                  onPressed: () async {
                    final confirmed = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('Start Blank Planner?'),
                        content: const Text(
                          'This clears sample classes, attendance subjects, deadlines, and sprint plans for the current account on this device.',
                        ),
                        actions: [
                          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
                          ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Clear All')),
                        ],
                      ),
                    );
                    if (confirmed == true && context.mounted) {
                      await context.read<TimetableProvider>().clearForBlankSetup();
                      if (!context.mounted) return;
                      await context.read<AttendanceProvider>().clearForBlankSetup();
                      if (!context.mounted) return;
                      await context.read<ExamSprintProvider>().clearForBlankSetup();
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Planner cleared to blank student view.')),
                      );
                    }
                  },
                  child: const Text('Clear'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
