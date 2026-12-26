import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/resume_provider.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/custom_card.dart';
import 'resume_studio_screen.dart';

class ResumeBuilderScreen extends StatefulWidget {
  const ResumeBuilderScreen({super.key});

  @override
  State<ResumeBuilderScreen> createState() => _ResumeBuilderScreenState();
}

class _ResumeBuilderScreenState extends State<ResumeBuilderScreen> {
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;
  late TextEditingController _summaryController;
  late TextEditingController _collegeController;
  late TextEditingController _cgpaController;

  @override
  void initState() {
    super.initState();
    final r = context.read<ResumeProvider>().resume;
    _nameController = TextEditingController(text: r.fullName);
    _emailController = TextEditingController(text: r.email);
    _phoneController = TextEditingController(text: r.phone);
    _summaryController = TextEditingController(text: r.summary);
    _collegeController = TextEditingController(text: r.collegeName);
    _cgpaController = TextEditingController(text: r.cgpa);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _summaryController.dispose();
    _collegeController.dispose();
    _cgpaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final resumeProvider = context.watch<ResumeProvider>();
    final r = resumeProvider.resume;

    return Scaffold(
      appBar: AppBar(
        title: const Text('ATS Resume Builder'),
        actions: [
          IconButton(
            icon: const Icon(Icons.picture_as_pdf, color: Colors.red),
            onPressed: () {
              resumeProvider.exportPdf();
            },
            tooltip: 'Export PDF',
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Switch to Professional Resume Studio Banner
              OutlinedButton.icon(
                onPressed: () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const ResumeStudioScreen()));
                },
                icon: const Icon(Icons.auto_awesome, color: Colors.amber),
                label: const Text('Open Professional Resume Studio (6 Templates & Drafts)'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 44),
                ),
              ),
              const SizedBox(height: 10),

              // Export Banner Button
              ElevatedButton.icon(
                onPressed: () {
                  resumeProvider.exportPdf();
                },
                icon: const Icon(Icons.download),
                label: const Text('Download / Export ATS PDF Resume'),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 48),
                ),
              ),
              const SizedBox(height: 20),

              // Personal Information Section
              const Text('Personal Information', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              CustomCard(
                child: Column(
                  children: [
                    TextFormField(
                      controller: _nameController,
                      decoration: const InputDecoration(labelText: 'Full Name'),
                      onChanged: (v) => _saveData(resumeProvider, auth.user?.uid),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _emailController,
                      decoration: const InputDecoration(labelText: 'Email Address'),
                      onChanged: (v) => _saveData(resumeProvider, auth.user?.uid),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _phoneController,
                      decoration: const InputDecoration(labelText: 'Phone Number'),
                      onChanged: (v) => _saveData(resumeProvider, auth.user?.uid),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _summaryController,
                      maxLines: 3,
                      decoration: const InputDecoration(labelText: 'Professional Summary'),
                      onChanged: (v) => _saveData(resumeProvider, auth.user?.uid),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Education Section
              const Text('Education', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              CustomCard(
                child: Column(
                  children: [
                    TextFormField(
                      controller: _collegeController,
                      decoration: const InputDecoration(labelText: 'College Name'),
                      onChanged: (v) => _saveData(resumeProvider, auth.user?.uid),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _cgpaController,
                      decoration: const InputDecoration(labelText: 'CGPA / Percentage'),
                      onChanged: (v) => _saveData(resumeProvider, auth.user?.uid),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Live Preview Box
              const Text('Live Resume Preview', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(r.fullName, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.blue)),
                    Text('${r.email} • ${r.phone}', style: const TextStyle(fontSize: 11, color: Colors.black87)),
                    const Divider(),
                    const Text('SUMMARY', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.blue)),
                    Text(r.summary, style: const TextStyle(fontSize: 11, color: Colors.black87)),
                    const SizedBox(height: 8),
                    const Text('EDUCATION', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.blue)),
                    Text('${r.collegeName} (${r.startYear}-${r.endYear}) - CGPA: ${r.cgpa}', style: const TextStyle(fontSize: 11, color: Colors.black87)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _saveData(ResumeProvider provider, [String? uid]) {
    provider.updatePersonalInfo(
      fullName: _nameController.text,
      email: _emailController.text,
      phone: _phoneController.text,
      location: provider.resume.location,
      linkedin: provider.resume.linkedin,
      github: provider.resume.github,
      summary: _summaryController.text,
      uid: uid,
    );
    provider.updateEducation(
      collegeName: _collegeController.text,
      degree: provider.resume.degree,
      branch: provider.resume.branch,
      startYear: provider.resume.startYear,
      endYear: provider.resume.endYear,
      cgpa: _cgpaController.text,
      uid: uid,
    );
  }
}
