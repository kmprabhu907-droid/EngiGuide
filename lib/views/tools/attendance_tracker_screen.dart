import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/app_theme.dart';
import '../../providers/attendance_provider.dart';
import '../../providers/user_provider.dart';
import '../../widgets/custom_card.dart';

class AttendanceTrackerScreen extends StatelessWidget {
  const AttendanceTrackerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final attendance = context.watch<AttendanceProvider>();
    final user = context.watch<UserProvider>().userProfile;
    final isTargetMet = attendance.overallPercentage >= attendance.targetPercentage;
    final isCollegeVerified = user.collegeMembershipStatus == 'approved';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Attendance Tracker'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline_rounded),
            tooltip: 'Add Subject',
            onPressed: () => _showAddSubjectDialog(context),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. DATA SOURCE ATTRIBUTION BADGE (CRITICAL FOR TRUTH)
              Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: isCollegeVerified
                      ? Colors.blue.withValues(alpha: 0.1)
                      : Colors.amber.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: isCollegeVerified ? Colors.blue.shade300 : Colors.amber.shade400,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      isCollegeVerified ? Icons.verified_user_rounded : Icons.info_outline_rounded,
                      size: 16,
                      color: isCollegeVerified ? Colors.blue.shade800 : Colors.amber.shade900,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isCollegeVerified ? 'College Verified Attendance' : 'Student-entered data',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: isCollegeVerified ? Colors.blue.shade900 : Colors.amber.shade900,
                            ),
                          ),
                          Text(
                            isCollegeVerified
                                ? 'Attendance authenticated with your college department.'
                                : 'Self-tracked personal attendance planner. Not an official college record.',
                            style: TextStyle(
                              fontSize: 10,
                              color: isCollegeVerified ? Colors.blue.shade700 : Colors.amber.shade900,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // 1.5 ONE-TAP & MANUAL ATTENDANCE COMBINATION GUIDE
              Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(context).brightness == Brightness.dark ? AppColors.darkSurface : Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.primaryBlue.withValues(alpha: 0.3)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.touch_app_rounded, size: 16, color: AppColors.primaryBlue),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'How One-Tap & Manual Tracking Combine',
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primaryBlue),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '• Your subject records combine baseline manual entries with one-tap class occurrences.\n'
                      '• Marking "Present" in your daily schedule automatically adds +1 Attended and +1 Total Conducted.\n'
                      '• Marking "Absent" adds +0 Attended and +1 Total Conducted.\n'
                      '• Marking "Cancelled" excludes the session entirely from counts.\n'
                      '• To avoid counting a class twice: Do not manually tap "+" on this screen for a class you already recorded from Home/Schedule.\n'
                      '• Corrections replace previous logs instantly without duplicate inflation.',
                      style: TextStyle(
                        fontSize: 11,
                        height: 1.4,
                        color: Theme.of(context).brightness == Brightness.dark ? Colors.white70 : Colors.black87,
                      ),
                    ),
                  ],
                ),
              ),

              // 2. ATTENDANCE OVERVIEW GAUGE CARD
              CustomCard(
                backgroundColor: isTargetMet ? AppTheme.successGreen : AppTheme.dangerRed,
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        Expanded(
                          child: Column(
                            children: [
                              const Text('Overall Attendance', textAlign: TextAlign.center, style: TextStyle(color: Colors.white70, fontSize: 12)),
                              const SizedBox(height: 4),
                              Text(
                                '${attendance.overallPercentage}%',
                                style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ),
                        Container(height: 40, width: 1, color: Colors.white30),
                        Expanded(
                          child: Column(
                            children: [
                              Text(
                                isTargetMet ? 'Classes You Can Miss' : 'Classes Needed',
                                textAlign: TextAlign.center,
                                style: const TextStyle(color: Colors.white70, fontSize: 12),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                isTargetMet ? '${attendance.overallClassesCanMiss}' : '${attendance.overallClassesNeeded}',
                                style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Attended ${attendance.totalAttendedSum} out of ${attendance.totalClassesSum} Total Classes Conducted',
                      style: const TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // 3. TARGET PERCENTAGE SLIDER CARD
              CustomCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Expanded(
                          child: Text('Target Attendance Threshold', style: TextStyle(fontWeight: FontWeight.bold)),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${attendance.targetPercentage.toInt()}%',
                          style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primaryBlue, fontSize: 16),
                        ),
                      ],
                    ),
                    Slider(
                      value: attendance.targetPercentage,
                      min: 50.0,
                      max: 95.0,
                      divisions: 9,
                      label: '${attendance.targetPercentage.toInt()}%',
                      onChanged: (val) {
                        context.read<AttendanceProvider>().setTargetPercentage(val);
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // 4. SUBJECT-WISE BREAKDOWN HEADER
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Expanded(
                    child: Text('Subject-Wise Attendance', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  ),
                  TextButton.icon(
                    style: TextButton.styleFrom(visualDensity: VisualDensity.compact),
                    icon: const Icon(Icons.add, size: 16),
                    label: const Text('Add Subject', style: TextStyle(fontSize: 12)),
                    onPressed: () => _showAddSubjectDialog(context),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // 5. SUBJECT ATTENDANCE ITEMS
              ...attendance.subjectAttendances.map(
                (sub) {
                  final pct = sub.percentage;
                  final met = pct >= attendance.targetPercentage;
                  final needed = sub.classesNeededToReach(attendance.targetPercentage);
                  final canMiss = sub.classesCanMiss(attendance.targetPercentage);

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12.0),
                    child: CustomCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  sub.subjectName,
                                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: met ? Colors.green.shade100 : Colors.red.shade100,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  '${pct.toStringAsFixed(1)}%',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: met ? Colors.green.shade800 : Colors.red.shade800,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            met ? 'Safe: You can miss $canMiss more classes' : 'Alert: Attend next $needed classes to reach target',
                            style: TextStyle(fontSize: 12, color: met ? Colors.grey.shade700 : Colors.red),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('${sub.attendedClasses} / ${sub.totalClasses} Attended', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                              Row(
                                children: [
                                  IconButton.filledTonal(
                                    icon: const Icon(Icons.check),
                                    onPressed: () {
                                      context.read<AttendanceProvider>().updateAttendance(sub.id, 1, 1);
                                    },
                                    tooltip: 'Attended Class (+1 Attended, +1 Total)',
                                  ),
                                  const SizedBox(width: 4),
                                  IconButton.filledTonal(
                                    icon: const Icon(Icons.close),
                                    onPressed: () {
                                      context.read<AttendanceProvider>().updateAttendance(sub.id, 0, 1);
                                    },
                                    tooltip: 'Missed Class (+0 Attended, +1 Total)',
                                  ),
                                  const SizedBox(width: 4),
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline, size: 18, color: Colors.grey),
                                    onPressed: () {
                                      context.read<AttendanceProvider>().removeSubject(sub.id);
                                    },
                                    tooltip: 'Remove Subject',
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  static void _showAddSubjectDialog(BuildContext context) {
    final nameCtrl = TextEditingController();
    final attCtrl = TextEditingController(text: '0');
    final totCtrl = TextEditingController(text: '0');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Course / Subject'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Subject Name')),
            TextField(controller: attCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Classes Attended')),
            TextField(controller: totCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Total Classes Conducted')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              if (nameCtrl.text.isNotEmpty) {
                final att = int.tryParse(attCtrl.text) ?? 0;
                final tot = int.tryParse(totCtrl.text) ?? att;
                context.read<AttendanceProvider>().addSubject(nameCtrl.text.trim(), att, tot);
                Navigator.pop(ctx);
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }
}
