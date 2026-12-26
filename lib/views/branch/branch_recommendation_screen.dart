import 'package:flutter/material.dart';
import '../../app/app_theme.dart';
import '../../models/branch_model.dart';
import '../../services/branch_service.dart';
import 'branch_detail_screen.dart';

class BranchRecommendationScreen extends StatefulWidget {
  const BranchRecommendationScreen({super.key});

  @override
  State<BranchRecommendationScreen> createState() => _BranchRecommendationScreenState();
}

class _BranchRecommendationScreenState extends State<BranchRecommendationScreen> {
  final Map<String, double> _answers = {
    'programming': 3.0,
    'electronics': 3.0,
    'machines': 3.0,
    'infrastructure': 3.0,
    'math': 3.0,
    'biology': 2.0,
    'robotics': 3.0,
    'chemical': 2.0,
  };

  bool _submitted = false;
  List<Map<String, dynamic>> _recommendations = [];

  final List<Map<String, dynamic>> _questions = [
    {
      'key': 'programming',
      'title': 'Computer Programming & Software',
      'desc': 'Writing code, building web/mobile applications, software logic, and algorithms.',
      'icon': Icons.code_rounded,
    },
    {
      'key': 'electronics',
      'title': 'Electronics, Chips & Circuits',
      'desc': 'Microcontrollers, semiconductor microchips, IoT sensors, and printed circuit boards (PCBs).',
      'icon': Icons.memory_rounded,
    },
    {
      'key': 'machines',
      'title': 'Physical Machines & Vehicles',
      'desc': 'Engines, CAD 3D modeling, aircraft, cars, aerodynamics, and thermal energy.',
      'icon': Icons.settings_rounded,
    },
    {
      'key': 'infrastructure',
      'title': 'Buildings, Bridges & Infrastructure',
      'desc': 'Skyscrapers, transportation networks, smart cities, and mega construction.',
      'icon': Icons.domain_rounded,
    },
    {
      'key': 'math',
      'title': 'Mathematics & Data Analytics',
      'desc': 'Statistics, probability, finding patterns in big data, and mathematical optimization.',
      'icon': Icons.analytics_rounded,
    },
    {
      'key': 'robotics',
      'title': 'Robotics, Drones & Autonomous Systems',
      'desc': 'Intelligent mobile robots, drone flight, robotic arms, and factory automation.',
      'icon': Icons.smart_toy_rounded,
    },
    {
      'key': 'biology',
      'title': 'Biology, Medicine & Healthcare',
      'desc': 'Human genetics, medical diagnostic equipment, vaccines, and healthcare technology.',
      'icon': Icons.biotech_rounded,
    },
    {
      'key': 'chemical',
      'title': 'Chemistry, Materials & Green Energy',
      'desc': 'Chemical reactions, nanomaterials, hydrogen energy, and battery electrochemistry.',
      'icon': Icons.science_rounded,
    },
  ];

  void _calculateRecommendations() {
    final mapped = _answers.map((k, v) => MapEntry(k, v.round()));
    final results = BranchService.recommendBranches(mapped);
    setState(() {
      _recommendations = results;
      _submitted = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Branch Discovery Quiz', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: _submitted ? _buildResultsView(context, isDark) : _buildQuizView(context, isDark),
    );
  }

  Widget _buildQuizView(BuildContext context, bool isDark) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.primaryBlue, AppColors.accentViolet],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(AppRadius.card),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Not sure which branch is right for you?',
                  style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 6),
                Text(
                  'Rate your genuine interest in each engineering dimension. Our discovery engine will match your passions to the most aligned disciplines.',
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.9), fontSize: 13, height: 1.4),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          const Text(
            'Rate Your Interest (1 = Low, 5 = High):',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
          ),
          const SizedBox(height: AppSpacing.sm),
          ..._questions.map((q) {
            final key = q['key'] as String;
            final val = _answers[key] ?? 3.0;

            return Card(
              margin: const EdgeInsets.only(bottom: AppSpacing.md),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.card)),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(q['icon'] as IconData, color: AppColors.primaryBlue, size: 22),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            q['title'] as String,
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                          ),
                        ),
                        Text(
                          '${val.round()} / 5',
                          style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primaryBlue),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      q['desc'] as String,
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                      ),
                    ),
                    Slider(
                      value: val,
                      min: 1.0,
                      max: 5.0,
                      divisions: 4,
                      activeColor: AppColors.primaryBlue,
                      onChanged: (newVal) {
                        setState(() {
                          _answers[key] = newVal;
                        });
                      },
                    ),
                  ],
                ),
              ),
            );
          }),
          const SizedBox(height: AppSpacing.md),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _calculateRecommendations,
              icon: const Icon(Icons.auto_awesome_rounded),
              label: const Text('DISCOVER MATCHING BRANCHES', style: TextStyle(fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                backgroundColor: AppColors.primaryBlue,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.pill)),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
        ],
      ),
    );
  }

  Widget _buildResultsView(BuildContext context, bool isDark) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Branches That Match Your Interests',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Based on your preference scores across 8 disciplines',
                      style: TextStyle(fontSize: 12, color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.refresh_rounded),
                tooltip: 'Retake Quiz',
                onPressed: () => setState(() => _submitted = false),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Container(
            padding: const EdgeInsets.all(AppSpacing.sm + 2),
            decoration: BoxDecoration(
              color: Colors.amber.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppRadius.sm),
              border: Border.all(color: Colors.amber.withValues(alpha: 0.4)),
            ),
            child: const Row(
              children: [
                Icon(Icons.info_outline_rounded, size: 18, color: Colors.amber),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Recommendation is an educational discovery guide, not a definitive professional directive. Follow your passion and consult academic mentors.',
                    style: TextStyle(fontSize: 11),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          ..._recommendations.take(6).map((rec) {
            final BranchModel branch = rec['branch'];
            final int score = rec['score'];
            final List<String> reasons = List<String>.from(rec['reasons']);

            return Card(
              margin: const EdgeInsets.only(bottom: AppSpacing.md),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.card)),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: AppColors.primaryBlue.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                          ),
                          child: Text(
                            branch.shortName,
                            style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primaryBlue),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            branch.name,
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: score >= 75
                                ? AppColors.statusSuccess.withValues(alpha: 0.15)
                                : AppColors.primaryBlue.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                          ),
                          child: Text(
                            '$score% Match',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: score >= 75 ? AppColors.statusSuccess : AppColors.primaryBlue,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      branch.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...reasons.map((r) => Padding(
                          padding: const EdgeInsets.only(bottom: 2.0),
                          child: Row(
                            children: [
                              const Icon(Icons.check_circle_outline_rounded, size: 14, color: AppColors.statusSuccess),
                              const SizedBox(width: 6),
                              Expanded(child: Text(r, style: const TextStyle(fontSize: 11))),
                            ],
                          ),
                        )),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton.icon(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => BranchDetailScreen(branch: branch)),
                            );
                          },
                          icon: const Icon(Icons.arrow_forward_rounded, size: 16),
                          label: const Text('Explore Branch'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
