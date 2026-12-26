import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/app_theme.dart';
import '../../providers/dsa_provider.dart';
import '../../services/url_launcher_service.dart';
import '../dsa/dsa_topic_screen.dart';

class PracticeHubScreen extends StatelessWidget {
  const PracticeHubScreen({super.key});

  static const List<Map<String, String>> practicePlatforms = [
    {
      'name': 'LeetCode',
      'category': 'DSA & Interview Prep',
      'url': 'https://leetcode.com/problemset/all/',
      'icon': 'terminal',
      'desc': 'Industry standard algorithmic problems with company tags.',
    },
    {
      'name': 'HackerRank',
      'category': 'Language & Problem Solving',
      'url': 'https://www.hackerrank.com/domains',
      'icon': 'code',
      'desc': 'Structured domain tracks for Python, SQL, C++, and algorithms.',
    },
    {
      'name': 'CodeChef',
      'category': 'Competitive Programming',
      'url': 'https://www.codechef.com/practice',
      'icon': 'psychology',
      'desc': 'Star-rated division contests and beginner problem ladders.',
    },
    {
      'name': 'Codeforces',
      'category': 'Advanced Algorithms',
      'url': 'https://codeforces.com/problemset',
      'icon': 'speed',
      'desc': 'Global competitive programming contest problems and ratings.',
    },
    {
      'name': 'Kaggle',
      'category': 'Data Science & ML',
      'url': 'https://www.kaggle.com/competitions',
      'icon': 'analytics',
      'desc': 'Real-world data science datasets, benchmarks, and competitions.',
    },
    {
      'name': 'GitHub Explore',
      'category': 'Open Source & Projects',
      'url': 'https://github.com/explore',
      'icon': 'hub',
      'desc': 'Discover open-source engineering repositories and contribution guides.',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dsaProv = context.watch<DsaProvider>();
    final dsaTopics = dsaProv.topics;
    final masteredCount = dsaTopics.where((t) => t.isCompleted).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Coding Practice & DSA Hub'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // External Platform Notice Card
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1E293B) : const Color(0xFFEFF6FF),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: isDark ? AppColors.darkBorder : const Color(0xFFBFDBFE)),
              ),
              child: const Row(
                children: [
                  Icon(Icons.info_outline_rounded, color: AppColors.primaryBlue, size: 22),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'These verified platforms are external practice destinations. ENGIGUIDE does not claim native account synchronization or automated scoring.',
                      style: TextStyle(fontSize: 12, height: 1.4),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Verified Practice Platforms
            const Text('Practice Platforms & Problem Sets', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                mainAxisExtent: 145,
              ),
              itemCount: practicePlatforms.length,
              itemBuilder: (context, index) {
                final plat = practicePlatforms[index];
                return Card(
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
                  ),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => UrlLauncherService.launchURL(plat['url']!),
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(plat['name']!, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                              const Icon(Icons.open_in_new_rounded, size: 14, color: AppColors.primaryBlue),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(plat['category']!, style: const TextStyle(fontSize: 10, color: AppColors.primaryBlue, fontWeight: FontWeight.w600)),
                          const SizedBox(height: 6),
                          Expanded(
                            child: Text(
                              plat['desc']!,
                              style: const TextStyle(fontSize: 11, color: Colors.grey, height: 1.25),
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 24),

            // DSA Masterclass Track Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Data Structures & Algorithms Track', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: Colors.green.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text('$masteredCount / ${dsaTopics.length} Mastered', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.green)),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // List of DSA Topics
            ...dsaTopics.map((topic) {
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                  side: BorderSide(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
                ),
                child: ListTile(
                  leading: Icon(
                    topic.isCompleted ? Icons.check_circle_rounded : Icons.code_rounded,
                    color: topic.isCompleted ? Colors.green : AppColors.primaryBlue,
                    size: 22,
                  ),
                  title: Text(topic.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  subtitle: Text('Time: ${topic.timeComplexity} | Space: ${topic.spaceComplexity}', style: const TextStyle(fontSize: 11, color: Colors.grey)),
                  trailing: const Icon(Icons.chevron_right_rounded, size: 18),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => DsaTopicScreen(topicId: topic.id)),
                    );
                  },
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
