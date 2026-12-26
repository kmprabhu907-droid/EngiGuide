import 'package:flutter/material.dart';
import '../../app/app_theme.dart';
import '../../models/technology_domain_model.dart';
import '../../services/career_service.dart';
import 'domain_detail_screen.dart';

class DomainsExplorerScreen extends StatefulWidget {
  const DomainsExplorerScreen({super.key});

  @override
  State<DomainsExplorerScreen> createState() => _DomainsExplorerScreenState();
}

class _DomainsExplorerScreenState extends State<DomainsExplorerScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedFilter = 'All'; // All, Popular, Emerging

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final query = _searchController.text.trim();
    var filtered = CareerService.searchDomains(query);

    if (_selectedFilter == 'Popular') {
      filtered = filtered.where((d) => d.isPopular).toList();
    } else if (_selectedFilter == 'Emerging') {
      filtered = filtered.where((d) => d.isEmerging).toList();
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Explore Technology Domains'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // 1. SEARCH BAR
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.sm, AppSpacing.md, 0),
              child: TextField(
                controller: _searchController,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'Search 32 technology domains...',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear_rounded),
                          onPressed: () {
                            _searchController.clear();
                            setState(() {});
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: isDark ? AppColors.darkSurface : Colors.grey[100],
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.input),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),

            // 2. FILTER PILLS
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
              child: Row(
                children: [
                  _buildFilterPill('All', isDark),
                  const SizedBox(width: 8),
                  _buildFilterPill('Popular', isDark),
                  const SizedBox(width: 8),
                  _buildFilterPill('Emerging', isDark),
                ],
              ),
            ),

            // 3. DOMAIN CARDS LIST
            Expanded(
              child: filtered.isEmpty
                  ? Center(
                      child: Text(
                        'No technology domains found matching "$query"',
                        style: TextStyle(color: Colors.grey[500]),
                      ),
                    )
                  : ListView.builder(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.all(AppSpacing.md),
                      itemCount: filtered.length,
                      itemBuilder: (context, index) {
                        final d = filtered[index];
                        return _buildDomainCard(context, d, isDark);
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterPill(String label, bool isDark) {
    final isSelected = _selectedFilter == label;

    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (val) {
        if (val) {
          setState(() {
            _selectedFilter = label;
          });
        }
      },
    );
  }

  Widget _buildDomainCard(BuildContext context, TechnologyDomainModel d, bool isDark) {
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
                Expanded(
                  child: Text(
                    d.name,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
                if (d.isPopular)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    margin: const EdgeInsets.only(right: 6),
                    decoration: BoxDecoration(
                      color: AppColors.primaryBlue.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                    child: const Text('POPULAR', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: AppColors.primaryBlue)),
                  ),
                if (d.isEmerging)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.accentTeal.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                    child: const Text('EMERGING', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: AppColors.accentTeal)),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              d.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(Icons.work_outline_rounded, size: 14, color: AppColors.primaryBlue),
                const SizedBox(width: 4),
                Text('${d.relatedCareerIds.length} Careers', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                const SizedBox(width: 12),
                const Icon(Icons.code_rounded, size: 14, color: AppColors.accentViolet),
                const SizedBox(width: 4),
                Text('${d.keySkillIds.length} Key Skills', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                const Spacer(),
                TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => DomainDetailScreen(domain: d)),
                    );
                  },
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('Explore Domain', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                      SizedBox(width: 4),
                      Icon(Icons.arrow_forward_ios_rounded, size: 12),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
