import 'package:flutter/material.dart';
import '../../app/app_theme.dart';
import '../../services/branch_service.dart';
import '../../services/resource_service.dart';
import '../../models/branch_model.dart';
import '../../models/learning_resource_model.dart';
import '../branch/branch_detail_screen.dart';
import '../branch/branch_comparison_screen.dart';
import '../branch/branch_recommendation_screen.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedCategory = 'All';
  String _selectedDifficulty = 'All';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 6, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final branches = BranchService.filterBranches(
      category: _selectedCategory,
      difficulty: _selectedDifficulty,
      query: _searchQuery,
    );
    final resources = ResourceService.searchResources(_searchQuery);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Explore Engineering',
          style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: -0.3),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(100),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
                child: TextField(
                  controller: _searchController,
                  onChanged: (val) => setState(() => _searchQuery = val),
                  decoration: InputDecoration(
                    hintText: 'Search branches, skills, domains...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear_rounded),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _searchQuery = '');
                            },
                          )
                        : null,
                    contentPadding: const EdgeInsets.symmetric(vertical: 10),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                      borderSide: BorderSide.none,
                    ),
                    filled: true,
                    fillColor: isDark ? AppColors.darkSurfaceBorder.withValues(alpha: 0.5) : AppColors.lightBackground,
                  ),
                ),
              ),
              TabBar(
                controller: _tabController,
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                indicatorColor: AppColors.primaryBlue,
                labelColor: AppColors.primaryBlue,
                unselectedLabelColor: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                tabs: const [
                  Tab(text: 'About Engineering'),
                  Tab(text: 'Branches'),
                  Tab(text: 'Career Paths'),
                  Tab(text: 'Top Courses'),
                  Tab(text: 'Domains'),
                  Tab(text: 'Industry Roles'),
                ],
              ),
            ],
          ),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildAboutEngineeringTab(context, isDark),
          _buildBranchesTab(context, branches, isDark),
          _buildCareerPathsTab(context, isDark),
          _buildTopCoursesTab(context, resources, isDark),
          _buildDomainsTab(context, isDark),
          _buildIndustryRolesTab(context, isDark),
        ],
      ),
    );
  }

  Widget _buildAboutEngineeringTab(BuildContext context, bool isDark) {
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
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
                'What is Engineering?',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
              ),
              const SizedBox(height: 8),
              Text(
                'Engineering is the application of science, mathematics, and empirical evidence to design, innovate, build, and maintain machines, structures, software, and systems that solve real-world human problems.',
                style: TextStyle(fontSize: 14, color: Colors.white.withValues(alpha: 0.9), height: 1.5),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(
          'Core Pillars of Engineering',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        _buildPillarCard('Scientific Rigor', 'Translating physics, chemistry, and mathematics into practical utility.', Icons.science_rounded, isDark),
        _buildPillarCard('Algorithmic & Logical Thinking', 'Breaking complex unstructured challenges into deterministic steps.', Icons.psychology_rounded, isDark),
        _buildPillarCard('System Architecture', 'Ensuring safety, scale, efficiency, and reliability in mission-critical applications.', Icons.hub_rounded, isDark),
        _buildPillarCard('Societal Impact', 'Advancing human capability in healthcare, communication, transport, and energy.', Icons.public_rounded, isDark),
      ],
    );
  }

  Widget _buildPillarCard(String title, String desc, IconData icon, bool isDark) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.card)),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.primaryBlue.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: AppColors.primaryBlue, size: 24),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  const SizedBox(height: 4),
                  Text(desc, style: TextStyle(fontSize: 12, color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary, height: 1.4)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBranchesTab(BuildContext context, List<BranchModel> branches, bool isDark) {
    final categories = BranchService.getFilterCategories();
    final difficulties = BranchService.getDifficultyLevels();

    return Column(
      children: [
        // Header & Quick Action Bar
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.md, AppSpacing.md, AppSpacing.xs),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Explore Engineering Branches',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, letterSpacing: -0.2),
              ),
              const SizedBox(height: 2),
              Text(
                'Understand what you study, what skills you need, and where each engineering branch can take you.',
                style: TextStyle(fontSize: 12, color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const BranchComparisonScreen()),
                        );
                      },
                      icon: const Icon(Icons.compare_arrows_rounded, size: 18),
                      label: const Text('Compare', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.pill)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const BranchRecommendationScreen()),
                        );
                      },
                      icon: const Icon(Icons.auto_awesome_rounded, size: 18),
                      label: const Text('Find My Branch', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryBlue,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.pill)),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        // Category Filter Chips (Phase 2 exact categories)
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 4),
          child: Row(
            children: categories.map((cat) {
              final isSel = _selectedCategory == cat;
              return Padding(
                padding: const EdgeInsets.only(right: 6.0),
                child: FilterChip(
                  label: Text(cat, style: const TextStyle(fontSize: 11)),
                  selected: isSel,
                  onSelected: (selected) {
                    setState(() => _selectedCategory = cat);
                  },
                  selectedColor: AppColors.primaryBlue.withValues(alpha: 0.18),
                  checkmarkColor: AppColors.primaryBlue,
                  visualDensity: VisualDensity.compact,
                ),
              );
            }).toList(),
          ),
        ),

        // Difficulty & Branch Count Header
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: Row(
            children: [
              Text(
                '${branches.length} Branches Available',
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primaryBlue),
              ),
              const Spacer(),
              Row(
                children: difficulties.map((diff) {
                  final isSel = _selectedDifficulty == diff;
                  return Padding(
                    padding: const EdgeInsets.only(left: 4.0),
                    child: ChoiceChip(
                      label: Text(diff, style: const TextStyle(fontSize: 10)),
                      selected: isSel,
                      onSelected: (val) {
                        setState(() => _selectedDifficulty = diff);
                      },
                      visualDensity: VisualDensity.compact,
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),

        const SizedBox(height: 4),

        // Branches List
        Expanded(
          child: branches.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.search_off_rounded, size: 48, color: Colors.grey),
                      const SizedBox(height: 8),
                      const Text('No branches matching your criteria.'),
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: () {
                          setState(() {
                            _selectedCategory = 'All';
                            _selectedDifficulty = 'All';
                            _searchController.clear();
                            _searchQuery = '';
                          });
                        },
                        child: const Text('Reset Filters'),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  itemCount: branches.length,
                  itemBuilder: (context, index) {
                    final b = branches[index];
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
                                    color: AppColors.primaryBlue.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(AppRadius.sm),
                                  ),
                                  child: Text(
                                    b.shortName,
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.primaryBlue),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        b.name,
                                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        b.category,
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Chip(
                                  label: Text(b.difficultyLevel, style: const TextStyle(fontSize: 10)),
                                  visualDensity: VisualDensity.compact,
                                  backgroundColor: isDark ? AppColors.darkSurfaceBorder : Colors.grey.shade100,
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              b.description,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontSize: 12, height: 1.4, color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
                            ),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 6,
                              runSpacing: 4,
                              children: b.careerPaths.take(3).map((path) {
                                return Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: AppColors.accentCyan.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(AppRadius.sm),
                                  ),
                                  child: Text(path, style: const TextStyle(fontSize: 10, color: AppColors.accentCyan)),
                                );
                              }).toList(),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    'Top Skills: ${b.importantSkills.take(3).join(', ')}',
                                    style: TextStyle(fontSize: 11, color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                ElevatedButton.icon(
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(builder: (_) => BranchDetailScreen(branch: b)),
                                    );
                                  },
                                  icon: const Icon(Icons.arrow_forward_rounded, size: 14),
                                  label: const Text('Explore Branch', style: TextStyle(fontSize: 11)),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.primaryBlue,
                                    foregroundColor: Colors.white,
                                    visualDensity: VisualDensity.compact,
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildCareerPathsTab(BuildContext context, bool isDark) {
    final paths = [
      {'title': 'Software Engineering (SDE)', 'desc': 'Full-stack, backend, mobile, and cloud software development.', 'icon': Icons.code_rounded},
      {'title': 'Artificial Intelligence & Data', 'desc': 'Machine learning, predictive data analytics, and generative AI systems.', 'icon': Icons.psychology_rounded},
      {'title': 'Semiconductors & VLSI', 'desc': 'Integrated circuit chip design, ASIC layout, and embedded firmware.', 'icon': Icons.memory_rounded},
      {'title': 'Autonomous Vehicles & Robotics', 'desc': 'Sensor fusion, ROS, path planning, and industrial automation.', 'icon': Icons.smart_toy_rounded},
      {'title': 'Structural & Smart Cities', 'desc': 'Skyscrapers, bridges, BIM modeling, and sustainable urban transport.', 'icon': Icons.domain_rounded},
      {'title': 'Biopharma & Medical Tech', 'desc': 'Medical imaging, biosensors, genetic research, and diagnostic equipment.', 'icon': Icons.biotech_rounded},
    ];

    return ListView.builder(
      padding: const EdgeInsets.all(AppSpacing.md),
      itemCount: paths.length,
      itemBuilder: (context, index) {
        final p = paths[index];
        return Card(
          margin: const EdgeInsets.only(bottom: AppSpacing.md),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.card)),
          child: ListTile(
            contentPadding: const EdgeInsets.all(AppSpacing.md),
            leading: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.accentViolet.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(p['icon'] as IconData, color: AppColors.accentViolet, size: 26),
            ),
            title: Text(p['title'] as String, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
            subtitle: Text(p['desc'] as String, style: const TextStyle(fontSize: 12)),
          ),
        );
      },
    );
  }

  Widget _buildTopCoursesTab(BuildContext context, List<LearningResourceModel> resources, bool isDark) {
    return ListView.builder(
      padding: const EdgeInsets.all(AppSpacing.md),
      itemCount: resources.length,
      itemBuilder: (context, index) {
        final r = resources[index];
        return Card(
          margin: const EdgeInsets.only(bottom: AppSpacing.md),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.card)),
          child: ListTile(
            contentPadding: const EdgeInsets.all(AppSpacing.md),
            leading: const Icon(Icons.school_rounded, color: AppColors.primaryBlue, size: 28),
            title: Text(r.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            subtitle: Text('${r.provider} • ${r.duration} • ${r.skill}', style: const TextStyle(fontSize: 12)),
          ),
        );
      },
    );
  }

  Widget _buildDomainsTab(BuildContext context, bool isDark) {
    final domains = [
      'Cloud & Distributed Systems',
      'Artificial Intelligence & Deep Learning',
      'Semiconductor & Chip Fabrication',
      'Electric Vehicles & Green Energy',
      'Autonomous Robotics & Drones',
      'Biotechnology & Gene Therapy',
      'Aerospace & Spacecraft Navigation',
      'Civil Megastructures & Smart Infrastructure',
    ];

    return ListView.builder(
      padding: const EdgeInsets.all(AppSpacing.md),
      itemCount: domains.length,
      itemBuilder: (context, index) {
        return Card(
          margin: const EdgeInsets.only(bottom: AppSpacing.sm),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
          child: ListTile(
            leading: const Icon(Icons.check_circle_outline_rounded, color: AppColors.primaryBlue),
            title: Text(domains[index], style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
            trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14),
          ),
        );
      },
    );
  }

  Widget _buildIndustryRolesTab(BuildContext context, bool isDark) {
    final roles = [
      {'role': 'Software Development Engineer (SDE)', 'demand': 'Very High', 'focus': 'Writing clean, performant, scalable code.'},
      {'role': 'Machine Learning Engineer', 'demand': 'Exceptional', 'focus': 'Building neural network models and training pipelines.'},
      {'role': 'VLSI Physical Design Engineer', 'demand': 'High', 'focus': 'Translating circuit netlists into semiconductor silicon.'},
      {'role': 'Aerospace Propulsion Engineer', 'demand': 'High', 'focus': 'Designing jet engines and rocket thrust chambers.'},
      {'role': 'Robotics Systems Developer', 'demand': 'High', 'focus': 'Kinematic modeling and autonomous navigation via ROS.'},
      {'role': 'Structural Civil Engineer', 'demand': 'Stable High', 'focus': 'Designing earthquake-resistant concrete and steel megastructures.'},
    ];

    return ListView.builder(
      padding: const EdgeInsets.all(AppSpacing.md),
      itemCount: roles.length,
      itemBuilder: (context, index) {
        final r = roles[index];
        return Card(
          margin: const EdgeInsets.only(bottom: AppSpacing.sm),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.card)),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(r['role']!, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    ),
                    Chip(
                      label: Text(r['demand']!, style: const TextStyle(fontSize: 10, color: AppColors.statusSuccess)),
                      visualDensity: VisualDensity.compact,
                      backgroundColor: AppColors.statusSuccess.withValues(alpha: 0.1),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(r['focus']!, style: TextStyle(fontSize: 12, color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary)),
              ],
            ),
          ),
        );
      },
    );
  }
}
