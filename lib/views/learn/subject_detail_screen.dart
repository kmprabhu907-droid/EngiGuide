import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/app_theme.dart';
import '../../models/subject_model.dart';
import '../../providers/learning_provider.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/animated_press_card.dart';
import '../../widgets/progress_ring.dart';
import 'topic_detail_screen.dart';

class SubjectDetailScreen extends StatelessWidget {
  final SubjectModel subject;

  const SubjectDetailScreen({super.key, required this.subject});

  @override
  Widget build(BuildContext context) {
    final learning = context.watch<LearningProvider>();
    final currentSub = learning.subjects.firstWhere((s) => s.id == subject.id, orElse: () => subject);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final completedTopicsCount = currentSub.topics.where((t) => t.isCompleted).length;
    final progress = currentSub.topics.isNotEmpty ? completedTopicsCount / currentSub.topics.length : 0.0;

    return Scaffold(
      appBar: AppBar(
        title: Text(currentSub.name),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Subject Progress Banner
              AnimatedPressCard(
                backgroundColor: isDark ? const Color(0xFF1E293B) : const Color(0xFFEFF6FF),
                border: Border.all(color: isDark ? const Color(0xFF334155) : const Color(0xFFDBEAFE)),
                child: Row(
                  children: [
                    ProgressRing(
                      progress: progress,
                      size: 56,
                      strokeWidth: 5,
                      progressColor: AppColors.primaryBlue,
                      centerWidget: Text(
                        '${(progress * 100).toInt()}%',
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primaryBlue),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            currentSub.name,
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '$completedTopicsCount of ${currentSub.topics.length} Topics Completed',
                            style: TextStyle(fontSize: 12, color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),

              const Text(
                'Syllabus Topics',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, letterSpacing: -0.3),
              ),
              const SizedBox(height: AppSpacing.md),

              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: currentSub.topics.length,
                itemBuilder: (context, index) {
                  final topic = currentSub.topics[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.md),
                    child: AnimatedPressCard(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => TopicDetailScreen(
                              subjectId: currentSub.id,
                              topic: topic,
                            ),
                          ),
                        );
                      },
                      child: Row(
                        children: [
                          Checkbox(
                            value: topic.isCompleted,
                            activeColor: AppColors.primaryBlue,
                            onChanged: (val) {
                              final auth = context.read<AuthProvider>();
                              context.read<LearningProvider>().toggleTopicCompletion(currentSub.id, topic.id, auth.user?.uid);
                            },
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  topic.title,
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    decoration: topic.isCompleted ? TextDecoration.lineThrough : null,
                                    color: topic.isCompleted ? Colors.grey : null,
                                  ),
                                ),
                                if (topic.explanation.isNotEmpty) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    topic.explanation,
                                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ],
                            ),
                          ),
                          const Icon(Icons.chevron_right, color: Colors.grey),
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
}
