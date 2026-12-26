import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/app_theme.dart';
import '../../providers/dsa_provider.dart';
import '../../widgets/editorial_panel.dart';
import 'dsa_topic_screen.dart';

class DsaLearningScreen extends StatefulWidget {
  const DsaLearningScreen({super.key});

  @override
  State<DsaLearningScreen> createState() => _DsaLearningScreenState();
}

class _DsaLearningScreenState extends State<DsaLearningScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _searchController.text = context.read<DsaProvider>().searchQuery;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = EngiPalette.of(context);
    final dsa = context.watch<DsaProvider>();

    final completedTopicsCount = dsa.completedCount;
    final totalTopics = dsa.totalCount;
    final overallProgress = dsa.dsaProgressPercentage;
    final filteredTopics = dsa.topics;

    const difficulties = ['All', 'Easy', 'Medium', 'Hard'];
    const languages = ['Python', 'C++', 'Java', 'C'];

    return Scaffold(
      appBar: AppBar(
        title: const Text('DSA Masterclass'),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1120),
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Editorial Hero Banner
                  EditorialHeroShell(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            EditorialHeroBadge(
                              dotColor: palette.lime,
                              textColor: palette.lime,
                              bgColor: const Color(0xFF08241E).withValues(alpha: 0.72),
                              borderColor: palette.lime.withValues(alpha: 0.35),
                              label: 'DATA STRUCTURES & ALGORITHMS',
                            ),
                            EditorialHeroBadge(
                              dotColor: palette.onForest,
                              textColor: palette.onLime,
                              bgColor: palette.lime,
                              borderColor: palette.lime,
                              showDot: false,
                              label: '$completedTopicsCount / $totalTopics Mastered',
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Polyglot Code Implementations & Interview Patterns',
                          style: EGTypography.serif(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: palette.onForest,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Filter by difficulty, switch default code snippets (${dsa.selectedLanguage}), and mark mastered concepts.',
                          style: TextStyle(
                            fontSize: 13,
                            color: palette.onForestMuted,
                          ),
                        ),
                        const SizedBox(height: 12),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(999),
                          child: LinearProgressIndicator(
                            value: overallProgress,
                            minHeight: 7,
                            backgroundColor:
                                palette.onForest.withValues(alpha: 0.16),
                            valueColor: AlwaysStoppedAnimation<Color>(palette.lime),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              'Language:',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: palette.onForestMuted,
                              ),
                            ),
                            ...languages.map((lang) {
                              final selected = dsa.selectedLanguage == lang;
                              return ChoiceChip(
                                label: Text(lang),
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
                                    .read<DsaProvider>()
                                    .setSelectedLanguage(lang),
                              );
                            }),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Search & Difficulty Filter Bar
                  TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Search DSA topic, pattern, or algorithm...',
                      prefixIcon: const Icon(Icons.search_rounded, size: 20),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear_rounded, size: 18),
                              onPressed: () {
                                _searchController.clear();
                                context.read<DsaProvider>().setSearchQuery('');
                                setState(() {});
                              },
                            )
                          : null,
                    ),
                    onChanged: (val) {
                      context.read<DsaProvider>().setSearchQuery(val);
                      setState(() {});
                    },
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: difficulties.map((diff) {
                      final selected = dsa.selectedDifficulty == diff;
                      final count = diff == 'All'
                          ? dsa.totalCount
                          : dsa.countByDifficulty(diff);
                      return FilterChip(
                        label: Text('$diff ($count)'),
                        selected: selected,
                        selectedColor: palette.forest,
                        checkmarkColor: palette.lime,
                        labelStyle: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: selected ? palette.onForest : palette.ink,
                        ),
                        onSelected: (_) => context
                            .read<DsaProvider>()
                            .setSelectedDifficulty(diff),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Topics (${filteredTopics.length})',
                        style: EGTypography.serif(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: palette.ink,
                        ),
                      ),
                      Text(
                        'Complexity & Interview Set',
                        style: TextStyle(fontSize: 12, color: palette.inkMuted),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  if (filteredTopics.isEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: palette.surface,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: palette.border),
                      ),
                      child: Column(
                        children: [
                          Icon(
                            Icons.search_off_rounded,
                            size: 36,
                            color: palette.inkMuted,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'No matching DSA topics found',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: palette.ink,
                            ),
                          ),
                          const SizedBox(height: 6),
                          TextButton(
                            onPressed: () {
                              _searchController.clear();
                              final prov = context.read<DsaProvider>();
                              prov.setSearchQuery('');
                              prov.setSelectedDifficulty('All');
                              setState(() {});
                            },
                            child: const Text('Reset Filters'),
                          ),
                        ],
                      ),
                    )
                  else
                    ...filteredTopics.map((topic) {
                      final Color difficultyColor;
                      if (topic.difficulty.toLowerCase() == 'hard') {
                        difficultyColor = palette.crimson;
                      } else if (topic.difficulty.toLowerCase() == 'medium') {
                        difficultyColor = palette.amber;
                      } else {
                        difficultyColor = palette.emerald;
                      }

                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        decoration: BoxDecoration(
                          color: palette.surface,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: topic.isCompleted
                                ? palette.emerald.withValues(alpha: 0.45)
                                : palette.border,
                          ),
                          boxShadow: EGShadows.subtle(context),
                        ),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(18),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => DsaTopicScreen(topicId: topic.id),
                              ),
                            );
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(11),
                                  decoration: BoxDecoration(
                                    color: difficultyColor.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Icon(
                                    Icons.hub_outlined,
                                    color: difficultyColor,
                                    size: 22,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        topic.title,
                                        style: TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w700,
                                          color: palette.ink,
                                        ),
                                      ),
                                      const SizedBox(height: 5),
                                      Wrap(
                                        spacing: 8,
                                        runSpacing: 4,
                                        crossAxisAlignment:
                                            WrapCrossAlignment.center,
                                        children: [
                                          EditorialStatusChip(
                                            label: topic.difficulty.toUpperCase(),
                                            bg: difficultyColor.withValues(alpha: 0.12),
                                            fg: difficultyColor,
                                          ),
                                          Text(
                                            '${topic.practiceQuestions.length} Problems • ${topic.timeComplexity}',
                                            style: TextStyle(
                                              fontSize: 11.5,
                                              color: palette.inkMuted,
                                              fontFeatures: const [
                                                FontFeature.tabularFigures(),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  tooltip: topic.isCompleted
                                      ? 'Mark incomplete'
                                      : 'Mark mastered',
                                  onPressed: () => context
                                      .read<DsaProvider>()
                                      .toggleDsaTopicCompletion(topic.id),
                                  icon: Icon(
                                    topic.isCompleted
                                        ? Icons.check_circle_rounded
                                        : Icons.radio_button_unchecked_rounded,
                                    color: topic.isCompleted
                                        ? palette.emerald
                                        : palette.inkMuted,
                                  ),
                                ),
                                Icon(
                                  Icons.chevron_right_rounded,
                                  color: palette.inkMuted,
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
