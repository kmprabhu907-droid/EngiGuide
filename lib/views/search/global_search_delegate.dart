import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/app_theme.dart';
import '../../providers/learning_provider.dart';
import '../../providers/career_provider.dart';
import '../learn/subject_detail_screen.dart';
import '../learn/topic_detail_screen.dart';
import '../career/career_detail_screen.dart';
import '../practice/quiz_play_screen.dart';
import '../career/placement_prep_screen.dart';
import '../career/project_detail_screen.dart';

class EngiGuideSearchDelegate extends SearchDelegate<String> {
  @override
  String get searchFieldLabel => 'Search subjects, topics, roadmaps, quizzes...';

  @override
  List<Widget>? buildActions(BuildContext context) {
    return [
      if (query.isNotEmpty)
        IconButton(
          icon: const Icon(Icons.clear_rounded),
          onPressed: () {
            query = '';
            showSuggestions(context);
          },
        ),
    ];
  }

  @override
  Widget? buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back_rounded),
      onPressed: () => close(context, ''),
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    return _buildSearchResults(context);
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    return _buildSearchResults(context);
  }

  Widget _buildSearchResults(BuildContext context) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_rounded, size: 56, color: Colors.grey.shade400),
            const SizedBox(height: 12),
            const Text(
              'Global Search Engine',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            const Text(
              'Search across subjects, topics, career roadmaps, projects & quizzes',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
      );
    }

    final learning = context.watch<LearningProvider>();
    final career = context.watch<CareerProvider>();

    final List<Map<String, dynamic>> results = [];

    // Search Subjects
    for (final sub in learning.subjects) {
      if (sub.name.toLowerCase().contains(q) || sub.code.toLowerCase().contains(q)) {
        results.add({
          'type': 'Subject',
          'title': sub.name,
          'subtitle': 'Course Code: ${sub.code} • Sem ${sub.semester}',
          'icon': Icons.book_outlined,
          'color': AppColors.primaryBlue,
          'onTap': () {
            close(context, sub.name);
            Navigator.push(context, MaterialPageRoute(builder: (_) => SubjectDetailScreen(subject: sub)));
          },
        });
      }
      // Search Topics
      for (final topic in sub.topics) {
        if (topic.title.toLowerCase().contains(q) || topic.explanation.toLowerCase().contains(q)) {
          results.add({
            'type': 'Topic',
            'title': topic.title,
            'subtitle': 'Subject: ${sub.name}',
            'icon': Icons.description_outlined,
            'color': AppColors.accentCyan,
            'onTap': () {
              close(context, topic.title);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => TopicDetailScreen(subjectId: sub.id, topic: topic),
                ),
              );
            },
          });
        }
      }
    }

    // Search Career Roadmaps
    for (final road in career.roadmaps) {
      if (road.title.toLowerCase().contains(q) || road.description.toLowerCase().contains(q)) {
        results.add({
          'type': 'Career Roadmap',
          'title': road.title,
          'subtitle': 'Salary: ${road.salaryRange} • ${road.milestones.length} Milestones',
          'icon': Icons.explore_outlined,
          'color': Colors.indigo,
          'onTap': () {
            close(context, road.title);
            Navigator.push(context, MaterialPageRoute(builder: (_) => CareerDetailScreen(roadmap: road)));
          },
        });
      }
    }

    // Search Projects
    for (final proj in career.projects) {
      if (proj.title.toLowerCase().contains(q) || proj.description.toLowerCase().contains(q)) {
        results.add({
          'type': 'Project',
          'title': proj.title,
          'subtitle': 'Tech: ${proj.technologies.join(', ')}',
          'icon': Icons.folder_special_outlined,
          'color': Colors.teal,
          'onTap': () {
            close(context, proj.title);
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => ProjectDetailScreen(project: proj)),
            );
          },
        });
      }
    }

    // Quizzes & Placement Guides match
    if ('quiz'.contains(q) || 'practice'.contains(q) || 'test'.contains(q) || 'dsa'.contains(q)) {
      results.add({
        'type': 'Practice',
        'title': 'Practice & Quizzes Platform',
        'subtitle': 'Timed speed challenges in DSA, DBMS & OS',
        'icon': Icons.quiz_outlined,
        'color': AppColors.accentAmber,
        'onTap': () {
          close(context, 'Quiz');
          Navigator.push(context, MaterialPageRoute(builder: (_) => const QuizPlayScreen()));
        },
      });
      results.add({
        'type': 'Placement',
        'title': 'Placement Preparation Accelerator',
        'subtitle': 'Aptitude, Tech Interview & Top Company Guides',
        'icon': Icons.business_center_outlined,
        'color': AppColors.successGreen,
        'onTap': () {
          close(context, 'Placement');
          Navigator.push(context, MaterialPageRoute(builder: (_) => const PlacementPrepScreen()));
        },
      });
    }

    if (results.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off_rounded, size: 56, color: Colors.grey.shade400),
            const SizedBox(height: 12),
            Text('No results for "$query"', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            const Text('Try searching for DSA, DBMS, Flutter, Python, or SQL', style: TextStyle(fontSize: 12, color: Colors.grey)),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(AppSpacing.md),
      itemCount: results.length,
      itemBuilder: (context, index) {
        final res = results[index];
        final Color col = res['color'] as Color;

        return ListTile(
          leading: CircleAvatar(
            backgroundColor: col.withValues(alpha: 0.12),
            child: Icon(res['icon'] as IconData, color: col, size: 20),
          ),
          title: Text(res['title'] as String, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
          subtitle: Text(res['subtitle'] as String, style: const TextStyle(fontSize: 12, color: Colors.grey)),
          trailing: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: col.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppRadius.pill),
            ),
            child: Text(
              res['type'] as String,
              style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: col),
            ),
          ),
          onTap: res['onTap'] as VoidCallback,
        );
      },
    );
  }
}
