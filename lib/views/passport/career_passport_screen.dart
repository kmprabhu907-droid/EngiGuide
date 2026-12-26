import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/app_theme.dart';
import '../../models/career_passport_model.dart';
import '../../models/evidence_model.dart';
import '../../services/career_passport_service.dart';
import '../../providers/user_provider.dart';
import '../../providers/career_os_provider.dart';
import '../../providers/project_provider.dart';
import 'evidence_detail_screen.dart';
import '../resume/resume_studio_screen.dart';

class CareerPassportScreen extends StatefulWidget {
  const CareerPassportScreen({super.key});

  @override
  State<CareerPassportScreen> createState() => _CareerPassportScreenState();
}

class _CareerPassportScreenState extends State<CareerPassportScreen> {
  late CareerPassportModel _passport;
  bool _initialized = false;
  String _selectedFilter = 'ALL';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final user = context.read<UserProvider>().userProfile;
      final primaryCareer = context.read<CareerOSProvider>().primaryCareer;

      _passport = CareerPassportModel(
        id: 'pass_primary',
        userId: user.uid,
        displayName: user.name.isNotEmpty ? user.name : 'Engineering Student',
        targetCareerId: primaryCareer?.id ?? 'data_scientist',
      );
      _initialized = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final user = context.watch<UserProvider>().userProfile;
    final careerOsProvider = context.watch<CareerOSProvider>();
    final projectProvider = context.watch<ProjectProvider>();

    final primaryCareer = careerOsProvider.primaryCareer;
    final completedSkills = careerOsProvider.completedSkills.toSet();

    final evidenceList = CareerPassportService.buildPassportEvidence(
      userId: user.uid,
      completedSkillIds: completedSkills,
      portfolio: projectProvider.portfolio,
    );

    final completeness = CareerPassportService.calculatePassportCompleteness(_passport, evidenceList);
    final int completenessPercentage = (completeness.score * 100).round();

    final filteredEvidence = _selectedFilter == 'ALL'
        ? evidenceList
        : evidenceList.where((e) => e.type == _selectedFilter).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Career Passport & Evidence Vault'),
        actions: [
          IconButton(
            icon: Icon(_passport.isPublic ? Icons.public_rounded : Icons.lock_outline_rounded, color: AppColors.primaryBlue),
            tooltip: _passport.isPublic ? 'Public Sharing Active' : 'Private Passport',
            onPressed: () => _showSharingModal(context),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. HERO HEADER IDENTITY CARD
              _buildHeaderCard(user.name, user.branch, primaryCareer?.name ?? 'Engineering Goal', completenessPercentage, isDark),
              const SizedBox(height: AppSpacing.lg),

              // 2. EVIDENCE VAULT FILTER BAR
              const Text('EVIDENCE VAULT', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 0.5)),
              const SizedBox(height: 8),
              _buildFilterChips(),
              const SizedBox(height: AppSpacing.md),

              // 3. EVIDENCE ITEMS LIST
              ...filteredEvidence.map((e) => _buildEvidenceTile(e, isDark)),
              const SizedBox(height: AppSpacing.lg),

              // 4. ACTION BUTTONS
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 12)),
                      icon: const Icon(Icons.share_rounded, size: 16),
                      label: const Text('SHARE PASSPORT', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
                      onPressed: () => _showSharingModal(context),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryBlue,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      icon: const Icon(Icons.description_rounded, size: 16),
                      label: const Text('RESUME STUDIO', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
                      onPressed: () {
                        Navigator.push(context, MaterialPageRoute(builder: (_) => const ResumeStudioScreen()));
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderCard(String name, String branch, String careerGoal, int score, bool isDark) {
    return Container(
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
                child: const Text('CAREER IDENTITY PASSPORT', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.white)),
              ),
              const Spacer(),
              Chip(
                visualDensity: VisualDensity.compact,
                backgroundColor: (_passport.isPublic ? Colors.green : Colors.grey).withValues(alpha: 0.15),
                label: Text(
                  _passport.isPublic ? 'PUBLIC PASSPORT' : 'PRIVATE PASSPORT',
                  style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: _passport.isPublic ? Colors.green : Colors.grey),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          Text(name.isNotEmpty ? name : 'Engineering Student', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          Text('$branch Engineering • Goal: $careerGoal', style: const TextStyle(fontSize: 11, color: Colors.grey)),
          const SizedBox(height: 12),

          Row(
            children: [
              const Text('PASSPORT COMPLETENESS', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey)),
              const Spacer(),
              Text('$score%', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.primaryBlue)),
            ],
          ),
          const SizedBox(height: 4),
          LinearProgressIndicator(
            value: score / 100.0,
            backgroundColor: Colors.grey.withValues(alpha: 0.2),
            color: AppColors.primaryBlue,
            minHeight: 6,
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChips() {
    final filters = ['ALL', 'LEARNING', 'PROJECT'];

    return Row(
      children: filters.map((f) {
        final isSelected = _selectedFilter == f;
        return Padding(
          padding: const EdgeInsets.only(right: 6),
          child: FilterChip(
            selected: isSelected,
            label: Text(f, style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: isSelected ? Colors.white : AppColors.primaryBlue)),
            selectedColor: AppColors.primaryBlue,
            onSelected: (val) {
              setState(() {
                _selectedFilter = f;
              });
            },
          ),
        );
      }).toList(),
    );
  }

  Widget _buildEvidenceTile(EvidenceModel e, bool isDark) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.card)),
      child: ListTile(
        dense: true,
        leading: Icon(e.type == 'PROJECT' ? Icons.folder_rounded : Icons.menu_book_rounded, color: AppColors.primaryBlue),
        title: Text(e.title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
        subtitle: Text('Source: ${e.sourceEntity} • Verified on ${e.createdAt}', style: const TextStyle(fontSize: 10, color: Colors.grey)),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(color: Colors.green.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(4)),
          child: Text(e.status, style: const TextStyle(fontSize: 8, fontWeight: FontWeight.bold, color: Colors.green)),
        ),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => EvidenceDetailScreen(evidence: e)),
          );
        },
      ),
    );
  }

  void _showSharingModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('PASSPORT PRIVACY & SHARING', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            SwitchListTile(
              title: const Text('Public Passport Sharing', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
              subtitle: const Text('Allows sharing a secure read-only passport link.', style: TextStyle(fontSize: 11)),
              value: _passport.isPublic,
              activeThumbColor: AppColors.primaryBlue,
              onChanged: (val) {
                setState(() {
                  _passport = _passport.copyWith(
                    isPublic: val,
                    publicToken: val ? CareerPassportService.generatePublicToken(_passport.userId) : '',
                  );
                });
                Navigator.pop(ctx);
              },
            ),
            if (_passport.isPublic) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: Colors.grey.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(4)),
                child: Text('Public Token: ${_passport.publicToken}', style: const TextStyle(fontSize: 10, fontFamily: 'monospace')),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
