import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/app_theme.dart';
import '../../models/timetable_model.dart';
import '../../models/timetable_ocr_models.dart';
import '../../providers/attendance_provider.dart';
import '../../providers/timetable_provider.dart';

class TimetableReviewScreen extends StatefulWidget {
  final TimetableParseResult parseResult;

  const TimetableReviewScreen({
    super.key,
    required this.parseResult,
  });

  @override
  State<TimetableReviewScreen> createState() => _TimetableReviewScreenState();
}

class _TimetableReviewScreenState extends State<TimetableReviewScreen> {
  late List<ParsedClassItem> _classes;
  late List<String> _rawLines;
  bool _skipDuplicates = true;
  int _selectedWeekday = DateTime.now().weekday;
  bool _viewRawFallback = false;

  final List<String> _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  @override
  void initState() {
    super.initState();
    _classes = List.from(widget.parseResult.parsedClasses);
    _rawLines = List.from(widget.parseResult.rawExtractedLines);
    _viewRawFallback = !widget.parseResult.parseSuccess || _classes.isEmpty;

    // Pick first weekday with classes if current day is empty
    if (_classes.isNotEmpty && !_classes.any((c) => c.weekday == _selectedWeekday)) {
      _selectedWeekday = _classes.first.weekday;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final timetable = context.watch<TimetableProvider>();
    final attendance = context.watch<AttendanceProvider>();

    final dayClasses = _classes.where((c) => c.weekday == _selectedWeekday).toList();
    dayClasses.sort((a, b) => a.startMinutes.compareTo(b.startMinutes));

    // Calculate duplicates & conflicts against existing timetable
    int exactDuplicatesCount = 0;
    int conflictCount = 0;
    for (final c in _classes) {
      final model = c.toTimetableClassModel(subjectId: '');
      if (timetable.isExactDuplicate(model)) {
        exactDuplicatesCount++;
      }
      if (timetable.getScheduleConflicts(model).isNotEmpty) {
        conflictCount++;
      }
    }

    final int importableCount = _skipDuplicates
        ? _classes.where((c) => !timetable.isExactDuplicate(c.toTimetableClassModel(subjectId: ''))).length
        : _classes.length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Review Imported Timetable'),
        actions: [
          IconButton(
            icon: Icon(_viewRawFallback ? Icons.table_chart_rounded : Icons.text_snippet_outlined),
            tooltip: _viewRawFallback ? 'View Timetable Grid' : 'View Extracted Text',
            onPressed: () {
              setState(() => _viewRawFallback = !_viewRawFallback);
            },
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomConfirmBar(context, timetable, attendance, importableCount),
      body: SafeArea(
        child: Column(
          children: [
            // TOP STATUS BANNER (Duplicates & Schedule Conflicts)
            _buildSummaryBanner(isDark, exactDuplicatesCount, conflictCount),

            if (_viewRawFallback) ...[
              Expanded(child: _buildRawTextFallbackView(context, isDark, attendance, timetable)),
            ] else ...[
              // WEEKDAY SELECTOR TABS WITH COUNT BADGES
              _buildWeekdayTabs(isDark),
              const Divider(height: 1),

              // CANDIDATE CLASSES LIST
              Expanded(
                child: dayClasses.isEmpty
                    ? _buildDayEmptyState(isDark)
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: dayClasses.length,
                        itemBuilder: (context, index) {
                          final item = dayClasses[index];
                          final model = item.toTimetableClassModel(subjectId: '');
                          final isDup = timetable.isExactDuplicate(model);
                          final conflicts = timetable.getScheduleConflicts(model);

                          return _buildClassCard(
                            context: context,
                            item: item,
                            isDark: isDark,
                            isDuplicate: isDup,
                            conflicts: conflicts,
                          );
                        },
                      ),
              ),
            ],
          ],
        ),
      ),
      floatingActionButton: _viewRawFallback
          ? null
          : FloatingActionButton.small(
              onPressed: () => _showEditDialog(context, null),
              tooltip: 'Add Class',
              child: const Icon(Icons.add_rounded),
            ),
    );
  }

  // ===========================================================================
  // SUMMARY BANNER
  // ===========================================================================

  Widget _buildSummaryBanner(bool isDark, int duplicatesCount, int conflictCount) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      color: isDark ? AppColors.darkSurface : const Color(0xFFF0F4F8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                widget.parseResult.parseSuccess ? Icons.check_circle_outline_rounded : Icons.info_outline_rounded,
                size: 18,
                color: widget.parseResult.parseSuccess ? Colors.green : Colors.orange,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  widget.parseResult.parseSuccess
                      ? 'Detected ${_classes.length} classes from screenshot'
                      : 'Layout ambiguous. Review or add manually below.',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                ),
              ),
              if (widget.parseResult.layoutFormat != TimetableLayoutFormat.unknown)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.primaryBlue.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    widget.parseResult.layoutFormat == TimetableLayoutFormat.formatAWeekdayRows
                        ? 'Row: Days / Col: Times'
                        : 'Col: Days / Row: Times',
                    style: const TextStyle(fontSize: 10, color: AppColors.primaryBlue, fontWeight: FontWeight.bold),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  visualDensity: VisualDensity.compact,
                  title: Text(
                    'Skip $duplicatesCount exact duplicate${duplicatesCount == 1 ? '' : 's'}',
                    style: const TextStyle(fontSize: 12),
                  ),
                  value: _skipDuplicates,
                  onChanged: (val) {
                    setState(() => _skipDuplicates = val ?? true);
                  },
                ),
              ),
              if (conflictCount > 0)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.amber.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: Colors.amber.shade700.withValues(alpha: 0.4)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.warning_amber_rounded, size: 14, color: Colors.amber.shade800),
                      const SizedBox(width: 4),
                      Text(
                        '$conflictCount conflict${conflictCount == 1 ? '' : 's'}',
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.amber.shade900),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // WEEKDAY TABS
  // ===========================================================================

  Widget _buildWeekdayTabs(bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        child: Row(
          children: List.generate(7, (index) {
            final dayInt = index + 1;
            final isSelected = _selectedWeekday == dayInt;
            final count = _classes.where((c) => c.weekday == dayInt).length;

            return Padding(
              padding: const EdgeInsets.only(right: 8.0),
              child: ChoiceChip(
                label: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(_weekdays[index]),
                    if (count > 0) ...[
                      const SizedBox(width: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                        decoration: BoxDecoration(
                          color: isSelected ? Colors.white24 : AppColors.primaryBlue.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '$count',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: isSelected ? Colors.white : AppColors.primaryBlue,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                selected: isSelected,
                selectedColor: AppColors.primaryBlue,
                labelStyle: TextStyle(
                  color: isSelected ? Colors.white : (isDark ? Colors.white70 : Colors.black87),
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  fontSize: 13,
                ),
                onSelected: (val) {
                  if (val) setState(() => _selectedWeekday = dayInt);
                },
              ),
            );
          }),
        ),
      ),
    );
  }

  // ===========================================================================
  // CLASS CARD
  // ===========================================================================

  Widget _buildClassCard({
    required BuildContext context,
    required ParsedClassItem item,
    required bool isDark,
    required bool isDuplicate,
    required List<TimetableClassModel> conflicts,
  }) {
    final bool willBeSkipped = isDuplicate && _skipDuplicates;

    return Opacity(
      opacity: willBeSkipped ? 0.55 : 1.0,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: willBeSkipped
                ? Colors.grey.withValues(alpha: 0.3)
                : item.isAmbiguousTime
                    ? Colors.amber.withValues(alpha: 0.5)
                    : item.isUnrecognized
                        ? Colors.red.withValues(alpha: 0.5)
                        : (item.isLab ? AppColors.accentCyan.withValues(alpha: 0.4) : (isDark ? Colors.white12 : Colors.black12)),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.04),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(14.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header: Time & Flags
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: item.isLab
                          ? AppColors.accentCyan.withValues(alpha: 0.15)
                          : AppColors.primaryBlue.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          item.isLab ? Icons.science_rounded : Icons.schedule_rounded,
                          size: 13,
                          color: item.isLab ? AppColors.accentCyan : AppColors.primaryBlue,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${item.startTime} - ${item.endTime}',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: item.isLab ? AppColors.accentCyan : AppColors.primaryBlue,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (willBeSkipped)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.grey.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Text('Exact Duplicate', style: TextStyle(fontSize: 10, color: Colors.grey, fontWeight: FontWeight.bold)),
                        )
                      else if (conflicts.isNotEmpty)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.amber.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text('Overlap with ${conflicts.first.subjectName}', style: TextStyle(fontSize: 10, color: Colors.amber.shade900, fontWeight: FontWeight.bold)),
                        )
                      else if (item.isLab)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.purple.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Text('Lab', style: TextStyle(fontSize: 10, color: Colors.purple, fontWeight: FontWeight.bold)),
                        ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Subject Title
              Text(
                item.subjectName,
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
              ),

              // Warnings for Ambiguous Time or Unrecognized Cell
              if (item.isAmbiguousTime || item.isUnrecognized) ...[
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  children: [
                    if (item.isAmbiguousTime)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.amber.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.warning_amber_rounded, size: 12, color: Colors.amber.shade800),
                            const SizedBox(width: 4),
                            Text('Ambiguous time: please check', style: TextStyle(fontSize: 10, color: Colors.amber.shade900)),
                          ],
                        ),
                      ),
                    if (item.isUnrecognized)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.red.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.help_outline_rounded, size: 12, color: Colors.red),
                            SizedBox(width: 4),
                            Text('Unrecognized title', style: TextStyle(fontSize: 10, color: Colors.red)),
                          ],
                        ),
                      ),
                  ],
                ),
              ],

              // Room
              if (item.room != null && item.room!.isNotEmpty) ...[
                const SizedBox(height: 6),
                Row(
                  children: [
                    Icon(Icons.room_rounded, size: 13, color: isDark ? Colors.white60 : Colors.black54),
                    const SizedBox(width: 4),
                    Text(item.room!, style: TextStyle(fontSize: 11, color: isDark ? Colors.white70 : Colors.black87)),
                  ],
                ),
              ],

              const SizedBox(height: 8),
              const Divider(height: 1),

              // Actions: Edit / Remove
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton.icon(
                    icon: const Icon(Icons.edit_outlined, size: 15),
                    label: const Text('Edit', style: TextStyle(fontSize: 11)),
                    onPressed: () => _showEditDialog(context, item),
                  ),
                  TextButton.icon(
                    icon: const Icon(Icons.delete_outline_rounded, size: 15, color: Colors.red),
                    label: const Text('Remove', style: TextStyle(fontSize: 11, color: Colors.red)),
                    onPressed: () {
                      setState(() {
                        _classes.remove(item);
                      });
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ===========================================================================
  // FALLBACK RAW TEXT VIEW
  // ===========================================================================

  Widget _buildRawTextFallbackView(
    BuildContext context,
    bool isDark,
    AttendanceProvider attendance,
    TimetableProvider timetable,
  ) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.amber.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.amber.withValues(alpha: 0.3)),
            ),
            child: const Row(
              children: [
                Icon(Icons.lightbulb_outline_rounded, color: Colors.amber, size: 20),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Tap any extracted text below to quickly create a class card with pre-filled details.',
                    style: TextStyle(fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          const Text('Extracted Text Lines from Screenshot:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
          const SizedBox(height: 8),
          Expanded(
            child: _rawLines.isEmpty
                ? const Center(child: Text('No text recognized.'))
                : ListView.builder(
                    itemCount: _rawLines.length,
                    itemBuilder: (ctx, i) {
                      final line = _rawLines[i];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 6),
                        child: ListTile(
                          dense: true,
                          title: Text(line, style: const TextStyle(fontSize: 13)),
                          trailing: const Icon(Icons.add_circle_outline_rounded, color: AppColors.primaryBlue, size: 18),
                          onTap: () {
                            _showEditDialog(
                              context,
                              null,
                              prefillSubject: line,
                            );
                          },
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildDayEmptyState(bool isDark) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.event_available_outlined, size: 40, color: Colors.grey.shade400),
            const SizedBox(height: 12),
            Text(
              'No classes detected for ${_weekdays[_selectedWeekday - 1]}',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            ),
            const SizedBox(height: 6),
            const Text(
              'You can add classes manually or review other days.',
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: () => _showEditDialog(context, null),
              icon: const Icon(Icons.add_rounded, size: 16),
              label: const Text('Add Class for this Day'),
            ),
          ],
        ),
      ),
    );
  }

  // ===========================================================================
  // EDIT / ADD CLASS DIALOG
  // ===========================================================================

  void _showEditDialog(
    BuildContext context,
    ParsedClassItem? item, {
    String? prefillSubject,
  }) {
    final nameCtrl = TextEditingController(text: item?.subjectName ?? prefillSubject ?? '');
    final startCtrl = TextEditingController(text: item?.startTime ?? '09:00');
    final endCtrl = TextEditingController(text: item?.endTime ?? '10:00');
    final roomCtrl = TextEditingController(text: item?.room ?? '');
    int weekday = item?.weekday ?? _selectedWeekday;
    bool isLab = item?.isLab ?? false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            title: Text(item == null ? 'Add Class' : 'Edit Class'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(labelText: 'Subject Name', hintText: 'e.g. DBMS, Algorithms'),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<int>(
                    initialValue: weekday,
                    decoration: const InputDecoration(labelText: 'Day of Week'),
                    items: List.generate(7, (i) => DropdownMenuItem(value: i + 1, child: Text(_weekdays[i]))),
                    onChanged: (val) {
                      if (val != null) setDialogState(() => weekday = val);
                    },
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: startCtrl,
                          decoration: const InputDecoration(labelText: 'Start (HH:mm)'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: endCtrl,
                          decoration: const InputDecoration(labelText: 'End (HH:mm)'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: roomCtrl,
                    decoration: const InputDecoration(labelText: 'Room / Lab (Optional)'),
                  ),
                  const SizedBox(height: 10),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Practical Lab Session', style: TextStyle(fontSize: 13)),
                    value: isLab,
                    onChanged: (val) => setDialogState(() => isLab = val),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
              ElevatedButton(
                onPressed: () {
                  final name = nameCtrl.text.trim();
                  if (name.isEmpty) return;

                  setState(() {
                    if (item != null) {
                      item.subjectName = name;
                      item.weekday = weekday;
                      item.startTime = startCtrl.text.trim();
                      item.endTime = endCtrl.text.trim();
                      item.room = roomCtrl.text.trim().isEmpty ? null : roomCtrl.text.trim();
                      item.isLab = isLab;
                      item.isAmbiguousTime = false;
                      item.isUnrecognized = false;
                    } else {
                      _classes.add(ParsedClassItem(
                        id: 'manual_${DateTime.now().microsecondsSinceEpoch}',
                        subjectName: name,
                        weekday: weekday,
                        startTime: startCtrl.text.trim(),
                        endTime: endCtrl.text.trim(),
                        room: roomCtrl.text.trim().isEmpty ? null : roomCtrl.text.trim(),
                        isLab: isLab,
                        isAmbiguousTime: false,
                        isUnrecognized: false,
                      ));
                    }
                  });
                  Navigator.pop(ctx);
                },
                child: const Text('Save'),
              ),
            ],
          );
        },
      ),
    );
  }

  // ===========================================================================
  // BOTTOM CONFIRM BAR
  // ===========================================================================

  Widget _buildBottomConfirmBar(
    BuildContext context,
    TimetableProvider timetable,
    AttendanceProvider attendance,
    int importableCount,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        border: const Border(top: BorderSide(color: Colors.black12)),
      ),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: ElevatedButton.icon(
              icon: const Icon(Icons.check_rounded),
              label: Text('Confirm & Import ($importableCount)'),
              onPressed: importableCount == 0
                  ? null
                  : () async {
                      // Prepare models and link subjects in AttendanceProvider
                      final List<TimetableClassModel> models = [];
                      for (final item in _classes) {
                        final sub = attendance.findOrCreateSubject(item.subjectName);
                        models.add(item.toTimetableClassModel(subjectId: sub.id));
                      }

                      final result = await timetable.importClasses(
                        models,
                        skipDuplicates: _skipDuplicates,
                      );

                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Successfully imported ${result.addedCount} classes! (${result.skippedDuplicatesCount} duplicates skipped)',
                            ),
                            backgroundColor: Colors.green,
                          ),
                        );
                        Navigator.pop(context, true);
                      }
                    },
            ),
          ),
        ],
      ),
    );
  }
}
