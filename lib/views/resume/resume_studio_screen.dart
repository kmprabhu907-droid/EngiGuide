import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/app_theme.dart';
import '../../models/resume_model.dart';
import '../../services/resume_truth_service.dart';
import '../../services/pdf_export_service.dart';
import '../../providers/user_provider.dart';
import '../../providers/career_os_provider.dart';
import '../../providers/project_provider.dart';
import '../../providers/resume_provider.dart';
import 'resume_preview_screen.dart';

class ResumeStudioScreen extends StatefulWidget {
  const ResumeStudioScreen({super.key});

  @override
  State<ResumeStudioScreen> createState() => _ResumeStudioScreenState();
}

class _ResumeStudioScreenState extends State<ResumeStudioScreen> {
  bool _initialized = false;

  final List<Map<String, String>> _templates = const [
    {'id': 'modern', 'name': 'Modern', 'desc': 'Two-column sidebar layout'},
    {'id': 'classic', 'name': 'Classic', 'desc': 'Traditional academic layout'},
    {'id': 'minimal', 'name': 'Minimal', 'desc': 'Clean whitespace typography'},
    {'id': 'technical', 'name': 'Technical', 'desc': 'Skills & repository first'},
    {'id': 'student', 'name': 'Student', 'desc': 'Coursework & achievements first'},
    {'id': 'ats_friendly', 'name': 'ATS Format', 'desc': 'Linear scanner-optimized'},
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final user = context.read<UserProvider>().userProfile;
      final resumeProvider = context.read<ResumeProvider>();
      resumeProvider.initDraftsIfNeeded(user);
      _initialized = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final user = context.watch<UserProvider>().userProfile;
    final careerOsProvider = context.watch<CareerOSProvider>();
    final projectProvider = context.watch<ProjectProvider>();
    final resumeProvider = context.watch<ResumeProvider>();

    final resume = resumeProvider.resume;
    final drafts = resumeProvider.getDrafts(user);
    final primaryCareer = careerOsProvider.primaryCareer;

    final claims = ResumeTruthService.analyzeResumeClaims(
      resume,
      completedSkillIds: careerOsProvider.completedSkills.toSet(),
      portfolio: projectProvider.portfolio,
    );

    final truthScore = ResumeTruthService.calculateTruthScore(claims);
    final atsResult = ResumeTruthService.calculateAtsMatch(resume, targetCareerId: resume.targetCareerId);

    final int truthPercentage = (truthScore * 100).round();
    final int atsPercentage = (atsResult.score * 100).round();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Resume Studio'),
        actions: [
          IconButton(
            icon: const Icon(Icons.auto_fix_high_rounded, color: AppColors.accentAmber),
            tooltip: 'Import from My Profile',
            onPressed: () {
              resumeProvider.importFromUserProfile(user);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Imported details, skills, and projects from your student profile!'),
                  backgroundColor: Colors.green,
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.visibility_rounded, color: AppColors.primaryBlue),
            tooltip: 'Preview Resume',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ResumePreviewScreen(resume: resume, claims: claims),
                ),
              );
            },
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
              // 1. DRAFT SWITCHER BAR
              _buildDraftsBar(drafts, resumeProvider, user, isDark),
              const SizedBox(height: AppSpacing.md),

              // 2. TEMPLATE SELECTOR STRIP
              _buildTemplateSelector(resumeProvider, isDark),
              const SizedBox(height: AppSpacing.md),

              // 3. HERO TRUTH & ATS METRICS CARD
              _buildTruthScoreCard(primaryCareer?.name ?? 'Software Engineer', truthPercentage, atsPercentage, isDark),
              const SizedBox(height: AppSpacing.lg),

              // 4. STEP-BY-STEP RESUME SECTIONS
              _buildSectionHeader('1. PERSONAL INFORMATION & LINKS', Icons.person_rounded),
              _buildPersonalInfoTile(resume, resumeProvider, user, isDark),
              const SizedBox(height: AppSpacing.md),

              _buildSectionHeader('2. PROFESSIONAL SUMMARY & GOAL', Icons.description_rounded),
              _buildSummaryTile(resume, resumeProvider, isDark),
              const SizedBox(height: AppSpacing.md),

              _buildSectionHeader('3. EDUCATION (REPEATABLE)', Icons.school_rounded, onAdd: () => _showAddEducationDialog(context, resumeProvider)),
              _buildEducationList(resume, resumeProvider, isDark),
              const SizedBox(height: AppSpacing.md),

              _buildSectionHeader('4. TECHNICAL SKILLS & DOMAINS', Icons.terminal_rounded),
              _buildSkillsSection(resume, resumeProvider, isDark),
              const SizedBox(height: AppSpacing.md),

              _buildSectionHeader('5. PROJECTS (REPEATABLE)', Icons.code_rounded, onAdd: () => _showAddProjectDialog(context, resumeProvider)),
              _buildProjectsList(resume, resumeProvider, isDark),
              const SizedBox(height: AppSpacing.md),

              _buildSectionHeader('6. EXPERIENCE & INTERNSHIPS', Icons.work_rounded, onAdd: () => _showAddExperienceDialog(context, resumeProvider)),
              _buildExperienceList(resume, resumeProvider, isDark),
              const SizedBox(height: AppSpacing.md),

              _buildSectionHeader('7. CERTIFICATIONS & ACHIEVEMENTS', Icons.verified_rounded, onAdd: () => _showAddCertificationDialog(context, resumeProvider)),
              _buildCertificationsList(resume, resumeProvider, isDark),
              const SizedBox(height: AppSpacing.xl),

              // 5. ACTION BUTTONS (PREVIEW & EXPORT)
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
                      icon: const Icon(Icons.visibility_rounded),
                      label: const Text('LIVE PREVIEW'),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ResumePreviewScreen(resume: resume, claims: claims),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryBlue,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      icon: const Icon(Icons.picture_as_pdf_rounded),
                      label: const Text('EXPORT PDF'),
                      onPressed: () async {
                        final exportService = PdfExportService();
                        await exportService.printOrSavePdf(resume, templateId: resumeProvider.selectedTemplate);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  // DRAFTS BAR
  Widget _buildDraftsBar(List<ResumeDraft> drafts, ResumeProvider provider, dynamic user, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: isDark ? Colors.grey.shade800 : Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('ACTIVE RESUME DRAFT', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.grey)),
              TextButton.icon(
                style: TextButton.styleFrom(visualDensity: VisualDensity.compact),
                icon: const Icon(Icons.add, size: 16),
                label: const Text('New Draft', style: TextStyle(fontSize: 11)),
                onPressed: () => _showCreateDraftDialog(context, provider, user),
              ),
            ],
          ),
          Wrap(
            spacing: 8,
            children: drafts.map((d) {
              final isSelected = d.id == provider.activeDraftId;
              return ChoiceChip(
                label: Text(d.name, style: TextStyle(fontSize: 12, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
                selected: isSelected,
                selectedColor: AppColors.primaryBlue.withValues(alpha: 0.15),
                onSelected: (selected) {
                  if (selected) {
                    provider.selectDraft(d.id, user);
                  }
                },
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  // TEMPLATE SELECTOR
  Widget _buildTemplateSelector(ResumeProvider provider, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('CHOOSE TEMPLATE', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.grey)),
        const SizedBox(height: 6),
        SizedBox(
          height: 40,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _templates.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final t = _templates[index];
              final isSelected = t['id'] == provider.selectedTemplate;
              return FilterChip(
                label: Text(t['name']!, style: TextStyle(fontSize: 11, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
                selected: isSelected,
                selectedColor: AppColors.primaryBlue.withValues(alpha: 0.2),
                onSelected: (val) {
                  provider.setTemplate(t['id']!);
                },
              );
            },
          ),
        ),
      ],
    );
  }

  // TRUTH SCORE CARD
  Widget _buildTruthScoreCard(String careerName, int truthScore, int atsScore, bool isDark) {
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
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          Column(
            children: [
              const Text('EVIDENCE TRUTH SCORE', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey)),
              const SizedBox(height: 4),
              Text('$truthScore%', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.green)),
              const Text('Verified Claims', style: TextStyle(fontSize: 9, color: Colors.grey)),
            ],
          ),
          Container(width: 1, height: 40, color: Colors.grey.withValues(alpha: 0.3)),
          Column(
            children: [
              const Text('ATS FORMAT COMPLIANCE', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey)),
              const SizedBox(height: 4),
              Text('$atsScore%', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.primaryBlue)),
              Text('Target: $careerName', style: const TextStyle(fontSize: 9, color: Colors.grey)),
            ],
          ),
        ],
      ),
    );
  }

  // SECTION HEADER
  Widget _buildSectionHeader(String title, IconData icon, {VoidCallback? onAdd}) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppColors.primaryBlue),
        const SizedBox(width: 6),
        Text(title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
        const Spacer(),
        if (onAdd != null)
          IconButton(
            icon: const Icon(Icons.add_circle_outline_rounded, size: 20, color: AppColors.primaryBlue),
            tooltip: 'Add Entry',
            onPressed: onAdd,
          ),
      ],
    );
  }

  // 1. PERSONAL INFO
  Widget _buildPersonalInfoTile(ResumeModel resume, ResumeProvider provider, dynamic user, bool isDark) {
    return Card(
      child: ListTile(
        title: Text(resume.fullName.isNotEmpty ? resume.fullName : user.name, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(
          '${resume.email.isNotEmpty ? resume.email : user.email} • ${resume.phone.isNotEmpty ? resume.phone : "No phone"}\n${resume.location.isNotEmpty ? resume.location : "Location not set"}',
          style: const TextStyle(fontSize: 11),
        ),
        trailing: IconButton(
          icon: const Icon(Icons.edit_outlined, size: 18),
          onPressed: () => _showEditPersonalInfoDialog(context, resume, provider),
        ),
      ),
    );
  }

  // 2. SUMMARY
  Widget _buildSummaryTile(ResumeModel resume, ResumeProvider provider, bool isDark) {
    return Card(
      child: ListTile(
        title: Text(
          resume.summary.isNotEmpty ? resume.summary : 'No summary provided yet.',
          style: const TextStyle(fontSize: 12, height: 1.3),
        ),
        trailing: IconButton(
          icon: const Icon(Icons.edit_outlined, size: 18),
          onPressed: () => _showEditSummaryDialog(context, resume, provider),
        ),
      ),
    );
  }

  // 3. EDUCATION LIST
  Widget _buildEducationList(ResumeModel resume, ResumeProvider provider, bool isDark) {
    if (resume.educations.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(8.0),
        child: Text('No education entries added. Tap + above to add your college.', style: TextStyle(fontSize: 12, color: Colors.grey)),
      );
    }
    return Column(
      children: resume.educations.asMap().entries.map((entry) {
        final idx = entry.key;
        final edu = entry.value;
        return Card(
          margin: const EdgeInsets.only(bottom: 6),
          child: ListTile(
            title: Text(edu.institution, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
            subtitle: Text('${edu.degree} in ${edu.branch} (${edu.startYear} - ${edu.endYear})\nCGPA: ${edu.cgpaOrPercentage}', style: const TextStyle(fontSize: 11)),
            trailing: IconButton(
              icon: const Icon(Icons.delete_outline, size: 18, color: Colors.red),
              onPressed: () => provider.removeEducation(idx),
            ),
          ),
        );
      }).toList(),
    );
  }

  // 4. SKILLS SECTION
  Widget _buildSkillsSection(ResumeModel resume, ResumeProvider provider, bool isDark) {
    final skills = resume.technicalSkills;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: skills.map((s) {
                return Chip(
                  label: Text(s, style: const TextStyle(fontSize: 10)),
                  backgroundColor: AppColors.primaryBlue.withValues(alpha: 0.08),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  // 5. PROJECTS LIST
  Widget _buildProjectsList(ResumeModel resume, ResumeProvider provider, bool isDark) {
    if (resume.resumeProjects.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(8.0),
        child: Text('No projects added. Tap + above to add a project.', style: TextStyle(fontSize: 12, color: Colors.grey)),
      );
    }
    return Column(
      children: resume.resumeProjects.asMap().entries.map((entry) {
        final idx = entry.key;
        final p = entry.value;
        return Card(
          margin: const EdgeInsets.only(bottom: 6),
          child: ListTile(
            title: Text(p.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
            subtitle: Text('Stack: ${p.technologies}\n${p.description}', style: const TextStyle(fontSize: 11)),
            trailing: IconButton(
              icon: const Icon(Icons.delete_outline, size: 18, color: Colors.red),
              onPressed: () => provider.removeProject(idx),
            ),
          ),
        );
      }).toList(),
    );
  }

  // 6. EXPERIENCE LIST
  Widget _buildExperienceList(ResumeModel resume, ResumeProvider provider, bool isDark) {
    if (resume.experiences.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(8.0),
        child: Text('No experience entries added. Tap + above to add internships or jobs.', style: TextStyle(fontSize: 12, color: Colors.grey)),
      );
    }
    return Column(
      children: resume.experiences.asMap().entries.map((entry) {
        final idx = entry.key;
        final exp = entry.value;
        return Card(
          margin: const EdgeInsets.only(bottom: 6),
          child: ListTile(
            title: Text('${exp.role} @ ${exp.company}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
            subtitle: Text('${exp.startDate} - ${exp.endDate}\n${exp.description}', style: const TextStyle(fontSize: 11)),
            trailing: IconButton(
              icon: const Icon(Icons.delete_outline, size: 18, color: Colors.red),
              onPressed: () => provider.removeExperience(idx),
            ),
          ),
        );
      }).toList(),
    );
  }

  // 7. CERTIFICATIONS LIST
  Widget _buildCertificationsList(ResumeModel resume, ResumeProvider provider, bool isDark) {
    if (resume.certificationsList.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(8.0),
        child: Text('No certifications added. Tap + above to add course certificates.', style: TextStyle(fontSize: 12, color: Colors.grey)),
      );
    }
    return Column(
      children: resume.certificationsList.asMap().entries.map((entry) {
        final idx = entry.key;
        final c = entry.value;
        return Card(
          margin: const EdgeInsets.only(bottom: 6),
          child: ListTile(
            title: Text(c.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
            subtitle: Text('${c.issuer} (${c.date})', style: const TextStyle(fontSize: 11)),
            trailing: IconButton(
              icon: const Icon(Icons.delete_outline, size: 18, color: Colors.red),
              onPressed: () => provider.removeCertification(idx),
            ),
          ),
        );
      }).toList(),
    );
  }

  // DIALOGS
  void _showCreateDraftDialog(BuildContext context, ResumeProvider provider, dynamic user) {
    final controller = TextEditingController(text: 'Full Stack Engineer Resume');
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('New Resume Draft'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(labelText: 'Draft Name'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              if (controller.text.trim().isNotEmpty) {
                provider.createNewDraft(controller.text.trim(), user: user);
                Navigator.pop(ctx);
              }
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }

  void _showEditPersonalInfoDialog(BuildContext context, ResumeModel resume, ResumeProvider provider) {
    final nameCtrl = TextEditingController(text: resume.fullName);
    final emailCtrl = TextEditingController(text: resume.email);
    final phoneCtrl = TextEditingController(text: resume.phone);
    final locCtrl = TextEditingController(text: resume.location);
    final linkedinCtrl = TextEditingController(text: resume.linkedin);
    final githubCtrl = TextEditingController(text: resume.github);
    final headCtrl = TextEditingController(text: resume.headline);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit Personal Info'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Full Name')),
              TextField(controller: headCtrl, decoration: const InputDecoration(labelText: 'Professional Headline')),
              TextField(controller: emailCtrl, decoration: const InputDecoration(labelText: 'Email')),
              TextField(controller: phoneCtrl, decoration: const InputDecoration(labelText: 'Phone')),
              TextField(controller: locCtrl, decoration: const InputDecoration(labelText: 'Location')),
              TextField(controller: linkedinCtrl, decoration: const InputDecoration(labelText: 'LinkedIn')),
              TextField(controller: githubCtrl, decoration: const InputDecoration(labelText: 'GitHub')),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              provider.updatePersonalInfo(
                fullName: nameCtrl.text,
                email: emailCtrl.text,
                phone: phoneCtrl.text,
                location: locCtrl.text,
                linkedin: linkedinCtrl.text,
                github: githubCtrl.text,
                summary: resume.summary,
                headline: headCtrl.text,
              );
              Navigator.pop(ctx);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showEditSummaryDialog(BuildContext context, ResumeModel resume, ResumeProvider provider) {
    final controller = TextEditingController(text: resume.summary);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit Professional Summary'),
        content: TextField(
          controller: controller,
          maxLines: 4,
          decoration: const InputDecoration(labelText: 'Career Summary'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              provider.updateResume(resume.copyWith(summary: controller.text));
              Navigator.pop(ctx);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showAddEducationDialog(BuildContext context, ResumeProvider provider) {
    final instCtrl = TextEditingController();
    final degCtrl = TextEditingController(text: 'Bachelor of Engineering (B.E.)');
    final branchCtrl = TextEditingController(text: 'Computer Science');
    final startCtrl = TextEditingController(text: '2022');
    final endCtrl = TextEditingController(text: '2026');
    final cgpaCtrl = TextEditingController(text: '8.5');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Education Entry'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: instCtrl, decoration: const InputDecoration(labelText: 'Institution / College')),
              TextField(controller: degCtrl, decoration: const InputDecoration(labelText: 'Degree')),
              TextField(controller: branchCtrl, decoration: const InputDecoration(labelText: 'Branch / Field')),
              TextField(controller: startCtrl, decoration: const InputDecoration(labelText: 'Start Year')),
              TextField(controller: endCtrl, decoration: const InputDecoration(labelText: 'End Year')),
              TextField(controller: cgpaCtrl, decoration: const InputDecoration(labelText: 'CGPA or %')),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              if (instCtrl.text.isNotEmpty) {
                provider.addEducation(ResumeEducation(
                  institution: instCtrl.text,
                  degree: degCtrl.text,
                  branch: branchCtrl.text,
                  startYear: startCtrl.text,
                  endYear: endCtrl.text,
                  cgpaOrPercentage: cgpaCtrl.text,
                ));
                Navigator.pop(ctx);
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _showAddProjectDialog(BuildContext context, ResumeProvider provider) {
    final titleCtrl = TextEditingController();
    final techCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final contribCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Project'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Project Title')),
              TextField(controller: techCtrl, decoration: const InputDecoration(labelText: 'Tech Stack (e.g. Flutter, Firebase)')),
              TextField(controller: descCtrl, maxLines: 2, decoration: const InputDecoration(labelText: 'Description')),
              TextField(controller: contribCtrl, decoration: const InputDecoration(labelText: 'Key Contribution')),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              if (titleCtrl.text.isNotEmpty) {
                provider.addProject(ResumeProject(
                  title: titleCtrl.text,
                  technologies: techCtrl.text,
                  description: descCtrl.text,
                  keyContributions: contribCtrl.text,
                ));
                Navigator.pop(ctx);
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _showAddExperienceDialog(BuildContext context, ResumeProvider provider) {
    final compCtrl = TextEditingController();
    final roleCtrl = TextEditingController();
    final startCtrl = TextEditingController();
    final endCtrl = TextEditingController(text: 'Present');
    final descCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Experience'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: compCtrl, decoration: const InputDecoration(labelText: 'Company / Organization')),
              TextField(controller: roleCtrl, decoration: const InputDecoration(labelText: 'Role')),
              TextField(controller: startCtrl, decoration: const InputDecoration(labelText: 'Start Date')),
              TextField(controller: endCtrl, decoration: const InputDecoration(labelText: 'End Date')),
              TextField(controller: descCtrl, maxLines: 2, decoration: const InputDecoration(labelText: 'Description')),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              if (compCtrl.text.isNotEmpty) {
                provider.addExperience(ResumeExperience(
                  company: compCtrl.text,
                  role: roleCtrl.text,
                  startDate: startCtrl.text,
                  endDate: endCtrl.text,
                  description: descCtrl.text,
                ));
                Navigator.pop(ctx);
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _showAddCertificationDialog(BuildContext context, ResumeProvider provider) {
    final nameCtrl = TextEditingController();
    final issuerCtrl = TextEditingController();
    final dateCtrl = TextEditingController(text: '2024');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Certification'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Certification Name')),
              TextField(controller: issuerCtrl, decoration: const InputDecoration(labelText: 'Issuer (e.g. AWS, Coursera)')),
              TextField(controller: dateCtrl, decoration: const InputDecoration(labelText: 'Year')),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              if (nameCtrl.text.isNotEmpty) {
                provider.addCertification(ResumeCertification(
                  name: nameCtrl.text,
                  issuer: issuerCtrl.text,
                  date: dateCtrl.text,
                ));
                Navigator.pop(ctx);
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }
}
