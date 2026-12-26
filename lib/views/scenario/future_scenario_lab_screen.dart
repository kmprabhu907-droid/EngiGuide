import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/app_theme.dart';
import '../../models/career_scenario_model.dart';
import '../../services/career_scenario_service.dart';
import '../../services/career_service.dart';
import '../../providers/career_os_provider.dart';
import '../../providers/project_provider.dart';
import 'scenario_detail_screen.dart';

class FutureScenarioLabScreen extends StatefulWidget {
  const FutureScenarioLabScreen({super.key});

  @override
  State<FutureScenarioLabScreen> createState() => _FutureScenarioLabScreenState();
}

class _FutureScenarioLabScreenState extends State<FutureScenarioLabScreen> {
  String _selectedTargetCareerId = 'data_scientist';

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final careerOsProvider = context.watch<CareerOSProvider>();
    final projectProvider = context.watch<ProjectProvider>();

    final primaryCareer = careerOsProvider.primaryCareer;
    final allCareers = CareerService.getAllCareers();
    final savedScenarios = CareerScenarioService.getSavedScenarios();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Future Scenario Lab'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. HERO HEADER BANNER
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: isDark
                        ? [const Color(0xFF0F172A), const Color(0xFF1E293B)]
                        : [const Color(0xFFEFF6FF), const Color(0xFFDBEAFE)],
                  ),
                  borderRadius: BorderRadius.circular(AppRadius.card),
                  border: Border.all(color: AppColors.primaryBlue.withValues(alpha: 0.2)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(color: AppColors.primaryBlue, borderRadius: BorderRadius.circular(4)),
                          child: const Text('WHAT-IF LAB', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.white)),
                        ),
                        const Spacer(),
                        const Text('Isolated Simulation Environment', style: TextStyle(fontSize: 10, color: Colors.grey)),
                      ],
                    ),
                    const SizedBox(height: 12),

                    const Text('Explore Possible Career Paths Without Mutating Real Data', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),

                    Text(
                      'Current Primary Goal: ${primaryCareer?.name ?? "Data Scientist"}. Create hypothetical scenarios to evaluate transferable skills and new preparation requirements.',
                      style: const TextStyle(fontSize: 11, color: Colors.grey),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // 2. CREATE SCENARIO CARD
              const Text('CREATE HYPOTHETICAL SCENARIO', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 0.5)),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkSurface : Colors.white,
                  borderRadius: BorderRadius.circular(AppRadius.card),
                  border: Border.all(color: Colors.grey.withValues(alpha: 0.2)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Base Career: ${primaryCareer?.name ?? "Data Scientist"}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),

                    DropdownButtonFormField<String>(
                      initialValue: _selectedTargetCareerId,
                      decoration: const InputDecoration(
                        labelText: 'Select Target Exploration Career',
                        border: OutlineInputBorder(),
                      ),
                      items: allCareers
                          .map((c) => DropdownMenuItem(
                                value: c.id,
                                child: Text(c.name, style: const TextStyle(fontSize: 12)),
                              ))
                          .toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setState(() {
                            _selectedTargetCareerId = val;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 12),

                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryBlue,
                        foregroundColor: Colors.white,
                        minimumSize: const Size.fromHeight(42),
                      ),
                      icon: const Icon(Icons.science_rounded, size: 18),
                      label: const Text('SIMULATE SCENARIO NOW', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
                      onPressed: () {
                        final newScen = CareerScenarioService.createScenario(
                          baseCareerId: primaryCareer?.id ?? 'data_scientist',
                          targetCareerId: _selectedTargetCareerId,
                        );

                        final analysis = CareerScenarioService.analyzeScenario(
                          newScen,
                          completedSkillIds: careerOsProvider.completedSkills.toSet(),
                          portfolio: projectProvider.portfolio,
                        );

                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => ScenarioDetailScreen(analysis: analysis)),
                        );
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // 3. SAVED SCENARIOS STACK
              const Text('SAVED HYPOTHETICAL SCENARIOS', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 0.5)),
              const SizedBox(height: 8),

              if (savedScenarios.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(AppSpacing.md),
                  child: Center(child: Text('No saved scenarios. Create your first simulation above.', style: TextStyle(fontSize: 11, color: Colors.grey))),
                )
              else
                ...savedScenarios.map((s) => _buildSavedScenarioTile(context, s, isDark, careerOsProvider, projectProvider)),

              const SizedBox(height: AppSpacing.lg),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSavedScenarioTile(BuildContext context, CareerScenario scenario, bool isDark, CareerOSProvider careerOsProvider, ProjectProvider projectProvider) {
    final analysis = CareerScenarioService.analyzeScenario(
      scenario,
      completedSkillIds: careerOsProvider.completedSkills.toSet(),
      portfolio: projectProvider.portfolio,
    );

    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.card)),
      child: ListTile(
        dense: true,
        leading: const Icon(Icons.science_rounded, color: AppColors.primaryBlue),
        title: Text(scenario.name, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
        subtitle: Text('Coverage: ${analysis.preparationCoveragePercentage}% • ${analysis.retainedSkills.length} Retained / ${analysis.newRequiredSkills.length} New', style: const TextStyle(fontSize: 10, color: Colors.grey)),
        trailing: IconButton(
          icon: const Icon(Icons.delete_outline_rounded, size: 18, color: Colors.grey),
          onPressed: () {
            setState(() {
              CareerScenarioService.deleteScenario(scenario.id);
            });
          },
        ),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => ScenarioDetailScreen(analysis: analysis)),
          );
        },
      ),
    );
  }
}
