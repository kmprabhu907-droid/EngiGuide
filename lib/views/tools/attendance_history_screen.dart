import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../app/app_theme.dart';
import '../../models/timetable_model.dart';
import '../../providers/attendance_provider.dart';
import '../../providers/timetable_provider.dart';
import 'attendance_tracker_screen.dart';

/// Displays chronological one-tap attendance occurrence logs alongside a summary
/// of recorded subject totals and direct access to subject details.
class AttendanceHistoryScreen extends StatelessWidget {
  const AttendanceHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = EngiPalette.of(context);
    final timetable = context.watch<TimetableProvider>();
    final attendance = context.watch<AttendanceProvider>();

    final records = timetable.attendanceRecords.values.toList()
      ..sort((a, b) {
        final dateCmp = b.dateString.compareTo(a.dateString);
        if (dateCmp != 0) return dateCmp;
        return b.timestamp.compareTo(a.timestamp);
      });

    final totalAttended = attendance.totalAttendedSum;
    final totalClasses = attendance.totalClassesSum;
    final hasTotals = totalClasses > 0;
    final metTarget = attendance.overallPercentage >= attendance.targetPercentage;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Attendance History'),
        actions: [
          TextButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AttendanceTrackerScreen()),
              );
            },
            icon: Icon(Icons.tune_rounded, size: 18, color: palette.emerald),
            label: Text(
              'Subject Details',
              style: TextStyle(color: palette.ink, fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1000),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Summary Banner
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: palette.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: palette.border),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              hasTotals
                                  ? '${attendance.overallPercentage}% overall ($totalAttended / $totalClasses)'
                                  : 'No classes recorded yet',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: palette.ink,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              hasTotals
                                  ? 'Target ${attendance.targetPercentage.toInt()}% • ${metTarget ? "On target" : "Below target"} • Student-entered data'
                                  : 'Record attendance from Today or add existing subject totals.',
                              style: TextStyle(fontSize: 13, color: palette.inkMuted),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      OutlinedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const AttendanceTrackerScreen()),
                          );
                        },
                        child: Text(hasTotals ? 'Edit Subjects' : 'Add Subjects'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                Text(
                  'Recorded Class Sessions (${records.length})',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: palette.ink,
                  ),
                ),
                const SizedBox(height: 8),

                if (records.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: palette.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: palette.border),
                    ),
                    child: Column(
                      children: [
                        Icon(Icons.history_toggle_off_rounded, size: 40, color: palette.inkMuted),
                        const SizedBox(height: 10),
                        Text(
                          'No session logs yet',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: palette.ink,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'When you mark a class Present, Absent, or Cancelled from Today, each dated session appears here.',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 13, color: palette.inkMuted),
                        ),
                      ],
                    ),
                  )
                else
                  ...records.map((rec) {
                    final parsedDate = DateTime.tryParse(rec.dateString);
                    final formattedDate = parsedDate != null
                        ? DateFormat('EEE, MMM d, y').format(parsedDate)
                        : rec.dateString;

                    Color badgeBg;
                    Color badgeFg;
                    IconData badgeIcon;
                    String label;
                    switch (rec.status) {
                      case AttendanceStatus.present:
                        badgeBg = palette.emeraldSoft;
                        badgeFg = palette.onEmeraldSoft;
                        badgeIcon = Icons.check_circle_rounded;
                        label = 'Present';
                        break;
                      case AttendanceStatus.absent:
                        badgeBg = palette.crimsonSoft;
                        badgeFg = palette.crimson;
                        badgeIcon = Icons.cancel_rounded;
                        label = 'Absent';
                        break;
                      case AttendanceStatus.cancelled:
                        badgeBg = palette.amberSoft;
                        badgeFg = palette.amber;
                        badgeIcon = Icons.event_busy_rounded;
                        label = 'Cancelled';
                        break;
                      case AttendanceStatus.unrecorded:
                        badgeBg = palette.surfaceSubtle;
                        badgeFg = palette.inkMuted;
                        badgeIcon = Icons.radio_button_unchecked_rounded;
                        label = 'Unrecorded';
                        break;
                    }

                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: palette.surface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: palette.border),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 96,
                            padding: const EdgeInsets.only(right: 10),
                            child: Text(
                              formattedDate,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: palette.inkMuted,
                              ),
                            ),
                          ),
                          Expanded(
                            child: Text(
                              rec.subjectName,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: palette.ink,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: badgeBg,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(badgeIcon, size: 14, color: badgeFg),
                                const SizedBox(width: 5),
                                Text(
                                  label,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: badgeFg,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
