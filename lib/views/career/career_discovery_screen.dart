import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/app_theme.dart';
import '../../models/career_model.dart';
import '../../providers/career_provider.dart';
import '../../services/career_service.dart';
import 'career_detail_screen.dart';

class CareerDiscoveryScreen extends StatefulWidget {
  const CareerDiscoveryScreen({super.key});

  @override
  State<CareerDiscoveryScreen> createState() => _CareerDiscoveryScreenState();
}

class _CareerDiscoveryScreenState extends State<CareerDiscoveryScreen> {
  int _currentStep = 0;

  String? _selectedInterest;
  String? _selectedWorkPreference;
  String? _selectedLevel;

  List<Map<String, dynamic>>? _recommendations;

  final List<String> _interests = [
    'Programming & Code',
    'Data & Statistics',
    'Artificial Intelligence',
    'Cloud & Infrastructure',
    'Cybersecurity & Defense',
    'Electronics & Microcontrollers',
    'Machines & Mechanical Systems',
    'Robotics & Control',
    'Design & User Experience',
    'Scientific Research',
    'Business & Product Management',
  ];

  final List<String> _workPreferences = [
    'Building applications & user tools',
    'Analyzing data & creating models',
    'Working with hardware boards & sensors',
    'Solving security vulnerabilities & defending networks',
    'Managing systems & deployment pipelines',
    'Designing physical components & mechanisms',
    'Scientific research & writing papers',
  ];

  final List<String> _levels = [
    'Beginner (1st / 2nd Year Student)',
    'Intermediate (3rd / 4th Year Student)',
    'Advanced (Ready for Placements / Jobs)',
  ];

  void _calculateRecommendations() {
    final results = CareerService.recommendCareers({
      'interest': _selectedInterest ?? '',
      'workPreference': _selectedWorkPreference ?? '',
      'level': _selectedLevel ?? '',
    });

    setState(() {
      _recommendations = results;
    });
  }

  void _reset() {
    setState(() {
      _currentStep = 0;
      _selectedInterest = null;
      _selectedWorkPreference = null;
      _selectedLevel = null;
      _recommendations = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Find My Career'),
        actions: [
          if (_recommendations != null)
            IconButton(
              icon: const Icon(Icons.refresh_rounded),
              tooltip: 'Retake Questionnaire',
              onPressed: _reset,
            ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: _recommendations != null
              ? _buildResultsView(context, isDark)
              : _buildQuestionnaireView(isDark),
        ),
      ),
    );
  }

  Widget _buildQuestionnaireView(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Progress indicator
        Row(
          children: [
            Text('Step ${_currentStep + 1} of 3', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.primaryBlue)),
            const Spacer(),
            Text('${((_currentStep + 1) / 3 * 100).toInt()}% completed', style: TextStyle(fontSize: 12, color: Colors.grey[500])),
          ],
        ),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: (_currentStep + 1) / 3,
          backgroundColor: isDark ? Colors.grey[800] : Colors.grey[300],
          valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primaryBlue),
        ),
        const SizedBox(height: AppSpacing.xl),

        if (_currentStep == 0) ...[
          const Text(
            'What technology area do you enjoy most?',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Text(
            'Select the primary subject area that excites your curiosity.',
            style: TextStyle(fontSize: 13, color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
          ),
          const SizedBox(height: AppSpacing.lg),
          ..._interests.map((item) {
            final isSelected = _selectedInterest == item;
            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.card),
                side: BorderSide(
                  color: isSelected ? AppColors.primaryBlue : Colors.transparent,
                  width: 1.5,
                ),
              ),
              child: ListTile(
                title: Text(item, style: TextStyle(fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
                trailing: isSelected ? const Icon(Icons.check_circle_rounded, color: AppColors.primaryBlue) : null,
                onTap: () {
                  setState(() {
                    _selectedInterest = item;
                  });
                },
              ),
            );
          }),
        ] else if (_currentStep == 1) ...[
          const Text(
            'What kind of day-to-day work do you prefer?',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Text(
            'Choose the work style you find most engaging.',
            style: TextStyle(fontSize: 13, color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
          ),
          const SizedBox(height: AppSpacing.lg),
          ..._workPreferences.map((item) {
            final isSelected = _selectedWorkPreference == item;
            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.card),
                side: BorderSide(
                  color: isSelected ? AppColors.primaryBlue : Colors.transparent,
                  width: 1.5,
                ),
              ),
              child: ListTile(
                title: Text(item, style: TextStyle(fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
                trailing: isSelected ? const Icon(Icons.check_circle_rounded, color: AppColors.primaryBlue) : null,
                onTap: () {
                  setState(() {
                    _selectedWorkPreference = item;
                  });
                },
              ),
            );
          }),
        ] else if (_currentStep == 2) ...[
          const Text(
            'What is your current preparation level?',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Text(
            'This helps calibrate roadmap starting milestones.',
            style: TextStyle(fontSize: 13, color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
          ),
          const SizedBox(height: AppSpacing.lg),
          ..._levels.map((item) {
            final isSelected = _selectedLevel == item;
            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.card),
                side: BorderSide(
                  color: isSelected ? AppColors.primaryBlue : Colors.transparent,
                  width: 1.5,
                ),
              ),
              child: ListTile(
                title: Text(item, style: TextStyle(fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
                trailing: isSelected ? const Icon(Icons.check_circle_rounded, color: AppColors.primaryBlue) : null,
                onTap: () {
                  setState(() {
                    _selectedLevel = item;
                  });
                },
              ),
            );
          }),
        ],

        const SizedBox(height: AppSpacing.xl),
        Row(
          children: [
            if (_currentStep > 0)
              OutlinedButton(
                onPressed: () {
                  setState(() {
                    _currentStep--;
                  });
                },
                child: const Text('Previous'),
              ),
            const Spacer(),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryBlue,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                if (_currentStep == 0 && _selectedInterest != null) {
                  setState(() => _currentStep = 1);
                } else if (_currentStep == 1 && _selectedWorkPreference != null) {
                  setState(() => _currentStep = 2);
                } else if (_currentStep == 2 && _selectedLevel != null) {
                  _calculateRecommendations();
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Please select an option to continue.')),
                  );
                }
              },
              child: Text(_currentStep == 2 ? 'Find My Matches' : 'Continue'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildResultsView(BuildContext context, bool isDark) {
    final careerProvider = context.read<CareerProvider>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Educational recommendation disclaimer
        Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E293B) : const Color(0xFFEFF6FF),
            borderRadius: BorderRadius.circular(AppRadius.card),
            border: Border.all(color: AppColors.primaryBlue.withValues(alpha: 0.3)),
          ),
          child: const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.info_outline_rounded, color: AppColors.primaryBlue, size: 20),
              SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Educational Recommendation',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.primaryBlue),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Based on your answers, these career areas may be worth exploring. Use these suggestions as an educational starting point to explore skills and domains.',
                      style: TextStyle(fontSize: 12, height: 1.4),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xl),

        const Text(
          'Top Career Matches for You',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: AppSpacing.md),

        ..._recommendations!.map((item) {
          final career = item['career'] as CareerModel;
          final score = item['score'] as int;
          final fitReason = item['fitReason'] as String;
          final isCurrentGoal = careerProvider.activeCareerGoal?.id == career.id;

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
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppColors.primaryBlue.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                        ),
                        child: Text(career.category, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.primaryBlue)),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppColors.accentTeal.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                        ),
                        child: Text(
                          '$score% Affinity Match',
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.accentTeal),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(career.name, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(fitReason, style: TextStyle(fontSize: 12, color: Colors.grey[600], fontStyle: FontStyle.italic)),
                  const SizedBox(height: 8),
                  Text(
                    career.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12, color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(visualDensity: VisualDensity.compact),
                        onPressed: () {
                          careerProvider.setActiveCareerGoal(career);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Target goal set to ${career.name}!'),
                              backgroundColor: AppColors.primaryBlue,
                            ),
                          );
                        },
                        icon: Icon(isCurrentGoal ? Icons.star_rounded : Icons.star_border_rounded, size: 14),
                        label: Text(isCurrentGoal ? 'Active Goal' : 'Set as Goal', style: const TextStyle(fontSize: 11)),
                      ),
                      const Spacer(),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          visualDensity: VisualDensity.compact,
                          backgroundColor: AppColors.primaryBlue,
                          foregroundColor: Colors.white,
                        ),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => CareerDetailScreen(career: career)),
                          );
                        },
                        child: const Text('Explore Career', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }
}
