import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/app_theme.dart';
import '../../models/college_model.dart';
import '../../providers/college_provider.dart';
import '../../services/college_service.dart';
import 'college_detail_screen.dart';

class CollegeComparisonScreen extends StatefulWidget {
  final List<String>? initialCollegeIds;

  const CollegeComparisonScreen({super.key, this.initialCollegeIds});

  @override
  State<CollegeComparisonScreen> createState() => _CollegeComparisonScreenState();
}

class _CollegeComparisonScreenState extends State<CollegeComparisonScreen> {
  @override
  void initState() {
    super.initState();
    if (widget.initialCollegeIds != null && widget.initialCollegeIds!.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final prov = Provider.of<CollegeProvider>(context, listen: false);
        for (final id in widget.initialCollegeIds!) {
          if (!prov.isInComparison(id) && prov.comparisonIds.length < 3) {
            prov.toggleComparison(id);
          }
        }
      });
    }
  }

  void _showAddCollegeModal(BuildContext context) {
    final collegeProv = Provider.of<CollegeProvider>(context, listen: false);
    final allColleges = CollegeService.getAllColleges();
    final available = allColleges.where((c) => !collegeProv.isInComparison(c.id)).toList();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        return DraggableScrollableSheet(
          initialChildSize: 0.7,
          minChildSize: 0.4,
          maxChildSize: 0.9,
          expand: false,
          builder: (_, scrollController) {
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Select College to Compare', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(ctx)),
                    ],
                  ),
                ),
                const Divider(height: 1),
                Expanded(
                  child: ListView.builder(
                    controller: scrollController,
                    itemCount: available.length,
                    itemBuilder: (_, index) {
                      final col = available[index];
                      return ListTile(
                        title: Text(col.name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                        subtitle: Text('${col.city}, ${col.state} • ${col.instituteType} • ${col.tierClassification}'),
                        trailing: const Icon(Icons.add_circle_outline_rounded, color: AppColors.primaryBlue),
                        onTap: () {
                          collegeProv.toggleComparison(col.id);
                          Navigator.pop(ctx);
                        },
                      );
                    },
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final collegeProv = context.watch<CollegeProvider>();
    final colleges = collegeProv.comparisonColleges;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Compare Colleges', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          if (colleges.isNotEmpty)
            TextButton(
              onPressed: () => collegeProv.clearComparison(),
              child: const Text('Clear All', style: TextStyle(color: Colors.red)),
            ),
        ],
      ),
      body: colleges.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.compare_arrows_rounded, size: 64, color: Colors.grey),
                    const SizedBox(height: 16),
                    const Text('No Colleges Selected', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                    const SizedBox(height: 8),
                    const Text(
                      'Select up to 3 colleges to compare their locations, tiers, fees, placements, rankings, and branches side-by-side.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey, fontSize: 13),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryBlue,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      icon: const Icon(Icons.add),
                      label: const Text('Select Colleges'),
                      onPressed: () => _showAddCollegeModal(context),
                    ),
                  ],
                ),
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Comparison Slot Bar
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Comparing ${colleges.length} of 3 Institutions',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                        ),
                      ),
                      if (colleges.length < 3)
                        OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.primaryBlue,
                            side: const BorderSide(color: AppColors.primaryBlue),
                          ),
                          icon: const Icon(Icons.add, size: 16),
                          label: const Text('Add College'),
                          onPressed: () => _showAddCollegeModal(context),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Side-by-side horizontal scroll comparison table
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: IntrinsicWidth(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Header row: College Names & Remove buttons
                          _buildHeaderRow(colleges, collegeProv, isDark),
                          const Divider(thickness: 1.5),

                          // Row 1: Location
                          _buildComparisonRow('Location', colleges.map((c) => '${c.city}, ${c.state}').toList(), isDark),

                          // Row 2: Institute Type
                          _buildComparisonRow('Institute Type', colleges.map((c) => c.instituteType).toList(), isDark),

                          // Row 3: Ownership
                          _buildComparisonRow('Ownership', colleges.map((c) => c.ownership).toList(), isDark),

                          // Row 4: ENGIGUIDE Tier
                          _buildComparisonRow('ENGIGUIDE Classification', colleges.map((c) => c.tierClassification).toList(), isDark),

                          // Row 5: NIRF Rank
                          _buildComparisonRow('NIRF Ranking', colleges.map((c) => c.nirfRank > 0 ? '#${c.nirfRank} in India' : 'N/A').toList(), isDark),

                          // Row 6: Branches Offered
                          _buildComparisonRow(
                            'Branches Offered',
                            colleges.map((c) => '${c.engineeringBranches.length} Branches (${c.engineeringBranches.take(3).join(', ')}...)').toList(),
                            isDark,
                          ),

                          // Row 7: Accepted Exams
                          _buildComparisonRow('Entrance Exams', colleges.map((c) => c.entranceExams.join(', ')).toList(), isDark),

                          // Row 8: Annual Tuition Fee
                          _buildComparisonRow('Tuition Fee / Year', colleges.map((c) => c.feeInfo?.tuitionFeePerYear ?? 'N/A').toList(), isDark),

                          // Row 9: Annual Hostel Fee
                          _buildComparisonRow('Hostel Fee / Year', colleges.map((c) => c.feeInfo?.hostelFeePerYear ?? 'N/A').toList(), isDark),

                          // Row 10: Average Package
                          _buildComparisonRow('Average Package', colleges.map((c) => c.avgPackage).toList(), isDark),

                          // Row 11: Highest Package
                          _buildComparisonRow('Highest Package', colleges.map((c) => c.highestPackage).toList(), isDark),

                          // Row 12: Placement Rate
                          _buildComparisonRow('Placement Rate', colleges.map((c) => c.placementInfo?.placementRate ?? 'N/A').toList(), isDark),

                          // Row 13: Accreditations
                          _buildComparisonRow('Accreditations', colleges.map((c) => c.accreditations.join(', ')).toList(), isDark),

                          // Row 14: Campus Area
                          _buildComparisonRow('Campus Area', colleges.map((c) => c.campus ?? 'N/A').toList(), isDark),

                          // Row 15: Actions
                          _buildActionsRow(colleges, isDark),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildHeaderRow(List<CollegeModel> colleges, CollegeProvider prov, bool isDark) {
    return Row(
      children: [
        const SizedBox(width: 140, child: Text('Criteria', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13))),
        ...colleges.map((c) {
          return Container(
            width: 180,
            padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        c.shortName,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.primaryBlue),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    IconButton(
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      icon: const Icon(Icons.cancel_rounded, size: 18, color: Colors.grey),
                      onPressed: () => prov.removeFromComparison(c.id),
                    ),
                  ],
                ),
                Text('${c.city}, ${c.state}', style: const TextStyle(fontSize: 11, color: Colors.grey)),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _buildComparisonRow(String criteria, List<String> values, bool isDark) {
    return Container(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: isDark ? AppColors.darkBorder : AppColors.lightBorder, width: 0.8)),
      ),
      padding: const EdgeInsets.symmetric(vertical: 10.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(
              criteria,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12, color: Colors.grey),
            ),
          ),
          ...values.map((v) {
            return Container(
              width: 180,
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: Text(
                v.isNotEmpty ? v : 'N/A',
                style: const TextStyle(fontSize: 12, height: 1.3),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildActionsRow(List<CollegeModel> colleges, bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16.0),
      child: Row(
        children: [
          const SizedBox(width: 140, child: Text('Action', style: TextStyle(fontWeight: FontWeight.bold))),
          ...colleges.map((c) {
            return Container(
              width: 180,
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryBlue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => CollegeDetailScreen(college: c)),
                  );
                },
                child: const Text('View Full Profile', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
              ),
            );
          }),
        ],
      ),
    );
  }
}
