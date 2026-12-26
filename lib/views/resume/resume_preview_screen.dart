import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/app_theme.dart';
import '../../models/resume_model.dart';
import '../../models/resume_claim_model.dart';
import '../../services/pdf_export_service.dart';
import '../../providers/user_provider.dart';

class ResumePreviewScreen extends StatefulWidget {
  final ResumeModel resume;
  final List<ResumeClaimModel> claims;

  const ResumePreviewScreen({
    super.key,
    required this.resume,
    this.claims = const [],
  });

  @override
  State<ResumePreviewScreen> createState() => _ResumePreviewScreenState();
}

class _ResumePreviewScreenState extends State<ResumePreviewScreen> {
  late String _selectedTemplate;
  bool _isExporting = false;

  final List<Map<String, String>> _templates = const [
    {'id': 'modern', 'name': 'Modern', 'desc': 'Two-column sidebar layout'},
    {'id': 'classic', 'name': 'Classic', 'desc': 'Traditional academic layout'},
    {'id': 'minimal', 'name': 'Minimal', 'desc': 'Clean whitespace typography'},
    {'id': 'technical', 'name': 'Technical', 'desc': 'Skills & repository first'},
    {'id': 'student', 'name': 'Student', 'desc': 'Coursework & achievements first'},
    {'id': 'ats_friendly', 'name': 'ATS Format', 'desc': 'Linear scanner-optimized'},
  ];

  @override
  void initState() {
    super.initState();
    _selectedTemplate = widget.resume.templateId.isNotEmpty ? widget.resume.templateId : 'modern';
  }

  Future<void> _exportPdf() async {
    setState(() => _isExporting = true);
    try {
      final exportService = PdfExportService();
      await exportService.printOrSavePdf(widget.resume, templateId: _selectedTemplate);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Generated ${_getTemplateName()} PDF cleanly.'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Export failed: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isExporting = false);
      }
    }
  }

  String _getTemplateName() {
    final t = _templates.firstWhere((item) => item['id'] == _selectedTemplate, orElse: () => _templates.first);
    return t['name']!;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final user = context.watch<UserProvider>().userProfile;
    final r = widget.resume;

    return Scaffold(
      appBar: AppBar(
        title: Text('${_getTemplateName()} Preview'),
        actions: [
          _isExporting
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.0),
                    child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)),
                  ),
                )
              : IconButton(
                  icon: const Icon(Icons.picture_as_pdf_rounded, color: AppColors.primaryBlue),
                  tooltip: 'Export / Print PDF',
                  onPressed: _exportPdf,
                ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // 1. TEMPLATE PICKER STRIP
            Container(
              height: 52,
              padding: const EdgeInsets.symmetric(vertical: 8),
              color: isDark ? AppColors.darkSurface : Colors.grey.shade100,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: _templates.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final t = _templates[index];
                  final isSelected = t['id'] == _selectedTemplate;
                  return ChoiceChip(
                    label: Text(t['name']!, style: TextStyle(fontSize: 12, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
                    selected: isSelected,
                    selectedColor: AppColors.primaryBlue.withValues(alpha: 0.15),
                    onSelected: (selected) {
                      if (selected) {
                        setState(() => _selectedTemplate = t['id']!);
                      }
                    },
                  );
                },
              ),
            ),

            // 2. LIVE DOCUMENT PREVIEW CANVAS
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF1E293B) : Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.08),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: _buildTemplateContent(r, user, isDark),
                ),
              ),
            ),

            // 3. BOTTOM EXPORT BAR
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurface : Colors.white,
                border: Border(top: BorderSide(color: isDark ? Colors.grey.shade800 : Colors.grey.shade200)),
              ),
              child: ElevatedButton.icon(
                onPressed: _isExporting ? null : _exportPdf,
                icon: const Icon(Icons.download_rounded),
                label: Text('Download / Print ${_getTemplateName()} (PDF)'),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 46),
                  backgroundColor: AppColors.primaryBlue,
                  foregroundColor: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTemplateContent(ResumeModel r, dynamic user, bool isDark) {
    switch (_selectedTemplate) {
      case 'classic':
        return _buildClassicLayout(r, isDark);
      case 'minimal':
        return _buildMinimalLayout(r, isDark);
      case 'technical':
        return _buildTechnicalLayout(r, isDark);
      case 'student':
        return _buildStudentLayout(r, isDark);
      case 'ats_friendly':
        return _buildAtsLayout(r, isDark);
      case 'modern':
      default:
        return _buildModernLayout(r, isDark);
    }
  }

  // MODERN LAYOUT
  Widget _buildModernLayout(ResumeModel r, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Left Sidebar Preview
            Container(
              width: 110,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: isDark ? Colors.grey.shade800 : const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('CONTACT', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: AppColors.primaryBlue)),
                  const SizedBox(height: 4),
                  Text(r.email, style: const TextStyle(fontSize: 8)),
                  Text(r.phone, style: const TextStyle(fontSize: 8)),
                  Text(r.location, style: const TextStyle(fontSize: 8)),
                  const SizedBox(height: 10),
                  const Text('EDUCATION', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: AppColors.primaryBlue)),
                  const SizedBox(height: 4),
                  ...r.educations.map((e) => Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(e.institution, style: const TextStyle(fontSize: 8, fontWeight: FontWeight.bold)),
                            Text(e.degree, style: const TextStyle(fontSize: 7.5, color: Colors.grey)),
                            if (e.cgpaOrPercentage.isNotEmpty)
                              Text('CGPA: ${e.cgpaOrPercentage}', style: const TextStyle(fontSize: 7.5, fontWeight: FontWeight.bold, color: AppColors.primaryBlue)),
                          ],
                        ),
                      )),
                ],
              ),
            ),
            const SizedBox(width: 14),
            // Right Content Preview
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(r.fullName.toUpperCase(), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.primaryBlue)),
                  if (r.headline.isNotEmpty) Text(r.headline, style: const TextStyle(fontSize: 10, color: Colors.grey)),
                  const Divider(height: 14, thickness: 1.5),
                  if (r.summary.isNotEmpty) ...[
                    const Text('PROFESSIONAL SUMMARY', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 3),
                    Text(r.summary, style: const TextStyle(fontSize: 9, height: 1.3)),
                    const SizedBox(height: 10),
                  ],
                  if (r.resumeProjects.isNotEmpty) ...[
                    const Text('PROJECTS', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    ...r.resumeProjects.map((p) => Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(p.title, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                              if (p.technologies.isNotEmpty)
                                Text('Stack: ${p.technologies}', style: const TextStyle(fontSize: 8, color: AppColors.primaryBlue)),
                              Text(p.description, style: const TextStyle(fontSize: 8.5)),
                            ],
                          ),
                        )),
                  ],
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  // CLASSIC LAYOUT
  Widget _buildClassicLayout(ResumeModel r, bool isDark) {
    return Column(
      children: [
        Center(
          child: Column(
            children: [
              Text(r.fullName.toUpperCase(), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
              const SizedBox(height: 2),
              Text('${r.email} • ${r.phone} • ${r.location}', style: const TextStyle(fontSize: 9, color: Colors.grey)),
            ],
          ),
        ),
        const Divider(height: 16, thickness: 1),
        _sectionHeading('EDUCATION'),
        ...r.educations.map((e) => Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('${e.institution} — ${e.degree}', style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.bold)),
                  Text(e.cgpaOrPercentage.isNotEmpty ? 'CGPA: ${e.cgpaOrPercentage}' : '', style: const TextStyle(fontSize: 9)),
                ],
              ),
            )),
        const SizedBox(height: 8),
        _sectionHeading('TECHNICAL SKILLS'),
        Text(r.technicalSkills.join(' • '), style: const TextStyle(fontSize: 9)),
        const SizedBox(height: 8),
        _sectionHeading('PROJECTS'),
        ...r.resumeProjects.map((p) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(p.title, style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.bold)),
                  Text(p.description, style: const TextStyle(fontSize: 8.5)),
                ],
              ),
            )),
      ],
    );
  }

  // MINIMAL LAYOUT
  Widget _buildMinimalLayout(ResumeModel r, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(r.fullName, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        Text('${r.email}  •  ${r.phone}  •  ${r.location}', style: const TextStyle(fontSize: 9, color: Colors.grey)),
        const SizedBox(height: 12),
        if (r.summary.isNotEmpty) ...[
          Text(r.summary, style: const TextStyle(fontSize: 9, height: 1.3)),
          const SizedBox(height: 12),
        ],
        _minimalDivider('Education'),
        ...r.educations.map((e) => Text('${e.institution} — ${e.degree} (${e.cgpaOrPercentage})', style: const TextStyle(fontSize: 9))),
        const SizedBox(height: 10),
        _minimalDivider('Projects'),
        ...r.resumeProjects.map((p) => Text('• ${p.title}: ${p.description}', style: const TextStyle(fontSize: 8.5))),
      ],
    );
  }

  // TECHNICAL LAYOUT
  Widget _buildTechnicalLayout(ResumeModel r, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(r.fullName, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                Text(r.headline.isNotEmpty ? r.headline : 'Technical Engineer', style: const TextStyle(fontSize: 9, color: Colors.blue, fontWeight: FontWeight.bold)),
              ],
            ),
            Text('${r.email} | ${r.phone}', style: const TextStyle(fontSize: 8, color: Colors.grey)),
          ],
        ),
        const Divider(height: 12, color: Colors.blue),
        const Text('CORE COMPETENCIES', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.blue)),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.all(6),
          color: Colors.blue.withValues(alpha: 0.05),
          child: Text(r.technicalSkills.join(', '), style: const TextStyle(fontSize: 8.5)),
        ),
        const SizedBox(height: 8),
        const Text('SYSTEM PROJECTS', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.blue)),
        const SizedBox(height: 4),
        ...r.resumeProjects.map((p) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${p.title} (${p.technologies})', style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.bold)),
                  Text(p.description, style: const TextStyle(fontSize: 8.5)),
                ],
              ),
            )),
      ],
    );
  }

  // STUDENT LAYOUT
  Widget _buildStudentLayout(ResumeModel r, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          color: Colors.green.withValues(alpha: 0.08),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(r.fullName, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.green)),
              Text('${r.email} | ${r.location}', style: const TextStyle(fontSize: 8)),
            ],
          ),
        ),
        const SizedBox(height: 8),
        const Text('ACADEMIC RECORD', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.green)),
        ...r.educations.map((e) => Text('${e.institution} - ${e.degree} (CGPA: ${e.cgpaOrPercentage})', style: const TextStyle(fontSize: 9))),
        const SizedBox(height: 8),
        const Text('COURSEWORK & PROJECTS', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.green)),
        ...r.resumeProjects.map((p) => Text('• ${p.title} - ${p.description}', style: const TextStyle(fontSize: 8.5))),
      ],
    );
  }

  // ATS LAYOUT
  Widget _buildAtsLayout(ResumeModel r, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(r.fullName, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        Text('${r.email} | ${r.phone} | ${r.location}', style: const TextStyle(fontSize: 8.5)),
        const SizedBox(height: 8),
        _atsHeading('PROFESSIONAL SUMMARY'),
        Text(r.summary, style: const TextStyle(fontSize: 8.5)),
        const SizedBox(height: 8),
        _atsHeading('EDUCATION'),
        ...r.educations.map((e) => Text('${e.institution}, ${e.degree}, CGPA: ${e.cgpaOrPercentage}', style: const TextStyle(fontSize: 8.5))),
        const SizedBox(height: 8),
        _atsHeading('TECHNICAL SKILLS'),
        Text(r.technicalSkills.join(', '), style: const TextStyle(fontSize: 8.5)),
        const SizedBox(height: 8),
        _atsHeading('PROJECTS'),
        ...r.resumeProjects.map((p) => Text('• ${p.title} (${p.technologies}): ${p.description}', style: const TextStyle(fontSize: 8.5))),
      ],
    );
  }

  Widget _sectionHeading(String title) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
          const Divider(thickness: 0.6),
          const SizedBox(height: 2),
        ],
      ),
    );
  }

  Widget _minimalDivider(String title) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
        const Divider(height: 8, thickness: 0.4),
      ],
    );
  }

  Widget _atsHeading(String title) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
        const Divider(height: 6, thickness: 0.5),
      ],
    );
  }
}
