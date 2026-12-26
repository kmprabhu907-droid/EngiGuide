import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/app_theme.dart';
import '../../providers/career_provider.dart';
import '../../providers/learning_provider.dart';
import '../../providers/planner_provider.dart';
import '../../providers/quiz_provider.dart';
import '../../services/recommendation_service.dart';
import '../../widgets/editorial_panel.dart';

class StudyPlannerScreen extends StatefulWidget {
  const StudyPlannerScreen({super.key});

  @override
  State<StudyPlannerScreen> createState() => _StudyPlannerScreenState();
}

class _StudyPlannerScreenState extends State<StudyPlannerScreen> {
  final _taskController = TextEditingController();

  @override
  void dispose() {
    _taskController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = EngiPalette.of(context);
    final planner = context.watch<PlannerProvider>();
    final learning = context.watch<LearningProvider>();
    final quiz = context.watch<QuizProvider>();
    final career = context.watch<CareerProvider>();

    final dailyTasks = RecommendationService().getDailyStudyPlan(
      learning: learning,
      quiz: quiz,
      career: career,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Study Planner & Pomodoro'),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1100),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Editorial Focus Timer Hero
                  EditorialHeroShell(
                    padding: const EdgeInsets.all(20),
                    highlightBorder: planner.isPomodoroRunning,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            EditorialHeroBadge(
                              dotColor: planner.isBreakTime
                                  ? palette.amberOnForest
                                  : palette.lime,
                              textColor: planner.isBreakTime
                                  ? palette.amberOnForest
                                  : palette.lime,
                              bgColor: const Color(0xFF08241E).withValues(alpha: 0.72),
                              borderColor: palette.forestBorder,
                              label: planner.isBreakTime
                                  ? 'Rest & Refresh Break'
                                  : 'Deep Study Focus Session',
                            ),
                            EditorialHeroBadge(
                              dotColor: palette.onForestMuted,
                              textColor: palette.onForest,
                              bgColor: const Color(0xFF08241E).withValues(alpha: 0.52),
                              borderColor: palette.forestBorder,
                              showDot: false,
                              icon: Icons.bolt_rounded,
                              label: '${planner.completedSessionsCount} completed',
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            EditorialRingGauge(
                              size: 86,
                              fraction: planner.pomodoroProgress,
                              activeColor: planner.isBreakTime
                                  ? palette.amberOnForest
                                  : palette.lime,
                              trackColor: palette.onForest.withValues(alpha: 0.16),
                              strokeWidth: 7,
                              center: Icon(
                                planner.isBreakTime
                                    ? Icons.coffee_rounded
                                    : Icons.timer_outlined,
                                color: palette.lime,
                                size: 28,
                              ),
                            ),
                            const SizedBox(width: 18),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    planner.formattedPomodoroTime,
                                    style: TextStyle(
                                      fontSize: 46,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: -1.4,
                                      height: 1.0,
                                      color: palette.onForest,
                                      fontFeatures: const [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    planner.linkedFocusTopic != null
                                        ? 'Focused on: ${planner.linkedFocusTopic}'
                                        : 'Preset: ${planner.preset.label}',
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: palette.onForestMuted,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: palette.lime,
                                foregroundColor: palette.onLime,
                                minimumSize: const Size(48, 46),
                              ),
                              onPressed: () =>
                                  context.read<PlannerProvider>().togglePomodoro(),
                              icon: Icon(
                                planner.isPomodoroRunning
                                    ? Icons.pause_rounded
                                    : Icons.play_arrow_rounded,
                              ),
                              label: Text(
                                planner.isPomodoroRunning
                                    ? 'Pause Session'
                                    : 'Start Focus Timer',
                              ),
                            ),
                            OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                foregroundColor: palette.onForest,
                                side: BorderSide(color: palette.forestBorder),
                                minimumSize: const Size(48, 46),
                              ),
                              onPressed: () =>
                                  context.read<PlannerProvider>().resetPomodoro(),
                              icon: const Icon(Icons.refresh_rounded, size: 18),
                              label: const Text('Reset'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Divider(height: 1, color: palette.forestBorder),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              'Mode:',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: palette.onForestMuted,
                              ),
                            ),
                            ...PomodoroPreset.values.map((preset) {
                              final selected = planner.preset == preset;
                              return ChoiceChip(
                                label: Text(preset.label),
                                selected: selected,
                                visualDensity: VisualDensity.compact,
                                selectedColor: palette.lime,
                                backgroundColor: const Color(0xFF08241E),
                                labelStyle: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: selected
                                      ? palette.onLime
                                      : palette.onForest,
                                ),
                                side: BorderSide(color: palette.forestBorder),
                                onSelected: (_) => context
                                    .read<PlannerProvider>()
                                    .selectPreset(preset),
                              );
                            }),
                          ],
                        ),
                        if (learning.subjects.isNotEmpty) ...[
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                'Subject:',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: palette.onForestMuted,
                                ),
                              ),
                              ...learning.subjects.take(4).map((sub) {
                                final isLinked =
                                    planner.linkedFocusTopic == sub.name;
                                return FilterChip(
                                  label: Text(sub.name.split(' ').take(2).join(' ')),
                                  selected: isLinked,
                                  visualDensity: VisualDensity.compact,
                                  selectedColor:
                                      palette.lime.withValues(alpha: 0.22),
                                  checkmarkColor: palette.lime,
                                  backgroundColor:
                                      const Color(0xFF08241E).withValues(alpha: 0.6),
                                  labelStyle: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: isLinked
                                        ? palette.lime
                                        : palette.onForestMuted,
                                  ),
                                  side: BorderSide(color: palette.forestBorder),
                                  onSelected: (val) => context
                                      .read<PlannerProvider>()
                                      .setLinkedFocusTopic(val ? sub.name : null),
                                );
                              }),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),

                  // AI Recommended Daily Agenda
                  Text(
                    'AI Personalized Daily Agenda',
                    style: EGTypography.serif(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: palette.ink,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ...dailyTasks.map(
                    (task) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Material(
                        color: palette.surface,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: BorderSide(color: palette.border),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: ListTile(
                        onTap: task.onAction != null
                            ? () => task.onAction!(context)
                            : null,
                        leading: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: task.color.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(task.icon, color: task.color, size: 20),
                        ),
                        title: Text(
                          task.title,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: palette.ink,
                          ),
                        ),
                        subtitle: Text(
                          'Recommended Duration: ${task.durationText}',
                          style: TextStyle(fontSize: 12, color: palette.inkMuted),
                        ),
                          trailing: Icon(
                            Icons.play_arrow_rounded,
                            color: palette.emerald,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Custom Goal Tasks Header
                  Text(
                    'Custom Study Tasks',
                    style: EGTypography.serif(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: palette.ink,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _taskController,
                          decoration: const InputDecoration(
                            hintText: 'Add custom study task...',
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.filled(
                        style: IconButton.styleFrom(
                          backgroundColor: palette.forest,
                          foregroundColor: palette.lime,
                          minimumSize: const Size(48, 48),
                        ),
                        onPressed: () {
                          if (_taskController.text.trim().isNotEmpty) {
                            context
                                .read<PlannerProvider>()
                                .addTask(_taskController.text.trim());
                            _taskController.clear();
                          }
                        },
                        icon: const Icon(Icons.add_rounded),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ...planner.tasks.map(
                    (task) => Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      decoration: BoxDecoration(
                        color: palette.surface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: palette.border),
                      ),
                      child: Row(
                        children: [
                          Checkbox(
                            value: task.isCompleted,
                            activeColor: palette.emerald,
                            onChanged: (_) => context
                                .read<PlannerProvider>()
                                .toggleTask(task.id),
                          ),
                          Expanded(
                            child: Text(
                              task.title,
                              style: TextStyle(
                                fontSize: 14,
                                decoration: task.isCompleted
                                    ? TextDecoration.lineThrough
                                    : null,
                                color: task.isCompleted
                                    ? palette.inkMuted
                                    : palette.ink,
                              ),
                            ),
                          ),
                          IconButton(
                            icon: Icon(
                              Icons.delete_outline,
                              size: 20,
                              color: palette.inkMuted,
                            ),
                            onPressed: () => context
                                .read<PlannerProvider>()
                                .deleteTask(task.id),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
