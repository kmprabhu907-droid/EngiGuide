import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/app_theme.dart';
import '../../providers/user_provider.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/animated_press_card.dart';
import '../../widgets/section_header.dart';
import '../../widgets/progress_ring.dart';
import 'settings_screen.dart';
import 'premium_upgrade_screen.dart';
import '../admin/admin_dashboard_screen.dart';
import '../resume/resume_builder_screen.dart';
import '../resume/resume_studio_screen.dart';
import '../passport/career_passport_screen.dart';
import '../career/portfolio_dashboard_screen.dart';
import '../college/college_directory_screen.dart';
import '../security/privacy_trust_center_screen.dart';
import '../observability/system_health_center_screen.dart';
import '../resilience/sync_center_screen.dart';
import '../recovery/intelligence_recovery_center_screen.dart';
import '../audit/intelligence_audit_center_screen.dart';
import '../../models/user_model.dart';
import '../../models/college_model.dart';
import '../../services/college_repository.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>().userProfile;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile & Achievements'),
        actions: [
          IconButton(
            tooltip: 'Settings',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen()));
            },
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // User Avatar & Name Card
              AnimatedPressCard(
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 34,
                      backgroundColor: AppColors.primaryBlue,
                      child: Text(
                        user.name.substring(0, 1).toUpperCase(),
                        style: const TextStyle(fontSize: 28, color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                user.name,
                                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, letterSpacing: -0.3),
                              ),
                              if (user.isPremium) ...[
                                const SizedBox(width: 6),
                                const Icon(Icons.verified, color: AppColors.accentAmber, size: 18),
                              ],
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(user.email, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                          const SizedBox(height: 6),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Flexible(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: AppColors.primaryBlue.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(AppRadius.sm),
                                  ),
                                  child: Text(
                                    '${user.branch} • Sem ${user.semester}',
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primaryBlue),
                                  ),
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.edit_outlined, size: 18, color: AppColors.primaryBlue),
                                tooltip: 'Edit Profile',
                                onPressed: () => _showEditProfileDialog(context, user),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // Profile 2.0 Completion Indicator (10 Verified Criteria)
              _buildProfileCompletionWidget(context, user, isDark),
              const SizedBox(height: AppSpacing.lg),

              // Premium Upgrade Banner
              if (!user.isPremium) ...[
                AnimatedPressCard(
                  backgroundColor: isDark ? const Color(0xFF1E293B) : const Color(0xFFFFFBEB),
                  border: Border.all(color: isDark ? const Color(0xFF334155) : const Color(0xFFFDE68A)),
                  onTap: () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const PremiumUpgradeScreen()));
                  },
                  child: Row(
                    children: [
                      const Icon(Icons.workspace_premium, color: AppColors.accentAmber, size: 32),
                      const SizedBox(width: AppSpacing.md),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Upgrade to EngiGuide Premium', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                            Text('Ad-free experience, advanced AI queries & PDF resume downloads', style: TextStyle(fontSize: 11, color: Colors.grey)),
                          ],
                        ),
                      ),
                      ElevatedButton(
                        onPressed: () {
                          Navigator.push(context, MaterialPageRoute(builder: (_) => const PremiumUpgradeScreen()));
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.accentAmber,
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        ),
                        child: const Text('Upgrade', style: TextStyle(fontSize: 12)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
              ],

              // My College & Campus Ecosystem Section
              _buildMyCollegeSection(context, user, isDark),
              const SizedBox(height: AppSpacing.lg),

              // Academic Stats Grid
              const SectionHeader(title: 'My Academic Stats'),
              Row(
                children: [
                  Expanded(
                    child: AnimatedPressCard(
                      child: Column(
                        children: [
                          ProgressRing(
                            progress: user.cgpa / 10.0,
                            size: 48,
                            strokeWidth: 5,
                            progressColor: AppColors.primaryBlue,
                            centerWidget: Text('${user.cgpa}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                          ),
                          const SizedBox(height: 6),
                          const Text('CGPA', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: AnimatedPressCard(
                      child: Column(
                        children: [
                          ProgressRing(
                            progress: (user.level / 10.0).clamp(0.0, 1.0),
                            size: 48,
                            strokeWidth: 5,
                            progressColor: AppColors.accentAmber,
                            centerWidget: Text('${user.level}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                          ),
                          const SizedBox(height: 6),
                          const Text('Level', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: AnimatedPressCard(
                      child: Column(
                        children: [
                          ProgressRing(
                            progress: (user.studyStreak / 30.0).clamp(0.0, 1.0),
                            size: 48,
                            strokeWidth: 5,
                            progressColor: Colors.orange,
                            centerWidget: Text('${user.studyStreak}d', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                          ),
                          const SizedBox(height: 6),
                          const Text('Streak', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),

              // Unlocked Achievements & Badges
              const SectionHeader(
                title: 'Achievements & Badges',
                subtitle: 'Earn badges as you complete topics & quizzes',
              ),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: user.badges.map((b) {
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      border: Border.all(color: AppColors.accentAmber.withValues(alpha: 0.4)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.military_tech, color: AppColors.accentAmber, size: 18),
                        const SizedBox(width: 6),
                        Text(b, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                      ],
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: AppSpacing.xl),

              // Career Identity & Verification Center (Phase 13)
              const SectionHeader(
                title: 'Career Identity & Trust Center',
                subtitle: 'Verified passport, resume truth studio & system diagnostics',
              ),
              AnimatedPressCard(
                onTap: () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const CareerPassportScreen()));
                },
                child: const Row(
                  children: [
                    Icon(Icons.verified_user_rounded, color: AppColors.accentViolet, size: 22),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Career Passport & Evidence Vault', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                          Text('Verifiable skill claims & proof of project completions', style: TextStyle(fontSize: 11, color: Colors.grey)),
                        ],
                      ),
                    ),
                    Icon(Icons.chevron_right, color: Colors.grey),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              AnimatedPressCard(
                onTap: () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const ResumeStudioScreen()));
                },
                child: const Row(
                  children: [
                    Icon(Icons.rule_rounded, color: Colors.deepOrange, size: 22),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Resume Studio & Truth Engine', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                          Text('ATS compliance verified against actual project evidence', style: TextStyle(fontSize: 11, color: Colors.grey)),
                        ],
                      ),
                    ),
                    Icon(Icons.chevron_right, color: Colors.grey),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              AnimatedPressCard(
                onTap: () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const PortfolioDashboardScreen()));
                },
                child: const Row(
                  children: [
                    Icon(Icons.folder_special_rounded, color: Colors.teal, size: 22),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Verified Portfolio Engine', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                          Text('Curated showcase of GitHub repos & live demo links', style: TextStyle(fontSize: 11, color: Colors.grey)),
                        ],
                      ),
                    ),
                    Icon(Icons.chevron_right, color: Colors.grey),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              AnimatedPressCard(
                onTap: () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const PrivacyTrustCenterScreen()));
                },
                child: const Row(
                  children: [
                    Icon(Icons.security_rounded, color: AppColors.primaryBlue, size: 22),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Privacy, Security & Trust Center', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                          Text('10-point audit, tenant isolation & zero-secret guarantee', style: TextStyle(fontSize: 11, color: Colors.grey)),
                        ],
                      ),
                    ),
                    Icon(Icons.chevron_right, color: Colors.grey),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              AnimatedPressCard(
                onTap: () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const SystemHealthCenterScreen()));
                },
                child: const Row(
                  children: [
                    Icon(Icons.monitor_heart_rounded, color: Colors.purple, size: 22),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('System Health & Observability', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                          Text('Telemetry logs, latency tracking & module health status', style: TextStyle(fontSize: 11, color: Colors.grey)),
                        ],
                      ),
                    ),
                    Icon(Icons.chevron_right, color: Colors.grey),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              AnimatedPressCard(
                onTap: () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const SyncCenterScreen()));
                },
                child: const Row(
                  children: [
                    Icon(Icons.sync_rounded, color: Colors.teal, size: 22),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Offline Resilience & Sync Center', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                          Text('Pending offline queue & automatic conflict resolution', style: TextStyle(fontSize: 11, color: Colors.grey)),
                        ],
                      ),
                    ),
                    Icon(Icons.chevron_right, color: Colors.grey),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              AnimatedPressCard(
                onTap: () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const IntelligenceRecoveryCenterScreen()));
                },
                child: const Row(
                  children: [
                    Icon(Icons.build_circle_rounded, color: Colors.indigo, size: 22),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Self-Healing Recovery Center', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                          Text('Controlled repair for eligible derived career intelligence', style: TextStyle(fontSize: 11, color: Colors.grey)),
                        ],
                      ),
                    ),
                    Icon(Icons.chevron_right, color: Colors.grey),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              AnimatedPressCard(
                onTap: () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const IntelligenceAuditCenterScreen()));
                },
                child: const Row(
                  children: [
                    Icon(Icons.shield_outlined, color: Colors.blueGrey, size: 22),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Data Integrity Audit Center', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                          Text('Detect contradictions, orphans & broken references', style: TextStyle(fontSize: 11, color: Colors.grey)),
                        ],
                      ),
                    ),
                    Icon(Icons.chevron_right, color: Colors.grey),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),

              // Quick Options Section
              const SectionHeader(title: 'Saved Resources & Tools'),
              AnimatedPressCard(
                onTap: () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const ResumeBuilderScreen()));
                },
                child: const Row(
                  children: [
                    Icon(Icons.description_outlined, color: AppColors.primaryBlue, size: 22),
                    SizedBox(width: 12),
                    Expanded(child: Text('My ATS Resume', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14))),
                    Icon(Icons.chevron_right, color: Colors.grey),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              AnimatedPressCard(
                onTap: () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen()));
                },
                child: const Row(
                  children: [
                    Icon(Icons.settings_outlined, color: AppColors.primaryBlue, size: 22),
                    SizedBox(width: 12),
                    Expanded(child: Text('Settings & Preferences', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14))),
                    Icon(Icons.chevron_right, color: Colors.grey),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.sm),

              // Admin Panel Button (if admin)
              if (user.isAdmin) ...[
                AnimatedPressCard(
                  onTap: () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminDashboardScreen()));
                  },
                  child: const Row(
                    children: [
                      Icon(Icons.admin_panel_settings_outlined, color: Colors.purple, size: 22),
                      SizedBox(width: 12),
                      Expanded(child: Text('Admin Control Panel', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14))),
                      Icon(Icons.chevron_right, color: Colors.grey),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
              ],

              // Logout Button
              Semantics(
                button: true,
                label: 'Sign Out of Account',
                child: Material(
                  color: Theme.of(context).brightness == Brightness.dark
                      ? AppColors.darkSurface
                      : AppColors.lightSurface,
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                    onTap: () async {
                      await context.read<AuthProvider>().signOut();
                      if (!context.mounted) return;
                      Navigator.of(context).popUntil((route) => route.isFirst);
                    },
                    child: Container(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                        border: Border.all(
                          color: AppColors.dangerRed.withValues(alpha: 0.35),
                        ),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.logout_rounded, color: AppColors.dangerRed, size: 22),
                          SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Sign Out of Account',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                                color: AppColors.dangerRed,
                              ),
                            ),
                          ),
                          Icon(Icons.chevron_right_rounded, color: AppColors.dangerRed),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),

              // DEVELOPER CREDIT (Bottom-Left)
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Designed by K.M. Prabhu',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.3,
                    color: Theme.of(context).colorScheme.onSurfaceVariant.withValues(alpha: 0.7),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileCompletionWidget(BuildContext context, UserModel user, bool isDark) {
    final completionPct = user.calculateCompletionPercentage();
    final missingFields = user.getMissingProfileFields();

    return AnimatedPressCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ProgressRing(
                progress: completionPct / 100.0,
                size: 52,
                strokeWidth: 6,
                progressColor: completionPct >= 80
                    ? Colors.green
                    : completionPct >= 50
                        ? AppColors.accentAmber
                        : AppColors.primaryBlue,
                centerWidget: Text(
                  '${completionPct.toInt()}%',
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Profile Strength & Completion',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      completionPct >= 100
                          ? 'All 10 verification criteria met'
                          : '${missingFields.length} essential fields pending completion',
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),
              ),
              ElevatedButton(
                onPressed: () => _showEditProfileDialog(context, user),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryBlue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                ),
                child: const Text('Complete'),
              ),
            ],
          ),
          if (missingFields.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            const Divider(height: 1),
            const SizedBox(height: AppSpacing.sm),
            const Text(
              'Missing Criteria for 100% Strength:',
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.grey),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: missingFields.map((field) {
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: Colors.amber.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                    border: Border.all(color: Colors.amber.withValues(alpha: 0.4)),
                  ),
                  child: Text(
                    field,
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: Colors.brown),
                  ),
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMyCollegeSection(BuildContext context, UserModel user, bool isDark) {
    final hasCollege = user.collegeName.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(
          title: 'My College & Campus Ecosystem',
          subtitle: 'Institutional affiliation & campus status',
        ),
        AnimatedPressCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.primaryBlue.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                    child: const Icon(Icons.school_rounded, color: AppColors.primaryBlue, size: 28),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          hasCollege ? user.collegeName : 'No College Linked',
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          hasCollege
                              ? (user.university.isNotEmpty ? user.university : 'Affiliated Campus')
                              : 'Connect your college to view verified departmental info',
                          style: const TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                  OutlinedButton(
                    onPressed: () => _showCollegeSearchPicker(context, user),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      textStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                    ),
                    child: Text(hasCollege ? 'Change' : 'Link College'),
                  ),
                ],
              ),
              if (hasCollege) ...[
                const SizedBox(height: AppSpacing.sm),
                const Divider(height: 1),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: 12,
                  runSpacing: 6,
                  children: [
                    Text('Branch: ${user.branch}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
                    Text('USN: ${user.usn.isNotEmpty ? user.usn : "Not set"}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
                    Text('Role: ${user.collegeRole}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.primaryBlue)),
                  ],
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.info_outline, size: 14, color: Colors.grey),
                      SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'Institutional synchronization is unavailable for this campus. College announcements & departmental feeds activate with verified partnership.',
                          style: TextStyle(fontSize: 11, color: Colors.grey),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const CollegeDirectoryScreen()),
                    );
                  },
                  icon: const Icon(Icons.account_balance_outlined, size: 18),
                  label: const Text('Explore College Directory'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _showCollegeSearchPicker(BuildContext context, UserModel user) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
      ),
      builder: (ctx) {
        String searchQuery = '';
        return StatefulBuilder(
          builder: (context, setStateModal) {
            final results = CollegeRepository().searchColleges(searchQuery);
            return DraggableScrollableSheet(
              initialChildSize: 0.85,
              minChildSize: 0.5,
              maxChildSize: 0.95,
              expand: false,
              builder: (context, scrollController) {
                return Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    children: [
                      Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.grey.withValues(alpha: 0.4),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Select Engineering College',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        autofocus: false,
                        decoration: InputDecoration(
                          hintText: 'Search college name, city or state...',
                          prefixIcon: const Icon(Icons.search),
                          filled: true,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(AppRadius.md),
                            borderSide: BorderSide.none,
                          ),
                        ),
                        onChanged: (val) {
                          setStateModal(() {
                            searchQuery = val;
                          });
                        },
                      ),
                      const SizedBox(height: 12),
                      Expanded(
                        child: results.isEmpty
                            ? Center(
                                child: Text(
                                  'No colleges found matching "$searchQuery"',
                                  style: const TextStyle(color: Colors.grey),
                                ),
                              )
                            : ListView.separated(
                                controller: scrollController,
                                itemCount: results.length > 50 ? 50 : results.length,
                                separatorBuilder: (_, __) => const Divider(height: 1),
                                itemBuilder: (context, idx) {
                                  final CollegeModel col = results[idx];
                                  final isSelected = col.id == user.collegeId;
                                  return ListTile(
                                    title: Text(
                                      col.name,
                                      style: TextStyle(
                                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                        color: isSelected ? AppColors.primaryBlue : null,
                                      ),
                                    ),
                                    subtitle: Text(
                                      '${col.state} • ${col.instituteType.toUpperCase()}',
                                      style: const TextStyle(fontSize: 11),
                                    ),
                                    trailing: isSelected
                                        ? const Icon(Icons.check_circle, color: AppColors.primaryBlue)
                                        : null,
                                    onTap: () {
                                      context.read<UserProvider>().updateCollegeInfo(
                                            collegeId: col.id,
                                            collegeName: col.name,
                                          );
                                      Navigator.pop(ctx);
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(content: Text('Selected ${col.name}')),
                                      );
                                    },
                                  );
                                },
                              ),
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

  void _showEditProfileDialog(BuildContext context, UserModel user) {
    final nameController = TextEditingController(text: user.name);
    final phoneController = TextEditingController(text: user.phone);
    final branchController = TextEditingController(text: user.branch);
    final semController = TextEditingController(text: user.semester.toString());
    final cgpaController = TextEditingController(text: user.cgpa.toString());
    final usnController = TextEditingController(text: user.usn);
    final universityController = TextEditingController(text: user.university);
    final targetCareerController = TextEditingController(text: user.targetCareer);
    final targetDomainController = TextEditingController(text: user.targetDomain);
    final linkedinController = TextEditingController(text: user.linkedinUrl);
    final githubController = TextEditingController(text: user.githubUrl);
    final portfolioController = TextEditingController(text: user.portfolioUrl);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit Student Profile 2.0'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Full Name *'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'Phone Number *'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: branchController,
                decoration: const InputDecoration(labelText: 'Branch (e.g. CSE, ECE, AI/ML) *'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: semController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Current Semester (1-8) *'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: cgpaController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(labelText: 'Current CGPA (0.0 - 10.0) *'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: usnController,
                decoration: const InputDecoration(labelText: 'University Seat Number (USN) *'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: universityController,
                decoration: const InputDecoration(labelText: 'University / Board'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: targetCareerController,
                decoration: const InputDecoration(labelText: 'Target Career (e.g. Software Engineer) *'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: targetDomainController,
                decoration: const InputDecoration(labelText: 'Specialization Domain'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: linkedinController,
                decoration: const InputDecoration(labelText: 'LinkedIn Profile URL *'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: githubController,
                decoration: const InputDecoration(labelText: 'GitHub Profile URL *'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: portfolioController,
                decoration: const InputDecoration(labelText: 'Portfolio Website URL'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              final newSem = int.tryParse(semController.text.trim()) ?? user.semester;
              final newCgpa = double.tryParse(cgpaController.text.trim()) ?? user.cgpa;

              final updated = user.copyWith(
                name: nameController.text.trim(),
                phone: phoneController.text.trim(),
                branch: branchController.text.trim(),
                semester: newSem,
                cgpa: newCgpa,
                usn: usnController.text.trim(),
                university: universityController.text.trim(),
                targetCareer: targetCareerController.text.trim(),
                targetDomain: targetDomainController.text.trim(),
                linkedinUrl: linkedinController.text.trim(),
                githubUrl: githubController.text.trim(),
                portfolioUrl: portfolioController.text.trim(),
              );

              context.read<UserProvider>().updateFullProfile(updated);
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Profile updated successfully!')),
              );
            },
            child: const Text('Save Changes'),
          ),
        ],
      ),
    );
  }
}
