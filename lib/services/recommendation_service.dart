import 'package:flutter/material.dart';
import '../models/subject_model.dart';
import '../models/user_model.dart';
import '../providers/learning_provider.dart';
import '../providers/quiz_provider.dart';
import '../providers/career_provider.dart';
import '../views/learn/topic_detail_screen.dart';
import '../views/practice/quiz_play_screen.dart';
import '../views/career/career_detail_screen.dart';
import '../app/app_theme.dart';

class RecommendationItem {
  final String id;
  final String title;
  final String subtitle;
  final String actionLabel;
  final IconData icon;
  final Color color;
  final String category; // 'topic', 'quiz', 'roadmap', 'project'
  final void Function(BuildContext context)? onNavigate;

  RecommendationItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.actionLabel,
    required this.icon,
    required this.color,
    required this.category,
    this.onNavigate,
  });
}

class CareerReadinessSummary {
  final String careerTitle;
  final double overallReadiness; // 0.0 to 1.0
  final double technicalSkillsScore;
  final double projectsScore;
  final double resumeScore;
  final double interviewScore;
  final String nextBestAction;

  CareerReadinessSummary({
    required this.careerTitle,
    required this.overallReadiness,
    required this.technicalSkillsScore,
    required this.projectsScore,
    required this.resumeScore,
    required this.interviewScore,
    required this.nextBestAction,
  });
}

class DailyTaskItem {
  final String title;
  final String durationText;
  final IconData icon;
  final Color color;
  final bool isCompleted;
  final void Function(BuildContext context)? onAction;

  DailyTaskItem({
    required this.title,
    required this.durationText,
    required this.icon,
    required this.color,
    this.isCompleted = false,
    this.onAction,
  });
}

class RecommendationService {
  /// Determines the "Next Best Action" for a student based on their actual progress data
  List<RecommendationItem> getNextLearningRecommendations({
    required UserModel user,
    required LearningProvider learning,
    required QuizProvider quiz,
    required CareerProvider career,
  }) {
    final List<RecommendationItem> recs = [];

    // 1. Weak Topic Recommendation (if quiz accuracy < 55%)
    final weakTopics = quiz.getWeakTopicNames();
    if (weakTopics.isNotEmpty) {
      final weakTopicName = weakTopics.first;
      recs.add(
        RecommendationItem(
          id: 'rec_weak_$weakTopicName',
          title: 'Revise Weak Topic: $weakTopicName',
          subtitle: 'Your recent quiz accuracy in $weakTopicName is below 55%. Review concept before next test.',
          actionLabel: 'Revise Now',
          icon: Icons.warning_amber_rounded,
          color: AppColors.dangerRed,
          category: 'topic',
          onNavigate: (context) {
            // Find subject containing this weak topic
            for (final sub in learning.subjects) {
              for (final top in sub.topics) {
                if (top.title.toLowerCase().contains(weakTopicName.toLowerCase())) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => TopicDetailScreen(subjectId: sub.id, topic: top),
                    ),
                  );
                  return;
                }
              }
            }
            // Default fallback if not matched
            Navigator.push(context, MaterialPageRoute(builder: (_) => const QuizPlayScreen()));
          },
        ),
      );
    }

    // 2. Unfinished Topic Recommendation from user's primary subjects
    TopicModel? nextUnfinishedTopic;
    SubjectModel? parentSubject;

    for (final sub in learning.subjects) {
      for (final top in sub.topics) {
        if (!top.isCompleted) {
          nextUnfinishedTopic = top;
          parentSubject = sub;
          break;
        }
      }
      if (nextUnfinishedTopic != null) break;
    }

    if (nextUnfinishedTopic != null && parentSubject != null) {
      recs.add(
        RecommendationItem(
          id: 'rec_unfinished_${nextUnfinishedTopic.id}',
          title: 'Continue Topic: ${nextUnfinishedTopic.title}',
          subtitle: 'In Subject: ${parentSubject.name} (${parentSubject.code})',
          actionLabel: 'Resume Learning',
          icon: Icons.play_circle_fill_rounded,
          color: AppColors.primaryBlue,
          category: 'topic',
          onNavigate: (context) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => TopicDetailScreen(subjectId: parentSubject!.id, topic: nextUnfinishedTopic!),
              ),
            );
          },
        ),
      );
    }

    // 3. Quiz Practice Recommendation
    recs.add(
      RecommendationItem(
        id: 'rec_quiz_practice',
        title: 'Daily Practice Quiz Challenge',
        subtitle: 'Test your understanding in DSA & DBMS to earn +100 XP & maintain your ${user.studyStreak}-day streak.',
        actionLabel: 'Start Quiz',
        icon: Icons.stars_rounded,
        color: AppColors.accentAmber,
        category: 'quiz',
        onNavigate: (context) {
          quiz.startQuiz('dsa');
          Navigator.push(context, MaterialPageRoute(builder: (_) => const QuizPlayScreen()));
        },
      ),
    );

    // 4. Career Roadmap Progression
    if (career.roadmaps.isNotEmpty) {
      final activeRoadmap = career.roadmaps.first;
      recs.add(
        RecommendationItem(
          id: 'rec_career_${activeRoadmap.id}',
          title: 'Career Target: ${activeRoadmap.title}',
          subtitle: 'Progress: ${(activeRoadmap.completionPercentage * 100).toInt()}% • Next: Complete milestone projects.',
          actionLabel: 'View Roadmap',
          icon: Icons.explore_rounded,
          color: Colors.purple,
          category: 'roadmap',
          onNavigate: (context) {
            Navigator.push(context, MaterialPageRoute(builder: (_) => CareerDetailScreen(roadmap: activeRoadmap)));
          },
        ),
      );
    }

    return recs;
  }

  /// Calculates Career Readiness breakdown
  CareerReadinessSummary getCareerReadiness({
    required UserModel user,
    required LearningProvider learning,
    required QuizProvider quiz,
    required CareerProvider career,
  }) {
    final activeRoadmap = career.roadmaps.isNotEmpty ? career.roadmaps.first : null;
    final roadmapTitle = activeRoadmap?.title ?? 'Software Development Engineer';

    int totalTopics = 0;
    int completedTopics = 0;
    for (final sub in learning.subjects) {
      totalTopics += sub.topics.length;
      completedTopics += sub.topics.where((t) => t.isCompleted).length;
    }
    final double overallProgress = totalTopics > 0 ? completedTopics / totalTopics : 0.5;

    final techSkills = (overallProgress * 0.8 + 0.2).clamp(0.0, 1.0);
    final projectsScore = (career.projects.where((p) => p.isBookmarked).length / 3).clamp(0.2, 1.0);
    final resumeScore = (user.name.isNotEmpty && user.email.isNotEmpty && user.branch.isNotEmpty) ? 0.85 : 0.40;
    final interviewScore = (quiz.history.length / 5).clamp(0.3, 1.0);

    final overall = (techSkills * 0.35 + projectsScore * 0.25 + resumeScore * 0.20 + interviewScore * 0.20);

    String nextAction = 'Complete one machine-learning or full-stack project.';
    if (techSkills < 0.5) {
      nextAction = 'Complete core topics in Data Structures and Operating Systems.';
    } else if (interviewScore < 0.5) {
      nextAction = 'Attempt 3 technical practice quizzes in DSA & DBMS.';
    }

    return CareerReadinessSummary(
      careerTitle: roadmapTitle,
      overallReadiness: overall,
      technicalSkillsScore: techSkills,
      projectsScore: projectsScore,
      resumeScore: resumeScore,
      interviewScore: interviewScore,
      nextBestAction: nextAction,
    );
  }

  /// Builds actionable daily study plan
  List<DailyTaskItem> getDailyStudyPlan({
    required LearningProvider learning,
    required QuizProvider quiz,
    required CareerProvider career,
  }) {
    return [
      DailyTaskItem(
        title: 'DSA — Trees & Graph Traversal',
        durationText: '25 min',
        icon: Icons.account_tree_outlined,
        color: AppColors.primaryBlue,
        onAction: (context) {
          for (final sub in learning.subjects) {
            for (final top in sub.topics) {
              if (top.title.toLowerCase().contains('tree')) {
                Navigator.push(context, MaterialPageRoute(builder: (_) => TopicDetailScreen(subjectId: sub.id, topic: top)));
                return;
              }
            }
          }
        },
      ),
      DailyTaskItem(
        title: 'DBMS — SQL Normalization (1NF-3NF)',
        durationText: '20 min',
        icon: Icons.storage_rounded,
        color: AppColors.accentCyan,
        onAction: (context) {
          for (final sub in learning.subjects) {
            for (final top in sub.topics) {
              if (top.title.toLowerCase().contains('database') || top.title.toLowerCase().contains('sql')) {
                Navigator.push(context, MaterialPageRoute(builder: (_) => TopicDetailScreen(subjectId: sub.id, topic: top)));
                return;
              }
            }
          }
        },
      ),
      DailyTaskItem(
        title: 'Practice Speed Quiz Challenge',
        durationText: '15 min',
        icon: Icons.timer_outlined,
        color: AppColors.accentAmber,
        onAction: (context) {
          quiz.startQuiz('dsa');
          Navigator.push(context, MaterialPageRoute(builder: (_) => const QuizPlayScreen()));
        },
      ),
      DailyTaskItem(
        title: 'Python / Flutter Hands-on Coding',
        durationText: '20 min',
        icon: Icons.code_rounded,
        color: Colors.purple,
        onAction: (context) {
          Navigator.push(context, MaterialPageRoute(builder: (_) => const QuizPlayScreen()));
        },
      ),
    ];
  }
}
