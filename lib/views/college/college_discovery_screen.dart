import 'package:flutter/material.dart';
import '../../app/app_theme.dart';
import '../../models/college_model.dart';
import '../../services/college_service.dart';
import 'college_detail_screen.dart';

class CollegeDiscoveryScreen extends StatefulWidget {
  const CollegeDiscoveryScreen({super.key});

  @override
  State<CollegeDiscoveryScreen> createState() => _CollegeDiscoveryScreenState();
}

class _CollegeDiscoveryScreenState extends State<CollegeDiscoveryScreen> {
  String _selectedState = 'All States';
  String _selectedBranch = 'All Branches';
  String _selectedExam = 'All Exams';
  String _selectedType = 'All Types';
  String _selectedTier = 'All Tiers';

  List<CollegeModel> _matchingColleges = [];
  bool _hasSearched = false;

  final List<String> _branchOptions = [
    'All Branches',
    'CSE',
    'AI & ML',
    'AI & DS',
    'Data Science',
    'ECE',
    'EEE',
    'Mechanical',
    'Civil',
    'Chemical',
    'Aerospace',
    'Biotech',
  ];

  @override
  void initState() {
    super.initState();
    _findColleges();
  }

  void _findColleges() {
    final results = CollegeService.discoverColleges(
      preferredState: _selectedState != 'All States' ? _selectedState : null,
      branch: _selectedBranch != 'All Branches' ? _selectedBranch : null,
      entranceExam: _selectedExam != 'All Exams' ? _selectedExam : null,
      instituteType: _selectedType != 'All Types' ? _selectedType : null,
      tier: _selectedTier != 'All Tiers' ? _selectedTier : null,
    );

    setState(() {
      _matchingColleges = results;
      _hasSearched = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Find Colleges For Me', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Responsible Discovery Banner
            Container(
              padding: const EdgeInsets.all(14.0),
              decoration: BoxDecoration(
                color: AppColors.primaryBlue.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.primaryBlue.withValues(alpha: 0.2)),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.lightbulb_outline_rounded, color: AppColors.primaryBlue, size: 20),
                  SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Personalized College Discovery',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.primaryBlue),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'This tool matches institutions configured in ENGIGUIDE against your preferences. It does not predict admission probability or guarantee seats.',
                          style: TextStyle(fontSize: 11, height: 1.4),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Preference Inputs Container
            Container(
              padding: const EdgeInsets.all(16.0),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Select Your Criteria', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  const SizedBox(height: 14),

                  // State Dropdown
                  _buildDropdown('Preferred State / UT', _selectedState, CollegeService.allIndianStates, (val) {
                    setState(() => _selectedState = val!);
                    _findColleges();
                  }),
                  const SizedBox(height: 12),

                  // Branch Dropdown
                  _buildDropdown('Engineering Branch', _selectedBranch, _branchOptions, (val) {
                    setState(() => _selectedBranch = val!);
                    _findColleges();
                  }),
                  const SizedBox(height: 12),

                  // Entrance Exam Dropdown
                  _buildDropdown('Entrance Exam', _selectedExam, CollegeService.entranceExamsList, (val) {
                    setState(() => _selectedExam = val!);
                    _findColleges();
                  }),
                  const SizedBox(height: 12),

                  // Institute Type Dropdown
                  _buildDropdown('Institute Type', _selectedType, CollegeService.instituteTypes, (val) {
                    setState(() => _selectedType = val!);
                    _findColleges();
                  }),
                  const SizedBox(height: 12),

                  // Tier Dropdown
                  _buildDropdown('ENGIGUIDE Classification', _selectedTier, CollegeService.tierOptions, (val) {
                    setState(() => _selectedTier = val!);
                    _findColleges();
                  }),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Matching Results Section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Matching Colleges (${_matchingColleges.length})',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                Text(
                  'Matches your preferences',
                  style: TextStyle(fontSize: 11, color: Colors.grey[600]),
                ),
              ],
            ),
            const SizedBox(height: 12),

            if (_matchingColleges.isEmpty && _hasSearched) ...[
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 40.0),
                  child: Column(
                    children: [
                      const Icon(Icons.search_off_rounded, size: 48, color: Colors.grey),
                      const SizedBox(height: 12),
                      const Text('No colleges match all selected criteria.', style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 6),
                      const Text('Try broadening your state or institute type filters.', style: TextStyle(fontSize: 12, color: Colors.grey)),
                      const SizedBox(height: 14),
                      TextButton(
                        onPressed: () {
                          setState(() {
                            _selectedState = 'All States';
                            _selectedBranch = 'All Branches';
                            _selectedExam = 'All Exams';
                            _selectedType = 'All Types';
                            _selectedTier = 'All Tiers';
                          });
                          _findColleges();
                        },
                        child: const Text('Reset All Preferences'),
                      ),
                    ],
                  ),
                ),
              ),
            ] else ...[
              ..._matchingColleges.map((college) => _buildDiscoveryCard(college, isDark)),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDropdown(String label, String currentVal, List<String> items, ValueChanged<String?> onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.grey)),
        const SizedBox(height: 4),
        DropdownButtonFormField<String>(
          initialValue: items.contains(currentVal) ? currentVal : items.first,
          isExpanded: true,
          decoration: InputDecoration(
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          ),
          items: items.map((i) => DropdownMenuItem(value: i, child: Text(i, style: const TextStyle(fontSize: 13)))).toList(),
          onChanged: onChanged,
        ),
      ],
    );
  }

  Widget _buildDiscoveryCard(CollegeModel c, bool isDark) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  c.name,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, height: 1.3),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.primaryBlue.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  c.tierClassification,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: AppColors.primaryBlue),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(Icons.location_on_outlined, size: 14, color: Colors.grey),
              const SizedBox(width: 4),
              Text('${c.city}, ${c.state} • ${c.instituteType}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 4,
            children: c.engineeringBranches.take(4).map((b) => Chip(
              labelPadding: const EdgeInsets.symmetric(horizontal: 4),
              visualDensity: VisualDensity.compact,
              label: Text(b, style: const TextStyle(fontSize: 10)),
            )).toList(),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'NIRF Rank: ${c.nirfRank > 0 ? '#${c.nirfRank}' : 'N/A'}',
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.accentTeal),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryBlue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => CollegeDetailScreen(college: c)),
                  );
                },
                child: const Text('Explore College', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
