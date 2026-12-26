import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/app_theme.dart';
import '../../providers/dsa_provider.dart';
import '../../providers/learning_provider.dart';
import '../../providers/quiz_provider.dart';
import '../../widgets/editorial_panel.dart';
import '../../widgets/hub_destination_tile.dart';
import '../ai/ai_assistant_screen.dart';
import '../branch/branch_comparison_screen.dart';
import '../branch/branch_recommendation_screen.dart';
import '../dsa/dsa_learning_screen.dart';
import '../explore/explore_screen.dart';
import '../learn/learn_screen.dart';
import '../learn/subject_detail_screen.dart';
import '../learning/learning_resources_screen.dart';
import '../practice/practice_hub_screen.dart';
import '../practice/quiz_platform_screen.dart';
import '../search/global_search_delegate.dart';
import '../skills/skills_explorer_screen.dart';

/// Editorial Learn Mastery Dashboard consolidating AI Tutor, Weak-Topic Radar,
/// DSA polyglot tracker, Quizzes, Subject progress filters, and Branch explorer.
class LearnHubScreen extends StatefulWidget {
  const LearnHubScreen({super.key});

  @override
  State<LearnHubScreen> createState() => _LearnHubScreenState();
}

class _LearnHubScreenState extends State<LearnHubScreen> {
  String _subjectFilter = 'All'; // 'All', 'In Progress', 'Completed'

  @override
  Widget build(BuildContext context) {
    final palette = EngiPalette.of(context);
    final learning = context.watch<LearningProvider>();
    final dsa = context.watch<DsaProvider>();
    final quiz = context.watch<QuizProvider>();

    final overallSyllabus = learning.overallProgress;
    final syllabusPercent = (overallSyllabus * 100).round();
    final weakTopics = quiz.getWeakTopicNames();

    int completedTopicsTotal = 0;
    int totalTopicsTotal = 0;
    for (final s in learning.subjects) {
      totalTopicsTotal += s.topics.length;
      completedTopicsTotal += s.topics.where((t) => t.isCompleted).length;
    }

    final filteredSubjects = learning.subjects.where((sub) {
      final done = sub.topics.where((t) => t.isCompleted).length;
      final total = sub.topics.length;
      if (_subjectFilter == 'Completed') {
        return total > 0 && done == total;
      }
      if (_subjectFilter == 'In Progress') {
        return done < total;
      }
      return true;
    }).toList();

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWideDesktop = constraints.maxWidth >= 820;
            final isTwoColumnGrid = constraints.maxWidth >= 700;

            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1200),
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(
                    isWideDesktop ? 28 : 16,
                    isWideDesktop ? 20 : 12,
                    isWideDesktop ? 28 : 16,
                    28,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      EditorialTabHeader(
                        title: 'Learn',
                        pillText: '$syllabusPercent% syllabus',
                        subtitle:
                            'Subjects, verified resources, DSA track, quizzes, AI Tutor, and branch exploration',
                        isWideDesktop: isWideDesktop,
                        trailing: Semantics(
                          button: true,
                          label: 'Search subjects, resources, and branches',
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(48, 42),
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                            ),
                            icon: const Icon(Icons.search_rounded, size: 18),
                            label: const Text('Search'),
                            onPressed: () {
                              showSearch(
                                context: context,
                                delegate: EngiGuideSearchDelegate(),
                              );
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // AI Engineering Tutor + Weak-Topic & Mastery Radar Hero
                      EditorialHeroShell(
                        padding: EdgeInsets.all(isWideDesktop ? 22 : 16),
                        child: isWideDesktop
                            ? Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    flex: 7,
                                    child: _buildTutorHeroLeft(
                                      context: context,
                                      palette: palette,
                                      branch: learning.selectedBranch,
                                      semester: learning.selectedSemester,
                                    ),
                                  ),
                                  const SizedBox(width: 20),
                                  Expanded(
                                    flex: 5,
                                    child: _buildMasteryRadarGlass(
                                      context: context,
                                      palette: palette,
                                      syllabusPercent: syllabusPercent,
                                      completedTopics: completedTopicsTotal,
                                      totalTopics: totalTopicsTotal,
                                      dsa: dsa,
                                      weakTopics: weakTopics,
                                      quizAttempts: quiz.attemptHistory.length,
                                    ),
                                  ),
                                ],
                              )
                            : Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  _buildTutorHeroLeft(
                                    context: context,
                                    palette: palette,
                                    branch: learning.selectedBranch,
                                    semester: learning.selectedSemester,
                                  ),
                                  const SizedBox(height: 14),
                                  _buildMasteryRadarGlass(
                                    context: context,
                                    palette: palette,
                                    syllabusPercent: syllabusPercent,
                                    completedTopics: completedTopicsTotal,
                                    totalTopics: totalTopicsTotal,
                                    dsa: dsa,
                                    weakTopics: weakTopics,
                                    quizAttempts: quiz.attemptHistory.length,
                                  ),
                                ],
                              ),
                      ),
                      const SizedBox(height: 18),

                      // DSA Quick Language & Difficulty Strip
                      _buildDsaQuickCard(
                        context: context,
                        palette: palette,
                        dsa: dsa,
                      ),
                      const SizedBox(height: 18),

                      // Core Learning Destinations
                      Text(
                        'Study & Practice Studio',
                        style: EGTypography.serif(
                          fontSize: 19,
                          fontWeight: FontWeight.w700,
                          color: palette.ink,
                        ),
                      ),
                      const SizedBox(height: 10),
                      _buildStudyGrid(
                        context: context,
                        palette: palette,
                        isTwoColumnGrid: isTwoColumnGrid,
                        learning: learning,
                        dsa: dsa,
                        quiz: quiz,
                        syllabusPercent: syllabusPercent,
                        weakCount: weakTopics.length,
                      ),
                      const SizedBox(height: 16),

                      // Branch Discovery & Skills Bar
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(48, 46),
                            ),
                            icon: const Icon(Icons.explore_outlined, size: 18),
                            label: const Text('Browse All Skills'),
                            onPressed: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const SkillsExplorerScreen(),
                              ),
                            ),
                          ),
                          OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(48, 46),
                            ),
                            icon: const Icon(Icons.compare_arrows_rounded, size: 18),
                            label: const Text('Compare Branches'),
                            onPressed: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const BranchComparisonScreen(),
                              ),
                            ),
                          ),
                          OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(48, 46),
                            ),
                            icon: const Icon(Icons.assistant_outlined, size: 18),
                            label: const Text('Branch Finder'),
                            onPressed: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const BranchRecommendationScreen(),
                              ),
                            ),
                          ),
                        ],
                      ),

                      if (learning.subjects.isNotEmpty) ...[
                        const SizedBox(height: 22),
                        Wrap(
                          spacing: 10,
                          runSpacing: 8,
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              'Jump Into a Subject',
                              style: EGTypography.serif(
                                fontSize: 19,
                                fontWeight: FontWeight.w700,
                                color: palette.ink,
                              ),
                            ),
                            Wrap(
                              spacing: 6,
                              children: ['All', 'In Progress', 'Completed']
                                  .map((filter) {
                                final selected = _subjectFilter == filter;
                                return ChoiceChip(
                                  label: Text(filter),
                                  selected: selected,
                                  visualDensity: VisualDensity.compact,
                                  selectedColor: palette.forest,
                                  labelStyle: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    color: selected
                                        ? palette.onForest
                                        : palette.ink,
                                  ),
                                  onSelected: (_) =>
                                      setState(() => _subjectFilter = filter),
                                );
                              }).toList(),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        if (filteredSubjects.isEmpty)
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: palette.surface,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: palette.border),
                            ),
                            child: Text(
                              'No subjects match the "$_subjectFilter" filter yet.',
                              style: TextStyle(
                                fontSize: 13,
                                color: palette.inkMuted,
                              ),
                            ),
                          )
                        else
                          LayoutBuilder(
                            builder: (context, subConstraints) {
                              final cardWidth = subConstraints.maxWidth >= 700
                                  ? (subConstraints.maxWidth - 20) / 3
                                  : (subConstraints.maxWidth >= 460
                                      ? (subConstraints.maxWidth - 10) / 2
                                      : subConstraints.maxWidth);
                              return Wrap(
                                spacing: 10,
                                runSpacing: 10,
                                children: filteredSubjects.take(6).map((sub) {
                                  final done = sub.topics
                                      .where((t) => t.isCompleted)
                                      .length;
                                  final total = sub.topics.length;
                                  final pct = total == 0
                                      ? 0.0
                                      : (done / total).clamp(0.0, 1.0);
                                  return SizedBox(
                                    width: cardWidth,
                                    child: Material(
                                      color: palette.surface,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(16),
                                        side: BorderSide(color: palette.border),
                                      ),
                                      clipBehavior: Clip.antiAlias,
                                      child: InkWell(
                                        onTap: () => Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) =>
                                                SubjectDetailScreen(subject: sub),
                                          ),
                                        ),
                                        child: Padding(
                                          padding: const EdgeInsets.all(14),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Row(
                                                children: [
                                                  Expanded(
                                                    child: Text(
                                                      sub.name,
                                                      style: TextStyle(
                                                        fontSize: 14,
                                                        fontWeight: FontWeight.w700,
                                                        color: palette.ink,
                                                      ),
                                                      maxLines: 1,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                    ),
                                                  ),
                                                  const SizedBox(width: 6),
                                                  Text(
                                                    '${(pct * 100).round()}%',
                                                    style: TextStyle(
                                                      fontSize: 12,
                                                      fontWeight: FontWeight.w800,
                                                      color: palette.emerald,
                                                      fontFeatures: const [
                                                        FontFeature.tabularFigures(),
                                                      ],
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              const SizedBox(height: 6),
                                              ClipRRect(
                                                borderRadius:
                                                    BorderRadius.circular(999),
                                                child: LinearProgressIndicator(
                                                  value: pct,
                                                  minHeight: 5,
                                                  backgroundColor:
                                                      palette.surfaceSubtle,
                                                  valueColor:
                                                      AlwaysStoppedAnimation<Color>(
                                                    palette.emerald,
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(height: 6),
                                              Text(
                                                '$done / $total topics completed',
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  color: palette.inkMuted,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                                }).toList(),
                              );
                            },
                          ),
                      ],
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildTutorHeroLeft({
    required BuildContext context,
    required EngiPalette palette,
    required String branch,
    required int semester,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        EditorialHeroBadge(
          dotColor: palette.lime,
          textColor: palette.lime,
          bgColor: const Color(0xFF08241E).withValues(alpha: 0.72),
          borderColor: palette.lime.withValues(alpha: 0.35),
          icon: Icons.psychology_rounded,
          showDot: false,
          label: 'AI ENGINEERING TUTOR',
        ),
        const SizedBox(height: 12),
        Text(
          'Ask doubts, debug lab code, or revise exam concepts',
          style: EGTypography.serif(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            height: 1.15,
            color: palette.onForest,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Context-aware study mentor calibrated for $branch (Sem $semester).',
          style: TextStyle(fontSize: 13, color: palette.onForestMuted),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: palette.lime,
                foregroundColor: palette.onLime,
                minimumSize: const Size(48, 46),
              ),
              icon: const Icon(Icons.chat_bubble_outline_rounded, size: 18),
              label: const Text('Open AI Tutor'),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AiAssistantScreen()),
              ),
            ),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: palette.onForest,
                side: BorderSide(color: palette.forestBorder),
                backgroundColor: const Color(0xFF08241E).withValues(alpha: 0.4),
                minimumSize: const Size(48, 46),
              ),
              icon: const Icon(Icons.quiz_outlined, size: 18),
              label: const Text('Timed Quizzes'),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const QuizPlatformScreen()),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildMasteryRadarGlass({
    required BuildContext context,
    required EngiPalette palette,
    required int syllabusPercent,
    required int completedTopics,
    required int totalTopics,
    required DsaProvider dsa,
    required List<String> weakTopics,
    required int quizAttempts,
  }) {
    final dsaPct = (dsa.dsaProgressPercentage * 100).round();
    return EditorialGlassCardlet(
      eyebrow: 'MASTERY & WEAK-TOPIC RADAR',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              EditorialRingGauge(
                size: 56,
                fraction: (syllabusPercent / 100.0).clamp(0.0, 1.0),
                activeColor: palette.lime,
                trackColor: palette.onForest.withValues(alpha: 0.16),
                strokeWidth: 5,
                center: Text(
                  '$syllabusPercent%',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: palette.onForest,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$completedTopics/$totalTopics topics done',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: palette.onForest,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'DSA $dsaPct% • $quizAttempts quiz attempts',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: palette.onForestMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFF08241E).withValues(alpha: 0.72),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: palette.forestBorder),
            ),
            child: Text(
              weakTopics.isEmpty
                  ? 'Quiz Radar: All attempted categories above 55%'
                  : 'Needs Revision: ${weakTopics.take(2).join(', ')}',
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: weakTopics.isEmpty ? palette.lime : palette.amberOnForest,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDsaQuickCard({
    required BuildContext context,
    required EngiPalette palette,
    required DsaProvider dsa,
  }) {
    const langs = ['Python', 'C++', 'Java', 'C'];
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: palette.border),
        boxShadow: EGShadows.subtle(context),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 10,
            runSpacing: 8,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.code_rounded, color: palette.emerald, size: 20),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      'DSA Track (${dsa.completedCount}/${dsa.totalCount} Mastered)',
                      style: EGTypography.serif(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: palette.ink,
                      ),
                    ),
                  ),
                ],
              ),
              TextButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const DsaLearningScreen()),
                ),
                child: const Text('Open DSA Studio →'),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              ...['Easy', 'Medium', 'Hard'].map((diff) {
                return EditorialStatusChip(
                  label:
                      '$diff ${dsa.completedByDifficulty(diff)}/${dsa.countByDifficulty(diff)}',
                  bg: palette.surfaceSubtle,
                  fg: palette.ink,
                );
              }),
              const SizedBox(width: 4),
              ...langs.map((lang) {
                final selected = dsa.selectedLanguage == lang;
                return ChoiceChip(
                  label: Text(lang),
                  selected: selected,
                  visualDensity: VisualDensity.compact,
                  selectedColor: palette.forest,
                  labelStyle: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: selected ? palette.onForest : palette.ink,
                  ),
                  onSelected: (_) =>
                      context.read<DsaProvider>().setSelectedLanguage(lang),
                );
              }),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStudyGrid({
    required BuildContext context,
    required EngiPalette palette,
    required bool isTwoColumnGrid,
    required LearningProvider learning,
    required DsaProvider dsa,
    required QuizProvider quiz,
    required int syllabusPercent,
    required int weakCount,
  }) {
    final cards = [
      HubDestinationTile(
        icon: Icons.menu_book_rounded,
        title: 'Engineering Subjects',
        badgeLabel: '$syllabusPercent% done',
        progress: learning.overallProgress,
        subtitle: '${learning.subjects.length} curriculum courses with notes & progress',
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const LearnScreen()),
        ),
      ),
      HubDestinationTile(
        icon: Icons.library_books_rounded,
        title: 'Verified Learning Resources',
        badgeLabel: 'Curated',
        subtitle: 'Curated lectures, official docs & textbooks organized by tier',
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const LearningResourcesScreen()),
        ),
      ),
      HubDestinationTile(
        icon: Icons.code_rounded,
        title: 'DSA Track',
        badgeLabel: '${dsa.completedCount}/${dsa.totalCount}',
        progress: dsa.dsaProgressPercentage,
        subtitle: 'Difficulty filters, live search & ${dsa.selectedLanguage} snippets',
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const DsaLearningScreen()),
        ),
      ),
      HubDestinationTile(
        icon: Icons.quiz_rounded,
        iconBg: weakCount > 0 ? palette.amberSoft : palette.emeraldSoft,
        iconColor: weakCount > 0 ? palette.amber : palette.onEmeraldSoft,
        title: 'Quizzes & Practice',
        badgeLabel: weakCount > 0
            ? '$weakCount weak topic${weakCount == 1 ? '' : 's'}'
            : '${quiz.attemptHistory.length} runs',
        badgeBg: weakCount > 0 ? palette.amberSoft : palette.surfaceSubtle,
        badgeTextColor: weakCount > 0 ? palette.amber : palette.ink,
        subtitle: 'Timed subject quizzes with weak-topic tracking',
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const QuizPlatformScreen()),
        ),
      ),
      HubDestinationTile(
        icon: Icons.terminal_rounded,
        title: 'Coding Practice Hub',
        subtitle: 'Hands-on problem practice & coding challenges',
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const PracticeHubScreen()),
        ),
      ),
      HubDestinationTile(
        icon: Icons.account_tree_rounded,
        title: 'Branch & Curriculum Explorer',
        badgeLabel: '40 branches',
        subtitle: 'Explore 40 engineering branches & semester syllabi',
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const ExploreScreen()),
        ),
      ),
    ];

    if (!isTwoColumnGrid) {
      return Column(
        children: cards
            .map((c) => Padding(padding: const EdgeInsets.only(bottom: 10), child: c))
            .toList(),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final w = (constraints.maxWidth - 12) / 2;
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: cards.map((c) => SizedBox(width: w, child: c)).toList(),
        );
      },
    );
  }
}
