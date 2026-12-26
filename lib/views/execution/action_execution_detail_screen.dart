import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/app_theme.dart';
import '../../models/career_action_model.dart';
import '../../services/career_execution_board_service.dart';
import '../../providers/career_os_provider.dart';
import '../../providers/project_provider.dart';

class ActionExecutionDetailScreen extends StatefulWidget {
  final CareerActionModel action;

  const ActionExecutionDetailScreen({
    super.key,
    required this.action,
  });

  @override
  State<ActionExecutionDetailScreen> createState() => _ActionExecutionDetailScreenState();
}

class _ActionExecutionDetailScreenState extends State<ActionExecutionDetailScreen> {
  late CareerActionModel _currentAction;

  @override
  void initState() {
    super.initState();
    _currentAction = widget.action;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final careerOsProvider = context.watch<CareerOSProvider>();
    final projectProvider = context.watch<ProjectProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Execution Workspace'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. HERO ACTION BADGE CARD
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkSurface : Colors.white,
                  borderRadius: BorderRadius.circular(AppRadius.card),
                  border: Border.all(color: Colors.grey.withValues(alpha: 0.2)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(color: AppColors.primaryBlue, borderRadius: BorderRadius.circular(4)),
                          child: Text(_currentAction.actionType, style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.white)),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(color: _getStatusColor(_currentAction.status).withValues(alpha: 0.15), borderRadius: BorderRadius.circular(4)),
                          child: Text(_currentAction.status, style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: _getStatusColor(_currentAction.status))),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    Text(_currentAction.title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),

                    Text(_currentAction.description, style: const TextStyle(fontSize: 11, color: Colors.grey)),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // 2. WHY THIS ACTION EXISTS
              const Text('WHY THIS ACTION EXISTS', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 0.5)),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.primaryBlue.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(AppRadius.card),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline_rounded, size: 18, color: AppColors.primaryBlue),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(_currentAction.reason, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500, height: 1.4)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // 3. VERIFICATION CHECK CONTROL
              const Text('SOURCE MODULE VERIFICATION', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 0.5)),
              const SizedBox(height: 6),

              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryBlue,
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(44),
                ),
                icon: const Icon(Icons.sync_rounded, size: 16),
                label: const Text('VERIFY & COMPLETE VIA SOURCE MODULE', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
                onPressed: () {
                  final verified = CareerExecutionBoardService.verifyAndCompleteAction(
                    _currentAction,
                    completedSkillIds: careerOsProvider.completedSkills.toSet(),
                    portfolio: projectProvider.portfolio,
                  );

                  setState(() {
                    _currentAction = verified;
                  });

                  final msg = verified.status == 'COMPLETED'
                      ? 'Action verified & marked COMPLETED!'
                      : 'Source state incomplete. Work on topic or project first.';
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
                },
              ),

              const SizedBox(height: AppSpacing.lg),

              // 4. OPEN SOURCE BUTTON
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(44),
                ),
                icon: const Icon(Icons.open_in_new_rounded, size: 16),
                label: const Text('OPEN SOURCE MODULE', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Opening source module for ${_currentAction.title}')),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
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
