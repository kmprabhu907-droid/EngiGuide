import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/app_theme.dart';
import '../../models/branch_model.dart';
import '../../models/career_model.dart';
import '../../models/technology_domain_model.dart';
import '../../providers/career_provider.dart';
import '../../providers/auth_provider.dart';
import '../../services/branch_service.dart';
import '../../services/career_service.dart';
import '../../services/roadmap_service.dart';
import '../../widgets/animated_press_card.dart';
import 'personalized_roadmap_screen.dart';

class RoadmapWizardScreen extends StatefulWidget {
  final String? initialBranchId;
  final String? initialCareerId;

  const RoadmapWizardScreen({
    super.key,
    this.initialBranchId,
    this.initialCareerId,
  });

  @override
  State<RoadmapWizardScreen> createState() => _RoadmapWizardScreenState();
}

class _RoadmapWizardScreenState extends State<RoadmapWizardScreen> {
  int _currentStep = 0;

  // Selected values
  String _selectedBranch = 'CSE';
  String _selectedLevel = 'Beginner';
  String _selectedCareerId = 'software_engineer';
  String _selectedDomainId = 'software_engineering';
  String _selectedGoalType = 'Job';
  String _selectedStudyTime = '2 hours/day';
  final Set<String> _selectedKnownSkills = {};

  final List<String> _levelOptions = ['Beginner', 'Intermediate', 'Advanced'];
  final List<String> _goalTypeOptions = [
    'Job',
    'Internship',
    'Higher Studies',
    'Projects',
    'Competitive Programming',
    'Research',
    'Entrepreneurship',
  ];
  final List<String> _studyTimeOptions = [
    '30 minutes/day',
    '1 hour/day',
    '2 hours/day',
    '3 hours/day',
    '4+ hours/day',
  ];

  final List<String> _commonSkillsPool = [
    'Python',
    'C++',
    'Java',
    'SQL',
    'Git',
    'HTML/CSS',
    'JavaScript',
    'Data Structures',
    'Pandas',
    'Linux',
    'React',
    'Docker',
  ];

  @override
  void initState() {
    super.initState();
    if (widget.initialBranchId != null && widget.initialBranchId!.isNotEmpty) {
      _selectedBranch = widget.initialBranchId!;
    }
    if (widget.initialCareerId != null && widget.initialCareerId!.isNotEmpty) {
      _selectedCareerId = widget.initialCareerId!;
    }
  }

  void _nextStep() {
    if (_currentStep < 6) {
      setState(() => _currentStep++);
    } else {
      _generateAndLaunchRoadmap();
    }
  }

  void _prevStep() {
    if (_currentStep > 0) {
      setState(() => _currentStep--);
    }
  }

  void _generateAndLaunchRoadmap() async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final careerProv = Provider.of<CareerProvider>(context, listen: false);

    final roadmap = RoadmapService.generatePersonalizedRoadmap(
      userId: auth.currentUser?.uid ?? 'guest_user',
      branchId: _selectedBranch,
      currentLevel: _selectedLevel,
      careerId: _selectedCareerId,
      domainId: _selectedDomainId,
      goalType: _selectedGoalType,
      studyTime: _selectedStudyTime,
      knownSkills: _selectedKnownSkills.toList(),
    );

    await careerProv.setPersonalizedRoadmap(roadmap, uid: auth.currentUser?.uid);

    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => const PersonalizedRoadmapScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final branches = BranchService.getAllBranches();
    final careers = CareerService.getAllCareers();
    final domains = CareerService.getAllDomains();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Personalized Roadmap Wizard',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
        ),
        elevation: 0,
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Step Progress Indicator
            Container(
              padding: const EdgeInsets.symmetric(horizontal: EGSpacing.lg, vertical: EGSpacing.md),
              color: isDark ? AppColors.darkSurface : Colors.white,
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Step ${_currentStep + 1} of 7',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.primaryBlue),
                      ),
                      Text(
                        _getStepTitle(_currentStep),
                        style: TextStyle(
                          fontSize: 13,
                          color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: EGSpacing.sm),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(EGRadius.pill),
                    child: LinearProgressIndicator(
                      value: (_currentStep + 1) / 7,
                      minHeight: 6,
                      backgroundColor: isDark ? AppColors.darkSurfaceVariant : Colors.grey[200],
                      valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primaryBlue),
                    ),
                  ),
                ],
              ),
            ),

            // Step Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(EGSpacing.lg),
                child: _buildStepContent(branches, careers, domains, isDark),
              ),
            ),

            // Bottom Navigation Controls
            Container(
              padding: const EdgeInsets.all(EGSpacing.lg),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurface : Colors.white,
                border: Border(
                  top: BorderSide(
                    color: isDark ? AppColors.darkSurfaceBorder : AppColors.lightSurfaceBorder,
                  ),
                ),
              ),
              child: Row(
                children: [
                  if (_currentStep > 0)
                    OutlinedButton(
                      onPressed: _prevStep,
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(EGRadius.button)),
                      ),
                      child: const Text('Back'),
                    ),
                  if (_currentStep > 0) const SizedBox(width: EGSpacing.md),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _nextStep,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryBlue,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(EGRadius.button)),
                      ),
                      child: Text(
                        _currentStep == 6 ? 'Generate My Personalized Roadmap' : 'Continue',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getStepTitle(int step) {
    switch (step) {
      case 0:
        return 'Engineering Branch';
      case 1:
        return 'Current Level';
      case 2:
        return 'Target Career';
      case 3:
        return 'Tech Domain';
      case 4:
        return 'Goal Type';
      case 5:
        return 'Daily Study Commitment';
      case 6:
        return 'Skills You Already Know';
      default:
        return '';
    }
  }

  Widget _buildStepContent(
    List<BranchModel> branches,
    List<CareerModel> careers,
    List<TechnologyDomainModel> domains,
    bool isDark,
  ) {
    switch (_currentStep) {
      case 0:
        return _buildBranchStep(branches, isDark);
      case 1:
        return _buildLevelStep(isDark);
      case 2:
        return _buildCareerStep(careers, isDark);
      case 3:
        return _buildDomainStep(domains, isDark);
      case 4:
        return _buildGoalTypeStep(isDark);
      case 5:
        return _buildStudyTimeStep(isDark);
      case 6:
        return _buildKnownSkillsStep(isDark);
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildBranchStep(List<BranchModel> branches, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Select your Engineering Branch',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 6),
        Text(
          'EngiGuide adapts foundational subjects based on your official curriculum.',
          style: TextStyle(fontSize: 13, color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
        ),
        const SizedBox(height: EGSpacing.lg),
        Wrap(
          spacing: 8,
          runSpacing: 10,
          children: branches.take(20).map((b) {
            final isSelected = _selectedBranch == b.id || _selectedBranch == b.shortName;
            return ChoiceChip(
              label: Text('${b.shortName} • ${b.name}', style: const TextStyle(fontSize: 12)),
              selected: isSelected,
              onSelected: (_) => setState(() => _selectedBranch = b.shortName),
              selectedColor: AppColors.primaryBlue.withValues(alpha: 0.2),
              side: BorderSide(
                color: isSelected ? AppColors.primaryBlue : (isDark ? AppColors.darkSurfaceBorder : AppColors.lightSurfaceBorder),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildLevelStep(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'What is your current preparation level?',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 6),
        Text(
          'This determines where your roadmap starts and how rapidly it accelerates.',
          style: TextStyle(fontSize: 13, color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
        ),
        const SizedBox(height: EGSpacing.lg),
        ..._levelOptions.map((lvl) {
          final isSelected = _selectedLevel == lvl;
          return Padding(
            padding: const EdgeInsets.only(bottom: EGSpacing.md),
            child: AnimatedPressCard(
              onTap: () => setState(() => _selectedLevel = lvl),
              child: Container(
                padding: const EdgeInsets.all(EGSpacing.lg),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.primaryBlue.withValues(alpha: 0.1) : (isDark ? AppColors.darkSurface : Colors.white),
                  borderRadius: BorderRadius.circular(EGRadius.card),
                  border: Border.all(
                    color: isSelected ? AppColors.primaryBlue : (isDark ? AppColors.darkSurfaceBorder : AppColors.lightSurfaceBorder),
                    width: isSelected ? 2 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      isSelected ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded,
                      color: isSelected ? AppColors.primaryBlue : Colors.grey,
                    ),
                    const SizedBox(width: EGSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(lvl, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                          const SizedBox(height: 4),
                          Text(
                            lvl == 'Beginner'
                                ? 'Starting from programming basics, syntax, and foundational problem solving.'
                                : (lvl == 'Intermediate'
                                    ? 'Familiar with core syntax; focusing on DSA, clean architecture, and projects.'
                                    : 'Strong coding background; aiming for advanced system design and interview mock drill.'),
                            style: TextStyle(fontSize: 12, color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildCareerStep(List<CareerModel> careers, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Choose your Target Career Goal',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 6),
        Text(
          'Every roadmap phase and project portfolio aligns with your target job profile.',
          style: TextStyle(fontSize: 13, color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
        ),
        const SizedBox(height: EGSpacing.lg),
        ...careers.map((career) {
          final isSelected = _selectedCareerId == career.id;
          return Padding(
            padding: const EdgeInsets.only(bottom: EGSpacing.sm),
            child: AnimatedPressCard(
              onTap: () => setState(() => _selectedCareerId = career.id),
              child: Container(
                padding: const EdgeInsets.all(EGSpacing.md),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.primaryBlue.withValues(alpha: 0.1) : (isDark ? AppColors.darkSurface : Colors.white),
                  borderRadius: BorderRadius.circular(EGRadius.card),
                  border: Border.all(
                    color: isSelected ? AppColors.primaryBlue : (isDark ? AppColors.darkSurfaceBorder : AppColors.lightSurfaceBorder),
                    width: isSelected ? 2 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      isSelected ? Icons.check_circle_rounded : Icons.circle_outlined,
                      color: isSelected ? AppColors.primaryBlue : Colors.grey,
                      size: 20,
                    ),
                    const SizedBox(width: EGSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(career.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                          Text(career.category, style: TextStyle(fontSize: 11, color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildDomainStep(List<TechnologyDomainModel> domains, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Select your Technology Domain',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 6),
        Text(
          'Choose the specific engineering tech stack domain you wish to specialize in.',
          style: TextStyle(fontSize: 13, color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
        ),
        const SizedBox(height: EGSpacing.lg),
        Wrap(
          spacing: 8,
          runSpacing: 10,
          children: domains.map((d) {
            final isSelected = _selectedDomainId == d.id;
            return ChoiceChip(
              label: Text(d.name, style: const TextStyle(fontSize: 12)),
              selected: isSelected,
              onSelected: (_) => setState(() => _selectedDomainId = d.id),
              selectedColor: AppColors.primaryBlue.withValues(alpha: 0.2),
              side: BorderSide(
                color: isSelected ? AppColors.primaryBlue : (isDark ? AppColors.darkSurfaceBorder : AppColors.lightSurfaceBorder),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildGoalTypeStep(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'What is your primary milestone goal?',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 6),
        Text(
          'Tailors interview questions, portfolio requirements, and project depth.',
          style: TextStyle(fontSize: 13, color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
        ),
        const SizedBox(height: EGSpacing.lg),
        ..._goalTypeOptions.map((g) {
          final isSelected = _selectedGoalType == g;
          return Padding(
            padding: const EdgeInsets.only(bottom: EGSpacing.sm),
            child: ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(EGRadius.card),
                side: BorderSide(
                  color: isSelected ? AppColors.primaryBlue : (isDark ? AppColors.darkSurfaceBorder : AppColors.lightSurfaceBorder),
                  width: isSelected ? 2 : 1,
                ),
              ),
              tileColor: isSelected ? AppColors.primaryBlue.withValues(alpha: 0.1) : (isDark ? AppColors.darkSurface : Colors.white),
              leading: Icon(
                isSelected ? Icons.flag_rounded : Icons.flag_outlined,
                color: isSelected ? AppColors.primaryBlue : Colors.grey,
              ),
              title: Text(g, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
              trailing: isSelected ? const Icon(Icons.check, color: AppColors.primaryBlue) : null,
              onTap: () => setState(() => _selectedGoalType = g),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildStudyTimeStep(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'How much time can you study per day?',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 6),
        Text(
          'Calculates realistic estimated learning times across phases without false promises.',
          style: TextStyle(fontSize: 13, color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
        ),
        const SizedBox(height: EGSpacing.lg),
        ..._studyTimeOptions.map((st) {
          final isSelected = _selectedStudyTime == st;
          return Padding(
            padding: const EdgeInsets.only(bottom: EGSpacing.sm),
            child: ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(EGRadius.card),
                side: BorderSide(
                  color: isSelected ? AppColors.primaryBlue : (isDark ? AppColors.darkSurfaceBorder : AppColors.lightSurfaceBorder),
                  width: isSelected ? 2 : 1,
                ),
              ),
              tileColor: isSelected ? AppColors.primaryBlue.withValues(alpha: 0.1) : (isDark ? AppColors.darkSurface : Colors.white),
              leading: Icon(
                Icons.schedule_rounded,
                color: isSelected ? AppColors.primaryBlue : Colors.grey,
              ),
              title: Text(st, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
              trailing: isSelected ? const Icon(Icons.check, color: AppColors.primaryBlue) : null,
              onTap: () => setState(() => _selectedStudyTime = st),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildKnownSkillsStep(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Which skills do you already know?',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 6),
        Text(
          'Selected skills are automatically marked completed so you do not repeat fundamentals.',
          style: TextStyle(fontSize: 13, color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
        ),
        const SizedBox(height: EGSpacing.lg),
        Wrap(
          spacing: 8,
          runSpacing: 10,
          children: _commonSkillsPool.map((skill) {
            final isKnown = _selectedKnownSkills.contains(skill);
            return FilterChip(
              label: Text(skill, style: const TextStyle(fontSize: 12)),
              selected: isKnown,
              onSelected: (selected) {
                setState(() {
                  if (selected) {
                    _selectedKnownSkills.add(skill);
                  } else {
                    _selectedKnownSkills.remove(skill);
                  }
                });
              },
              selectedColor: AppColors.successGreen.withValues(alpha: 0.2),
              checkmarkColor: AppColors.successGreen,
              side: BorderSide(
                color: isKnown ? AppColors.successGreen : (isDark ? AppColors.darkSurfaceBorder : AppColors.lightSurfaceBorder),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
