import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../app/app_theme.dart';
import '../../models/timetable_model.dart';
import '../../models/timetable_ocr_models.dart';
import '../../providers/timetable_provider.dart';
import '../../providers/attendance_provider.dart';
import '../../services/timetable_ocr_parser.dart';
import '../../services/timetable_sharing_service.dart';
import 'timetable_review_screen.dart';

enum TimetableInitialAction {
  none,
  addClass,
  importSharedFile,
  importScreenshot,
}

class TimetableManagerScreen extends StatefulWidget {
  final TimetableInitialAction initialAction;
  final int? initialWeekday;

  const TimetableManagerScreen({
    super.key,
    this.initialAction = TimetableInitialAction.none,
    this.initialWeekday,
  });

  @override
  State<TimetableManagerScreen> createState() => _TimetableManagerScreenState();
}

class _TimetableManagerScreenState extends State<TimetableManagerScreen> {
  late int _selectedWeekday; // 1 = Mon ... 7 = Sun

  final List<String> _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  @override
  void initState() {
    super.initState();
    _selectedWeekday = (widget.initialWeekday ?? DateTime.now().weekday).clamp(1, 7);
    if (widget.initialAction != TimetableInitialAction.none) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final attendance = context.read<AttendanceProvider>();
        final timetable = context.read<TimetableProvider>();
        switch (widget.initialAction) {
          case TimetableInitialAction.addClass:
            _showAddClassDialog(context, attendance, timetable);
            break;
          case TimetableInitialAction.importSharedFile:
            _importSharedTimetableFile(context);
            break;
          case TimetableInitialAction.importScreenshot:
            if (!kIsWeb) {
              _importTimetableFromScreenshot(context);
            }
            break;
          case TimetableInitialAction.none:
            break;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final timetable = context.watch<TimetableProvider>();
    final attendance = context.watch<AttendanceProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final classesForDay = timetable.getClassesForWeekday(_selectedWeekday);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Weekly Timetable & Schedule'),
        actions: [
          IconButton(
            icon: const Icon(Icons.share_outlined),
            tooltip: 'Share timetable',
            onPressed: () => _shareTimetable(context, timetable),
          ),
          IconButton(
            icon: const Icon(Icons.file_download_outlined),
            tooltip: 'Import timetable',
            onPressed: () => _showImportOptions(context),
          ),
          IconButton(
            icon: const Icon(Icons.add_circle_outline_rounded),
            tooltip: 'Add Class',
            onPressed: () => _showAddClassDialog(context, attendance, timetable),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddClassDialog(context, attendance, timetable),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Class'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // WEEKDAY SELECTOR TABS
            Container(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
              color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                child: Row(
                  children: List.generate(7, (index) {
                    final dayInt = index + 1;
                    final isSelected = _selectedWeekday == dayInt;
                    final isToday = DateTime.now().weekday == dayInt;

                    return Padding(
                      padding: const EdgeInsets.only(right: 8.0),
                      child: ChoiceChip(
                        label: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(_weekdays[index]),
                            if (isToday) ...[
                              const SizedBox(width: 4),
                              Container(
                                width: 6,
                                height: 6,
                                decoration: const BoxDecoration(
                                  color: AppColors.accentCyan,
                                  shape: BoxShape.circle,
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
                          if (val) {
                            setState(() => _selectedWeekday = dayInt);
                          }
                        },
                      ),
                    );
                  }),
                ),
              ),
            ),
            const Divider(height: 1),

            // CLASSES LIST OR EMPTY STATE
            Expanded(
              child: classesForDay.isEmpty
                  ? _buildEmptyState(context, isDark, attendance, timetable)
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: classesForDay.length,
                      itemBuilder: (context, index) {
                        final cls = classesForDay[index];
                        final isCancelledToday = _selectedWeekday == DateTime.now().weekday &&
                            timetable.isClassCancelledOnDate(cls.id, DateTime.now());
                        final override = _selectedWeekday == DateTime.now().weekday
                            ? timetable.getOverrideForClass(cls.id, DateTime.now())
                            : null;

                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          decoration: BoxDecoration(
                            color: isDark ? AppColors.darkSurface : Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isCancelledToday
                                  ? Colors.red.withValues(alpha: 0.4)
                                  : (cls.isLab ? AppColors.accentCyan.withValues(alpha: 0.4) : (isDark ? Colors.white12 : Colors.black12)),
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
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: cls.isLab
                                            ? AppColors.accentCyan.withValues(alpha: 0.15)
                                            : AppColors.primaryBlue.withValues(alpha: 0.12),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            cls.isLab ? Icons.science_rounded : Icons.schedule_rounded,
                                            size: 14,
                                            color: cls.isLab ? AppColors.accentCyan : AppColors.primaryBlue,
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            cls.formattedTime,
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.bold,
                                              color: cls.isLab ? AppColors.accentCyan : AppColors.primaryBlue,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    if (isCancelledToday)
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                        decoration: BoxDecoration(
                                          color: Colors.red.withValues(alpha: 0.15),
                                          borderRadius: BorderRadius.circular(6),
                                        ),
                                        child: const Text(
                                          'Cancelled Today',
                                          style: TextStyle(color: Colors.red, fontSize: 11, fontWeight: FontWeight.bold),
                                        ),
                                      )
                                    else if (cls.isLab)
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                        decoration: BoxDecoration(
                                          color: Colors.purple.withValues(alpha: 0.15),
                                          borderRadius: BorderRadius.circular(6),
                                        ),
                                        child: const Text(
                                          'Practical Lab',
                                          style: TextStyle(color: Colors.purple, fontSize: 11, fontWeight: FontWeight.bold),
                                        ),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  cls.subjectName,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    decoration: isCancelledToday ? TextDecoration.lineThrough : null,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    if (cls.room != null && cls.room!.isNotEmpty) ...[
                                      Icon(Icons.room_rounded, size: 14, color: isDark ? Colors.white60 : Colors.black54),
                                      const SizedBox(width: 4),
                                      Text(
                                        override?.roomOverride ?? cls.room!,
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: override?.roomOverride != null ? Colors.amber.shade700 : (isDark ? Colors.white60 : Colors.black54),
                                          fontWeight: override?.roomOverride != null ? FontWeight.bold : FontWeight.normal,
                                        ),
                                      ),
                                      const SizedBox(width: 14),
                                    ],
                                    if (cls.instructor != null && cls.instructor!.isNotEmpty) ...[
                                      Icon(Icons.person_outline_rounded, size: 14, color: isDark ? Colors.white60 : Colors.black54),
                                      const SizedBox(width: 4),
                                      Text(
                                        cls.instructor!,
                                        style: TextStyle(fontSize: 12, color: isDark ? Colors.white60 : Colors.black54),
                                      ),
                                    ],
                                  ],
                                ),
                                const SizedBox(height: 12),
                                const Divider(height: 1),
                                const SizedBox(height: 8),

                                // ACTIONS ROW: Edit, Delete, Date Override
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      children: [
                                        TextButton.icon(
                                          icon: Icon(
                                            isCancelledToday ? Icons.restore_rounded : Icons.cancel_outlined,
                                            size: 16,
                                            color: isCancelledToday ? Colors.green : Colors.amber.shade800,
                                          ),
                                          label: Text(
                                            isCancelledToday ? 'Restore Today' : 'Cancel for Today',
                                            style: TextStyle(fontSize: 11, color: isCancelledToday ? Colors.green : Colors.amber.shade800),
                                          ),
                                          onPressed: () {
                                            timetable.setDateCancellation(cls.id, DateTime.now(), !isCancelledToday);
                                            ScaffoldMessenger.of(context).showSnackBar(
                                              SnackBar(
                                                content: Text(!isCancelledToday ? 'Class marked cancelled for today' : 'Class restored for today'),
                                                duration: const Duration(seconds: 2),
                                              ),
                                            );
                                          },
                                        ),
                                        const SizedBox(width: 4),
                                        TextButton.icon(
                                          icon: const Icon(Icons.edit_location_alt_rounded, size: 16),
                                          label: const Text('Change Room', style: TextStyle(fontSize: 11)),
                                          onPressed: () => _showRoomOverrideDialog(context, cls, timetable),
                                        ),
                                      ],
                                    ),
                                    Row(
                                      children: [
                                        IconButton(
                                          icon: const Icon(Icons.edit_outlined, size: 18),
                                          tooltip: 'Edit Recurring Class',
                                          onPressed: () => _showAddClassDialog(context, attendance, timetable, existing: cls),
                                        ),
                                        IconButton(
                                          icon: const Icon(Icons.delete_outline_rounded, size: 18, color: Colors.red),
                                          tooltip: 'Delete Class',
                                          onPressed: () => _confirmDelete(context, cls, timetable),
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
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, bool isDark, AttendanceProvider attendance, TimetableProvider timetable) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.primaryBlue.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.calendar_month_outlined, size: 48, color: AppColors.primaryBlue),
            ),
            const SizedBox(height: 16),
            Text(
              'No Classes on ${_weekdays[_selectedWeekday - 1]}',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'Add recurring weekly lectures and labs for ${_weekdays[_selectedWeekday - 1]} to enable one-tap attendance tracking.',
              textAlign: TextAlign.center,
              style: TextStyle(color: isDark ? Colors.white60 : Colors.black54, fontSize: 13),
            ),
            const SizedBox(height: 20),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: () => _showImportOptions(context),
                  icon: const Icon(Icons.file_download_outlined, size: 16),
                  label: const Text('Import Timetable'),
                ),
                ElevatedButton.icon(
                  onPressed: () => _showAddClassDialog(context, attendance, timetable),
                  icon: const Icon(Icons.add_rounded, size: 16),
                  label: const Text('Add Class'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ===========================================================================
  // SHARE & IMPORT FLOWS (PHASE 16C)
  // ===========================================================================

  Future<void> _shareTimetable(BuildContext context, TimetableProvider timetable) async {
    if (timetable.allClasses.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No recurring classes found to share. Add classes first.'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    try {
      await TimetableSharingService.shareTimetable(timetable.allClasses);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to open share sheet: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _showImportOptions(BuildContext context) async {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.grey.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const Text(
                'Import Timetable',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'Choose how to import your class schedule into EngiGuide.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
              const SizedBox(height: 16),
              ListTile(
                leading: const Icon(Icons.upload_file_rounded, color: AppColors.primaryBlue),
                title: const Text('Import Shared File (.json)'),
                subtitle: const Text('Open a timetable file shared by a classmate'),
                onTap: () {
                  Navigator.pop(ctx);
                  _importSharedTimetableFile(context);
                },
              ),
              if (!kIsWeb)
                ListTile(
                  leading: const Icon(Icons.document_scanner_outlined, color: AppColors.accentCyan),
                  title: const Text('Scan from Screenshot (OCR)'),
                  subtitle: const Text('Pick or capture a college timetable screenshot'),
                  onTap: () {
                    Navigator.pop(ctx);
                    _importTimetableFromScreenshot(context);
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _importSharedTimetableFile(BuildContext context) async {
    try {
      final validationResult = await TimetableSharingService.pickAndImportFile();
      if (validationResult == null || !context.mounted) return; // User cancelled

      if (!validationResult.isValid) {
        // Show rejection dialog and confirm timetable is untouched
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Row(
              children: [
                Icon(Icons.error_outline_rounded, color: Colors.red),
                SizedBox(width: 8),
                Text('Invalid Timetable File'),
              ],
            ),
            content: Text(
              '${validationResult.errorMessage ?? "File could not be parsed."}\n\nYour existing classes and attendance history remain completely untouched.',
            ),
            actions: [
              ElevatedButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('OK'),
              ),
            ],
          ),
        );
        return;
      }

      // Valid shared timetable! Show classes in the editable review screen
      final parseResult = TimetableParseResult(
        parseSuccess: true,
        layoutFormat: TimetableLayoutFormat.unknown,
        parsedClasses: validationResult.parsedClasses,
        rawExtractedLines: const [],
      );

      await Navigator.push<bool>(
        context,
        MaterialPageRoute(
          builder: (_) => TimetableReviewScreen(parseResult: parseResult),
        ),
      );
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to import shared file: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _importTimetableFromScreenshot(BuildContext context) async {
    final ImageSource? source = await showModalBottomSheet<ImageSource>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.grey.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const Text(
                'Import Timetable from Screenshot',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'Select a timetable image from your college portal or camera. On-device OCR reads your schedule privately.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
              const SizedBox(height: 16),
              ListTile(
                leading: const Icon(Icons.photo_library_outlined, color: AppColors.primaryBlue),
                title: const Text('Choose from Gallery / Photos'),
                subtitle: const Text('Upload a saved screenshot'),
                onTap: () => Navigator.pop(ctx, ImageSource.gallery),
              ),
              ListTile(
                leading: const Icon(Icons.camera_alt_outlined, color: AppColors.accentCyan),
                title: const Text('Take a Photo / Camera'),
                subtitle: const Text('Capture printed notice board timetable'),
                onTap: () => Navigator.pop(ctx, ImageSource.camera),
              ),
            ],
          ),
        ),
      ),
    );

    if (source == null || !context.mounted) return;

    try {
      final picker = ImagePicker();
      final XFile? pickedFile = await picker.pickImage(
        source: source,
        maxWidth: 2400,
        maxHeight: 2400,
      );

      if (pickedFile == null || !context.mounted) return;

      // Show on-device OCR progress dialog
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => Center(
          child: Card(
            margin: const EdgeInsets.all(24),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: const Padding(
              padding: EdgeInsets.all(24.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 20),
                  Text(
                    'Reading Timetable with On-Device OCR...',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Private & offline. No data leaves your phone.',
                    style: TextStyle(fontSize: 11, color: Colors.grey),
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      final parseResult = await TimetableOcrParser.parseImageFile(pickedFile.path);

      if (context.mounted) {
        Navigator.pop(context); // Close scanning dialog

        await Navigator.push<bool>(
          context,
          MaterialPageRoute(
            builder: (_) => TimetableReviewScreen(parseResult: parseResult),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        // If progress dialog is still open, try popping
        Navigator.of(context, rootNavigator: true).maybePop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to read image: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _showAddClassDialog(
    BuildContext context,
    AttendanceProvider attendance,
    TimetableProvider timetable, {
    TimetableClassModel? existing,
  }) {
    final nameCtrl = TextEditingController(text: existing?.subjectName ?? '');
    final startCtrl = TextEditingController(text: existing?.startTime ?? '09:00');
    final endCtrl = TextEditingController(text: existing?.endTime ?? '10:00');
    final roomCtrl = TextEditingController(text: existing?.room ?? '');
    final instructorCtrl = TextEditingController(text: existing?.instructor ?? '');
    int weekday = existing?.weekday ?? _selectedWeekday;
    bool isLab = existing?.isLab ?? false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            title: Text(existing == null ? 'Add Weekly Class' : 'Edit Class'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Subject / Course Name',
                      hintText: 'e.g. DBMS Lab, Algorithms',
                      prefixIcon: Icon(Icons.book_outlined),
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<int>(
                    initialValue: weekday,
                    decoration: const InputDecoration(
                      labelText: 'Day of Week',
                      prefixIcon: Icon(Icons.calendar_today_rounded),
                    ),
                    items: List.generate(7, (i) => DropdownMenuItem(value: i + 1, child: Text(_weekdays[i]))),
                    onChanged: (val) {
                      if (val != null) setDialogState(() => weekday = val);
                    },
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: startCtrl,
                          decoration: const InputDecoration(labelText: 'Start (HH:mm)', hintText: '09:00'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: endCtrl,
                          decoration: const InputDecoration(labelText: 'End (HH:mm)', hintText: '10:00'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: roomCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Room / Lab (Optional)',
                      hintText: 'e.g. LH-301, Lab 2',
                      prefixIcon: Icon(Icons.meeting_room_outlined),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: instructorCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Instructor / Faculty (Optional)',
                      hintText: 'e.g. Dr. Sharma',
                      prefixIcon: Icon(Icons.person_outline_rounded),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Practical Lab Session', style: TextStyle(fontSize: 14)),
                    subtitle: const Text('Highlights as lab in timetable', style: TextStyle(fontSize: 11)),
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

                  // Link or ensure subject exists in AttendanceProvider
                  final sub = attendance.findOrCreateSubject(name);

                  final cls = TimetableClassModel(
                    id: existing?.id ?? 'cls_${DateTime.now().millisecondsSinceEpoch}',
                    subjectId: sub.id,
                    subjectName: name,
                    weekday: weekday,
                    startTime: startCtrl.text.trim(),
                    endTime: endCtrl.text.trim(),
                    room: roomCtrl.text.trim().isEmpty ? null : roomCtrl.text.trim(),
                    instructor: instructorCtrl.text.trim().isEmpty ? null : instructorCtrl.text.trim(),
                    isLab: isLab,
                  );

                  if (existing == null) {
                    timetable.addClass(cls);
                  } else {
                    timetable.updateClass(cls);
                  }

                  Navigator.pop(ctx);
                },
                child: Text(existing == null ? 'Add Class' : 'Save Changes'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showRoomOverrideDialog(BuildContext context, TimetableClassModel cls, TimetableProvider timetable) {
    final override = timetable.getOverrideForClass(cls.id, DateTime.now());
    final roomCtrl = TextEditingController(text: override?.roomOverride ?? cls.room ?? '');
    final noteCtrl = TextEditingController(text: override?.note ?? '');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Change Room for ${cls.subjectName} Today'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'This room change applies ONLY to today\'s session without changing your master recurring timetable.',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(height: 12),
            TextField(controller: roomCtrl, decoration: const InputDecoration(labelText: 'New Room for Today', hintText: 'e.g. Auditorium 2')),
            const SizedBox(height: 8),
            TextField(controller: noteCtrl, decoration: const InputDecoration(labelText: 'Reason / Note (Optional)', hintText: 'e.g. Guest lecture')),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              timetable.setDateRoomOverride(cls.id, DateTime.now(), null);
              Navigator.pop(ctx);
            },
            child: const Text('Reset to Default'),
          ),
          ElevatedButton(
            onPressed: () {
              final newRoom = roomCtrl.text.trim();
              timetable.setDateRoomOverride(cls.id, DateTime.now(), newRoom.isEmpty ? null : newRoom, note: noteCtrl.text.trim());
              Navigator.pop(ctx);
            },
            child: const Text('Save Room for Today'),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, TimetableClassModel cls, TimetableProvider timetable) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Class?'),
        content: Text('Are you sure you want to remove "${cls.subjectName}" from your recurring schedule?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
            onPressed: () {
              timetable.deleteClass(cls.id);
              Navigator.pop(ctx);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
