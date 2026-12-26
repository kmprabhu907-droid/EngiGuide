import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/user_provider.dart';
import '../../widgets/custom_card.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>().userProfile;

    // Security Gate Check: Never allow normal users to access Admin functionality
    if (!user.isAdmin) {
      return Scaffold(
        appBar: AppBar(title: const Text('Access Denied')),
        body: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.lock, size: 64, color: Colors.red),
              SizedBox(height: 16),
              Text('Admin Privileges Required', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              SizedBox(height: 8),
              Text('You do not have administrative authorization to access this panel.', style: TextStyle(color: Colors.grey)),
            ],
          ),
        ),
      );
    }

    final adminModules = [
      {'title': 'Manage Subjects & Topics', 'icon': Icons.menu_book, 'desc': 'Create, edit or update syllabus content'},
      {'title': 'Manage Quizzes & Questions', 'icon': Icons.quiz, 'desc': 'Add MCQ practice questions & categories'},
      {'title': 'Manage Projects & Roadmaps', 'icon': Icons.folder_special, 'desc': 'Publish new student project guidelines'},
      {'title': 'Announcements & Push System', 'icon': Icons.campaign, 'desc': 'Broadcast exam updates to students'},
      {'title': 'User Management & Metrics', 'icon': Icons.people, 'desc': 'Monitor student engagement & active profiles'},
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Platform Admin Control Center'),
      ),
      body: SafeArea(
        child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: adminModules.length,
          itemBuilder: (context, index) {
            final mod = adminModules[index];
            return Padding(
              padding: const EdgeInsets.only(bottom: 12.0),
              child: CustomCard(
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Admin Action: ${mod['title']} opened.')),
                  );
                },
                child: Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: Colors.purple.shade100,
                      child: Icon(mod['icon'] as IconData, color: Colors.purple.shade800),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(mod['title'] as String, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                          const SizedBox(height: 2),
                          Text(mod['desc'] as String, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right, color: Colors.grey),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
