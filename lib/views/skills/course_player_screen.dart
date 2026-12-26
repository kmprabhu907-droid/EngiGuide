import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/app_theme.dart';
import '../../models/skill_model.dart';
import '../../providers/skill_provider.dart';

class CoursePlayerScreen extends StatefulWidget {
  final SkillModel skill;
  final CourseModuleModel module;

  const CoursePlayerScreen({
    super.key,
    required this.skill,
    required this.module,
  });

  @override
  State<CoursePlayerScreen> createState() => _CoursePlayerScreenState();
}

class _CoursePlayerScreenState extends State<CoursePlayerScreen> {
  int _currentLessonIndex = 0;
  int? _selectedQuizAnswer;
  bool _quizSubmitted = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final skillProvider = context.watch<SkillProvider>();
    final lessons = widget.module.lessons;
    final currentLesson = lessons.isNotEmpty && _currentLessonIndex < lessons.length
        ? lessons[_currentLessonIndex]
        : null;

    final isLessonDone = currentLesson != null
        ? skillProvider.isLessonCompleted(widget.skill.id, currentLesson.id)
        : false;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.module.title),
      ),
      body: currentLesson == null
          ? const Center(child: Text('No lessons available in this module.'))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Lesson Navigation Header Pill
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.primaryBlue.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                        ),
                        child: Text(
                          'LESSON ${_currentLessonIndex + 1} OF ${lessons.length}',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: AppColors.primaryBlue),
                        ),
                      ),
                      const Spacer(),
                      if (isLessonDone)
                        const Chip(
                          avatar: Icon(Icons.check_circle_rounded, color: Colors.green, size: 16),
                          label: Text('Completed', style: TextStyle(fontSize: 11, color: Colors.green, fontWeight: FontWeight.bold)),
                          visualDensity: VisualDensity.compact,
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Lesson Title
                  Text(
                    currentLesson.title,
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),

                  // Summary Card
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkSurface : const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      border: Border.all(color: isDark ? AppColors.darkSurfaceBorder : Colors.grey.shade300),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.info_outline_rounded, color: AppColors.primaryBlue, size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            currentLesson.summary,
                            style: TextStyle(fontSize: 13, height: 1.4, color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // Content Body
                  Text(
                    'Lesson Notes',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkBg : Colors.white,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      border: Border.all(color: isDark ? AppColors.darkSurfaceBorder : Colors.grey.shade200),
                    ),
                    child: Text(
                      currentLesson.content,
                      style: const TextStyle(fontSize: 14, height: 1.6),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // Key Takeaways
                  if (currentLesson.keyTakeaways.isNotEmpty) ...[
                    Text(
                      'Key Takeaways',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary),
                    ),
                    const SizedBox(height: 6),
                    ...currentLesson.keyTakeaways.map((point) => Padding(
                          padding: const EdgeInsets.only(bottom: 6.0),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(Icons.check_rounded, size: 18, color: AppColors.statusSuccess),
                              const SizedBox(width: 8),
                              Expanded(child: Text(point, style: const TextStyle(fontSize: 13))),
                            ],
                          ),
                        )),
                    const SizedBox(height: AppSpacing.lg),
                  ],

                  // Check Quiz Section (if module has a quiz)
                  if (widget.module.quizQuestion != null) ...[
                    const Divider(height: 32),
                    Text(
                      'Concept Check Quiz',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary),
                    ),
                    const SizedBox(height: 8),
                    Card(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.card)),
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(widget.module.quizQuestion!, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                            const SizedBox(height: 12),
                            ...List.generate(widget.module.quizOptions.length, (idx) {
                              final option = widget.module.quizOptions[idx];
                              final isSelected = _selectedQuizAnswer == idx;
                              final isCorrect = idx == widget.module.correctAnswerIndex;

                              Color? tileColor;
                              if (_quizSubmitted) {
                                if (isCorrect) tileColor = Colors.green.withValues(alpha: 0.15);
                                if (isSelected && !isCorrect) tileColor = Colors.red.withValues(alpha: 0.15);
                              }

                              return Container(
                                margin: const EdgeInsets.only(bottom: 6),
                                decoration: BoxDecoration(
                                  color: tileColor,
                                  borderRadius: BorderRadius.circular(AppRadius.sm),
                                  border: Border.all(
                                    color: isSelected ? AppColors.primaryBlue : Colors.grey.withValues(alpha: 0.3),
                                  ),
                                ),
                                child: RadioListTile<int>(
                                  value: idx,
                                  groupValue: _selectedQuizAnswer,
                                  onChanged: _quizSubmitted ? null : (val) => setState(() => _selectedQuizAnswer = val),
                                  title: Text(option, style: const TextStyle(fontSize: 13)),
                                  dense: true,
                                ),
                              );
                            }),
                            const SizedBox(height: 8),
                            if (!_quizSubmitted)
                              ElevatedButton(
                                onPressed: _selectedQuizAnswer == null
                                    ? null
                                    : () {
                                        setState(() => _quizSubmitted = true);
                                      },
                                child: const Text('Submit Answer'),
                              )
                            else
                              Text(
                                _selectedQuizAnswer == widget.module.correctAnswerIndex
                                    ? 'Correct! Great understanding.'
                                    : 'Incorrect. The right answer was option ${widget.module.correctAnswerIndex + 1}.',
                                style: TextStyle(
                                  color: _selectedQuizAnswer == widget.module.correctAnswerIndex ? Colors.green : Colors.red,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],

                  // Action Bar (Mark Completed & Next/Previous)
                  const SizedBox(height: AppSpacing.xl),
                  Row(
                    children: [
                      if (_currentLessonIndex > 0)
                        OutlinedButton(
                          onPressed: () {
                            setState(() {
                              _currentLessonIndex--;
                              _quizSubmitted = false;
                              _selectedQuizAnswer = null;
                            });
                          },
                          child: const Text('Previous'),
                        ),
                      const Spacer(),
                      ElevatedButton.icon(
                        onPressed: () async {
                          final messenger = ScaffoldMessenger.of(context);
                          await skillProvider.completeLesson(widget.skill.id, currentLesson.id);
                          if (_currentLessonIndex < lessons.length - 1) {
                            setState(() {
                              _currentLessonIndex++;
                              _quizSubmitted = false;
                              _selectedQuizAnswer = null;
                            });
                          } else {
                            if (mounted) {
                              messenger.showSnackBar(
                                SnackBar(content: Text('Completed all lessons in ${widget.module.title}!')),
                              );
                            }
                          }
                        },
                        icon: const Icon(Icons.check_circle_rounded, size: 18),
                        label: Text(_currentLessonIndex < lessons.length - 1 ? 'Complete & Next' : 'Finish Module'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryBlue,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                ],
              ),
            ),
    );
  }
}
