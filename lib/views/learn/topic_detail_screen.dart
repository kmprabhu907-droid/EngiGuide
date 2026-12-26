import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/app_theme.dart';
import '../../models/subject_model.dart';
import '../../providers/learning_provider.dart';
import '../../providers/user_provider.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/animated_press_card.dart';
import '../ai/ai_assistant_screen.dart';
import '../practice/quiz_play_screen.dart';

class TopicDetailScreen extends StatelessWidget {
  final String subjectId;
  final TopicModel topic;

  const TopicDetailScreen({super.key, required this.subjectId, required this.topic});

  @override
  Widget build(BuildContext context) {
    final learning = context.watch<LearningProvider>();
    final userProvider = context.watch<UserProvider>();
    final currentSub = learning.subjects.firstWhere((s) => s.id == subjectId, orElse: () => learning.subjects.first);
    final currentTopic = currentSub.topics.firstWhere((t) => t.id == topic.id, orElse: () => topic);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isBookmarked = userProvider.userProfile.bookmarks.contains(currentTopic.id);

    return Scaffold(
      appBar: AppBar(
        title: Text(currentTopic.title),
        actions: [
          IconButton(
            icon: Icon(
              isBookmarked ? Icons.bookmark : Icons.bookmark_border_rounded,
              color: isBookmarked ? AppColors.accentAmber : null,
            ),
            tooltip: 'Bookmark Topic',
            onPressed: () {
              context.read<UserProvider>().toggleBookmark(currentTopic.id);
            },
          ),
          IconButton(
            icon: Icon(
              currentTopic.isCompleted ? Icons.check_circle : Icons.check_circle_outline,
              color: currentTopic.isCompleted ? AppColors.successGreen : null,
            ),
            tooltip: 'Mark Complete',
            onPressed: () {
              final auth = context.read<AuthProvider>();
              context.read<LearningProvider>().toggleTopicCompletion(subjectId, currentTopic.id, auth.user?.uid);
            },
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Topic Overview Header
              AnimatedPressCard(
                backgroundColor: isDark ? AppColors.darkSurface : Colors.white,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            currentTopic.title,
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, letterSpacing: -0.3),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: currentTopic.isCompleted ? AppColors.successGreen.withValues(alpha: 0.15) : AppColors.primaryBlue.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                          ),
                          child: Text(
                            currentTopic.isCompleted ? 'Completed' : 'In Progress',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: currentTopic.isCompleted ? AppColors.successGreen : AppColors.primaryBlue,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      currentTopic.explanation,
                      style: TextStyle(
                        fontSize: 14,
                        height: 1.6,
                        color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),

              // Key Concepts
              if (currentTopic.importantConcepts.isNotEmpty) ...[
                const Text('Key Important Concepts', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: AppSpacing.sm),
                AnimatedPressCard(
                  child: Column(
                    children: currentTopic.importantConcepts
                        .map(
                          (concept) => Padding(
                            padding: const EdgeInsets.only(bottom: 8.0),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(Icons.check_circle_outline, size: 18, color: AppColors.primaryBlue),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    concept,
                                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
              ],

              // Practice Questions
              if (currentTopic.practiceQuestions.isNotEmpty) ...[
                const Text('Practice Questions & Challenges', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: AppSpacing.sm),
                ...currentTopic.practiceQuestions.map(
                  (q) => Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.md),
                    child: AnimatedPressCard(
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppColors.accentViolet.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(AppRadius.sm),
                            ),
                            child: const Icon(Icons.help_outline_rounded, color: AppColors.accentViolet, size: 20),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Text(
                              q,
                              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
              ],

              // Action Toolbar
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const AiAssistantScreen(),
                          ),
                        );
                      },
                      icon: const Icon(Icons.psychology_outlined, color: AppColors.accentViolet),
                      label: const Text('Ask AI Tutor', style: TextStyle(color: AppColors.accentViolet)),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const QuizPlayScreen(),
                          ),
                        );
                      },
                      icon: const Icon(Icons.play_arrow_rounded),
                      label: const Text('Take Quiz'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}
