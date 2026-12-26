import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/app_theme.dart';
import '../../providers/quiz_provider.dart';
import '../../providers/user_provider.dart';
import '../../widgets/animated_press_card.dart';
import '../../widgets/section_header.dart';
import 'quiz_play_screen.dart';

class QuizPlatformScreen extends StatelessWidget {
  const QuizPlatformScreen({super.key});

  final List<Map<String, String>> _quizCategories = const [
    {'id': 'dsa', 'title': 'Data Structures & Algorithms (DSA)', 'description': 'Arrays, Trees, Graphs, Sorting & Dynamic Programming'},
    {'id': 'dbms', 'title': 'Database Management Systems (DBMS)', 'description': 'SQL Queries, Normalization (1NF-3NF), Indexing & Transactions'},
    {'id': 'os', 'title': 'Operating Systems (OS)', 'description': 'Process Scheduling, Deadlocks, Paging & Virtual Memory'},
    {'id': 'cn', 'title': 'Computer Networks (CN)', 'description': 'OSI Model, TCP/IP Protocols, IP Addressing & Routing'},
    {'id': 'prog', 'title': 'Programming & OOPs', 'description': 'C++, Java, Python Fundamentals, OOPs & Memory Management'},
    {'id': 'ds', 'title': 'Data Science & Analytics', 'description': 'Statistics, Pandas, SQL Data Querying & Visualization'},
    {'id': 'aiml', 'title': 'AI & Machine Learning', 'description': 'Supervised Learning, Neural Networks & PyTorch'},
    {'id': 'aptitude', 'title': 'Quantitative Aptitude', 'description': 'Speed Math, Permutations, Probability & Logic'},
  ];

  @override
  Widget build(BuildContext context) {
    final quizProvider = context.watch<QuizProvider>();
    final user = context.watch<UserProvider>().userProfile;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Practice & Quizzes'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Daily Challenge Hero Card
              AnimatedPressCard(
                backgroundColor: isDark ? const Color(0xFF1E293B) : const Color(0xFFFFFBEB),
                border: Border.all(
                  color: isDark ? const Color(0xFF334155) : const Color(0xFFFDE68A),
                ),
                onTap: () {
                  quizProvider.startQuiz('cse');
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const QuizPlayScreen()));
                },
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: AppColors.accentAmber.withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.stars_rounded, color: AppColors.accentAmber, size: 32),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: const [
                              Text('DAILY CHALLENGE', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 10, letterSpacing: 1.0, color: AppColors.accentAmber)),
                              SizedBox(width: 6),
                              Icon(Icons.local_fire_department, color: Colors.orange, size: 14),
                            ],
                          ),
                          const SizedBox(height: 2),
                          const Text('Computer Science Speed Test', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                          const SizedBox(height: 2),
                          Text('Earn +100 XP & maintain your ${user.studyStreak}-day streak!', style: const TextStyle(fontSize: 11, color: Colors.grey)),
                        ],
                      ),
                    ),
                    const Icon(Icons.arrow_forward_ios_rounded, color: AppColors.accentAmber, size: 18),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),

              // Gamification XP & Level Summary
              Row(
                children: [
                  Expanded(
                    child: AnimatedPressCard(
                      child: Column(
                        children: [
                          const Icon(Icons.military_tech_outlined, color: AppColors.accentAmber, size: 28),
                          const SizedBox(height: 4),
                          Text('${user.xp} XP', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 2),
                          Text('Level ${user.level} Engineer', style: const TextStyle(fontSize: 11, color: Colors.grey)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: AnimatedPressCard(
                      child: Column(
                        children: [
                          const Icon(Icons.local_fire_department_outlined, color: Colors.orange, size: 28),
                          const SizedBox(height: 4),
                          Text('${user.studyStreak} Days', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 2),
                          const Text('Current Streak', style: TextStyle(fontSize: 11, color: Colors.grey)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),

              const SectionHeader(
                title: 'Quiz Categories',
                subtitle: 'Test your engineering knowledge across departments',
              ),

              // Quiz Categories Grid
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _quizCategories.length,
                itemBuilder: (context, index) {
                  final cat = _quizCategories[index];

                  Color catColor;
                  if (cat['id'] == 'cse') {
                    catColor = AppColors.primaryBlue;
                  } else if (cat['id'] == 'ece') {
                    catColor = AppColors.accentCyan;
                  } else {
                    catColor = AppColors.accentViolet;
                  }

                  return Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.md),
                    child: AnimatedPressCard(
                      onTap: () {
                        quizProvider.startQuiz(cat['id']!);
                        Navigator.push(context, MaterialPageRoute(builder: (_) => const QuizPlayScreen()));
                      },
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(AppSpacing.md),
                            decoration: BoxDecoration(
                              color: catColor.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(AppRadius.md),
                            ),
                            child: Icon(Icons.quiz_outlined, color: catColor, size: 26),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  cat['title']!,
                                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  cat['description']!,
                                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          ElevatedButton(
                            onPressed: () {
                              quizProvider.startQuiz(cat['id']!);
                              Navigator.push(context, MaterialPageRoute(builder: (_) => const QuizPlayScreen()));
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: catColor,
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                            ),
                            child: const Text('Start', style: TextStyle(fontSize: 12)),
                          ),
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
