import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/project_model.dart';
import '../services/project_service.dart';

class ProjectProvider with ChangeNotifier {
  List<ProjectModel> _allProjects = [];
  String _searchQuery = '';
  String _selectedCategory = 'All';
  String _selectedDifficulty = 'All Difficulties';
  String _selectedBranch = 'All Branches';
  String _selectedCareer = 'All Careers';
  String _selectedSort = 'recommended';

  final Map<String, List<ProjectMilestoneModel>> _projectMilestones = {};
  List<PortfolioProjectModel> _portfolio = [];

  ProjectProvider() {
    _init();
  }

  Future<void> _init() async {
    _allProjects = ProjectService.getAllProjects();
    await _loadMilestonesFromStorage();
    await _loadPortfolioFromStorage();
    notifyListeners();
  }

  String get searchQuery => _searchQuery;
  String get selectedCategory => _selectedCategory;
  String get selectedDifficulty => _selectedDifficulty;
  String get selectedBranch => _selectedBranch;
  String get selectedCareer => _selectedCareer;
  String get selectedSort => _selectedSort;
  List<PortfolioProjectModel> get portfolio => List.unmodifiable(_portfolio);

  List<ProjectModel> get filteredProjects {
    final list = ProjectService.searchAndFilterProjects(
      query: _searchQuery,
      category: _selectedCategory,
      difficulty: _selectedDifficulty,
      branch: _selectedBranch,
      career: _selectedCareer,
      sortBy: _selectedSort,
    );

    // Merge in user's saved milestones
    return list.map((p) {
      if (_projectMilestones.containsKey(p.id)) {
        return p.copyWith(milestones: _projectMilestones[p.id]);
      }
      return p;
    }).toList();
  }

  ProjectModel getProject(String id) {
    final base = ProjectService.getProjectById(id) ?? _allProjects.first;
    if (_projectMilestones.containsKey(id)) {
      return base.copyWith(milestones: _projectMilestones[id]);
    }
    return base;
  }

  void setSearchQuery(String q) {
    _searchQuery = q;
    notifyListeners();
  }

  void setCategory(String cat) {
    _selectedCategory = cat;
    notifyListeners();
  }

  void setDifficulty(String diff) {
    _selectedDifficulty = diff;
    notifyListeners();
  }

  void setBranch(String branch) {
    _selectedBranch = branch;
    notifyListeners();
  }

  void setCareer(String career) {
    _selectedCareer = career;
    notifyListeners();
  }

  void setSortBy(String sort) {
    _selectedSort = sort;
    notifyListeners();
  }

  void resetFilters() {
    _searchQuery = '';
    _selectedCategory = 'All';
    _selectedDifficulty = 'All Difficulties';
    _selectedBranch = 'All Branches';
    _selectedCareer = 'All Careers';
    _selectedSort = 'recommended';
    notifyListeners();
  }

  Future<void> toggleProjectMilestone(String projectId, String milestoneId) async {
    final project = getProject(projectId);
    final updatedMilestones = project.milestones.map((m) {
      if (m.id == milestoneId) {
        String nextStatus;
        if (m.status == 'notStarted') {
          nextStatus = 'inProgress';
        } else if (m.status == 'inProgress') {
          nextStatus = 'completed';
        } else {
          nextStatus = 'notStarted';
        }
        return m.copyWith(status: nextStatus);
      }
      return m;
    }).toList();

    _projectMilestones[projectId] = updatedMilestones;
    notifyListeners();
    await _saveMilestonesToStorage();
  }

  Future<void> _loadMilestonesFromStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString('user_project_milestones_json');
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw) as Map<String, dynamic>;
        decoded.forEach((projId, mList) {
          _projectMilestones[projId] = (mList as List<dynamic>)
              .map((m) => ProjectMilestoneModel.fromMap(m as Map<String, dynamic>))
              .toList();
        });
      }
    } catch (_) {}
  }

  Future<void> _saveMilestonesToStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final data = <String, dynamic>{};
      _projectMilestones.forEach((k, v) {
        data[k] = v.map((m) => m.toMap()).toList();
      });
      await prefs.setString('user_project_milestones_json', jsonEncode(data));
    } catch (_) {}
  }

  // --- PORTFOLIO MANAGEMENT ---

  Future<void> addPortfolioProject(PortfolioProjectModel item) async {
    _portfolio.removeWhere((p) => p.id == item.id);
    _portfolio.insert(0, item);
    notifyListeners();
    await _savePortfolioToStorage();
  }

  Future<void> updatePortfolioProject(PortfolioProjectModel item) async {
    final index = _portfolio.indexWhere((p) => p.id == item.id);
    if (index != -1) {
      _portfolio[index] = item;
      notifyListeners();
      await _savePortfolioToStorage();
    }
  }

  Future<void> removePortfolioProject(String id) async {
    _portfolio.removeWhere((p) => p.id == id);
    notifyListeners();
    await _savePortfolioToStorage();
  }

  Future<void> _loadPortfolioFromStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString('user_portfolio_projects_json');
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw) as List<dynamic>;
        _portfolio = decoded
            .map((item) => PortfolioProjectModel.fromMap(item as Map<String, dynamic>))
            .toList();
      }
    } catch (_) {}
  }

  Future<void> _savePortfolioToStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = jsonEncode(_portfolio.map((p) => p.toMap()).toList());
      await prefs.setString('user_portfolio_projects_json', encoded);
    } catch (_) {}
  }
}
