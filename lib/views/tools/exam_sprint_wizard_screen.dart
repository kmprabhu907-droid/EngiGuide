import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../app/app_theme.dart';
import '../../models/exam_sprint_model.dart';
import '../../models/timetable_model.dart';
import '../../providers/exam_sprint_provider.dart';
import '../../providers/reminder_provider.dart';
import 'exam_sprint_detail_screen.dart';

class ExamSprintWizardScreen extends StatefulWidget {
  final DeadlineModel deadline;

  const ExamSprintWizardScreen({
    super.key,
    required this.deadline,
  });

  @override
  State<ExamSprintWizardScreen> createState() => _ExamSprintWizardScreenState();
}

class _ExamSprintWizardScreenState extends State<ExamSprintWizardScreen> {
  int _availableMinutesPerDay = 90;
  late List<ExamRevisionTopic> _topics;
  final TextEditingController _customTopicCtrl = TextEditingController();
  int _customTopicMinutes = 45;
  String _customTopicPriority = 'medium';
  bool _enableSessionReminders = false;
  TimeOfDay _reminderTime = const TimeOfDay(hour: 19, minute: 0);
  bool _permissionDenied = false;

  @override
  void initState() {
    super.initState();
    _topics = _generateInitialTopics(widget.deadline.subjectName, widget.deadline.title);
  }

  @override
  void dispose() {
    _customTopicCtrl.dispose();
    super.dispose();
  }

  int get _daysUntilExam {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final examDay = DateTime(widget.deadline.dueDate.year, widget.deadline.dueDate.month, widget.deadline.dueDate.day);
    final diff = examDay.difference(today).inDays;
    return diff > 0 ? diff : 1;
  }

  int get _totalAvailableMinutes => _daysUntilExam * _availableMinutesPerDay;

  int get _totalRequiredMinutes {
    return _topics
        .where((t) => t.isSelected)
        .fold<int>(0, (sum, t) => sum + t.estimatedMinutes);
  }

  int get _shortfallMinutes {
    final diff = _totalRequiredMinutes - _totalAvailableMinutes;
    return diff > 0 ? diff : 0;
  }

  bool get _hasShortfall => _shortfallMinutes > 0;

  static List<ExamRevisionTopic> _generateInitialTopics(String subject, String title) {
    final s = '$subject $title'.toLowerCase();

    if (s.contains('dbms') || s.contains('database')) {
      return [
        const ExamRevisionTopic(id: 't_dbms_1', name: 'ER Modeling & Relational Schema', estimatedMinutes: 45, priority: 'high'),
        const ExamRevisionTopic(id: 't_dbms_2', name: 'Relational Algebra & Tuple Calculus', estimatedMinutes: 45, priority: 'medium'),
        const ExamRevisionTopic(id: 't_dbms_3', name: 'SQL Joins, Subqueries & Aggregations', estimatedMinutes: 60, priority: 'high'),
        const ExamRevisionTopic(id: 't_dbms_4', name: 'Normalization (1NF, 2NF, 3NF, BCNF)', estimatedMinutes: 60, priority: 'high'),
        const ExamRevisionTopic(id: 't_dbms_5', name: 'Indexing, B-Trees & B+ Trees', estimatedMinutes: 45, priority: 'medium'),
        const ExamRevisionTopic(id: 't_dbms_6', name: 'Transactions, ACID & Concurrency Control', estimatedMinutes: 60, priority: 'high'),
        const ExamRevisionTopic(id: 't_dbms_7', name: 'Crash Recovery & WAL Protocol', estimatedMinutes: 30, priority: 'low'),
      ];
    } else if (s.contains('dsa') || s.contains('data struct') || s.contains('algorithm')) {
      return [
        const ExamRevisionTopic(id: 't_dsa_1', name: 'Arrays, Two-Pointers & Sliding Window', estimatedMinutes: 45, priority: 'high'),
        const ExamRevisionTopic(id: 't_dsa_2', name: 'Stacks, Queues & Monotonic Sequences', estimatedMinutes: 45, priority: 'medium'),
        const ExamRevisionTopic(id: 't_dsa_3', name: 'Binary Trees & BST Traversals', estimatedMinutes: 60, priority: 'high'),
        const ExamRevisionTopic(id: 't_dsa_4', name: 'Graph Algorithms (BFS, DFS, Dijkstra)', estimatedMinutes: 60, priority: 'high'),
        const ExamRevisionTopic(id: 't_dsa_5', name: 'Dynamic Programming & Memoization', estimatedMinutes: 60, priority: 'high'),
        const ExamRevisionTopic(id: 't_dsa_6', name: 'Heaps, Sorting & Priority Queues', estimatedMinutes: 45, priority: 'medium'),
      ];
    } else if (s.contains('os') || s.contains('operating system')) {
      return [
        const ExamRevisionTopic(id: 't_os_1', name: 'Processes, Threads & Context Switching', estimatedMinutes: 45, priority: 'high'),
        const ExamRevisionTopic(id: 't_os_2', name: 'CPU Scheduling (FCFS, SJF, Round Robin)', estimatedMinutes: 45, priority: 'high'),
        const ExamRevisionTopic(id: 't_os_3', name: 'Process Synchronization & Semaphores', estimatedMinutes: 60, priority: 'high'),
        const ExamRevisionTopic(id: 't_os_4', name: 'Deadlock Detection, Prevention & Banker\'s', estimatedMinutes: 45, priority: 'high'),
        const ExamRevisionTopic(id: 't_os_5', name: 'Memory Management & Paging Systems', estimatedMinutes: 60, priority: 'high'),
        const ExamRevisionTopic(id: 't_os_6', name: 'Virtual Memory & Page Replacement (LRU)', estimatedMinutes: 45, priority: 'medium'),
      ];
    } else if (s.contains('network') || s.contains('cn')) {
      return [
        const ExamRevisionTopic(id: 't_net_1', name: 'OSI & TCP/IP Layer Architectures', estimatedMinutes: 30, priority: 'medium'),
        const ExamRevisionTopic(id: 't_net_2', name: 'Data Link Layer, Framing & Error Codes', estimatedMinutes: 45, priority: 'medium'),
        const ExamRevisionTopic(id: 't_net_3', name: 'IPv4, IPv6 Addressing & Subnetting', estimatedMinutes: 60, priority: 'high'),
        const ExamRevisionTopic(id: 't_net_4', name: 'Routing Protocols (OSPF, RIP, BGP)', estimatedMinutes: 60, priority: 'high'),
        const ExamRevisionTopic(id: 't_net_5', name: 'TCP Congestion Control & 3-Way Handshake', estimatedMinutes: 60, priority: 'high'),
        const ExamRevisionTopic(id: 't_net_6', name: 'DNS, HTTP, HTTPS & Security Protocols', estimatedMinutes: 45, priority: 'medium'),
      ];
    } else {
      return [
        const ExamRevisionTopic(id: 't_gen_1', name: 'Module 1: Foundations & Core Concepts', estimatedMinutes: 45, priority: 'high'),
        const ExamRevisionTopic(id: 't_gen_2', name: 'Module 2: Theoretical Principles & Formulations', estimatedMinutes: 60, priority: 'high'),
        const ExamRevisionTopic(id: 't_gen_3', name: 'Module 3: Advanced Problems & Case Studies', estimatedMinutes: 60, priority: 'medium'),
        const ExamRevisionTopic(id: 't_gen_4', name: 'Module 4: Numerical & Practical Implementations', estimatedMinutes: 60, priority: 'high'),
        const ExamRevisionTopic(id: 't_gen_5', name: 'Module 5: Revision, Important Proofs & PYQs', estimatedMinutes: 45, priority: 'medium'),
      ];
    }
  }

  void _addCustomTopic() {
    final text = _customTopicCtrl.text.trim();
    if (text.isEmpty) return;

    setState(() {
      _topics.add(ExamRevisionTopic(
        id: 't_custom_${DateTime.now().millisecondsSinceEpoch}',
        name: text,
        estimatedMinutes: _customTopicMinutes,
        priority: _customTopicPriority,
        isSelected: true,
      ));
      _customTopicCtrl.clear();
      _customTopicMinutes = 45;
      _customTopicPriority = 'medium';
    });
  }

  void _showAddTopicDialog() {
    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (dialogCtx, setDialogState) {
            return AlertDialog(
              title: const Text('Add Revision Topic'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: _customTopicCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Topic Title',
                        hintText: 'e.g. B-Trees and Concurrency',
                        border: OutlineInputBorder(),
                      ),
                      autofocus: true,
                    ),
                    const SizedBox(height: 16),
                    const Text('Estimated Revision Time (mins):', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    Row(
                      children: [30, 45, 60, 90].map((mins) {
                        final isSel = _customTopicMinutes == mins;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8.0),
                          child: ChoiceChip(
                            label: Text('$mins m'),
                            selected: isSel,
                            onSelected: (val) {
                              if (val) setDialogState(() => _customTopicMinutes = mins);
                            },
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),
                    const Text('Topic Priority:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    Row(
                      children: ['high', 'medium', 'low'].map((p) {
                        final isSel = _customTopicPriority == p;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8.0),
                          child: ChoiceChip(
                            label: Text(p.toUpperCase()),
                            selected: isSel,
                            selectedColor: p == 'high'
                                ? Colors.red.withValues(alpha: 0.3)
                                : (p == 'medium' ? Colors.orange.withValues(alpha: 0.3) : Colors.green.withValues(alpha: 0.3)),
                            onSelected: (val) {
                              if (val) setDialogState(() => _customTopicPriority = p);
                            },
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    _addCustomTopic();
                    Navigator.pop(ctx);
                  },
                  child: const Text('Add Topic'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dateStr = DateFormat('EEE, MMM d, yyyy').format(widget.deadline.dueDate);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Exam Sprint Planner'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. EXAM DEADLINE HEADER CARD
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.primaryBlue.withValues(alpha: isDark ? 0.3 : 0.12),
                    Colors.purple.withValues(alpha: isDark ? 0.25 : 0.08),
                  ],
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.primaryBlue.withValues(alpha: 0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: Colors.purple.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.bolt_rounded, size: 14, color: Colors.purple),
                            SizedBox(width: 4),
                            Text('EXAM SPRINT', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.purple)),
                          ],
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.amber.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '$_daysUntilExam days left',
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.amber),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    widget.deadline.title,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  if (widget.deadline.subjectName.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      widget.deadline.subjectName,
                      style: TextStyle(fontSize: 13, color: isDark ? Colors.white70 : Colors.black87),
                    ),
                  ],
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.calendar_month_rounded, size: 14, color: Colors.grey),
                      const SizedBox(width: 6),
                      Text(
                        'Target Exam Date: $dateStr',
                        style: const TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // 2. DAILY AVAILABLE STUDY TIME SELECTOR
            const Text(
              '1. Available Study Time Per Day',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              'How much time can you dedicate exclusively to this exam revision each day?',
              style: TextStyle(fontSize: 12, color: isDark ? Colors.white60 : Colors.black54),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [45, 60, 90, 120, 150, 180].map((mins) {
                final isSel = _availableMinutesPerDay == mins;
                final hours = mins >= 60 ? '${(mins / 60).toStringAsFixed(mins % 60 == 0 ? 0 : 1)}h' : '${mins}m';
                return ChoiceChip(
                  label: Text('$mins mins ($hours)'),
                  selected: isSel,
                  selectedColor: AppColors.primaryBlue.withValues(alpha: 0.25),
                  onSelected: (val) {
                    if (val) setState(() => _availableMinutesPerDay = mins);
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 24),

            // 3. REMAINING TOPICS CHECKLIST & MINUTES
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '2. Remaining Topics & Time',
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Select topics and fine-tune estimated revision minutes',
                        style: TextStyle(fontSize: 12, color: isDark ? Colors.white60 : Colors.black54),
                      ),
                    ],
                  ),
                ),
                TextButton.icon(
                  onPressed: _showAddTopicDialog,
                  icon: const Icon(Icons.add_circle_outline_rounded, size: 16),
                  label: const Text('Add Topic', style: TextStyle(fontSize: 12)),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Topic List
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _topics.length,
              itemBuilder: (context, index) {
                final t = _topics[index];
                Color priorityColor;
                if (t.priority == 'high') {
                  priorityColor = Colors.red;
                } else if (t.priority == 'medium') {
                  priorityColor = Colors.orange;
                } else {
                  priorityColor = Colors.green;
                }

                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkSurface : Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: t.isSelected
                          ? (isDark ? Colors.white24 : Colors.black12)
                          : (isDark ? Colors.white10 : Colors.black12.withValues(alpha: 0.5)),
                    ),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    leading: Checkbox(
                      value: t.isSelected,
                      activeColor: AppColors.primaryBlue,
                      onChanged: (val) {
                        setState(() {
                          _topics[index] = t.copyWith(isSelected: val == true);
                        });
                      },
                    ),
                    title: Text(
                      t.name,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: t.isSelected ? null : Colors.grey,
                        decoration: t.isSelected ? null : TextDecoration.lineThrough,
                      ),
                    ),
                    subtitle: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                          decoration: BoxDecoration(
                            color: priorityColor.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            t.priority.toUpperCase(),
                            style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: priorityColor),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text('${t.estimatedMinutes} mins', style: const TextStyle(fontSize: 11, color: Colors.grey)),
                      ],
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Quick minute adjusters
                        IconButton(
                          icon: const Icon(Icons.remove_circle_outline, size: 18),
                          tooltip: 'Decrease 15 min',
                          onPressed: t.estimatedMinutes > 15
                              ? () {
                                  setState(() {
                                    _topics[index] = t.copyWith(estimatedMinutes: t.estimatedMinutes - 15);
                                  });
                                }
                              : null,
                        ),
                        Text('${t.estimatedMinutes}m', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                        IconButton(
                          icon: const Icon(Icons.add_circle_outline, size: 18),
                          tooltip: 'Increase 15 min',
                          onPressed: () {
                            setState(() {
                              _topics[index] = t.copyWith(estimatedMinutes: t.estimatedMinutes + 15);
                            });
                          },
                        ),
                        PopupMenuButton<String>(
                          icon: const Icon(Icons.more_vert, size: 18),
                          onSelected: (val) {
                            if (val == 'remove') {
                              setState(() => _topics.removeAt(index));
                            } else if (val == 'high' || val == 'medium' || val == 'low') {
                              setState(() {
                                _topics[index] = t.copyWith(priority: val);
                              });
                            }
                          },
                          itemBuilder: (ctx) => [
                            const PopupMenuItem(value: 'high', child: Text('Priority: High')),
                            const PopupMenuItem(value: 'medium', child: Text('Priority: Medium')),
                            const PopupMenuItem(value: 'low', child: Text('Priority: Low')),
                            const PopupMenuDivider(),
                            const PopupMenuItem(value: 'remove', child: Text('Remove Topic', style: TextStyle(color: Colors.red))),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 20),

            // 4. REAL-TIME SHORTFALL & WORKLOAD BALANCE CARD
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _hasShortfall
                    ? (isDark ? const Color(0xFF3B1D1D) : const Color(0xFFFEF2F2))
                    : (isDark ? const Color(0xFF132B20) : const Color(0xFFF0FDF4)),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: _hasShortfall ? Colors.red.withValues(alpha: 0.5) : Colors.green.withValues(alpha: 0.5),
                  width: 1.5,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        _hasShortfall ? Icons.warning_amber_rounded : Icons.check_circle_outline_rounded,
                        color: _hasShortfall ? Colors.red : Colors.green,
                        size: 22,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _hasShortfall ? 'Study Time Shortfall Detected' : 'Time Budget Balanced',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: _hasShortfall ? Colors.red : Colors.green,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildMetricSummary('Available Time', '$_totalAvailableMinutes m (${(_totalAvailableMinutes / 60).toStringAsFixed(1)}h)'),
                      _buildMetricSummary('Required Work', '$_totalRequiredMinutes m (${(_totalRequiredMinutes / 60).toStringAsFixed(1)}h)'),
                      _buildMetricSummary('Days Window', '$_daysUntilExam days'),
                    ],
                  ),
                  if (_hasShortfall) ...[
                    const Divider(height: 20),
                    Text(
                      'Shortfall: $_shortfallMinutes minutes (${(_shortfallMinutes / 60).toStringAsFixed(1)} hrs) excess work required before exam date.',
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.red),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Actions to balance your sprint plan:',
                      style: TextStyle(fontSize: 11, color: Colors.grey),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        ActionChip(
                          avatar: const Icon(Icons.timer_outlined, size: 14),
                          label: Text('Set ${((_totalRequiredMinutes / _daysUntilExam) + 5).ceil()} min/day'),
                          onPressed: () {
                            setState(() {
                              _availableMinutesPerDay = ((_totalRequiredMinutes / _daysUntilExam) + 5).ceil();
                            });
                          },
                        ),
                        ActionChip(
                          avatar: const Icon(Icons.filter_list_rounded, size: 14),
                          label: const Text('Keep High Priority Only'),
                          onPressed: () {
                            setState(() {
                              for (int i = 0; i < _topics.length; i++) {
                                if (_topics[i].priority == 'low') {
                                  _topics[i] = _topics[i].copyWith(isSelected: false);
                                }
                              }
                            });
                          },
                        ),
                      ],
                    ),
                  ] else ...[
                    const SizedBox(height: 6),
                    Text(
                      'Great! You have a safe buffer of ${_totalAvailableMinutes - _totalRequiredMinutes} minutes before the exam.',
                      style: const TextStyle(fontSize: 11, color: Colors.green),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 4.5 OPTIONAL STUDY SESSION REMINDERS (PHASE 16E)
            Material(
              color: isDark ? AppColors.darkSurface : Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: isDark ? Colors.white12 : Colors.black12),
              ),
              clipBehavior: Clip.antiAlias,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text(
                      'Study Session Reminders',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                    ),
                    subtitle: const Text(
                      'Optional on-device alert for each scheduled Exam Sprint session',
                      style: TextStyle(fontSize: 11, color: Colors.grey),
                    ),
                    secondary: const Icon(Icons.notifications_active_outlined, color: AppColors.primaryBlue),
                    value: _enableSessionReminders,
                    onChanged: (val) async {
                      if (val) {
                        final granted =
                            await context.read<ReminderProvider>().ensurePermissionForUserAction();
                        if (!mounted) return;
                        if (!granted) {
                          setState(() {
                            _enableSessionReminders = false;
                            _permissionDenied = true;
                          });
                          return;
                        }
                      }
                      setState(() {
                        _enableSessionReminders = val;
                        _permissionDenied = false;
                      });
                    },
                  ),
                  if (_permissionDenied) ...[
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.amber.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.amber.withValues(alpha: 0.4)),
                      ),
                      child: const Text(
                        'Notification permission was denied. You can still generate and track your Exam Sprint plan without alerts.',
                        style: TextStyle(fontSize: 11, color: Colors.orange),
                      ),
                    ),
                  ],
                  if (_enableSessionReminders) ...[
                    const Divider(),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.schedule_rounded, size: 20, color: AppColors.primaryBlue),
                      title: Text(
                        'Preferred Reminder Time: ${_reminderTime.format(context)}',
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                      ),
                      trailing: const Text('Change', style: TextStyle(fontSize: 12, color: AppColors.primaryBlue, fontWeight: FontWeight.bold)),
                      onTap: () async {
                        final picked = await showTimePicker(
                          context: context,
                          initialTime: _reminderTime,
                        );
                        if (picked != null && mounted) {
                          setState(() => _reminderTime = picked);
                        }
                      },
                    ),
                  ],
                ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // 5. GENERATE SPRINT BUTTON
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryBlue,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                icon: const Icon(Icons.rocket_launch_rounded),
                label: const Text('Generate Revision Sprint Plan', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                onPressed: _topics.any((t) => t.isSelected)
                    ? () async {
                        final sprintProvider = context.read<ExamSprintProvider>();
                        final plan = await sprintProvider.createPlan(
                          deadline: widget.deadline,
                          topics: _topics,
                          availableMinutesPerDay: _availableMinutesPerDay,
                          enableReminders: _enableSessionReminders,
                          reminderHour: _reminderTime.hour,
                          reminderMinute: _reminderTime.minute,
                        );

                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Revision Sprint created: ${plan.tasks.length} tasks scheduled across $_daysUntilExam days!'),
                              backgroundColor: Colors.green,
                            ),
                          );
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(builder: (_) => ExamSprintDetailScreen(planId: plan.id)),
                          );
                        }
                      }
                    : null,
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricSummary(String title, String val) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontSize: 10, color: Colors.grey)),
        const SizedBox(height: 2),
        Text(val, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
      ],
    );
  }
}
