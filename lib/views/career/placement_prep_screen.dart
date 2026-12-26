import 'package:flutter/material.dart';
import '../../app/app_theme.dart';
import '../../widgets/animated_press_card.dart';
import '../../widgets/section_header.dart';
import '../practice/quiz_platform_screen.dart';
import '../dsa/dsa_learning_screen.dart';

class PlacementPrepScreen extends StatelessWidget {
  const PlacementPrepScreen({super.key});

  final List<Map<String, dynamic>> _sections = const [
    {
      'title': 'Quantitative Aptitude',
      'icon': Icons.calculate_outlined,
      'color': AppColors.primaryBlue,
      'count': '250+ Solved Questions',
      'description': 'Speed math, probability, time & work, permutations, profit & loss.',
      'topics': ['Time & Distance', 'Permutation & Combination', 'Probability', 'Profit & Loss'],
    },
    {
      'title': 'Logical Reasoning',
      'icon': Icons.psychology_outlined,
      'color': AppColors.accentViolet,
      'count': '180+ Patterns',
      'description': 'Blood relations, seating arrangements, syllogism, coding-decoding.',
      'topics': ['Seating Arrangements', 'Syllogism', 'Data Sufficiency', 'Blood Relations'],
    },
    {
      'title': 'Verbal Ability & English',
      'icon': Icons.record_voice_over_outlined,
      'color': AppColors.accentCyan,
      'count': '150+ Grammar Rules',
      'description': 'Reading comprehension, para jumbles, sentence correction, antonyms.',
      'topics': ['Reading Comprehension', 'Sentence Correction', 'Para Jumbles', 'Vocabulary'],
    },
    {
      'title': 'Coding & DSA Round',
      'icon': Icons.code_rounded,
      'color': Colors.deepOrange,
      'count': '100+ Top Company Questions',
      'description': 'Arrays, Strings, Linked Lists, Trees, Graphs, DP & System Design.',
      'topics': ['Two Pointer / Sliding Window', 'Tree Traversal', 'Graph BFS/DFS', 'Dynamic Programming'],
    },
    {
      'title': 'DBMS & SQL Interview Q&A',
      'icon': Icons.storage_rounded,
      'color': Colors.teal,
      'count': '50+ Query Challenges',
      'description': 'SQL Joins, Normalization (1NF-3NF/BCNF), Indexing, ACID Properties.',
      'topics': ['JOIN Queries', 'Indexing & B-Trees', 'Transactions & ACID', 'Normalization'],
    },
    {
      'title': 'Operating Systems Core',
      'icon': Icons.memory_rounded,
      'color': Colors.indigo,
      'count': '40+ Core Topics',
      'description': 'Process vs Thread, Deadlocks, Paging, Virtual Memory, CPU Scheduling.',
      'topics': ['Process Synchronization', 'Deadlock Avoidance', 'Virtual Memory & Paging', 'CPU Scheduling'],
    },
    {
      'title': 'Technical Interview Transcripts',
      'icon': Icons.laptop_mac_rounded,
      'color': AppColors.accentAmber,
      'count': '75+ Real Transcripts',
      'description': 'Real interview experiences from SDE-1 candidates at top tech firms.',
      'topics': ['Project Deep-Dive Questions', 'System Design Basics', 'OOPs Design Patterns', 'CS Fundamentals'],
    },
    {
      'title': 'HR & STAR Behavioral Round',
      'icon': Icons.people_outline_rounded,
      'color': AppColors.successGreen,
      'count': '20+ Master Scenarios',
      'description': 'Situation, Task, Action, Result framework for behavioral interviews.',
      'topics': ['"Tell Me About Yourself"', 'Handling Conflicts', 'Strengths & Weaknesses', 'Career Goals'],
    },
  ];

  final List<Map<String, dynamic>> _companies = const [
    {
      'name': 'Google',
      'package': '₹30 - 55 LPA',
      'rounds': 'DSA MCQ (1) + Coding (3) + Leadership (1)',
      'focus': 'Advanced Graph/DP & Clean Code',
      'color': Color(0xFF4285F4),
    },
    {
      'name': 'Microsoft',
      'package': '₹28 - 48 LPA',
      'rounds': 'Online Test (1) + Tech Rounds (3) + AA Round (1)',
      'focus': 'Trees, Strings, System Design Basics',
      'color': Color(0xFF00A4EF),
    },
    {
      'name': 'Amazon',
      'package': '₹25 - 45 LPA',
      'rounds': 'OA (2 Coding + Behavior) + SDE Rounds (3)',
      'focus': '16 Leadership Principles & DSA',
      'color': Color(0xFFFF9900),
    },
    {
      'name': 'TCS Digital / Prime',
      'package': '₹7 - 11 LPA',
      'rounds': 'NQT Exam + Tech Interview + HR Round',
      'focus': 'Aptitude, SQL, C/Java & Projects',
      'color': Color(0xFF000000),
    },
    {
      'name': 'Infosys Specialist Programmer',
      'package': '₹9.5 - 13 LPA',
      'rounds': 'HackWithInfy / InfyTQ + Tech Interview',
      'focus': 'DSA, Python/Java, DB Normalization',
      'color': Color(0xFF007CC3),
    },
    {
      'name': 'Wipro Velocity',
      'package': '₹6.5 - 8.5 LPA',
      'rounds': 'NLTH Test + Tech & HR Round',
      'focus': 'Aptitude, Verbal, Coding & OOPs',
      'color': Color(0xFF4083C4),
    },
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Placement Preparation Hub'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Hero Banner
              AnimatedPressCard(
                backgroundColor: isDark ? const Color(0xFF1E293B) : const Color(0xFFEFF6FF),
                border: Border.all(color: isDark ? const Color(0xFF334155) : const Color(0xFFDBEAFE)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.stars_rounded, color: AppColors.primaryBlue, size: 24),
                        SizedBox(width: 8),
                        Text('PLACEMENT ACCELERATOR', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 11, letterSpacing: 1.0, color: AppColors.primaryBlue)),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    const Text(
                      'Campus Placement Prep Center',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, letterSpacing: -0.3),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Aptitude, Technical Interviews, HR STAR Framework & Top Company Guides',
                      style: TextStyle(fontSize: 12, color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),

              // Section 1: Preparation Modules
              const SectionHeader(
                title: 'Placement Preparation Modules',
                subtitle: 'Practice key rounds asked by campus recruiters',
              ),
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _sections.length,
                itemBuilder: (context, index) {
                  final sec = _sections[index];
                  final Color secColor = sec['color'] as Color;

                  return Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.md),
                    child: AnimatedPressCard(
                      onTap: () => _showSectionDetailDialog(context, sec),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(AppSpacing.md),
                            decoration: BoxDecoration(
                              color: secColor.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(AppRadius.md),
                            ),
                            child: Icon(sec['icon'] as IconData, color: secColor, size: 24),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  sec['title'] as String,
                                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, letterSpacing: -0.2),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  sec['count'] as String,
                                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                                ),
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
              const SizedBox(height: AppSpacing.xl),

              // Section 2: Top Company Guides
              const SectionHeader(
                title: 'Top Company Placement Guides',
                subtitle: 'Hiring patterns, packages & interview focus areas',
              ),
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _companies.length,
                itemBuilder: (context, index) {
                  final company = _companies[index];
                  final Color compColor = company['color'] as Color;

                  return Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.md),
                    child: AnimatedPressCard(
                      onTap: () => _showCompanyDetailDialog(context, company),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                company['name'] as String,
                                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                                decoration: BoxDecoration(
                                  color: compColor.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(AppRadius.pill),
                                ),
                                child: Text(
                                  company['package'] as String,
                                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: compColor),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Selection Rounds: ${company['rounds']}',
                            style: const TextStyle(fontSize: 12, color: Colors.grey),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Interview Focus: ${company['focus']}',
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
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

  void _showSectionDetailDialog(BuildContext context, Map<String, dynamic> section) {
    final List<String> topics = (section['topics'] as List).cast<String>();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(section['title'] as String),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              section['description'] as String,
              style: const TextStyle(fontSize: 13, color: Colors.grey),
            ),
            const SizedBox(height: 16),
            const Text('Key Preparation Topics:', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            ...topics.map(
              (t) => Padding(
                padding: const EdgeInsets.only(bottom: 6.0),
                child: Row(
                  children: [
                    const Icon(Icons.check_circle_outline_rounded, size: 16, color: AppColors.primaryBlue),
                    const SizedBox(width: 8),
                    Expanded(child: Text(t, style: const TextStyle(fontSize: 13))),
                  ],
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              if ((section['title'] as String).contains('Coding') || (section['title'] as String).contains('DSA')) {
                Navigator.push(context, MaterialPageRoute(builder: (_) => const DsaLearningScreen()));
              } else {
                Navigator.push(context, MaterialPageRoute(builder: (_) => const QuizPlatformScreen()));
              }
            },
            child: const Text('Start Practice'),
          ),
        ],
      ),
    );
  }

  void _showCompanyDetailDialog(BuildContext context, Map<String, dynamic> company) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('${company['name']} Placement Guide'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Expected Package: ${company['package']}', style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primaryBlue)),
            const SizedBox(height: 12),
            const Text('Hiring Rounds:', style: TextStyle(fontWeight: FontWeight.bold)),
            Text(company['rounds'] as String, style: const TextStyle(fontSize: 13, color: Colors.grey)),
            const SizedBox(height: 12),
            const Text('Core Focus Areas:', style: TextStyle(fontWeight: FontWeight.bold)),
            Text(company['focus'] as String, style: const TextStyle(fontSize: 13, color: Colors.grey)),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.push(context, MaterialPageRoute(builder: (_) => const DsaLearningScreen()));
            },
            child: const Text('Practice Coding Problems'),
          ),
        ],
      ),
    );
  }
}
