import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/app_theme.dart';
import '../../models/career_action_model.dart';
import '../../services/career_execution_board_service.dart';
import '../../providers/user_provider.dart';
import '../../providers/career_os_provider.dart';
import '../../providers/project_provider.dart';
import 'action_execution_detail_screen.dart';

class CareerExecutionBoardScreen extends StatefulWidget {
  const CareerExecutionBoardScreen({super.key});

  @override
  State<CareerExecutionBoardScreen> createState() => _CareerExecutionBoardScreenState();
}

class _CareerExecutionBoardScreenState extends State<CareerExecutionBoardScreen> {
  String _activeTab = 'NOW';

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final user = context.watch<UserProvider>().userProfile;
    final careerOsProvider = context.watch<CareerOSProvider>();
    final projectProvider = context.watch<ProjectProvider>();

    final primaryCareer = careerOsProvider.primaryCareer;
    final completedSkills = careerOsProvider.completedSkills.toSet();

    final stack = CareerExecutionBoardService.buildExecutionBoard(
      userId: user.uid,
      targetCareerId: primaryCareer?.id ?? 'data_scientist',
      completedSkillIds: completedSkills,
      portfolio: projectProvider.portfolio,
    );

    final dailySummary = CareerExecutionBoardService.getDailySummary(stack);

    List<CareerActionModel> currentStackActions;
    switch (_activeTab) {
      case 'NOW':
        currentStackActions = stack.nowStack;
        break;
      case 'NEXT':
        currentStackActions = stack.nextStack;
        break;
      case 'LATER':
        currentStackActions = stack.laterStack;
        break;
      case 'BLOCKED':
        currentStackActions = stack.blockedStack;
        break;
      case 'COMPLETED':
        currentStackActions = stack.completedStack;
        break;
      default:
        currentStackActions = stack.nowStack;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Career Execution Board'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. HERO SPOTLIGHT CARD - TODAY'S PRIORITY
              if (stack.todayPriority != null)
                _buildPrioritySpotlightCard(stack.todayPriority!, isDark)
              else
                _buildEmptyPrioritySpotlightCard(isDark),

              const SizedBox(height: AppSpacing.lg),

              // 2. DAILY EXECUTION METRICS
              _buildDailyMetricsRow(dailySummary, isDark),
              const SizedBox(height: AppSpacing.lg),

              // 3. STACK TAB BAR
              const Text('YOUR ACTION STACK', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 0.5)),
              const SizedBox(height: 8),
              _buildStackTabs(),
              const SizedBox(height: AppSpacing.md),

              // 4. ACTION STACK LIST
              if (currentStackActions.isEmpty)
                _buildEmptyStackMessage(_activeTab)
              else
                ...currentStackActions.map((a) => _buildExecutionActionTile(a, isDark)),

              const SizedBox(height: AppSpacing.lg),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPrioritySpotlightCard(CareerActionModel action, bool isDark) {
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
                child: const Text("TODAY'S PRIORITY", style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.white)),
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
            label: const Text('EXECUTE NOW', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => ActionExecutionDetailScreen(action: action)),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyPrioritySpotlightCard(bool isDark) {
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
          Text('All Today Actions Completed!', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          SizedBox(height: 4),
          Text('No active priority actions remaining for your current target career.', style: TextStyle(fontSize: 11, color: Colors.grey), textAlign: TextAlign.center),
        ],
      ),
    );
  }

  Widget _buildDailyMetricsRow(Map<String, int> summary, bool isDark) {
    return Row(
      children: [
        Expanded(
          child: _buildMetricTile('Completed', '${summary["Completed"] ?? 0}', Colors.green, isDark),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildMetricTile('Active', '${summary["Active"] ?? 0}', AppColors.primaryBlue, isDark),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildMetricTile('Blocked', '${summary["Blocked"] ?? 0}', Colors.orange, isDark),
        ),
      ],
    );
  }

  Widget _buildMetricTile(String label, String value, Color color, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Text(label, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey)),
          const SizedBox(height: 2),
          Text(value, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: color)),
        ],
      ),
    );
  }

  Widget _buildStackTabs() {
    final tabs = ['NOW', 'NEXT', 'LATER', 'BLOCKED', 'COMPLETED'];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: tabs.map((t) {
          final isSelected = _activeTab == t;
          return Padding(
            padding: const EdgeInsets.only(right: 6),
            child: FilterChip(
              selected: isSelected,
              label: Text(t, style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: isSelected ? Colors.white : AppColors.primaryBlue)),
              selectedColor: AppColors.primaryBlue,
              onSelected: (val) {
                setState(() {
                  _activeTab = t;
                });
              },
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildExecutionActionTile(CareerActionModel action, bool isDark) {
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
          decoration: BoxDecoration(color: _getStatusColor(action.status).withValues(alpha: 0.12), borderRadius: BorderRadius.circular(4)),
          child: Text(action.status, style: TextStyle(fontSize: 8, fontWeight: FontWeight.bold, color: _getStatusColor(action.status))),
        ),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => ActionExecutionDetailScreen(action: action)),
          );
        },
      ),
    );
  }

  Widget _buildEmptyStackMessage(String tab) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Center(
        child: Text('No actions currently in $tab stack.', style: const TextStyle(fontSize: 11, color: Colors.grey)),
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

  Color _getStatusColor(String status) {
    switch (status) {
      case 'COMPLETED':
        return Colors.green;
      case 'IN_PROGRESS':
        return AppColors.primaryBlue;
      case 'BLOCKED':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }
}
