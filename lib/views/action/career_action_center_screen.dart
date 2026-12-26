import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/app_theme.dart';
import '../../models/career_action_model.dart';
import '../../services/career_action_engine.dart';
import '../../providers/user_provider.dart';
import '../../providers/career_os_provider.dart';
import '../../providers/project_provider.dart';
import 'action_detail_screen.dart';

class CareerActionCenterScreen extends StatefulWidget {
  const CareerActionCenterScreen({super.key});

  @override
  State<CareerActionCenterScreen> createState() => _CareerActionCenterScreenState();
}

class _CareerActionCenterScreenState extends State<CareerActionCenterScreen> {
  String _selectedPriority = 'ALL';

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final user = context.watch<UserProvider>().userProfile;
    final careerOsProvider = context.watch<CareerOSProvider>();
    final projectProvider = context.watch<ProjectProvider>();

    final primaryCareer = careerOsProvider.primaryCareer;
    final completedSkills = careerOsProvider.completedSkills.toSet();

    final actions = CareerActionEngine.generateActions(
      userId: user.uid,
      targetCareerId: primaryCareer?.id ?? 'data_scientist',
      completedSkillIds: completedSkills,
      portfolio: projectProvider.portfolio,
    );

    final nextBestAction = CareerActionEngine.getNextBestAction(actions);

    final filteredActions = _selectedPriority == 'ALL'
        ? actions
        : actions.where((a) => a.priority == _selectedPriority).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Career Action Center'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. HERO SPOTLIGHT CARD - NEXT BEST ACTION
              if (nextBestAction != null)
                _buildSpotlightCard(nextBestAction, isDark)
              else
                _buildEmptySpotlightCard(isDark),

              const SizedBox(height: AppSpacing.lg),

              // 2. PRIORITY FILTER CHIPS
              const Text('ACTION QUEUE BY PRIORITY', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 0.5)),
              const SizedBox(height: 8),
              _buildFilterChips(),
              const SizedBox(height: AppSpacing.md),

              // 3. ACTIONS LIST
              ...filteredActions.map((a) => _buildActionTile(a, isDark)),

              const SizedBox(height: AppSpacing.lg),

              // 4. METRICS SUMMARY CARD
              _buildSummaryCard(actions.length, isDark),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSpotlightCard(CareerActionModel action, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? [const Color(0xFF0F172A), const Color(0xFF1E293B)]
              : [const Color(0xFFEFF6FF), const Color(0xFFDBEAFE)],
        ),
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: AppColors.primaryBlue.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(4)),
                child: const Text('NEXT BEST ACTION', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.white)),
              ),
              const Spacer(),
              Chip(
                visualDensity: VisualDensity.compact,
                backgroundColor: AppColors.primaryBlue.withValues(alpha: 0.15),
                label: Text(action.priority, style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: AppColors.primaryBlue)),
              ),
            ],
          ),
          const SizedBox(height: 12),

          Text(action.title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),

          Text(action.reason, style: TextStyle(fontSize: 11, color: isDark ? Colors.grey[300] : Colors.grey[700])),
          const SizedBox(height: 12),

          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryBlue,
              foregroundColor: Colors.white,
              minimumSize: const Size.fromHeight(42),
            ),
            icon: const Icon(Icons.play_arrow_rounded, size: 18),
            label: const Text('START ACTION NOW', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => ActionDetailScreen(action: action)),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildEmptySpotlightCard(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: Colors.grey.withValues(alpha: 0.2)),
      ),
      child: const Column(
        children: [
          Icon(Icons.check_circle_rounded, size: 36, color: Colors.green),
          SizedBox(height: 8),
          Text('All Actions Caught Up!', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          SizedBox(height: 4),
          Text('Your recorded evidence meets all active requirements for your selected career goal.', style: TextStyle(fontSize: 11, color: Colors.grey), textAlign: TextAlign.center),
        ],
      ),
    );
  }

  Widget _buildFilterChips() {
    final priorities = ['ALL', 'CRITICAL', 'HIGH', 'MEDIUM', 'LOW'];

    return Row(
      children: priorities.map((p) {
        final isSelected = _selectedPriority == p;
        return Padding(
          padding: const EdgeInsets.only(right: 6),
          child: FilterChip(
            selected: isSelected,
            label: Text(p, style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: isSelected ? Colors.white : AppColors.primaryBlue)),
            selectedColor: AppColors.primaryBlue,
            onSelected: (val) {
              setState(() {
                _selectedPriority = p;
              });
            },
          ),
        );
      }).toList(),
    );
  }

  Widget _buildActionTile(CareerActionModel action, bool isDark) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.card)),
      child: ListTile(
        dense: true,
        leading: Icon(_getActionIcon(action.actionType), color: AppColors.primaryBlue),
        title: Text(action.title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
        subtitle: Text('Source: ${action.sourceType} • ${action.reason}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10, color: Colors.grey)),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(color: _getPriorityColor(action.priority).withValues(alpha: 0.12), borderRadius: BorderRadius.circular(4)),
          child: Text(action.priority, style: TextStyle(fontSize: 8, fontWeight: FontWeight.bold, color: _getPriorityColor(action.priority))),
        ),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => ActionDetailScreen(action: action)),
          );
        },
      ),
    );
  }

  Widget _buildSummaryCard(int totalCount, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: Colors.grey.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          const Icon(Icons.analytics_rounded, size: 20, color: AppColors.primaryBlue),
          const SizedBox(width: 8),
          Text('Total Action Backlog: $totalCount Actions', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
          const Spacer(),
          const Text('100% Deterministic', style: TextStyle(fontSize: 10, color: Colors.grey)),
        ],
      ),
    );
  }

  IconData _getActionIcon(String type) {
    switch (type) {
      case 'LEARN_SKILL':
        return Icons.school_rounded;
      case 'BUILD_PROJECT':
        return Icons.construction_rounded;
      case 'VALIDATE_PROJECT':
        return Icons.verified_user_rounded;
      case 'UPDATE_RESUME':
        return Icons.description_rounded;
      default:
        return Icons.task_alt_rounded;
    }
  }

  Color _getPriorityColor(String priority) {
    switch (priority) {
      case 'CRITICAL':
        return Colors.red;
      case 'HIGH':
        return Colors.orange;
      case 'MEDIUM':
        return AppColors.primaryBlue;
      default:
        return Colors.grey;
    }
  }
}
