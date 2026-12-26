import '../models/college_model.dart';
import '../data/colleges/iit_colleges_data.dart';
import '../data/colleges/nit_colleges_data.dart';
import '../data/colleges/iiit_colleges_data.dart';
import '../data/colleges/gfti_colleges_data.dart';
import '../data/colleges/state_gov_colleges_data.dart';
import '../data/colleges/private_colleges_data.dart';

class CollegeService {
  // All 28 Indian States + 8 Union Territories
  static const List<String> allIndianStates = [
    'All States',
    'Andhra Pradesh',
    'Arunachal Pradesh',
    'Assam',
    'Bihar',
    'Chhattisgarh',
    'Goa',
    'Gujarat',
    'Haryana',
    'Himachal Pradesh',
    'Jharkhand',
    'Karnataka',
    'Kerala',
    'Madhya Pradesh',
    'Maharashtra',
    'Manipur',
    'Meghalaya',
    'Mizoram',
    'Nagaland',
    'Odisha',
    'Punjab',
    'Rajasthan',
    'Sikkim',
    'Tamil Nadu',
    'Telangana',
    'Tripura',
    'Uttar Pradesh',
    'Uttarakhand',
    'West Bengal',
    // Union Territories
    'Andaman and Nicobar Islands',
    'Chandigarh',
    'Dadra and Nagar Haveli and Daman and Diu',
    'Delhi',
    'Jammu and Kashmir',
    'Ladakh',
    'Lakshadweep',
    'Puducherry',
  ];

  static const List<String> instituteTypes = [
    'All Types',
    'IIT',
    'NIT',
    'IIIT',
    'GFTI',
    'Central University',
    'State University',
    'State Government College',
    'Private University',
    'Deemed University',
    'Autonomous Institute',
  ];

  static const List<String> entranceExamsList = [
    'All Exams',
    'JEE Advanced',
    'JEE Main',
    'KCET',
    'COMEDK',
    'BITSAT',
    'MHT-CET',
    'WBJEE',
    'TNEA',
    'AP EAMCET',
    'TS EAMCET',
    'KEAM',
    'VITEEE',
    'SRMJEEE',
  ];

  static const List<String> tierOptions = [
    'All Tiers',
    'Tier 1',
    'Tier 2',
    'Tier 3',
  ];

  // ==========================================
  // INDIA-WIDE ENGINEERING COLLEGE REPOSITORY
  // Modular datasets dynamically aggregated
  // ==========================================
  static final List<CollegeModel> _colleges = [
    ...iitCollegesData,
    ...nitCollegesData,
    ...iiitCollegesData,
    ...gftiCollegesData,
    ...stateGovCollegesData,
    ...privateCollegesData,
  ];

  // ==========================================
  // DYNAMIC DATABASE SUMMARY & STATISTICS
  // ==========================================

  /// Real-time dynamic database statistics (never hardcoded)
  static Map<String, int> getStatistics() {
    final colleges = getAllColleges();
    final states = <String>{};
    int iitCount = 0;
    int nitCount = 0;
    int iiitCount = 0;
    int gftiCount = 0;
    int govCount = 0;
    int privateCount = 0;

    for (final c in colleges) {
      states.add(c.state);
      final typeLower = c.instituteType.toLowerCase();
      final ownLower = c.ownership.toLowerCase();

      if (typeLower == 'iit') iitCount++;
      if (typeLower == 'nit') nitCount++;
      if (typeLower == 'iiit') iiitCount++;
      if (typeLower == 'gfti' || typeLower.contains('central')) gftiCount++;

      if (ownLower.contains('government') || ownLower.contains('public') || ownLower.contains('aided')) {
        govCount++;
      } else {
        privateCount++;
      }
    }

    return {
      'totalColleges': colleges.length,
      'statesCount': states.length,
      'iitCount': iitCount,
      'nitCount': nitCount,
      'iiitCount': iiitCount,
      'gftiCount': gftiCount,
      'govCount': govCount,
      'privateCount': privateCount,
    };
  }

  /// Dynamic state college counts: Map<StateName, CollegeCount> sorted descending
  static Map<String, int> getStateCollegeCounts() {
    final Map<String, int> counts = {};
    for (final c in _colleges) {
      counts[c.state] = (counts[c.state] ?? 0) + 1;
    }
    final sortedEntries = counts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return Map.fromEntries(sortedEntries);
  }

  /// Dynamic city college counts: Map<CityName, CollegeCount> sorted descending
  static Map<String, int> getMajorCities() {
    final Map<String, int> counts = {};
    for (final c in _colleges) {
      counts[c.city] = (counts[c.city] ?? 0) + 1;
    }
    final sortedEntries = counts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return Map.fromEntries(sortedEntries);
  }

  // ==========================================
  // QUERY & FILTER METHODS
  // ==========================================

  static List<CollegeModel> getAllColleges() => List.unmodifiable(_colleges);

  static CollegeModel? getCollegeById(String id) {
    try {
      return _colleges.firstWhere((c) => c.id == id || c.id.toLowerCase() == id.toLowerCase());
    } catch (_) {
      return null;
    }
  }

  /// Extracts numeric LPA value (e.g. `21.48` from `'₹21.48 LPA'`), or `0.0`.
  static double parsePackageLpa(String raw) {
    final cleaned = raw.replaceAll(',', '');
    final match = RegExp(r'(\d+(?:\.\d+)?)').firstMatch(cleaned);
    if (match == null) return 0.0;
    return double.tryParse(match.group(1)!) ?? 0.0;
  }

  /// Extracts numeric annual tuition fee in Lakhs (e.g. `2.09` from `'₹2,09,150'`).
  static double parseAnnualTuitionLakhs(CollegeModel c) {
    final raw = c.feeInfo?.tuitionFeePerYear ?? '';
    if (raw.isEmpty) return 0.0;
    final cleaned = raw.replaceAll(',', '');
    final match = RegExp(r'(\d+(?:\.\d+)?)').firstMatch(cleaned);
    if (match == null) return 0.0;
    final value = double.tryParse(match.group(1)!) ?? 0.0;
    if (value <= 0) return 0.0;
    final lower = raw.toLowerCase();
    if (lower.contains('lakh') || lower.contains('lac') || value < 100.0) {
      return value;
    }
    return value / 100000.0;
  }

  /// Placement ROI ratio (`avgPackageLPA / annualTuitionLakhs`), rounded to 1 decimal.
  static double computeRoiScore(CollegeModel c) {
    final pkg = parsePackageLpa(c.avgPackage);
    final fee = parseAnnualTuitionLakhs(c);
    if (pkg <= 0 || fee <= 0) return 0.0;
    return double.parse((pkg / fee).toStringAsFixed(1));
  }

  static List<CollegeModel> searchAndFilterColleges({
    String? query,
    String? state,
    String? city,
    String? instituteType,
    String? ownership,
    String? tier,
    String? branch,
    String? exam,
    String? sortBy = 'recommended',
  }) {
    var result = List<CollegeModel>.from(_colleges);

    // 1. Text Search (Name, ShortName, City, State, Branch, Type)
    if (query != null && query.trim().isNotEmpty) {
      final q = query.toLowerCase().trim();
      result = result.where((c) {
        return c.name.toLowerCase().contains(q) ||
            c.shortName.toLowerCase().contains(q) ||
            c.city.toLowerCase().contains(q) ||
            c.state.toLowerCase().contains(q) ||
            c.instituteType.toLowerCase().contains(q) ||
            c.engineeringBranches.any((b) => b.toLowerCase().contains(q));
      }).toList();
    }

    // 2. State Filter
    if (state != null && state.isNotEmpty && state != 'All States' && state != 'All') {
      result = result.where((c) => c.state.toLowerCase() == state.toLowerCase()).toList();
    }

    // 3. City Filter
    if (city != null && city.isNotEmpty && city != 'All Cities') {
      result = result.where((c) => c.city.toLowerCase() == city.toLowerCase()).toList();
    }

    // 4. Institute Type Filter
    if (instituteType != null && instituteType.isNotEmpty && instituteType != 'All Types' && instituteType != 'All') {
      result = result.where((c) => c.instituteType.toLowerCase() == instituteType.toLowerCase()).toList();
    }

    // 5. Ownership Filter
    if (ownership != null && ownership.isNotEmpty && ownership != 'All') {
      result = result.where((c) => c.ownership.toLowerCase().contains(ownership.toLowerCase())).toList();
    }

    // 6. Tier Filter
    if (tier != null && tier.isNotEmpty && tier != 'All Tiers' && tier != 'All') {
      result = result.where((c) => c.tierClassification.toLowerCase() == tier.toLowerCase()).toList();
    }

    // 7. Branch Filter
    if (branch != null && branch.isNotEmpty && branch != 'All Branches') {
      final bClean = branch.toLowerCase();
      result = result.where((c) => c.engineeringBranches.any((b) => b.toLowerCase().contains(bClean))).toList();
    }

    // 8. Entrance Exam Filter
    if (exam != null && exam.isNotEmpty && exam != 'All Exams' && exam != 'All') {
      result = result.where((c) => c.entranceExams.any((e) => e.toLowerCase().contains(exam.toLowerCase()))).toList();
    }

    // 9. Sorting
    switch (sortBy) {
      case 'tier':
        result.sort((a, b) => a.tierClassification.compareTo(b.tierClassification));
        break;
      case 'nameAsc':
        result.sort((a, b) => a.name.compareTo(b.name));
        break;
      case 'nameDesc':
        result.sort((a, b) => b.name.compareTo(a.name));
        break;
      case 'state':
        result.sort((a, b) => a.state.compareTo(b.state));
        break;
      case 'city':
        result.sort((a, b) => a.city.compareTo(b.city));
        break;
      case 'nirf':
        result.sort((a, b) => a.nirfRank.compareTo(b.nirfRank));
        break;
      case 'packageDesc':
        result.sort((a, b) =>
            parsePackageLpa(b.avgPackage).compareTo(parsePackageLpa(a.avgPackage)));
        break;
      case 'roi':
        result.sort((a, b) => computeRoiScore(b).compareTo(computeRoiScore(a)));
        break;
      case 'recommended':
      default:
        // Rank/tier prioritized default
        result.sort((a, b) {
          final tierCompare = a.tierClassification.compareTo(b.tierClassification);
          if (tierCompare != 0) return tierCompare;
          return a.nirfRank.compareTo(b.nirfRank);
        });
        break;
    }

    return result;
  }

  /// Side-by-side comparison of up to 3 colleges
  static List<CollegeModel> compareColleges(List<String> collegeIds) {
    final validIds = collegeIds.take(3).toList();
    final List<CollegeModel> selected = [];

    for (final id in validIds) {
      final c = getCollegeById(id);
      if (c != null) selected.add(c);
    }
    return selected;
  }

  /// Personalized discovery engine based on student preferences
  static List<CollegeModel> discoverColleges({
    String? preferredState,
    String? preferredCity,
    String? branch,
    String? entranceExam,
    String? instituteType,
    String? tier,
    bool? hasHostel,
  }) {
    return searchAndFilterColleges(
      state: preferredState,
      city: preferredCity,
      branch: branch,
      exam: entranceExam,
      instituteType: instituteType,
      tier: tier,
      sortBy: 'recommended',
    );
  }
}
