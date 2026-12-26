import '../models/college_model.dart';
import 'college_service.dart';

class CollegePageResult {
  final List<CollegeModel> items;
  final int page;
  final int pageSize;
  final int totalCount;
  final bool hasMore;

  const CollegePageResult({
    required this.items,
    required this.page,
    required this.pageSize,
    required this.totalCount,
    required this.hasMore,
  });
}

class CollegeRepository {
  static final CollegeRepository _instance = CollegeRepository._internal();
  factory CollegeRepository() => _instance;
  CollegeRepository._internal();

  List<CollegeModel>? _cachedColleges;

  /// Returns cached colleges or initializes from CollegeService once
  List<CollegeModel> _getColleges() {
    _cachedColleges ??= CollegeService.getAllColleges();
    return _cachedColleges!;
  }

  /// Total count of verified colleges currently indexed
  int get totalCount => _getColleges().length;

  /// Fetches a paginated, filtered page of colleges (lazy loading support)
  CollegePageResult fetchPage({
    int page = 0,
    int pageSize = 25,
    String? query,
    String? state,
    String? instituteType,
    String? ownership,
  }) {
    final all = _getColleges();
    final cleanQuery = query?.trim().toLowerCase() ?? '';
    final cleanState = (state == null || state == 'All States') ? '' : state.toLowerCase();
    final cleanType = (instituteType == null || instituteType == 'All Types') ? '' : instituteType.toLowerCase();
    final cleanOwnership = (ownership == null || ownership == 'All') ? '' : ownership.toLowerCase();

    final filtered = all.where((c) {
      if (cleanQuery.isNotEmpty) {
        final matchesName = c.name.toLowerCase().contains(cleanQuery);
        final matchesShortName = c.shortName.toLowerCase().contains(cleanQuery);
        final matchesCity = c.city.toLowerCase().contains(cleanQuery);
        final matchesState = c.state.toLowerCase().contains(cleanQuery);
        final matchesBranch = c.engineeringBranches.any((b) => b.toLowerCase().contains(cleanQuery));
        if (!matchesName && !matchesShortName && !matchesCity && !matchesState && !matchesBranch) {
          return false;
        }
      }

      if (cleanState.isNotEmpty && c.state.toLowerCase() != cleanState) {
        return false;
      }

      if (cleanType.isNotEmpty && !c.instituteType.toLowerCase().contains(cleanType)) {
        return false;
      }

      if (cleanOwnership.isNotEmpty && !c.ownership.toLowerCase().contains(cleanOwnership)) {
        return false;
      }

      return true;
    }).toList();

    final startIndex = page * pageSize;
    if (startIndex >= filtered.length) {
      return CollegePageResult(
        items: const [],
        page: page,
        pageSize: pageSize,
        totalCount: filtered.length,
        hasMore: false,
      );
    }

    final endIndex = (startIndex + pageSize) > filtered.length ? filtered.length : (startIndex + pageSize);
    final items = filtered.sublist(startIndex, endIndex);

    return CollegePageResult(
      items: items,
      page: page,
      pageSize: pageSize,
      totalCount: filtered.length,
      hasMore: endIndex < filtered.length,
    );
  }

  /// Looks up a college by ID
  CollegeModel? getCollegeById(String id) {
    try {
      return _getColleges().firstWhere((c) => c.id == id);
    } catch (_) {
      return null;
    }
  }

  /// Quick autocomplete / search for selection pickers (limited to [limit] results)
  List<CollegeModel> searchColleges(String query, {int limit = 15}) {
    final cleanQuery = query.trim().toLowerCase();
    if (cleanQuery.isEmpty) {
      return _getColleges().take(limit).toList();
    }
    return _getColleges()
        .where((c) =>
            c.name.toLowerCase().contains(cleanQuery) ||
            c.shortName.toLowerCase().contains(cleanQuery) ||
            c.city.toLowerCase().contains(cleanQuery) ||
            c.state.toLowerCase().contains(cleanQuery))
        .take(limit)
        .toList();
  }

  /// Distinct list of states present in repository
  List<String> getAvailableStates() {
    final states = _getColleges().map((c) => c.state).toSet().toList()..sort();
    return ['All States', ...states];
  }

  /// Distinct list of institute types present in repository
  List<String> getAvailableTypes() {
    final types = _getColleges().map((c) => c.instituteType).toSet().toList()..sort();
    return ['All Types', ...types];
  }
}
