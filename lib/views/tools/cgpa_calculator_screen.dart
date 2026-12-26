import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/app_theme.dart';
import '../../app/constants.dart';
import '../../providers/cgpa_provider.dart';
import '../../providers/user_provider.dart';
import '../../widgets/editorial_panel.dart';

class CgpaCalculatorScreen extends StatefulWidget {
  const CgpaCalculatorScreen({super.key});

  @override
  State<CgpaCalculatorScreen> createState() => _CgpaCalculatorScreenState();
}

class _CgpaCalculatorScreenState extends State<CgpaCalculatorScreen> {
  double _targetCgpa = 9.0;
  int _completedSemesters = 4;
  final int _creditsPerSemester = 20;

  @override
  Widget build(BuildContext context) {
    final palette = EngiPalette.of(context);
    final cgpa = context.watch<CgpaProvider>();
    final user = context.watch<UserProvider>().userProfile;

    final currentBaselineCgpa =
        cgpa.history.isNotEmpty ? cgpa.overallCgpa : user.cgpa;
    final completedCredits = _completedSemesters * _creditsPerSemester;
    final plannedCredits = cgpa.totalCreditsSum > 0 ? cgpa.totalCreditsSum : 20;
    final requiredNextSgpa = cgpa.calculateRequiredNextSemSgpa(
      targetCgpa: _targetCgpa,
      currentCgpa: currentBaselineCgpa,
      completedCredits: completedCredits,
      plannedNextCredits: plannedCredits,
    );
    final isFeasible = requiredNextSgpa <= 10.0;
    final alreadyAchieved = requiredNextSgpa <= 0.0;
    final highestBoost = cgpa.findHighestImpactSubjectBoost();

    return Scaffold(
      appBar: AppBar(
        title: const Text('SGPA / CGPA Calculator'),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1120),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Editorial Hero Summary
                  EditorialHeroShell(
                    padding: const EdgeInsets.all(20),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final wide = constraints.maxWidth >= 660;
                        final leftStats = Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            EditorialHeroBadge(
                              dotColor: palette.lime,
                              textColor: palette.lime,
                              bgColor: const Color(0xFF08241E).withValues(alpha: 0.72),
                              borderColor: palette.lime.withValues(alpha: 0.35),
                              label: 'Semester Analytics • ${cgpa.totalCreditsSum} Credits',
                            ),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 24,
                              runSpacing: 12,
                              crossAxisAlignment: WrapCrossAlignment.end,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'CALCULATED SGPA',
                                      style: TextStyle(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: 0.7,
                                        color: palette.onForestMuted,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      cgpa.calculatedSgpa.toStringAsFixed(2),
                                      style: TextStyle(
                                        fontSize: 40,
                                        fontWeight: FontWeight.w800,
                                        height: 1.0,
                                        letterSpacing: -1.0,
                                        color: palette.onForest,
                                        fontFeatures: const [FontFeature.tabularFigures()],
                                      ),
                                    ),
                                  ],
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'PERCENTAGE EQUIVALENT',
                                      style: TextStyle(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: 0.7,
                                        color: palette.onForestMuted,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${cgpa.calculatedPercentage.toStringAsFixed(1)}%',
                                      style: TextStyle(
                                        fontSize: 28,
                                        fontWeight: FontWeight.w800,
                                        height: 1.08,
                                        color: palette.lime,
                                        fontFeatures: const [FontFeature.tabularFigures()],
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'Cumulative CGPA: ${cgpa.overallCgpa.toStringAsFixed(2)} • Formula: SGPA × 9.5',
                              style: TextStyle(
                                fontSize: 12.5,
                                color: palette.onForestMuted,
                              ),
                            ),
                          ],
                        );

                        final simulatorBox = EditorialGlassCardlet(
                          eyebrow: 'TARGET SIMULATOR',
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Goal CGPA: ${_targetCgpa.toStringAsFixed(2)}',
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w700,
                                      color: palette.onForest,
                                      fontFeatures: const [FontFeature.tabularFigures()],
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isFeasible
                                          ? palette.lime.withValues(alpha: 0.18)
                                          : palette.amberOnForest.withValues(alpha: 0.2),
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      alreadyAchieved
                                          ? 'On track'
                                          : isFeasible
                                              ? 'Need ${requiredNextSgpa.toStringAsFixed(2)}'
                                              : 'Needs >10.0',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: isFeasible
                                            ? palette.lime
                                            : palette.amberOnForest,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              SliderTheme(
                                data: SliderTheme.of(context).copyWith(
                                  activeTrackColor: palette.lime,
                                  inactiveTrackColor:
                                      palette.onForest.withValues(alpha: 0.2),
                                  thumbColor: palette.lime,
                                  overlayColor: palette.lime.withValues(alpha: 0.15),
                                ),
                                child: Slider(
                                  value: _targetCgpa,
                                  min: 6.5,
                                  max: 10.0,
                                  divisions: 35,
                                  onChanged: (val) =>
                                      setState(() => _targetCgpa = val),
                                ),
                              ),
                              Text(
                                'Completed: $_completedSemesters sem (${completedCredits}Cr) @ ${currentBaselineCgpa.toStringAsFixed(2)}',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color: palette.onForestMuted,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                children: [2, 3, 4, 5, 6].map((sem) {
                                  final selected = _completedSemesters == sem;
                                  return ChoiceChip(
                                    label: Text('${sem}S'),
                                    selected: selected,
                                    visualDensity: VisualDensity.compact,
                                    selectedColor: palette.lime,
                                    backgroundColor: const Color(0xFF08241E),
                                    labelStyle: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: selected
                                          ? palette.onLime
                                          : palette.onForestMuted,
                                    ),
                                    side: BorderSide(color: palette.forestBorder),
                                    onSelected: (_) => setState(
                                        () => _completedSemesters = sem),
                                  );
                                }).toList(),
                              ),
                            ],
                          ),
                        );

                        if (!wide) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              leftStats,
                              const SizedBox(height: 16),
                              simulatorBox,
                            ],
                          );
                        }

                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(flex: 6, child: leftStats),
                            const SizedBox(width: 18),
                            Expanded(flex: 5, child: simulatorBox),
                          ],
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Highest-Impact Grade Boost Advisor
                  if (highestBoost != null)
                    Container(
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        color: palette.surface,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: palette.border),
                        boxShadow: EGShadows.subtle(context),
                      ),
                      child: Wrap(
                        spacing: 12,
                        runSpacing: 10,
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: palette.emeraldSoft,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  Icons.auto_graph_rounded,
                                  color: palette.onEmeraldSoft,
                                ),
                              ),
                              const SizedBox(width: 12),
                              ConstrainedBox(
                                constraints: const BoxConstraints(maxWidth: 520),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Highest-Impact Grade Boost (+${highestBoost['delta']} SGPA)',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                        color: palette.ink,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'Raising ${highestBoost['subjectName']} (${highestBoost['credits']} Cr) from ${(highestBoost['currentGrade'] as double).toInt()} to ${(highestBoost['nextGrade'] as double).toInt()} lifts SGPA to ${(highestBoost['newSgpa'] as double).toStringAsFixed(2)}.',
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        color: palette.inkMuted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          FilledButton.tonalIcon(
                            style: FilledButton.styleFrom(
                              backgroundColor: palette.forest,
                              foregroundColor: palette.lime,
                              minimumSize: const Size(48, 44),
                            ),
                            onPressed: () {
                              context.read<CgpaProvider>().applyHighestImpactBoost();
                            },
                            icon: const Icon(Icons.bolt_rounded, size: 17),
                            label: const Text('Simulate Boost'),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 20),

                  // Subject Rows Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Subjects & Grades',
                        style: EGTypography.serif(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: palette.ink,
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () =>
                            context.read<CgpaProvider>().addSubject(),
                        icon: const Icon(Icons.add_circle_outline, size: 18),
                        label: const Text('Add Subject'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Subject Row List
                  ...List.generate(cgpa.subjects.length, (index) {
                    final item = cgpa.subjects[index];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: palette.surface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: palette.border),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            flex: 3,
                            child: TextFormField(
                              key: ValueKey('sub_name_$index'),
                              initialValue: item.name,
                              decoration: const InputDecoration(
                                isDense: true,
                                labelText: 'Course',
                                contentPadding: EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 10,
                                ),
                              ),
                              onChanged: (val) {
                                context.read<CgpaProvider>().updateSubject(
                                      index,
                                      val,
                                      item.credits,
                                      item.gradePoint,
                                    );
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            flex: 2,
                            child: DropdownButtonFormField<int>(
                              key: ValueKey('cr_${index}_${item.credits}'),
                              initialValue: item.credits,
                              isDense: true,
                              decoration: const InputDecoration(
                                isDense: true,
                                labelText: 'Credits',
                                contentPadding: EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 8,
                                ),
                              ),
                              items: [1, 2, 3, 4, 5, 6].map((c) {
                                return DropdownMenuItem(
                                  value: c,
                                  child: Text('$c Cr'),
                                );
                              }).toList(),
                              onChanged: (val) {
                                if (val != null) {
                                  context.read<CgpaProvider>().updateSubject(
                                        index,
                                        item.name,
                                        val,
                                        item.gradePoint,
                                      );
                                }
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            flex: 3,
                            child: DropdownButtonFormField<double>(
                              key: ValueKey('grade_${index}_${item.gradePoint}'),
                              initialValue: item.gradePoint,
                              isDense: true,
                              isExpanded: true,
                              decoration: const InputDecoration(
                                isDense: true,
                                labelText: 'Grade',
                                contentPadding: EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 8,
                                ),
                              ),
                              items: AppConstants.gradePoints.entries.map((e) {
                                return DropdownMenuItem(
                                  value: e.value,
                                  child: Text(
                                    e.key.split(' ').first,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                );
                              }).toList(),
                              onChanged: (val) {
                                if (val != null) {
                                  context.read<CgpaProvider>().updateSubject(
                                        index,
                                        item.name,
                                        item.credits,
                                        val,
                                      );
                                }
                              },
                            ),
                          ),
                          IconButton(
                            icon: Icon(
                              Icons.remove_circle_outline,
                              color: palette.crimson,
                              size: 20,
                            ),
                            onPressed: cgpa.subjects.length > 1
                                ? () => context
                                    .read<CgpaProvider>()
                                    .removeSubject(index)
                                : null,
                          ),
                        ],
                      ),
                    );
                  }),
                  const SizedBox(height: 16),

                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: palette.forest,
                            foregroundColor: palette.lime,
                            minimumSize: const Size(48, 48),
                          ),
                          onPressed: () {
                            final nextSem = cgpa.history.length + 1;
                            context
                                .read<CgpaProvider>()
                                .saveCurrentSemester(nextSem);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Semester $nextSem SGPA (${cgpa.calculatedSgpa}) saved to academic history!',
                                ),
                              ),
                            );
                          },
                          icon: const Icon(Icons.save_outlined),
                          label: const Text('Save Calculation to Academic History'),
                        ),
                      ),
                    ],
                  ),

                  if (cgpa.history.isNotEmpty) ...[
                    const SizedBox(height: 22),
                    Text(
                      'Saved Semester Trend',
                      style: EGTypography.serif(
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                        color: palette.ink,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: cgpa.history.map((record) {
                        return Container(
                          width: 155,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: palette.surface,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: palette.border),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Semester ${record.semester}',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: palette.inkMuted,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                record.sgpa.toStringAsFixed(2),
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                  color: palette.emerald,
                                  fontFeatures: const [FontFeature.tabularFigures()],
                                ),
                              ),
                              const SizedBox(height: 6),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(999),
                                child: LinearProgressIndicator(
                                  value: (record.sgpa / 10.0).clamp(0.0, 1.0),
                                  minHeight: 5,
                                  backgroundColor: palette.surfaceSubtle,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    palette.emerald,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${record.totalCredits} credits',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: palette.inkMuted,
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
