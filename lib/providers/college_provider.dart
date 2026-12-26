import 'package:flutter/foundation.dart';
import '../models/college_model.dart';
import '../services/college_repository.dart';
import '../services/college_service.dart';

class CollegeProvider with ChangeNotifier {
  final CollegeRepository _repository;
  List<CollegeModel> _allColleges = [];
  bool _isLoading = false;

  String _searchQuery = '';
  String _selectedState = 'All States';
  String _selectedCity = 'All Cities';
  String _selectedInstituteType = 'All Types';
  String _selectedTier = 'All Tiers';
  String _selectedBranch = 'All Branches';
  String _selectedExam = 'All Exams';
  String _selectedSort = 'recommended';

  final List<String> _comparisonIds = [];

  CollegeProvider({CollegeRepository? repository})
      : _repository = repository ?? CollegeRepository() {
    _loadColleges();
  }

  List<CollegeModel> get allColleges => List.unmodifiable(_allColleges);
  int get totalRepositoryCount => _repository.totalCount;
  bool get isLoading => _isLoading;
  String get searchQuery => _searchQuery;
  String get selectedState => _selectedState;
  String get selectedCity => _selectedCity;
  String get selectedInstituteType => _selectedInstituteType;
  String get selectedTier => _selectedTier;
  String get selectedBranch => _selectedBranch;
  String get selectedExam => _selectedExam;
  String get selectedSort => _selectedSort;
  List<String> get comparisonIds => List.unmodifiable(_comparisonIds);

  void _loadColleges() {
    _isLoading = true;
    _allColleges = _repository.fetchPage(page: 0, pageSize: _repository.totalCount).items;
    if (_allColleges.isEmpty) {
      _allColleges = CollegeService.getAllColleges();
    }
    _isLoading = false;
    notifyListeners();
  }

  CollegeModel? getCollegeById(String id) => _repository.getCollegeById(id);

  List<CollegeModel> get filteredColleges {
    return CollegeService.searchAndFilterColleges(
      query: _searchQuery,
      state: _selectedState,
      city: _selectedCity,
      instituteType: _selectedInstituteType,
      tier: _selectedTier,
      branch: _selectedBranch,
      exam: _selectedExam,
      sortBy: _selectedSort,
    );
  }

  List<CollegeModel> get comparisonColleges {
    return CollegeService.compareColleges(_comparisonIds);
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setStateFilter(String state) {
    _selectedState = state;
    notifyListeners();
  }

  void setCityFilter(String city) {
    _selectedCity = city;
    notifyListeners();
  }

  void setInstituteTypeFilter(String type) {
    _selectedInstituteType = type;
    notifyListeners();
  }

  void setTierFilter(String tier) {
    _selectedTier = tier;
    notifyListeners();
  }

  void setBranchFilter(String branch) {
    _selectedBranch = branch;
    notifyListeners();
  }

  void setExamFilter(String exam) {
    _selectedExam = exam;
    notifyListeners();
  }

  void setSortBy(String sort) {
    _selectedSort = sort;
    notifyListeners();
  }

  void resetFilters() {
    _searchQuery = '';
    _selectedState = 'All States';
    _selectedCity = 'All Cities';
    _selectedInstituteType = 'All Types';
    _selectedTier = 'All Tiers';
    _selectedBranch = 'All Branches';
    _selectedExam = 'All Exams';
    _selectedSort = 'recommended';
    notifyListeners();
  }

  bool isInComparison(String collegeId) {
    return _comparisonIds.contains(collegeId);
  }

  bool toggleComparison(String collegeId) {
    if (_comparisonIds.contains(collegeId)) {
      _comparisonIds.remove(collegeId);
      notifyListeners();
      return false;
    } else {
      if (_comparisonIds.length >= 3) {
        return false; // Max 3 reached
      }
      _comparisonIds.add(collegeId);
      notifyListeners();
      return true;
    }
  }

  void removeFromComparison(String collegeId) {
    _comparisonIds.remove(collegeId);
    notifyListeners();
  }

  void clearComparison() {
    _comparisonIds.clear();
    notifyListeners();
  }
}
