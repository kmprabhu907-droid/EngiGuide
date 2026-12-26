import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../models/resume_model.dart';

class PdfExportService {
  /// Generates vector PDF bytes for the specified resume using one of the 6 templates:
  /// 'classic', 'modern', 'minimal', 'technical', 'student', 'ats_friendly'.
  Future<Uint8List> generateResumePdf(ResumeModel resume, {String? templateId}) async {
    final selectedTemplate = (templateId ?? resume.templateId).toLowerCase();

    switch (selectedTemplate) {
      case 'classic':
        return _generateClassicTemplate(resume);
      case 'minimal':
        return _generateMinimalTemplate(resume);
      case 'technical':
        return _generateTechnicalTemplate(resume);
      case 'student':
        return _generateStudentTemplate(resume);
      case 'ats_friendly':
      case 'ats':
        return _generateAtsFriendlyTemplate(resume);
      case 'modern':
      default:
        return _generateModernTemplate(resume);
    }
  }

  /// Direct print or system share dialog via Printing package
  Future<void> printOrSavePdf(ResumeModel resume, {String? templateId, String? filename}) async {
    final pdfBytes = await generateResumePdf(resume, templateId: templateId);
    final docName = filename ?? '${resume.fullName.replaceAll(' ', '_')}_Resume.pdf';
    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdfBytes,
      name: docName,
    );
  }

  // ===========================================================================
  // TEMPLATE 1: MODERN (Left Sidebar Accent + Main Content Body)
  // ===========================================================================
  Future<Uint8List> _generateModernTemplate(ResumeModel resume) async {
    final pdf = pw.Document();
    final primary = PdfColor.fromHex('#1E3A8A'); // Deep Navy
    final sidebarBg = PdfColor.fromHex('#F1F5F9'); // Slate 100
    final darkText = PdfColor.fromHex('#0F172A'); // Slate 900
    final mutedText = PdfColor.fromHex('#475569'); // Slate 600

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(24),
        build: (pw.Context context) {
          return [
            pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                // LEFT SIDEBAR (Width 180)
                pw.Container(
                  width: 170,
                  padding: const pw.EdgeInsets.all(12),
                  decoration: pw.BoxDecoration(
                    color: sidebarBg,
                    borderRadius: const pw.BorderRadius.all(pw.Radius.circular(6)),
                  ),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text('CONTACT',
                          style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold, color: primary)),
                      pw.SizedBox(height: 6),
                      _sidebarItem('Email', resume.email),
                      _sidebarItem('Phone', resume.phone),
                      _sidebarItem('Location', resume.location),
                      if (resume.linkedin.isNotEmpty) _sidebarItem('LinkedIn', resume.linkedin),
                      if (resume.github.isNotEmpty) _sidebarItem('GitHub', resume.github),
                      if (resume.portfolio.isNotEmpty) _sidebarItem('Portfolio', resume.portfolio),
                      pw.SizedBox(height: 14),

                      // EDUCATION (In sidebar for Modern)
                      pw.Text('EDUCATION',
                          style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold, color: primary)),
                      pw.SizedBox(height: 6),
                      if (resume.educations.isNotEmpty)
                        ...resume.educations.map((edu) => pw.Container(
                              margin: const pw.EdgeInsets.only(bottom: 8),
                              child: pw.Column(
                                crossAxisAlignment: pw.CrossAxisAlignment.start,
                                children: [
                                  pw.Text(edu.degree, style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold, color: darkText)),
                                  pw.Text(edu.institution, style: pw.TextStyle(fontSize: 8, color: mutedText)),
                                  if (edu.branch.isNotEmpty) pw.Text(edu.branch, style: pw.TextStyle(fontSize: 7.5, color: mutedText)),
                                  pw.Text('${edu.startYear} - ${edu.endYear}', style: pw.TextStyle(fontSize: 7.5, color: mutedText)),
                                  if (edu.cgpaOrPercentage.isNotEmpty)
                                    pw.Text('CGPA: ${edu.cgpaOrPercentage}', style: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold, color: primary)),
                                ],
                              ),
                            ))
                      else
                        pw.Text('${resume.collegeName}\n${resume.degree} (${resume.cgpa})', style: pw.TextStyle(fontSize: 8, color: mutedText)),
                      pw.SizedBox(height: 14),

                      // SKILLS (Grouped)
                      pw.Text('SKILLS',
                          style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold, color: primary)),
                      pw.SizedBox(height: 6),
                      if (resume.skillsGrouped.isNotEmpty)
                        ...resume.skillsGrouped.entries.map((entry) => pw.Container(
                              margin: const pw.EdgeInsets.only(bottom: 6),
                              child: pw.Column(
                                crossAxisAlignment: pw.CrossAxisAlignment.start,
                                children: [
                                  pw.Text(entry.key, style: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold, color: darkText)),
                                  pw.SizedBox(height: 2),
                                  pw.Text(entry.value.join(', '), style: pw.TextStyle(fontSize: 7.5, color: mutedText)),
                                ],
                              ),
                            ))
                      else
                        pw.Text(resume.technicalSkills.join(', '), style: pw.TextStyle(fontSize: 8, color: mutedText)),
                      pw.SizedBox(height: 14),

                      // LANGUAGES
                      if (resume.languages.isNotEmpty) ...[
                        pw.Text('LANGUAGES',
                            style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold, color: primary)),
                        pw.SizedBox(height: 4),
                        pw.Text(resume.languages.join(' | '), style: pw.TextStyle(fontSize: 8, color: mutedText)),
                      ],
                    ],
                  ),
                ),

                pw.SizedBox(width: 16),

                // RIGHT MAIN COLUMN
                pw.Expanded(
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      // Header
                      pw.Text(resume.fullName,
                          style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold, color: primary)),
                      if (resume.headline.isNotEmpty) ...[
                        pw.SizedBox(height: 2),
                        pw.Text(resume.headline, style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold, color: mutedText)),
                      ],
                      pw.SizedBox(height: 8),
                      pw.Divider(thickness: 1.5, color: primary),
                      pw.SizedBox(height: 8),

                      // Professional Summary
                      if (resume.summary.isNotEmpty) ...[
                        _sectionTitle('PROFESSIONAL SUMMARY', primary),
                        pw.SizedBox(height: 4),
                        pw.Text(resume.summary, style: pw.TextStyle(fontSize: 9, color: darkText, lineSpacing: 1.3)),
                        pw.SizedBox(height: 14),
                      ],

                      // Projects
                      if (resume.resumeProjects.isNotEmpty) ...[
                        _sectionTitle('TECHNICAL PROJECTS', primary),
                        pw.SizedBox(height: 6),
                        ...resume.resumeProjects.map((p) => pw.Container(
                              margin: const pw.EdgeInsets.only(bottom: 10),
                              child: pw.Column(
                                crossAxisAlignment: pw.CrossAxisAlignment.start,
                                children: [
                                  pw.Row(
                                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                                    children: [
                                      pw.Text(p.title, style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold, color: darkText)),
                                      pw.Text(p.date, style: pw.TextStyle(fontSize: 8, color: mutedText)),
                                    ],
                                  ),
                                  if (p.technologies.isNotEmpty)
                                    pw.Text('Technologies: ${p.technologies}',
                                        style: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold, color: primary)),
                                  pw.SizedBox(height: 2),
                                  pw.Text(p.description, style: pw.TextStyle(fontSize: 8.5, color: darkText, lineSpacing: 1.2)),
                                  if (p.keyContributions.isNotEmpty)
                                    pw.Text('- ${p.keyContributions}', style: pw.TextStyle(fontSize: 8, color: mutedText)),
                                ],
                              ),
                            )),
                        pw.SizedBox(height: 10),
                      ],

                      // Experience
                      if (resume.experiences.isNotEmpty) ...[
                        _sectionTitle('EXPERIENCE & INTERNSHIPS', primary),
                        pw.SizedBox(height: 6),
                        ...resume.experiences.map((exp) => pw.Container(
                              margin: const pw.EdgeInsets.only(bottom: 8),
                              child: pw.Column(
                                crossAxisAlignment: pw.CrossAxisAlignment.start,
                                children: [
                                  pw.Row(
                                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                                    children: [
                                      pw.Text('${exp.role} - ${exp.company}',
                                          style: pw.TextStyle(fontSize: 9.5, fontWeight: pw.FontWeight.bold, color: darkText)),
                                      pw.Text('${exp.startDate} - ${exp.endDate}',
                                          style: pw.TextStyle(fontSize: 8, color: mutedText)),
                                    ],
                                  ),
                                  pw.SizedBox(height: 2),
                                  pw.Text(exp.description, style: pw.TextStyle(fontSize: 8.5, color: darkText)),
                                  if (exp.achievements.isNotEmpty)
                                    pw.Text('Key Achievement: ${exp.achievements}', style: pw.TextStyle(fontSize: 8, color: mutedText)),
                                ],
                              ),
                            )),
                        pw.SizedBox(height: 10),
                      ],

                      // Certifications & Achievements
                      if (resume.certificationsList.isNotEmpty || resume.achievementsList.isNotEmpty) ...[
                        _sectionTitle('CERTIFICATIONS & ACHIEVEMENTS', primary),
                        pw.SizedBox(height: 4),
                        ...resume.certificationsList.map((c) => _bulletPoint(
                              '${c.name} - ${c.issuer} (${c.date})',
                              style: pw.TextStyle(fontSize: 8.5, color: darkText),
                            )),
                        ...resume.achievementsList.map((a) => _bulletPoint(
                              a,
                              style: pw.TextStyle(fontSize: 8.5, color: darkText),
                            )),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ];
        },
      ),
    );

    return pdf.save();
  }

  // ===========================================================================
  // TEMPLATE 2: CLASSIC (Traditional Single Column, Formal Divider Rules)
  // ===========================================================================
  Future<Uint8List> _generateClassicTemplate(ResumeModel resume) async {
    final pdf = pw.Document();
    final headerColor = PdfColor.fromHex('#111827');
    final darkText = PdfColor.fromHex('#1F2937');
    final mutedText = PdfColor.fromHex('#4B5563');

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.symmetric(horizontal: 36, vertical: 32),
        build: (pw.Context context) {
          return [
            // Centered Header
            pw.Center(
              child: pw.Column(
                children: [
                  pw.Text(resume.fullName.toUpperCase(),
                      style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold, color: headerColor, letterSpacing: 1.5)),
                  if (resume.headline.isNotEmpty) ...[
                    pw.SizedBox(height: 2),
                    pw.Text(resume.headline, style: pw.TextStyle(fontSize: 10, color: mutedText, fontStyle: pw.FontStyle.italic)),
                  ],
                  pw.SizedBox(height: 4),
                  pw.Text(
                    [
                      resume.email,
                      resume.phone,
                      resume.location,
                      if (resume.linkedin.isNotEmpty) resume.linkedin,
                      if (resume.github.isNotEmpty) resume.github,
                    ].where((s) => s.isNotEmpty).join(' | '),
                    style: pw.TextStyle(fontSize: 8.5, color: darkText),
                    textAlign: pw.TextAlign.center,
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 10),
            pw.Divider(thickness: 1.2, color: headerColor),
            pw.SizedBox(height: 10),

            // Education First (Traditional Academic Layout)
            _classicSectionHeading('EDUCATION'),
            ...resume.educations.map((edu) => pw.Container(
                  margin: const pw.EdgeInsets.only(bottom: 6),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                        children: [
                          pw.Text(edu.institution, style: pw.TextStyle(fontSize: 9.5, fontWeight: pw.FontWeight.bold, color: darkText)),
                          pw.Text('${edu.startYear} - ${edu.endYear}', style: pw.TextStyle(fontSize: 9, color: mutedText)),
                        ],
                      ),
                      pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                        children: [
                          pw.Text('${edu.degree}${edu.branch.isNotEmpty ? " in ${edu.branch}" : ""}',
                              style: pw.TextStyle(fontSize: 9, fontStyle: pw.FontStyle.italic, color: darkText)),
                          if (edu.cgpaOrPercentage.isNotEmpty)
                            pw.Text('CGPA: ${edu.cgpaOrPercentage}', style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold, color: darkText)),
                        ],
                      ),
                      if (edu.coursework.isNotEmpty)
                        pw.Text('Relevant Coursework: ${edu.coursework}', style: pw.TextStyle(fontSize: 8, color: mutedText)),
                    ],
                  ),
                )),
            pw.SizedBox(height: 10),

            // Technical Skills
            _classicSectionHeading('TECHNICAL SKILLS'),
            if (resume.skillsGrouped.isNotEmpty)
              ...resume.skillsGrouped.entries.map((entry) => pw.Padding(
                    padding: const pw.EdgeInsets.only(bottom: 3),
                    child: pw.Row(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.SizedBox(
                          width: 140,
                          child: pw.Text('${entry.key}:', style: pw.TextStyle(fontSize: 8.5, fontWeight: pw.FontWeight.bold, color: darkText)),
                        ),
                        pw.Expanded(
                          child: pw.Text(entry.value.join(', '), style: pw.TextStyle(fontSize: 8.5, color: darkText)),
                        ),
                      ],
                    ),
                  ))
            else
              pw.Text(resume.technicalSkills.join(' | '), style: pw.TextStyle(fontSize: 8.5, color: darkText)),
            pw.SizedBox(height: 10),

            // Projects
            if (resume.resumeProjects.isNotEmpty) ...[
              _classicSectionHeading('PROJECTS'),
              ...resume.resumeProjects.map((p) => pw.Container(
                    margin: const pw.EdgeInsets.only(bottom: 8),
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Row(
                          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                          children: [
                            pw.Text(p.title, style: pw.TextStyle(fontSize: 9.5, fontWeight: pw.FontWeight.bold, color: darkText)),
                            pw.Text(p.date, style: pw.TextStyle(fontSize: 8.5, color: mutedText)),
                          ],
                        ),
                        if (p.technologies.isNotEmpty)
                          pw.Text('Tech Stack: ${p.technologies}', style: pw.TextStyle(fontSize: 8, fontStyle: pw.FontStyle.italic, color: mutedText)),
                        _bulletPoint(p.description, style: pw.TextStyle(fontSize: 8.5, color: darkText)),
                        if (p.keyContributions.isNotEmpty)
                          _bulletPoint(p.keyContributions, style: pw.TextStyle(fontSize: 8.5, color: darkText)),
                      ],
                    ),
                  )),
              pw.SizedBox(height: 10),
            ],

            // Experience / Internships
            if (resume.experiences.isNotEmpty) ...[
              _classicSectionHeading('EXPERIENCE'),
              ...resume.experiences.map((exp) => pw.Container(
                    margin: const pw.EdgeInsets.only(bottom: 8),
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Row(
                          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                          children: [
                            pw.Text('${exp.company} - ${exp.role}', style: pw.TextStyle(fontSize: 9.5, fontWeight: pw.FontWeight.bold, color: darkText)),
                            pw.Text('${exp.startDate} - ${exp.endDate}', style: pw.TextStyle(fontSize: 8.5, color: mutedText)),
                          ],
                        ),
                        _bulletPoint(exp.description, style: pw.TextStyle(fontSize: 8.5, color: darkText)),
                        if (exp.achievements.isNotEmpty)
                          _bulletPoint(exp.achievements, style: pw.TextStyle(fontSize: 8.5, color: darkText)),
                      ],
                    ),
                  )),
            ],
          ];
        },
      ),
    );

    return pdf.save();
  }

  // ===========================================================================
  // TEMPLATE 3: MINIMAL (Pure Whitespace, Understated Typography, Subtle Lines)
  // ===========================================================================
  Future<Uint8List> _generateMinimalTemplate(ResumeModel resume) async {
    final pdf = pw.Document();
    final dark = PdfColor.fromHex('#18181B');
    final gray = PdfColor.fromHex('#71717A');
    final dividerColor = PdfColor.fromHex('#E4E4E7');

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(36),
        build: (pw.Context context) {
          return [
            // Minimal Header
            pw.Text(resume.fullName, style: pw.TextStyle(fontSize: 26, fontWeight: pw.FontWeight.bold, color: dark)),
            if (resume.headline.isNotEmpty) ...[
              pw.SizedBox(height: 2),
              pw.Text(resume.headline, style: pw.TextStyle(fontSize: 10, color: gray)),
            ],
            pw.SizedBox(height: 6),
            pw.Text(
              '${resume.email}  |  ${resume.phone}  |  ${resume.location}${resume.github.isNotEmpty ? "  |  ${resume.github}" : ""}',
              style: pw.TextStyle(fontSize: 8.5, color: gray),
            ),
            pw.SizedBox(height: 16),

            // Summary
            if (resume.summary.isNotEmpty) ...[
              pw.Text(resume.summary, style: pw.TextStyle(fontSize: 9, color: dark, lineSpacing: 1.4)),
              pw.SizedBox(height: 16),
            ],

            // Experience
            if (resume.experiences.isNotEmpty) ...[
              _minimalHeader('Experience', dark, dividerColor),
              ...resume.experiences.map((exp) => pw.Container(
                    margin: const pw.EdgeInsets.only(bottom: 10),
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Row(
                          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                          children: [
                            pw.Text('${exp.role}, ${exp.company}', style: pw.TextStyle(fontSize: 9.5, fontWeight: pw.FontWeight.bold, color: dark)),
                            pw.Text('${exp.startDate} - ${exp.endDate}', style: pw.TextStyle(fontSize: 8.5, color: gray)),
                          ],
                        ),
                        pw.SizedBox(height: 2),
                        pw.Text(exp.description, style: pw.TextStyle(fontSize: 8.5, color: dark, lineSpacing: 1.3)),
                      ],
                    ),
                  )),
              pw.SizedBox(height: 12),
            ],

            // Projects
            if (resume.resumeProjects.isNotEmpty) ...[
              _minimalHeader('Projects', dark, dividerColor),
              ...resume.resumeProjects.map((p) => pw.Container(
                    margin: const pw.EdgeInsets.only(bottom: 10),
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Row(
                          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                          children: [
                            pw.Text(p.title, style: pw.TextStyle(fontSize: 9.5, fontWeight: pw.FontWeight.bold, color: dark)),
                            pw.Text(p.technologies, style: pw.TextStyle(fontSize: 8, color: gray)),
                          ],
                        ),
                        pw.SizedBox(height: 2),
                        pw.Text(p.description, style: pw.TextStyle(fontSize: 8.5, color: dark, lineSpacing: 1.3)),
                      ],
                    ),
                  )),
              pw.SizedBox(height: 12),
            ],

            // Education
            _minimalHeader('Education', dark, dividerColor),
            ...resume.educations.map((edu) => pw.Container(
                  margin: const pw.EdgeInsets.only(bottom: 6),
                  child: pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text(edu.institution, style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold, color: dark)),
                          pw.Text('${edu.degree} - ${edu.branch}', style: pw.TextStyle(fontSize: 8, color: gray)),
                        ],
                      ),
                      pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.end,
                        children: [
                          pw.Text('${edu.startYear} - ${edu.endYear}', style: pw.TextStyle(fontSize: 8, color: gray)),
                          if (edu.cgpaOrPercentage.isNotEmpty)
                            pw.Text('CGPA: ${edu.cgpaOrPercentage}', style: pw.TextStyle(fontSize: 8.5, fontWeight: pw.FontWeight.bold, color: dark)),
                        ],
                      ),
                    ],
                  ),
                )),
            pw.SizedBox(height: 12),

            // Skills
            _minimalHeader('Skills', dark, dividerColor),
            pw.Text(
              resume.skillsGrouped.isNotEmpty
                  ? resume.skillsGrouped.entries.map((e) => '${e.key}: ${e.value.join(", ")}').join('  |  ')
                  : resume.technicalSkills.join(', '),
              style: pw.TextStyle(fontSize: 8.5, color: dark, lineSpacing: 1.3),
            ),
          ];
        },
      ),
    );

    return pdf.save();
  }

  // ===========================================================================
  // TEMPLATE 4: TECHNICAL (Skills-First, Architecture & Contribution Focused)
  // ===========================================================================
  Future<Uint8List> _generateTechnicalTemplate(ResumeModel resume) async {
    final pdf = pw.Document();
    final primary = PdfColor.fromHex('#0284C7'); // Sky Blue
    final dark = PdfColor.fromHex('#0F172A');
    final slate = PdfColor.fromHex('#334155');

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(30),
        build: (pw.Context context) {
          return [
            // Technical Header
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(resume.fullName, style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold, color: dark)),
                    pw.Text(resume.headline.isNotEmpty ? resume.headline : 'Software & Systems Engineer',
                        style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold, color: primary)),
                  ],
                ),
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    pw.Text('${resume.email} | ${resume.phone}', style: pw.TextStyle(fontSize: 8, color: slate)),
                    pw.Text('${resume.github} | ${resume.linkedin}', style: pw.TextStyle(fontSize: 8, color: primary)),
                  ],
                ),
              ],
            ),
            pw.SizedBox(height: 10),
            pw.Divider(thickness: 1.5, color: primary),
            pw.SizedBox(height: 8),

            // TECHNICAL SKILLS AT THE VERY TOP
            _technicalSectionHeader('TECHNICAL ARSENAL & CORE COMPETENCIES', primary),
            pw.Container(
              padding: const pw.EdgeInsets.all(8),
              decoration: pw.BoxDecoration(
                border: pw.Border.all(color: PdfColor.fromHex('#E2E8F0'), width: 1),
                borderRadius: const pw.BorderRadius.all(pw.Radius.circular(4)),
              ),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: resume.skillsGrouped.entries.map((entry) => pw.Padding(
                      padding: const pw.EdgeInsets.only(bottom: 3),
                      child: pw.Row(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.SizedBox(
                            width: 130,
                            child: pw.Text('${entry.key}:', style: pw.TextStyle(fontSize: 8.5, fontWeight: pw.FontWeight.bold, color: primary)),
                          ),
                          pw.Expanded(
                            child: pw.Text(entry.value.join(', '), style: pw.TextStyle(fontSize: 8.5, color: dark)),
                          ),
                        ],
                      ),
                    )).toList(),
              ),
            ),
            pw.SizedBox(height: 12),

            // SYSTEM & REPOSITORY PROJECTS
            _technicalSectionHeader('SYSTEM & ENGINEERING PROJECTS', primary),
            ...resume.resumeProjects.map((p) => pw.Container(
                  margin: const pw.EdgeInsets.only(bottom: 10),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                        children: [
                          pw.Text(p.title, style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold, color: dark)),
                          if (p.githubUrl.isNotEmpty)
                            pw.Text(p.githubUrl, style: pw.TextStyle(fontSize: 8, color: primary))
                          else
                            pw.Text(p.date, style: pw.TextStyle(fontSize: 8, color: slate)),
                        ],
                      ),
                      if (p.technologies.isNotEmpty)
                        pw.Text('Stack: ${p.technologies}', style: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold, color: slate)),
                      pw.SizedBox(height: 2),
                      _bulletPoint(p.description, style: pw.TextStyle(fontSize: 8.5, color: dark)),
                      if (p.keyContributions.isNotEmpty)
                        _bulletPoint(p.keyContributions, style: pw.TextStyle(fontSize: 8.5, color: dark)),
                    ],
                  ),
                )),
            pw.SizedBox(height: 10),

            // EXPERIENCE / INTERNSHIPS
            if (resume.experiences.isNotEmpty) ...[
              _technicalSectionHeader('WORK EXPERIENCE & INTERNSHIPS', primary),
              ...resume.experiences.map((exp) => pw.Container(
                    margin: const pw.EdgeInsets.only(bottom: 8),
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Row(
                          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                          children: [
                            pw.Text('${exp.role} @ ${exp.company}', style: pw.TextStyle(fontSize: 9.5, fontWeight: pw.FontWeight.bold, color: dark)),
                            pw.Text('${exp.startDate} - ${exp.endDate}', style: pw.TextStyle(fontSize: 8, color: slate)),
                          ],
                        ),
                        _bulletPoint(exp.description, style: pw.TextStyle(fontSize: 8.5, color: dark)),
                        if (exp.achievements.isNotEmpty)
                          _bulletPoint(exp.achievements, style: pw.TextStyle(fontSize: 8.5, color: dark)),
                      ],
                    ),
                  )),
              pw.SizedBox(height: 10),
            ],

            // EDUCATION
            _technicalSectionHeader('EDUCATION', primary),
            ...resume.educations.map((edu) => pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text('${edu.institution} - ${edu.degree} in ${edu.branch}', style: pw.TextStyle(fontSize: 8.5, color: dark)),
                    pw.Text('CGPA: ${edu.cgpaOrPercentage} (${edu.startYear}-${edu.endYear})',
                        style: pw.TextStyle(fontSize: 8.5, fontWeight: pw.FontWeight.bold, color: primary)),
                  ],
                )),
          ];
        },
      ),
    );

    return pdf.save();
  }

  // ===========================================================================
  // TEMPLATE 5: STUDENT (Education & Coursework First, Hackathons, Projects)
  // ===========================================================================
  Future<Uint8List> _generateStudentTemplate(ResumeModel resume) async {
    final pdf = pw.Document();
    final primary = PdfColor.fromHex('#047857'); // Emerald Green
    final dark = PdfColor.fromHex('#064E3B');
    final textDark = PdfColor.fromHex('#1F2937');

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (pw.Context context) {
          return [
            // Student Banner
            pw.Container(
              padding: const pw.EdgeInsets.all(12),
              decoration: pw.BoxDecoration(
                color: PdfColor.fromHex('#ECFDF5'),
                borderRadius: const pw.BorderRadius.all(pw.Radius.circular(6)),
                border: pw.Border.all(color: primary, width: 1),
              ),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(resume.fullName, style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold, color: dark)),
                      pw.Text(resume.headline.isNotEmpty ? resume.headline : 'Engineering Student',
                          style: pw.TextStyle(fontSize: 10, color: primary, fontWeight: pw.FontWeight.bold)),
                    ],
                  ),
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      pw.Text(resume.email, style: pw.TextStyle(fontSize: 8.5, color: textDark)),
                      pw.Text(resume.phone, style: pw.TextStyle(fontSize: 8.5, color: textDark)),
                      pw.Text(resume.location, style: pw.TextStyle(fontSize: 8.5, color: textDark)),
                    ],
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 12),

            // OBJECTIVE
            if (resume.summary.isNotEmpty) ...[
              pw.Text('CAREER OBJECTIVE', style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold, color: primary)),
              pw.SizedBox(height: 4),
              pw.Text(resume.summary, style: pw.TextStyle(fontSize: 9, color: textDark)),
              pw.SizedBox(height: 12),
            ],

            // ACADEMIC EDUCATION (PROMINENT)
            pw.Text('ACADEMIC EDUCATION', style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold, color: primary)),
            pw.SizedBox(height: 4),
            ...resume.educations.map((edu) => pw.Container(
                  margin: const pw.EdgeInsets.only(bottom: 8),
                  padding: const pw.EdgeInsets.all(8),
                  decoration: pw.BoxDecoration(
                    color: PdfColor.fromHex('#F9FAFB'),
                    borderRadius: const pw.BorderRadius.all(pw.Radius.circular(4)),
                  ),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                        children: [
                          pw.Text(edu.institution, style: pw.TextStyle(fontSize: 9.5, fontWeight: pw.FontWeight.bold, color: textDark)),
                          pw.Text('${edu.startYear} - ${edu.endYear}', style: const pw.TextStyle(fontSize: 8.5, color: PdfColors.grey700)),
                        ],
                      ),
                      pw.Text('${edu.degree} - ${edu.branch}', style: pw.TextStyle(fontSize: 9, color: textDark)),
                      if (edu.cgpaOrPercentage.isNotEmpty)
                        pw.Text('Current Cumulative Grade: ${edu.cgpaOrPercentage} CGPA',
                            style: pw.TextStyle(fontSize: 8.5, fontWeight: pw.FontWeight.bold, color: primary)),
                      if (edu.coursework.isNotEmpty)
                        pw.Text('Key Courses: ${edu.coursework}', style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey700)),
                    ],
                  ),
                )),
            pw.SizedBox(height: 10),

            // STUDENT PROJECTS & LABS
            pw.Text('ACADEMIC & PERSONAL PROJECTS', style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold, color: primary)),
            pw.SizedBox(height: 4),
            ...resume.resumeProjects.map((p) => pw.Container(
                  margin: const pw.EdgeInsets.only(bottom: 8),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(p.title, style: pw.TextStyle(fontSize: 9.5, fontWeight: pw.FontWeight.bold, color: textDark)),
                      if (p.technologies.isNotEmpty)
                        pw.Text('Technologies: ${p.technologies}', style: pw.TextStyle(fontSize: 8, color: primary)),
                      pw.Text(p.description, style: pw.TextStyle(fontSize: 8.5, color: textDark)),
                    ],
                  ),
                )),
            pw.SizedBox(height: 10),

            // SKILLS & ACHIEVEMENTS
            pw.Text('TECHNICAL SKILLS & CERTIFICATIONS', style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold, color: primary)),
            pw.SizedBox(height: 4),
            pw.Text(resume.technicalSkills.join(' | '), style: pw.TextStyle(fontSize: 8.5, color: textDark)),
            if (resume.achievementsList.isNotEmpty) ...[
              pw.SizedBox(height: 6),
              ...resume.achievementsList.map((a) => _bulletPoint(a, style: pw.TextStyle(fontSize: 8.5, color: textDark))),
            ],
          ];
        },
      ),
    );

    return pdf.save();
  }

  // ===========================================================================
  // TEMPLATE 6: ATS-FRIENDLY (Linear, Standard Headings, Zero Graphics, Text Only)
  // ===========================================================================
  Future<Uint8List> _generateAtsFriendlyTemplate(ResumeModel resume) async {
    final pdf = pw.Document();
    const black = PdfColors.black;
    final darkGrey = PdfColor.fromHex('#374151');

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.symmetric(horizontal: 36, vertical: 36),
        build: (pw.Context context) {
          return [
            // Standard ATS Header
            pw.Text(resume.fullName, style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold, color: black)),
            pw.SizedBox(height: 3),
            pw.Text('${resume.email} | ${resume.phone} | ${resume.location}', style: const pw.TextStyle(fontSize: 9, color: black)),
            if (resume.linkedin.isNotEmpty || resume.github.isNotEmpty)
              pw.Text('${resume.linkedin} | ${resume.github}', style: const pw.TextStyle(fontSize: 9, color: black)),
            pw.SizedBox(height: 12),

            // Professional Summary
            if (resume.summary.isNotEmpty) ...[
              _atsHeading('PROFESSIONAL SUMMARY'),
              pw.Text(resume.summary, style: const pw.TextStyle(fontSize: 9.5, color: black, lineSpacing: 1.2)),
              pw.SizedBox(height: 12),
            ],

            // Education
            _atsHeading('EDUCATION'),
            ...resume.educations.map((edu) => pw.Container(
                  margin: const pw.EdgeInsets.only(bottom: 6),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                        children: [
                          pw.Text(edu.institution, style: pw.TextStyle(fontSize: 9.5, fontWeight: pw.FontWeight.bold, color: black)),
                          pw.Text('${edu.startYear} - ${edu.endYear}', style: const pw.TextStyle(fontSize: 9, color: black)),
                        ],
                      ),
                      pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                        children: [
                          pw.Text('${edu.degree} in ${edu.branch}', style: const pw.TextStyle(fontSize: 9, color: black)),
                          if (edu.cgpaOrPercentage.isNotEmpty)
                            pw.Text('CGPA: ${edu.cgpaOrPercentage}', style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold, color: black)),
                        ],
                      ),
                    ],
                  ),
                )),
            pw.SizedBox(height: 12),

            // Technical Skills
            _atsHeading('TECHNICAL SKILLS'),
            if (resume.skillsGrouped.isNotEmpty)
              ...resume.skillsGrouped.entries.map((entry) => pw.Padding(
                    padding: const pw.EdgeInsets.only(bottom: 2),
                    child: pw.Text('${entry.key}: ${entry.value.join(", ")}', style: const pw.TextStyle(fontSize: 9, color: black)),
                  ))
            else
              pw.Text(resume.technicalSkills.join(', '), style: const pw.TextStyle(fontSize: 9, color: black)),
            pw.SizedBox(height: 12),

            // Projects
            if (resume.resumeProjects.isNotEmpty) ...[
              _atsHeading('PROJECTS'),
              ...resume.resumeProjects.map((p) => pw.Container(
                    margin: const pw.EdgeInsets.only(bottom: 8),
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Row(
                          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                          children: [
                            pw.Text(p.title, style: pw.TextStyle(fontSize: 9.5, fontWeight: pw.FontWeight.bold, color: black)),
                            pw.Text(p.date, style: const pw.TextStyle(fontSize: 8.5, color: black)),
                          ],
                        ),
                        if (p.technologies.isNotEmpty)
                          pw.Text('Technologies: ${p.technologies}', style: pw.TextStyle(fontSize: 8.5, fontStyle: pw.FontStyle.italic, color: darkGrey)),
                        _bulletPoint(p.description, style: const pw.TextStyle(fontSize: 9, color: black)),
                        if (p.keyContributions.isNotEmpty)
                          _bulletPoint(p.keyContributions, style: const pw.TextStyle(fontSize: 9, color: black)),
                      ],
                    ),
                  )),
              pw.SizedBox(height: 12),
            ],

            // Experience
            if (resume.experiences.isNotEmpty) ...[
              _atsHeading('EXPERIENCE'),
              ...resume.experiences.map((exp) => pw.Container(
                    margin: const pw.EdgeInsets.only(bottom: 8),
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Row(
                          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                          children: [
                            pw.Text('${exp.role} - ${exp.company}', style: pw.TextStyle(fontSize: 9.5, fontWeight: pw.FontWeight.bold, color: black)),
                            pw.Text('${exp.startDate} - ${exp.endDate}', style: const pw.TextStyle(fontSize: 8.5, color: black)),
                          ],
                        ),
                        _bulletPoint(exp.description, style: const pw.TextStyle(fontSize: 9, color: black)),
                        if (exp.achievements.isNotEmpty)
                          _bulletPoint(exp.achievements, style: const pw.TextStyle(fontSize: 9, color: black)),
                      ],
                    ),
                  )),
              pw.SizedBox(height: 12),
            ],

            // Certifications
            if (resume.certificationsList.isNotEmpty) ...[
              _atsHeading('CERTIFICATIONS'),
              ...resume.certificationsList.map((c) => _bulletPoint(
                    '${c.name} - ${c.issuer} (${c.date})',
                    style: const pw.TextStyle(fontSize: 9, color: black),
                  )),
            ],
          ];
        },
      ),
    );

    return pdf.save();
  }

  // ===========================================================================
  // HELPER WIDGETS
  // ===========================================================================
  static pw.Widget _sidebarItem(String label, String value) {
    if (value.isEmpty) return pw.SizedBox();
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 4),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(label, style: pw.TextStyle(fontSize: 7.5, color: PdfColor.fromHex('#64748B'))),
          pw.Text(value, style: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold, color: PdfColor.fromHex('#0F172A'))),
        ],
      ),
    );
  }

  static pw.Widget _sectionTitle(String title, PdfColor color) {
    return pw.Text(
      title,
      style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold, color: color, letterSpacing: 0.5),
    );
  }

  static pw.Widget _classicSectionHeading(String title) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(title, style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold, color: PdfColor.fromHex('#111827'), letterSpacing: 0.8)),
        pw.SizedBox(height: 2),
        pw.Divider(thickness: 0.8, color: PdfColor.fromHex('#D1D5DB')),
        pw.SizedBox(height: 4),
      ],
    );
  }

  static pw.Widget _minimalHeader(String title, PdfColor color, PdfColor dividerColor) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(title, style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold, color: color)),
        pw.SizedBox(height: 2),
        pw.Divider(thickness: 0.5, color: dividerColor),
        pw.SizedBox(height: 6),
      ],
    );
  }

  static pw.Widget _technicalSectionHeader(String title, PdfColor color) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(bottom: 6),
      child: pw.Text(
        title,
        style: pw.TextStyle(fontSize: 9.5, fontWeight: pw.FontWeight.bold, color: color, letterSpacing: 0.5),
      ),
    );
  }

  static pw.Widget _atsHeading(String title) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(title, style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold, color: PdfColors.black, letterSpacing: 0.5)),
        pw.Divider(thickness: 0.5, color: PdfColors.black),
        pw.SizedBox(height: 4),
      ],
    );
  }

  static pw.Widget _bulletPoint(String text, {pw.TextStyle? style}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 2),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text('- ', style: style),
          pw.Expanded(child: pw.Text(text, style: style)),
        ],
      ),
    );
  }
}
