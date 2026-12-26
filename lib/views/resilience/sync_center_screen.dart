import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/app_theme.dart';
import '../../models/career_sync_model.dart';
import '../../services/career_intelligence_resilience_service.dart';
import '../../providers/user_provider.dart';
import '../../providers/career_os_provider.dart';
import '../../providers/project_provider.dart';
import 'sync_operation_detail_screen.dart';

class SyncCenterScreen extends StatefulWidget {
  const SyncCenterScreen({super.key});

  @override
  State<SyncCenterScreen> createState() => _SyncCenterScreenState();
}

class _SyncCenterScreenState extends State<SyncCenterScreen> {
  bool _isOnlineMode = true;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final user = context.watch<UserProvider>().userProfile;
    final careerOsProvider = context.watch<CareerOSProvider>();
    final projectProvider = context.watch<ProjectProvider>();

    final primaryCareer = careerOsProvider.primaryCareer;
    final userId = user.uid.isNotEmpty ? user.uid : 'u1';

    final report = CareerIntelligenceResilienceService.getQueueReport(
      userId: userId,
      isNetworkAvailable: _isOnlineMode,
    );

    Color connColor = _isOnlineMode ? Colors.green : Colors.orange;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Offline Resilience & Sync Center'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. HERO BANNER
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
                          child: const Text('OFFLINE-FIRST CONTINUITY', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.white)),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(color: connColor.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(4)),
                          child: Text(report.connectivityState, style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: connColor)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    const Text('EngiGuide Remains Useful Even Offline', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),

                    Text(
                      _isOnlineMode
                          ? 'Connected to server. Offline-first local data synchronized automatically with safe recalculations.'
                          : 'You\'re offline. ENGIGUIDE is using saved local data. Pending operations queued safely.',
                      style: const TextStyle(fontSize: 11, color: Colors.grey),
                    ),
                    const SizedBox(height: 12),

                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primaryBlue,
                              foregroundColor: Colors.white,
                              minimumSize: const Size.fromHeight(38),
                            ),
                            icon: const Icon(Icons.sync_rounded, size: 16),
                            label: const Text('SYNC QUEUE NOW', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 10)),
                            onPressed: () {
                              CareerIntelligenceResilienceService.processSyncQueue(
                                userId: userId,
                                primaryCareer: primaryCareer,
                                completedSkillIds: careerOsProvider.completedSkills.toSet(),
                                portfolio: projectProvider.portfolio,
                                isNetworkAvailable: _isOnlineMode,
                              );
                              setState(() {});
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Sync queue processed & derived intelligence recalculated.')),
                              );
                            },
                          ),
                        ),
                        const SizedBox(width: 8),
                        OutlinedButton(
                          style: OutlinedButton.styleFrom(minimumSize: const Size(80, 38)),
                          onPressed: () => setState(() => _isOnlineMode = !_isOnlineMode),
                          child: Text(_isOnlineMode ? 'GO OFFLINE' : 'GO ONLINE', style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // 2. QUEUE METRICS SNAPSHOT
              Row(
                children: [
                  _buildMetricCard('Pending', '${report.pendingCount}', Colors.orange),
                  const SizedBox(width: 6),
                  _buildMetricCard('Synced', '${report.syncedCount}', Colors.green),
                  const SizedBox(width: 6),
                  _buildMetricCard('Failed', '${report.failedCount}', Colors.red),
                  const SizedBox(width: 6),
                  _buildMetricCard('Conflicts', '${report.conflictCount}', Colors.purple),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),

              // 3. PENDING OPERATIONS LIST
              const Text('PENDING LOCAL SYNCHRONIZATION QUEUE', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 0.5)),
              const SizedBox(height: 8),

              if (report.items.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(AppSpacing.md),
                  child: Center(child: Text('No pending operations in local queue. All changes synchronized.', style: TextStyle(fontSize: 11, color: Colors.grey))),
                )
              else
                ...report.items.map((item) => _buildItemCard(context, item, isDark)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMetricCard(String label, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(AppRadius.card),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Column(
          children: [
            Text(label, style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: color)),
            const SizedBox(height: 2),
            Text(value, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Widget _buildItemCard(BuildContext context, SyncOperationItem item, bool isDark) {
    Color statusColor;
    switch (item.syncStatus) {
      case 'SYNCED':
        statusColor = Colors.green;
        break;
      case 'PENDING':
        statusColor = Colors.orange;
        break;
      case 'FAILED':
        statusColor = Colors.red;
        break;
      default:
        statusColor = Colors.purple;
        break;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.card)),
      child: ListTile(
        dense: true,
        leading: Icon(item.syncStatus == 'SYNCED' ? Icons.cloud_done_rounded : Icons.cloud_upload_rounded, color: statusColor, size: 18),
        title: Text('${item.operationType} ${item.entityType}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
        subtitle: Text('Entity ID: ${item.entityId} | User ID: ${item.userId}', style: const TextStyle(fontSize: 9, color: Colors.grey)),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(color: statusColor.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(4)),
          child: Text(item.syncStatus, style: TextStyle(fontSize: 8, fontWeight: FontWeight.bold, color: statusColor)),
        ),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => SyncOperationDetailScreen(item: item)),
          );
        },
      ),
    );
  }
}
