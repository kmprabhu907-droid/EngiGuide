import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/app_theme.dart';
import '../../models/college_model.dart';
import '../../providers/college_provider.dart';
import '../../providers/user_provider.dart';
import '../../services/branch_service.dart';
import '../../services/url_launcher_service.dart';
import '../../widgets/section_header.dart';
import '../branch/branch_detail_screen.dart';
import '../career/roadmap_wizard_screen.dart';
import 'college_comparison_screen.dart';

class CollegeDetailScreen extends StatefulWidget {
  final CollegeModel college;

  const CollegeDetailScreen({super.key, required this.college});

  @override
  State<CollegeDetailScreen> createState() => _CollegeDetailScreenState();
}

class _CollegeDetailScreenState extends State<CollegeDetailScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Color _getTierColor(String tier) {
    switch (tier.toLowerCase()) {
      case 'tier 1':
        return Colors.amber[800]!;
      case 'tier 2':
        return AppColors.primaryBlue;
      case 'tier 3':
        return Colors.teal;
      default:
        return Colors.grey;
    }
  }

  void _openBranch(BuildContext context, String branchName) {
    // Attempt lookup in BranchService
    final allBranches = BranchService.getAllBranches();
    final matched = allBranches.firstWhere(
      (b) =>
          b.shortName.toLowerCase() == branchName.toLowerCase() ||
          b.name.toLowerCase().contains(branchName.toLowerCase()) ||
          b.id.toLowerCase() == branchName.toLowerCase(),
      orElse: () => allBranches.first,
    );

    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => BranchDetailScreen(branch: matched)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final college = widget.college;
    final userProv = context.watch<UserProvider>();
    final collegeProv = context.watch<CollegeProvider>();

    final bookmarkKey = 'college_${college.id}';
    final isBookmarked = userProv.userProfile.bookmarks.contains(bookmarkKey) ||
        userProv.userProfile.bookmarks.contains(college.id);
    final isComparing = collegeProv.isInComparison(college.id);

    return Scaffold(
      appBar: AppBar(
        title: Text(college.shortName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        actions: [
          IconButton(
            icon: Icon(
              isComparing ? Icons.compare_rounded : Icons.compare_arrows_rounded,
              color: isComparing ? AppColors.accentTeal : null,
            ),
            tooltip: isComparing ? 'In Comparison' : 'Add to Compare',
            onPressed: () {
              final added = collegeProv.toggleComparison(college.id);
              if (added) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Added ${college.shortName} to comparison list (${collegeProv.comparisonIds.length}/3)'),
                    action: SnackBarAction(
                      label: 'View Compare',
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => CollegeComparisonScreen(initialCollegeIds: collegeProv.comparisonIds),
                          ),
                        );
                      },
                    ),
                    duration: const Duration(seconds: 3),
                  ),
                );
              } else if (!isComparing && collegeProv.comparisonIds.length >= 3) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Maximum 3 colleges can be compared at once.')),
                );
              }
            },
          ),
          IconButton(
            icon: Icon(
              isBookmarked ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
              color: isBookmarked ? Colors.amber : null,
            ),
            tooltip: isBookmarked ? 'Saved in Profile' : 'Save College',
            onPressed: () {
              userProv.toggleBookmark(bookmarkKey);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(isBookmarked ? 'Removed from saved colleges' : 'Saved to your profile'),
                  duration: const Duration(seconds: 2),
                ),
              );
            },
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          labelColor: isDark ? AppColors.accentTeal : AppColors.primaryBlue,
          indicatorColor: isDark ? AppColors.accentTeal : AppColors.primaryBlue,
          unselectedLabelColor: Colors.grey,
          tabs: const [
            Tab(text: 'Overview'),
            Tab(text: 'Branches & Admissions'),
            Tab(text: 'Fees & Aid'),
            Tab(text: 'Placements & NIRF'),
            Tab(text: 'Campus & Sources'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildOverviewTab(college, isDark),
          _buildBranchesAndAdmissionsTab(college, isDark),
          _buildFeesAndScholarshipsTab(college, isDark),
          _buildPlacementsAndRankingsTab(college, isDark),
          _buildCampusAndSourcesTab(college, isDark),
        ],
      ),
      bottomNavigationBar: _buildStickyBottomBar(context, college, isDark),
    );
  }

  // --- TAB 1: OVERVIEW ---
  Widget _buildOverviewTab(CollegeModel c, bool isDark) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Hero Card
          Container(
            padding: const EdgeInsets.all(18.0),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isDark
                    ? [const Color(0xFF1E293B), const Color(0xFF0F172A)]
                    : [AppColors.primaryBlue.withValues(alpha: 0.08), Colors.white],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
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
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, height: 1.3),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: _getTierColor(c.tierClassification).withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: _getTierColor(c.tierClassification)),
                      ),
                      child: Text(
                        c.tierClassification,
                        style: TextStyle(
                          color: _getTierColor(c.tierClassification),
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 12,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.location_on_outlined, size: 16, color: AppColors.primaryBlue),
                        const SizedBox(width: 4),
                        Text('${c.city}, ${c.state}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
                      ],
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.account_balance_outlined, size: 16, color: AppColors.accentTeal),
                        const SizedBox(width: 4),
                        Text(c.instituteType, style: const TextStyle(fontSize: 13)),
                      ],
                    ),
                  ],
                ),
                if (c.establishedYear != null) ...[
                  const SizedBox(height: 6),
                  Text('Established in ${c.establishedYear} • ${c.ownership}', style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),

          // ENGIGUIDE Classification Disclaimer Card
          Container(
            padding: const EdgeInsets.all(14.0),
            decoration: BoxDecoration(
              color: Colors.amber.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.amber.withValues(alpha: 0.4)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.info_outline_rounded, size: 18, color: Colors.amber[900]),
                    const SizedBox(width: 8),
                    Text(
                      'ENGIGUIDE CLASSIFICATION',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.amber[900]),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  c.tierReason,
                  style: const TextStyle(fontSize: 12, height: 1.4),
                ),
                const SizedBox(height: 6),
                Text(
                  'ENGIGUIDE classification is an informational grouping based on configured institutional signals and is not an official government classification.',
                  style: TextStyle(fontSize: 11, fontStyle: FontStyle.italic, color: Colors.grey[700]),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Overview Description
          const SectionHeader(title: 'About the Institution'),
          const SizedBox(height: 8),
          Text(
            c.description.isNotEmpty ? c.description : 'Information not configured yet.',
            style: const TextStyle(fontSize: 14, height: 1.5),
          ),
          const SizedBox(height: 20),

          // Key At-a-Glance Highlights
          const SectionHeader(title: 'Key Information'),
          const SizedBox(height: 10),
          _buildInfoRow('NIRF Ranking', c.nirfRank > 0 ? '#${c.nirfRank} in India' : 'Data not available'),
          _buildInfoRow('Average Package', c.avgPackage),
          _buildInfoRow('Highest Package', c.highestPackage),
          _buildInfoRow('Ownership Structure', c.ownership),
          _buildInfoRow('Campus Area', c.campus ?? 'Data not available'),
          _buildInfoRow('Last Updated', c.lastUpdated),
        ],
      ),
    );
  }

  // --- TAB 2: BRANCHES & ADMISSIONS ---
  Widget _buildBranchesAndAdmissionsTab(CollegeModel c, bool isDark) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(title: 'Engineering Branches Offered'),
          const SizedBox(height: 6),
          const Text(
            'Tap any branch to inspect syllabus, subject roadmap, career tracks, and job domains.',
            style: TextStyle(fontSize: 12, color: Colors.grey),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: c.engineeringBranches.map((branch) {
              return ActionChip(
                avatar: const Icon(Icons.school_outlined, size: 16, color: AppColors.primaryBlue),
                label: Text(branch, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
                onPressed: () => _openBranch(context, branch),
              );
            }).toList(),
          ),
          const SizedBox(height: 24),

          const SectionHeader(title: 'Entrance Exams Accepted'),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: c.entranceExams.map((exam) {
              return Chip(
                backgroundColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                side: const BorderSide(color: AppColors.accentTeal),
                label: Text(exam, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppColors.accentTeal)),
              );
            }).toList(),
          ),
          const SizedBox(height: 24),

          const SectionHeader(title: 'Admission Process & Counselling'),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(14.0),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  c.admissionProcess.isNotEmpty ? c.admissionProcess : 'Information not configured yet.',
                  style: const TextStyle(fontSize: 13, height: 1.4),
                ),
                const SizedBox(height: 12),
                const Divider(),
                const SizedBox(height: 8),
                const Text('General Eligibility:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                const SizedBox(height: 4),
                Text(c.eligibility, style: const TextStyle(fontSize: 12, color: Colors.grey)),
              ],
            ),
          ),
          const SizedBox(height: 24),

          const SectionHeader(title: 'Cutoff Insights'),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(14.0),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
            ),
            child: Row(
              children: [
                const Icon(Icons.analytics_outlined, color: AppColors.primaryBlue, size: 28),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    c.cutoffInfo,
                    style: const TextStyle(fontSize: 13, height: 1.4),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- TAB 3: FEES & SCHOLARSHIPS ---
  Widget _buildFeesAndScholarshipsTab(CollegeModel c, bool isDark) {
    final fee = c.feeInfo;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(title: 'Annual Fee Structure'),
          const SizedBox(height: 6),
          const Text('All figures are derived from official institute fee notifications.', style: TextStyle(fontSize: 12, color: Colors.grey)),
          const SizedBox(height: 14),

          if (fee != null) ...[
            _buildStatCard('Tuition Fee / Year', fee.tuitionFeePerYear, Icons.receipt_long_rounded, Colors.blue),
            const SizedBox(height: 10),
            _buildStatCard('Hostel Fee / Year', fee.hostelFeePerYear, Icons.hotel_rounded, Colors.orange),
            const SizedBox(height: 12),
            Text('Academic Year: ${fee.academicYear} • Source: ${fee.source}', style: TextStyle(fontSize: 11, color: Colors.grey[600])),
          ] else ...[
            Container(
              padding: const EdgeInsets.all(16.0),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text('Fee information unavailable. Official institutional fee disclosure pending configuration.', style: TextStyle(fontSize: 13)),
            ),
          ],
          const SizedBox(height: 24),

          const SectionHeader(title: 'Scholarships & Financial Aid'),
          const SizedBox(height: 10),
          if (c.scholarships.isNotEmpty) ...[
            ...c.scholarships.map((s) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4.0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.check_circle_rounded, size: 16, color: Colors.green),
                      const SizedBox(width: 8),
                      Expanded(child: Text(s, style: const TextStyle(fontSize: 13))),
                    ],
                  ),
                )),
          ] else ...[
            const Text('Information not configured yet.', style: TextStyle(fontSize: 13, color: Colors.grey)),
          ],
        ],
      ),
    );
  }

  // --- TAB 4: PLACEMENTS & RANKINGS ---
  Widget _buildPlacementsAndRankingsTab(CollegeModel c, bool isDark) {
    final placement = c.placementInfo;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(title: 'Placement Highlights'),
          const SizedBox(height: 6),
          const Text('Accurate verified data from official career placement reports.', style: TextStyle(fontSize: 12, color: Colors.grey)),
          const SizedBox(height: 14),

          if (placement != null) ...[
            Row(
              children: [
                Expanded(child: _buildStatCard('Average CTC', placement.avgPackage, Icons.trending_up_rounded, Colors.green)),
                const SizedBox(width: 10),
                Expanded(child: _buildStatCard('Highest CTC', placement.highestPackage, Icons.star_rounded, Colors.amber[800]!)),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(child: _buildStatCard('Median CTC', placement.medianPackage, Icons.equalizer_rounded, Colors.teal)),
                const SizedBox(width: 10),
                Expanded(child: _buildStatCard('Placement Rate', placement.placementRate, Icons.work_outline_rounded, Colors.purple)),
              ],
            ),
            const SizedBox(height: 16),
            if (placement.topRecruiters.isNotEmpty) ...[
              const Text('Top Frequent Recruiters:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: placement.topRecruiters.map((r) => Chip(
                  label: Text(r, style: const TextStyle(fontSize: 11)),
                  backgroundColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                )).toList(),
              ),
            ],
            const SizedBox(height: 10),
            Text('Year: ${placement.year} • Sourced: ${placement.source}', style: TextStyle(fontSize: 11, color: Colors.grey[600])),
          ] else ...[
            const Text('Information not configured yet.', style: TextStyle(fontSize: 13, color: Colors.grey)),
          ],
          const SizedBox(height: 24),

          const SectionHeader(title: 'Accreditations & Government Approvals'),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: c.accreditations.map((a) {
              return Chip(
                avatar: const Icon(Icons.verified_rounded, size: 16, color: Colors.blue),
                label: Text(a, style: const TextStyle(fontSize: 12)),
              );
            }).toList(),
          ),
          const SizedBox(height: 24),

          const SectionHeader(title: 'Official National Rankings'),
          const SizedBox(height: 10),
          if (c.rankingSources.isNotEmpty) ...[
            ...c.rankingSources.map((r) {
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.primaryBlue.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '#${r.rank}',
                        style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primaryBlue, fontSize: 16),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('${r.rankingSource} — ${r.rankingCategory}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                          Text('Year: ${r.year}', style: const TextStyle(fontSize: 11, color: Colors.grey)),
                        ],
                      ),
                    ),
                    if (r.sourceUrl.isNotEmpty)
                      IconButton(
                        icon: const Icon(Icons.open_in_new_rounded, size: 18),
                        onPressed: () => UrlLauncherService.launchURL(r.sourceUrl),
                      ),
                  ],
                ),
              );
            }),
          ] else ...[
            const Text('Information not configured yet.', style: TextStyle(fontSize: 13, color: Colors.grey)),
          ],
        ],
      ),
    );
  }

  // --- TAB 5: CAMPUS & SOURCES ---
  Widget _buildCampusAndSourcesTab(CollegeModel c, bool isDark) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(title: 'Campus Life & Hostels'),
          const SizedBox(height: 8),
          if (c.campus != null) ...[
            Text(c.campus!, style: const TextStyle(fontSize: 13, height: 1.4)),
            const SizedBox(height: 10),
          ],
          if (c.hostelInfo != null) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  const Icon(Icons.home_work_outlined, color: Colors.orange),
                  const SizedBox(width: 10),
                  Expanded(child: Text(c.hostelInfo!, style: const TextStyle(fontSize: 12, height: 1.4))),
                ],
              ),
            ),
          ],
          const SizedBox(height: 20),

          const SectionHeader(title: 'Campus Facilities'),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: c.facilities.map((f) => Chip(
              label: Text(f, style: const TextStyle(fontSize: 11)),
              backgroundColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
            )).toList(),
          ),
          const SizedBox(height: 24),

          const SectionHeader(title: 'Official Website & Verification'),
          const SizedBox(height: 10),
          if (c.officialWebsite.isNotEmpty) ...[
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryBlue,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                minimumSize: const Size(double.infinity, 44),
              ),
              icon: const Icon(Icons.open_in_browser_rounded, size: 18),
              label: const Text('Open Official Institution Website'),
              onPressed: () => UrlLauncherService.launchURL(c.officialWebsite),
            ),
          ] else ...[
            const Text('Official website not configured.', style: TextStyle(fontSize: 13, color: Colors.grey)),
          ],
          const SizedBox(height: 24),

          const SectionHeader(title: 'Authoritative Data References'),
          const SizedBox(height: 8),
          if (c.sourceReferences.isNotEmpty) ...[
            ...c.sourceReferences.map((s) {
              return ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.link_rounded, size: 18, color: AppColors.accentTeal),
                title: Text(s.name, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                subtitle: Text('Verified for Academic Year ${s.year}', style: const TextStyle(fontSize: 11, color: Colors.grey)),
                trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 12),
                onTap: () => UrlLauncherService.launchURL(s.url),
              );
            }),
          ] else ...[
            const Text('Information not configured yet.', style: TextStyle(fontSize: 13, color: Colors.grey)),
          ],
        ],
      ),
    );
  }

  // --- STICKY BOTTOM BAR ---
  Widget _buildStickyBottomBar(BuildContext context, CollegeModel college, bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primaryBlue,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            minimumSize: const Size(double.infinity, 48),
          ),
          icon: const Icon(Icons.alt_route_rounded),
          label: const Text('START LEARNING ROADMAP', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 0.5)),
          onPressed: () {
            final firstBranch = college.engineeringBranches.isNotEmpty ? college.engineeringBranches.first : 'CSE';
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => RoadmapWizardScreen(initialBranchId: firstBranch),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 13, color: Colors.grey)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: color.withValues(alpha: 0.15),
            radius: 18,
            child: Icon(icon, size: 18, color: color),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 11, color: Colors.grey)),
                Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
