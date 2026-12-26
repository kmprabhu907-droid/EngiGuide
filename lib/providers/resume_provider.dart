import 'package:flutter/material.dart';
import '../models/resume_model.dart';
import '../models/user_model.dart';
import '../services/pdf_export_service.dart';
import '../services/firestore_service.dart';
import '../services/resume_drafts_service.dart';

class ResumeProvider with ChangeNotifier {
  final PdfExportService _pdfExportService = PdfExportService();
  final FirestoreService _firestoreService = FirestoreService();
  final ResumeDraftsService _draftsService = ResumeDraftsService();

  ResumeModel _resume = ResumeModel();
  String _activeDraftId = 'draft_swe';
  String _selectedTemplate = 'modern';

  ResumeModel get resume => _resume;
  String get activeDraftId => _activeDraftId;
  String get selectedTemplate => _selectedTemplate;

  List<ResumeDraft> getDrafts(UserModel user) => _draftsService.getDrafts(user);

  void initDraftsIfNeeded(UserModel user) {
    final drafts = _draftsService.getDrafts(user);
    if (drafts.isNotEmpty && _resume.fullName.isEmpty) {
      final active = drafts.firstWhere(
        (d) => d.id == _activeDraftId,
        orElse: () => drafts.first,
      );
      _resume = active.resume;
      _activeDraftId = active.id;
      _selectedTemplate = active.templateId;
    }
  }

  void selectDraft(String draftId, UserModel user) {
    final drafts = _draftsService.getDrafts(user);
    final selected = drafts.firstWhere((d) => d.id == draftId, orElse: () => drafts.first);
    _activeDraftId = selected.id;
    _resume = selected.resume;
    _selectedTemplate = selected.templateId;
    notifyListeners();
  }

  void createNewDraft(String name, {String templateId = 'modern', required UserModel user}) {
    final draft = _draftsService.createDraft(name, templateId: templateId, user: user);
    _activeDraftId = draft.id;
    _resume = draft.resume;
    _selectedTemplate = templateId;
    notifyListeners();
  }

  void deleteDraft(String id, UserModel user) {
    _draftsService.deleteDraft(id);
    final drafts = _draftsService.getDrafts(user);
    if (drafts.isNotEmpty) {
      _activeDraftId = drafts.first.id;
      _resume = drafts.first.resume;
      _selectedTemplate = drafts.first.templateId;
    }
    notifyListeners();
  }

  void setTemplate(String templateId) {
    _selectedTemplate = templateId;
    _resume = _resume.copyWith(templateId: templateId);
    _draftsService.saveDraft(
      ResumeDraft(
        id: _activeDraftId,
        name: _resume.title.isNotEmpty ? _resume.title : 'Resume Draft',
        templateId: templateId,
        resume: _resume,
      ),
    );
    notifyListeners();
  }

  void importFromUserProfile(UserModel user) {
    final imported = _draftsService.importFromUserProfile(user, templateId: _selectedTemplate);
    _resume = imported;
    _draftsService.saveDraft(
      ResumeDraft(
        id: _activeDraftId,
        name: _resume.title,
        templateId: _selectedTemplate,
        resume: _resume,
      ),
    );
    notifyListeners();
  }

  void updateResume(ResumeModel updated, {String? uid}) {
    _resume = updated;
    _draftsService.saveDraft(
      ResumeDraft(
        id: _activeDraftId,
        name: updated.title.isNotEmpty ? updated.title : 'Engineering Resume',
        templateId: _selectedTemplate,
        resume: updated,
      ),
    );
    if (uid != null) {
      saveToFirestore(uid);
    }
    notifyListeners();
  }

  Future<void> fetchResumeData(String uid) async {
    final fetched = await _firestoreService.getResumeData(uid);
    if (fetched != null) {
      _resume = fetched;
      notifyListeners();
    }
  }

  Future<void> saveToFirestore(String uid) async {
    await _firestoreService.saveResumeData(uid, _resume);
  }

  void updatePersonalInfo({
    required String fullName,
    required String email,
    required String phone,
    required String location,
    required String linkedin,
    required String github,
    required String summary,
    String? headline,
    String? uid,
  }) {
    _resume = _resume.copyWith(
      fullName: fullName,
      email: email,
      phone: phone,
      location: location,
      linkedin: linkedin,
      github: github,
      summary: summary,
      headline: headline ?? _resume.headline,
    );
    _draftsService.saveDraft(
      ResumeDraft(
        id: _activeDraftId,
        name: _resume.title,
        templateId: _selectedTemplate,
        resume: _resume,
      ),
    );
    if (uid != null) {
      saveToFirestore(uid);
    }
    notifyListeners();
  }

  void updateEducation({
    required String collegeName,
    required String degree,
    required String branch,
    required String startYear,
    required String endYear,
    required String cgpa,
    String? uid,
  }) {
    final newEducations = [
      ResumeEducation(
        institution: collegeName,
        degree: degree,
        branch: branch,
        startYear: startYear,
        endYear: endYear,
        cgpaOrPercentage: cgpa,
      ),
    ];

    _resume = _resume.copyWith(
      collegeName: collegeName,
      degree: degree,
      branch: branch,
      startYear: startYear,
      endYear: endYear,
      cgpa: cgpa,
      educations: newEducations,
    );
    _draftsService.saveDraft(
      ResumeDraft(
        id: _activeDraftId,
        name: _resume.title,
        templateId: _selectedTemplate,
        resume: _resume,
      ),
    );
    if (uid != null) {
      saveToFirestore(uid);
    }
    notifyListeners();
  }

  // Repeatable section helpers
  void addEducation(ResumeEducation edu) {
    final updated = List<ResumeEducation>.from(_resume.educations)..add(edu);
    _resume = _resume.copyWith(educations: updated);
    _persistActiveDraft();
  }

  void removeEducation(int index) {
    if (index >= 0 && index < _resume.educations.length) {
      final updated = List<ResumeEducation>.from(_resume.educations)..removeAt(index);
      _resume = _resume.copyWith(educations: updated);
      _persistActiveDraft();
    }
  }

  void addProject(ResumeProject proj) {
    final updated = List<ResumeProject>.from(_resume.resumeProjects)..add(proj);
    _resume = _resume.copyWith(resumeProjects: updated);
    _persistActiveDraft();
  }

  void removeProject(int index) {
    if (index >= 0 && index < _resume.resumeProjects.length) {
      final updated = List<ResumeProject>.from(_resume.resumeProjects)..removeAt(index);
      _resume = _resume.copyWith(resumeProjects: updated);
      _persistActiveDraft();
    }
  }

  void addExperience(ResumeExperience exp) {
    final updated = List<ResumeExperience>.from(_resume.experiences)..add(exp);
    _resume = _resume.copyWith(experiences: updated);
    _persistActiveDraft();
  }

  void removeExperience(int index) {
    if (index >= 0 && index < _resume.experiences.length) {
      final updated = List<ResumeExperience>.from(_resume.experiences)..removeAt(index);
      _resume = _resume.copyWith(experiences: updated);
      _persistActiveDraft();
    }
  }

  void addCertification(ResumeCertification cert) {
    final updated = List<ResumeCertification>.from(_resume.certificationsList)..add(cert);
    _resume = _resume.copyWith(certificationsList: updated);
    _persistActiveDraft();
  }

  void removeCertification(int index) {
    if (index >= 0 && index < _resume.certificationsList.length) {
      final updated = List<ResumeCertification>.from(_resume.certificationsList)..removeAt(index);
      _resume = _resume.copyWith(certificationsList: updated);
      _persistActiveDraft();
    }
  }

  void _persistActiveDraft() {
    _draftsService.saveDraft(
      ResumeDraft(
        id: _activeDraftId,
        name: _resume.title.isNotEmpty ? _resume.title : 'Resume Draft',
        templateId: _selectedTemplate,
        resume: _resume,
      ),
    );
    notifyListeners();
  }

  Future<void> exportPdf({String? templateId}) async {
    await _pdfExportService.printOrSavePdf(
      _resume,
      templateId: templateId ?? _selectedTemplate,
      filename: '${_resume.fullName.replaceAll(" ", "_")}_Resume.pdf',
    );
  }
}
