import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/app_theme.dart';
import '../../models/college_model.dart';
import '../../providers/college_provider.dart';
import '../../providers/user_provider.dart';
import '../../services/college_service.dart';
import '../../widgets/animated_press_card.dart';
import 'college_detail_screen.dart';
import 'college_comparison_screen.dart';
import 'college_discovery_screen.dart';

class CollegeExplorerScreen extends StatefulWidget {
  const CollegeExplorerScreen({super.key});

  @override
  State<CollegeExplorerScreen> createState() => _CollegeExplorerScreenState();
}

class _CollegeExplorerScreenState extends State<CollegeExplorerScreen> {
  final TextEditingController _searchController = TextEditingController();
  bool _onlySaved = false;
  int _displayedBatch = 25;

  @override
  void dispose() {
    _searchController.dispose();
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

  void _showFilterSheet(BuildContext context) {
    final prov = Provider.of<CollegeProvider>(context, listen: false);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return DraggableScrollableSheet(
              initialChildSize: 0.8,
              minChildSize: 0.4,
              maxChildSize: 0.95,
              expand: false,
              builder: (_, scrollController) {
                return SingleChildScrollView(
                  controller: scrollController,
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Filter Colleges', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                          TextButton(
                            onPressed: () {
                              prov.resetFilters();
                              setSheetState(() {});
                              Navigator.pop(ctx);
                            },
                            child: const Text('Reset All', style: TextStyle(color: Colors.red)),
                          ),
                        ],
                      ),
                      const Divider(),
                      const SizedBox(height: 10),

                      // State / UT Filter
                      const Text('State or Union Territory', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                      const SizedBox(height: 6),
                      DropdownButtonFormField<String>(
                        initialValue: prov.selectedState,
                        isExpanded: true,
                        decoration: InputDecoration(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        items: CollegeService.allIndianStates.map((s) => DropdownMenuItem(value: s, child: Text(s, style: const TextStyle(fontSize: 13)))).toList(),
                        onChanged: (val) {
                          if (val != null) {
                            prov.setStateFilter(val);
                            setSheetState(() {});
                          }
                        },
                      ),
                      const SizedBox(height: 16),

                      // Institute Type Filter
                      const Text('Institute Type', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                      const SizedBox(height: 6),
                      DropdownButtonFormField<String>(
                        initialValue: prov.selectedInstituteType,
                        isExpanded: true,
                        decoration: InputDecoration(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        items: CollegeService.instituteTypes.map((t) => DropdownMenuItem(value: t, child: Text(t, style: const TextStyle(fontSize: 13)))).toList(),
                        onChanged: (val) {
                          if (val != null) {
                            prov.setInstituteTypeFilter(val);
                            setSheetState(() {});
                          }
                        },
                      ),
                      const SizedBox(height: 16),

                      // ENGIGUIDE Tier Filter
                      const Text('ENGIGUIDE Classification', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                      const SizedBox(height: 6),
                      DropdownButtonFormField<String>(
                        initialValue: prov.selectedTier,
                        isExpanded: true,
                        decoration: InputDecoration(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        items: CollegeService.tierOptions.map((t) => DropdownMenuItem(value: t, child: Text(t, style: const TextStyle(fontSize: 13)))).toList(),
                        onChanged: (val) {
                          if (val != null) {
                            prov.setTierFilter(val);
                            setSheetState(() {});
                          }
                        },
                      ),
                      const SizedBox(height: 16),

                      // Entrance Exam Filter
                      const Text('Entrance Exam', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                      const SizedBox(height: 6),
                      DropdownButtonFormField<String>(
                        initialValue: prov.selectedExam,
                        isExpanded: true,
                        decoration: InputDecoration(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        items: CollegeService.entranceExamsList.map((e) => DropdownMenuItem(value: e, child: Text(e, style: const TextStyle(fontSize: 13)))).toList(),
                        onChanged: (val) {
                          if (val != null) {
                            prov.setExamFilter(val);
                            setSheetState(() {});
                          }
                        },
                      ),
                      const SizedBox(height: 24),

                      // Apply Button
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryBlue,
                          foregroundColor: Colors.white,
                          minimumSize: const Size(double.infinity, 46),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        onPressed: () => Navigator.pop(ctx),
                        child: const Text('Apply Filters', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                );
              },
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
    final userProv = context.watch<UserProvider>();

    var list = collegeProv.filteredColleges;

    if (_onlySaved) {
      list = list.where((c) {
        return userProv.userProfile.bookmarks.contains('college_${c.id}') ||
            userProv.userProfile.bookmarks.contains(c.id);
      }).toList();
    }

    final comparisonCount = collegeProv.comparisonIds.length;
    final stats = CollegeService.getStatistics();
    final stateCounts = CollegeService.getStateCollegeCounts();
    final cityCounts = CollegeService.getMajorCities();

    // Slice for progressive lazy loading / pagination
    final visibleList = list.take(_displayedBatch).toList();
    final hasMore = list.length > _displayedBatch;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'College Explorer',
          style: EGTypography.serif(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: EngiPalette.of(context).ink,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(
              _onlySaved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
              color: _onlySaved ? Colors.amber : null,
            ),
            tooltip: _onlySaved ? 'Show All Colleges' : 'Show Saved Colleges',
            onPressed: () {
              setState(() {
                _onlySaved = !_onlySaved;
                _displayedBatch = 25;
              });
            },
          ),
          IconButton(
            icon: Badge(
              isLabelVisible: comparisonCount > 0,
              label: Text('$comparisonCount'),
              child: const Icon(Icons.compare_arrows_rounded),
            ),
            tooltip: 'Compare Colleges',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => CollegeComparisonScreen(initialCollegeIds: collegeProv.comparisonIds),
                ),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // 1. Search Input & Filter Button
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: 'Search college, city, state, branch...',
                        hintStyle: const TextStyle(fontSize: 13),
                        prefixIcon: const Icon(Icons.search, size: 20),
                        suffixIcon: _searchController.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear, size: 18),
                                onPressed: () {
                                  _searchController.clear();
                                  collegeProv.setSearchQuery('');
                                  setState(() => _displayedBatch = 25);
                                },
                              )
                            : null,
                        contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 12),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onChanged: (val) {
                        collegeProv.setSearchQuery(val);
                        setState(() => _displayedBatch = 25);
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filledTonal(
                    icon: const Icon(Icons.filter_list_rounded),
                    tooltip: 'Filter Options',
                    onPressed: () => _showFilterSheet(context),
                  ),
                ],
              ),
            ),

            // 2. Dynamic College Database Summary Metrics Bar
            Container(
              height: 48,
              margin: const EdgeInsets.symmetric(vertical: 4),
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  _buildStatBadge(
                    icon: Icons.account_balance_rounded,
                    label: 'Institutions',
                    count: '${stats['totalColleges']}',
                    color: AppColors.primaryBlue,
                    isDark: isDark,
                  ),
                  const SizedBox(width: 8),
                  _buildStatBadge(
                    icon: Icons.map_rounded,
                    label: 'States Covered',
                    count: '${stats['statesCount']}',
                    color: AppColors.accentTeal,
                    isDark: isDark,
                  ),
                  const SizedBox(width: 8),
                  _buildStatBadge(
                    icon: Icons.school_rounded,
                    label: 'IITs',
                    count: '${stats['iitCount']}',
                    color: Colors.amber[800]!,
                    isDark: isDark,
                    onTap: () {
                      collegeProv.setInstituteTypeFilter('IIT');
                      setState(() => _displayedBatch = 25);
                    },
                  ),
                  const SizedBox(width: 8),
                  _buildStatBadge(
                    icon: Icons.engineering_rounded,
                    label: 'NITs',
                    count: '${stats['nitCount']}',
                    color: Colors.indigo,
                    isDark: isDark,
                    onTap: () {
                      collegeProv.setInstituteTypeFilter('NIT');
                      setState(() => _displayedBatch = 25);
                    },
                  ),
                  const SizedBox(width: 8),
                  _buildStatBadge(
                    icon: Icons.computer_rounded,
                    label: 'IIITs',
                    count: '${stats['iiitCount']}',
                    color: Colors.deepPurple,
                    isDark: isDark,
                    onTap: () {
                      collegeProv.setInstituteTypeFilter('IIIT');
                      setState(() => _displayedBatch = 25);
                    },
                  ),
                  const SizedBox(width: 8),
                  _buildStatBadge(
                    icon: Icons.public_rounded,
                    label: 'Gov / Public',
                    count: '${stats['govCount']}',
                    color: Colors.green[700]!,
                    isDark: isDark,
                  ),
                  const SizedBox(width: 8),
                  _buildStatBadge(
                    icon: Icons.domain_rounded,
                    label: 'Private / Deemed',
                    count: '${stats['privateCount']}',
                    color: Colors.teal[700]!,
                    isDark: isDark,
                  ),
                ],
              ),
            ),

            // 3. State Explorer Carousel with Live State Badges
            Container(
              height: 38,
              margin: const EdgeInsets.only(bottom: 4),
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  _buildStateFilterChip(
                    label: 'All India',
                    count: stats['totalColleges'] ?? 0,
                    isSelected: collegeProv.selectedState == 'All States',
                    onTap: () {
                      collegeProv.setStateFilter('All States');
                      setState(() => _displayedBatch = 25);
                    },
                  ),
                  const SizedBox(width: 6),
                  ...stateCounts.entries.map((entry) {
                    final isSelected = collegeProv.selectedState.toLowerCase() == entry.key.toLowerCase();
                    return Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: _buildStateFilterChip(
                        label: entry.key,
                        count: entry.value,
                        isSelected: isSelected,
                        onTap: () {
                          if (isSelected) {
                            collegeProv.setStateFilter('All States');
                          } else {
                            collegeProv.setStateFilter(entry.key);
                          }
                          setState(() => _displayedBatch = 25);
                        },
                      ),
                    );
                  }),
                ],
              ),
            ),

            // 4. City Explorer Chips Bar (for top engineering tech hubs)
            Container(
              height: 34,
              margin: const EdgeInsets.only(bottom: 4),
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  const Padding(
                    padding: EdgeInsets.only(right: 8, top: 8),
                    child: Text('Hubs:', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.grey)),
                  ),
                  ...cityCounts.entries.take(12).map((entry) {
                    final isSelected = collegeProv.selectedCity.toLowerCase() == entry.key.toLowerCase();
                    return Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: ActionChip(
                        label: Text('${entry.key} (${entry.value})', style: TextStyle(fontSize: 11, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
                        backgroundColor: isSelected ? AppColors.primaryBlue.withValues(alpha: 0.15) : null,
                        side: isSelected ? const BorderSide(color: AppColors.primaryBlue) : null,
                        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 0),
                        visualDensity: VisualDensity.compact,
                        onPressed: () {
                          if (isSelected) {
                            collegeProv.setCityFilter('All Cities');
                          } else {
                            collegeProv.setCityFilter(entry.key);
                          }
                          setState(() => _displayedBatch = 25);
                        },
                      ),
                    );
                  }),
                ],
              ),
            ),

            // 5. Active Filters Indicator Banner (if any filter is applied)
            if (collegeProv.selectedState != 'All States' ||
                collegeProv.selectedCity != 'All Cities' ||
                collegeProv.selectedInstituteType != 'All Types' ||
                collegeProv.selectedTier != 'All Tiers' ||
                collegeProv.selectedExam != 'All Exams')
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
                child: Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    if (collegeProv.selectedState != 'All States')
                      InputChip(
                        label: Text('State: ${collegeProv.selectedState}', style: const TextStyle(fontSize: 11)),
                        onDeleted: () {
                          collegeProv.setStateFilter('All States');
                          setState(() => _displayedBatch = 25);
                        },
                        visualDensity: VisualDensity.compact,
                      ),
                    if (collegeProv.selectedCity != 'All Cities')
                      InputChip(
                        label: Text('City: ${collegeProv.selectedCity}', style: const TextStyle(fontSize: 11)),
                        onDeleted: () {
                          collegeProv.setCityFilter('All Cities');
                          setState(() => _displayedBatch = 25);
                        },
                        visualDensity: VisualDensity.compact,
                      ),
                    if (collegeProv.selectedInstituteType != 'All Types')
                      InputChip(
                        label: Text('Type: ${collegeProv.selectedInstituteType}', style: const TextStyle(fontSize: 11)),
                        onDeleted: () {
                          collegeProv.setInstituteTypeFilter('All Types');
                          setState(() => _displayedBatch = 25);
                        },
                        visualDensity: VisualDensity.compact,
                      ),
                    if (collegeProv.selectedTier != 'All Tiers')
                      InputChip(
                        label: Text('Tier: ${collegeProv.selectedTier}', style: const TextStyle(fontSize: 11)),
                        onDeleted: () {
                          collegeProv.setTierFilter('All Tiers');
                          setState(() => _displayedBatch = 25);
                        },
                        visualDensity: VisualDensity.compact,
                      ),
                    if (collegeProv.selectedExam != 'All Exams')
                      InputChip(
                        label: Text('Exam: ${collegeProv.selectedExam}', style: const TextStyle(fontSize: 11)),
                        onDeleted: () {
                          collegeProv.setExamFilter('All Exams');
                          setState(() => _displayedBatch = 25);
                        },
                        visualDensity: VisualDensity.compact,
                      ),
                    TextButton(
                      style: TextButton.styleFrom(padding: EdgeInsets.zero, visualDensity: VisualDensity.compact),
                      onPressed: () {
                        collegeProv.resetFilters();
                        setState(() => _displayedBatch = 25);
                      },
                      child: const Text('Clear All', style: TextStyle(fontSize: 11, color: Colors.red)),
                    ),
                  ],
                ),
              ),

            // 6. Personalized Discovery Banner Shortcut
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
              child: InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const CollegeDiscoveryScreen()),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                  decoration: BoxDecoration(
                    color: EngiPalette.of(context).emeraldSoft,
                    borderRadius: BorderRadius.circular(11),
                    border: Border.all(
                      color: EngiPalette.of(context).emerald.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.explore_rounded,
                        color: EngiPalette.of(context).onEmeraldSoft,
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Find Colleges For Me — Match by Branch & Exams',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.bold,
                            color: EngiPalette.of(context).onEmeraldSoft,
                          ),
                        ),
                      ),
                      Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 11,
                        color: EngiPalette.of(context).onEmeraldSoft,
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // 7. Results count and sorting header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Showing ${visibleList.length} of ${list.length} Institutions',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  DropdownButton<String>(
                    value: collegeProv.selectedSort,
                    underline: const SizedBox(),
                    icon: const Icon(Icons.sort_rounded, size: 16),
                    style: TextStyle(fontSize: 11, color: isDark ? Colors.white : Colors.black87),
                    items: const [
                      DropdownMenuItem(value: 'recommended', child: Text('Recommended')),
                      DropdownMenuItem(value: 'roi', child: Text('Best ROI Score')),
                      DropdownMenuItem(value: 'packageDesc', child: Text('Highest Avg Package')),
                      DropdownMenuItem(value: 'tier', child: Text('By Tier')),
                      DropdownMenuItem(value: 'nirf', child: Text('By NIRF Rank')),
                      DropdownMenuItem(value: 'nameAsc', child: Text('Name A-Z')),
                      DropdownMenuItem(value: 'state', child: Text('State')),
                    ],
                    onChanged: (val) {
                      if (val != null) {
                        collegeProv.setSortBy(val);
                        setState(() => _displayedBatch = 25);
                      }
                    },
                  ),
                ],
              ),
            ),

            // 8. Progressive College Cards List (25 per batch for 60fps scrolling)
            Expanded(
              child: list.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(32.0),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.school_outlined, size: 54, color: Colors.grey),
                            const SizedBox(height: 12),
                            Text(
                              _onlySaved ? 'No saved colleges yet' : 'No colleges match your criteria',
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              _onlySaved
                                  ? 'Tap the bookmark icon on any college card to save it here.'
                                  : 'Try adjusting your search terms or filters.',
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontSize: 12, color: Colors.grey),
                            ),
                            const SizedBox(height: 12),
                            if (!_onlySaved)
                              ElevatedButton(
                                onPressed: () {
                                  _searchController.clear();
                                  collegeProv.resetFilters();
                                  setState(() => _displayedBatch = 25);
                                },
                                child: const Text('Reset Filters'),
                              ),
                          ],
                        ),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                      itemCount: visibleList.length + (hasMore ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (index < visibleList.length) {
                          return _buildCollegeCard(context, visibleList[index], isDark, userProv, collegeProv);
                        } else {
                          // "Load More" pagination trigger button
                          final remaining = list.length - visibleList.length;
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 14.0),
                            child: Center(
                              child: OutlinedButton.icon(
                                style: OutlinedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  side: BorderSide(color: EngiPalette.of(context).forestBorder),
                                  foregroundColor: EngiPalette.of(context).ink,
                                ),
                                icon: const Icon(Icons.expand_more_rounded),
                                label: Text(
                                  'Load More Institutions ($remaining Remaining)',
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                                ),
                                onPressed: () {
                                  setState(() {
                                    _displayedBatch += 25;
                                  });
                                },
                              ),
                            ),
                          );
                        }
                      },
                    ),
            ),

            // 9. Floating Comparison Dock (up to 3 institutions)
            if (comparisonCount > 0)
              Container(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
                decoration: BoxDecoration(
                  color: EngiPalette.of(context).forest,
                  border: Border(
                    top: BorderSide(color: EngiPalette.of(context).forestBorder),
                  ),
                ),
                child: Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  alignment: WrapAlignment.spaceBetween,
                  children: [
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                          decoration: BoxDecoration(
                            color: EngiPalette.of(context).lime,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            '$comparisonCount/3',
                            style: TextStyle(
                              color: EngiPalette.of(context).onLime,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        ...collegeProv.comparisonColleges.map((sel) {
                          return Chip(
                            visualDensity: VisualDensity.compact,
                            backgroundColor: const Color(0xFF08241E),
                            side: BorderSide(color: EngiPalette.of(context).forestBorder),
                            label: Text(
                              sel.shortName,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: EngiPalette.of(context).onForest,
                              ),
                            ),
                            deleteIcon: Icon(
                              Icons.close_rounded,
                              size: 14,
                              color: EngiPalette.of(context).onForestMuted,
                            ),
                            onDeleted: () => collegeProv.removeFromComparison(sel.id),
                          );
                        }),
                      ],
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TextButton(
                          style: TextButton.styleFrom(
                            foregroundColor: EngiPalette.of(context).onForestMuted,
                          ),
                          onPressed: () => collegeProv.clearComparison(),
                          child: const Text('Clear', style: TextStyle(fontSize: 12)),
                        ),
                        const SizedBox(width: 6),
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: EngiPalette.of(context).lime,
                            foregroundColor: EngiPalette.of(context).onLime,
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          icon: const Icon(Icons.compare_arrows_rounded, size: 16),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => CollegeComparisonScreen(
                                  initialCollegeIds: collegeProv.comparisonIds,
                                ),
                              ),
                            );
                          },
                          label: const Text(
                            'Compare Now',
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatBadge({
    required IconData icon,
    required String label,
    required String count,
    required Color color,
    required bool isDark,
    VoidCallback? onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: color.withValues(alpha: isDark ? 0.2 : 0.08),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 6),
            Text(
              count,
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: color),
            ),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(fontSize: 11, color: isDark ? Colors.grey[300] : Colors.grey[700]),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStateFilterChip({
    required String label,
    required int count,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final palette = EngiPalette.of(context);
    return FilterChip(
      label: Text(
        '$label ($count)',
        style: TextStyle(
          fontSize: 11,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          color: isSelected ? palette.onForest : null,
        ),
      ),
      selected: isSelected,
      selectedColor: palette.forest,
      checkmarkColor: palette.lime,
      onSelected: (_) => onTap(),
      visualDensity: VisualDensity.compact,
      padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 0),
    );
  }

  Widget _buildCollegeCard(
    BuildContext context,
    CollegeModel c,
    bool isDark,
    UserProvider userProv,
    CollegeProvider collegeProv,
  ) {
    final bookmarkKey = 'college_${c.id}';
    final isSaved = userProv.userProfile.bookmarks.contains(bookmarkKey) ||
        userProv.userProfile.bookmarks.contains(c.id);
    final isComparing = collegeProv.isInComparison(c.id);

    final palette = EngiPalette.of(context);
    final roiScore = CollegeService.computeRoiScore(c);

    return AnimatedPressCard(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => CollegeDetailScreen(college: c)),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: palette.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isComparing ? palette.emerald : palette.border,
            width: isComparing ? 1.5 : 1.0,
          ),
          boxShadow: EGShadows.subtle(context),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Row: Name, Tier Badge, Bookmark
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        c.name,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14.5,
                          height: 1.25,
                          color: palette.ink,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(Icons.location_on_outlined, size: 13, color: palette.emerald),
                          const SizedBox(width: 3),
                          Flexible(
                            child: Text(
                              '${c.city}, ${c.state} • ${c.instituteType}',
                              style: TextStyle(fontSize: 11.5, color: palette.inkMuted),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  icon: Icon(
                    isSaved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                    color: isSaved ? palette.amber : palette.inkMuted,
                    size: 21,
                  ),
                  tooltip: isSaved ? 'Remove Bookmark' : 'Bookmark College',
                  onPressed: () {
                    userProv.toggleBookmark(bookmarkKey);
                  },
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Tier Badge & NIRF Rank & Avg Package & ROI Ratio
            Wrap(
              spacing: 8,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: _getTierColor(c.tierClassification).withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: _getTierColor(c.tierClassification).withValues(alpha: 0.45),
                    ),
                  ),
                  child: Text(
                    c.tierClassification,
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.bold,
                      color: _getTierColor(c.tierClassification),
                    ),
                  ),
                ),
                if (c.nirfRank > 0)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: palette.emeraldSoft,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      'NIRF #${c.nirfRank}',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.bold,
                        color: palette.onEmeraldSoft,
                      ),
                    ),
                  ),
                Text(
                  'Avg: ${c.avgPackage}',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: palette.emerald,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                if (roiScore > 0)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: palette.surfaceSubtle,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: palette.border),
                    ),
                    child: Text(
                      'ROI ${roiScore.toStringAsFixed(1)}x',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: palette.ink,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),

            // Branches Offered preview
            Wrap(
              spacing: 5,
              runSpacing: 4,
              children: c.engineeringBranches.take(4).map((b) => Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkSurfaceVariant : Colors.grey[100],
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(b, style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.w500)),
              )).toList(),
            ),
            const SizedBox(height: 10),

            // Action Buttons Row
            SizedBox(
              width: double.infinity,
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: [
                  // Compare Toggle
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      side: BorderSide(color: isComparing ? AppColors.accentTeal : Colors.grey[400]!),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    icon: Icon(
                      isComparing ? Icons.check_circle_rounded : Icons.compare_arrows_rounded,
                      size: 13,
                      color: isComparing ? AppColors.accentTeal : null,
                    ),
                    label: Text(
                      isComparing ? 'Comparing' : 'Compare',
                      style: TextStyle(fontSize: 10.5, color: isComparing ? AppColors.accentTeal : null),
                    ),
                    onPressed: () {
                      final added = collegeProv.toggleComparison(c.id);
                      if (!added && !isComparing && collegeProv.comparisonIds.length >= 3) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Maximum 3 colleges can be compared at once.')),
                        );
                      }
                    },
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: EngiPalette.of(context).isDark
                          ? EngiPalette.of(context).lime
                          : EngiPalette.of(context).forest,
                      foregroundColor: EngiPalette.of(context).isDark
                          ? EngiPalette.of(context).onLime
                          : EngiPalette.of(context).onForest,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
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
            ),
          ],
        ),
      ),
    );
  }
}
