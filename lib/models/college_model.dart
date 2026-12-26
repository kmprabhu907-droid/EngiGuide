class CollegeRankingModel {
  final String rankingSource; // e.g. 'NIRF', 'QS World', 'India Today'
  final String rankingCategory; // e.g. 'Engineering', 'Overall'
  final int rank;
  final int year;
  final String sourceUrl;

  CollegeRankingModel({
    required this.rankingSource,
    this.rankingCategory = 'Engineering',
    required this.rank,
    required this.year,
    this.sourceUrl = '',
  });

  factory CollegeRankingModel.fromMap(Map<String, dynamic> map) {
    return CollegeRankingModel(
      rankingSource: map['rankingSource'] ?? 'NIRF',
      rankingCategory: map['rankingCategory'] ?? 'Engineering',
      rank: map['rank'] ?? 1,
      year: map['year'] ?? 2024,
      sourceUrl: map['sourceUrl'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'rankingSource': rankingSource,
      'rankingCategory': rankingCategory,
      'rank': rank,
      'year': year,
      'sourceUrl': sourceUrl,
    };
  }
}

class CollegePlacementModel {
  final int year;
  final String avgPackage;
  final String medianPackage;
  final String highestPackage;
  final String placementRate;
  final List<String> topRecruiters;
  final String source;

  CollegePlacementModel({
    required this.year,
    required this.avgPackage,
    required this.medianPackage,
    required this.highestPackage,
    this.placementRate = 'Data not available',
    this.topRecruiters = const [],
    this.source = 'Official Annual Report / NIRF Disclosure',
  });

  factory CollegePlacementModel.fromMap(Map<String, dynamic> map) {
    return CollegePlacementModel(
      year: map['year'] ?? 2024,
      avgPackage: map['avgPackage'] ?? 'Data not available',
      medianPackage: map['medianPackage'] ?? 'Data not available',
      highestPackage: map['highestPackage'] ?? 'Data not available',
      placementRate: map['placementRate'] ?? 'Data not available',
      topRecruiters: List<String>.from(map['topRecruiters'] ?? []),
      source: map['source'] ?? 'Official Annual Report',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'year': year,
      'avgPackage': avgPackage,
      'medianPackage': medianPackage,
      'highestPackage': highestPackage,
      'placementRate': placementRate,
      'topRecruiters': topRecruiters,
      'source': source,
    };
  }
}

class CollegeFeeModel {
  final String tuitionFeePerYear;
  final String hostelFeePerYear;
  final String academicYear;
  final String source;

  CollegeFeeModel({
    required this.tuitionFeePerYear,
    this.hostelFeePerYear = 'Data not available',
    required this.academicYear,
    this.source = 'Official Fee Structure Notification',
  });

  factory CollegeFeeModel.fromMap(Map<String, dynamic> map) {
    return CollegeFeeModel(
      tuitionFeePerYear: map['tuitionFeePerYear'] ?? 'Data not available',
      hostelFeePerYear: map['hostelFeePerYear'] ?? 'Data not available',
      academicYear: map['academicYear'] ?? '2024-25',
      source: map['source'] ?? 'Official Website',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'tuitionFeePerYear': tuitionFeePerYear,
      'hostelFeePerYear': hostelFeePerYear,
      'academicYear': academicYear,
      'source': source,
    };
  }
}

class DataSourceReferenceModel {
  final String name;
  final String url;
  final int year;

  DataSourceReferenceModel({
    required this.name,
    required this.url,
    required this.year,
  });

  factory DataSourceReferenceModel.fromMap(Map<String, dynamic> map) {
    return DataSourceReferenceModel(
      name: map['name'] ?? '',
      url: map['url'] ?? '',
      year: map['year'] ?? 2024,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'url': url,
      'year': year,
    };
  }
}

class CollegeCutoffModel {
  final String collegeId;
  final String branchId;
  final String exam;
  final int year;
  final String category;
  final String quota;
  final int openingRank;
  final int closingRank;
  final String source;

  CollegeCutoffModel({
    required this.collegeId,
    required this.branchId,
    required this.exam,
    required this.year,
    this.category = 'General',
    this.quota = 'All India',
    required this.openingRank,
    required this.closingRank,
    required this.source,
  });

  factory CollegeCutoffModel.fromMap(Map<String, dynamic> map) {
    return CollegeCutoffModel(
      collegeId: map['collegeId'] ?? '',
      branchId: map['branchId'] ?? '',
      exam: map['exam'] ?? 'JEE Main',
      year: map['year'] ?? 2024,
      category: map['category'] ?? 'General',
      quota: map['quota'] ?? 'All India',
      openingRank: map['openingRank'] ?? 0,
      closingRank: map['closingRank'] ?? 0,
      source: map['source'] ?? 'JoSAA / State Authority',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'collegeId': collegeId,
      'branchId': branchId,
      'exam': exam,
      'year': year,
      'category': category,
      'quota': quota,
      'openingRank': openingRank,
      'closingRank': closingRank,
      'source': source,
    };
  }
}

class CollegeModel {
  final String id;
  final String name;
  final String shortName;
  final String state;
  final String city;
  final String district;
  final String instituteType; // IIT, NIT, IIIT, GFTI, Central University, State Government, Private University, Autonomous Institute
  final String ownership; // Government / Public, Private, PPP
  final int? establishedYear;
  final String officialWebsite;
  final String description;
  final String? campus; // e.g. "630 Acres Eco Campus"
  final List<String> engineeringBranches;
  final List<String> entranceExams;
  final String admissionProcess;
  final List<String> accreditations;
  final List<CollegeRankingModel> rankingSources;
  final String tierClassification; // 'Tier 1', 'Tier 2', 'Tier 3', 'Unclassified'
  final String tierReason;
  final List<String> facilities;
  final String? hostelInfo;
  final CollegePlacementModel? placementInfo;
  final CollegeFeeModel? feeInfo;
  final List<String> scholarships;
  final String? contactEmail;
  final String? contactPhone;
  final double? latitude;
  final double? longitude;
  final List<DataSourceReferenceModel> sourceReferences;
  final String lastUpdated;

  // Backward compatibility fields & getters
  final double rating;
  final bool isVerified;
  final List<String> courses;
  final String eligibility;
  final String cutoffInfo;

  CollegeModel({
    required this.id,
    required this.name,
    String? shortName,
    required this.state,
    required this.city,
    this.district = '',
    this.instituteType = 'Autonomous Institute',
    this.ownership = 'Government / Public',
    this.establishedYear,
    this.officialWebsite = '',
    this.description = '',
    this.campus,
    List<String>? engineeringBranches,
    this.entranceExams = const ['JEE Main'],
    this.admissionProcess = 'Centralized Counselling',
    this.accreditations = const ['AICTE Approved', 'NBA Accredited'],
    this.rankingSources = const [],
    this.tierClassification = 'Tier 1',
    this.tierReason = 'Classified by ENGIGUIDE based on institute category and configured ranking/accreditation signals.',
    this.facilities = const ['Central Library', 'Advanced Computing Labs', 'Sports Complex', 'High-speed Wi-Fi'],
    this.hostelInfo,
    this.placementInfo,
    this.feeInfo,
    this.scholarships = const ['Merit-cum-Means Scholarships', 'State Post-Matric Scholarships'],
    this.contactEmail,
    this.contactPhone,
    this.latitude,
    this.longitude,
    this.sourceReferences = const [],
    this.lastUpdated = '2026-08-27',
    double? rating,
    bool? isVerified,
    List<String>? courses,
    List<String>? branches,
    int? nirfRank,
    String? avgPackage,
    String? highestPackage,
    String? eligibility,
    String? cutoffInfo,
    String? websiteUrl,
  })  : shortName = shortName ?? _extractShortName(name),
        engineeringBranches = engineeringBranches ?? branches ?? ['CSE', 'ECE', 'EEE', 'Mechanical'],
        rating = rating ?? 4.7,
        isVerified = isVerified ?? true,
        courses = courses ?? ['B.Tech', 'M.Tech', 'PhD'],
        eligibility = eligibility ?? '10+2 with PCM (Minimum 75% or State criteria) + Valid Entrance Exam score',
        cutoffInfo = cutoffInfo ?? 'Admission through JoSAA / CSAB / State Counselling based on entrance cutoff rank.',
        _legacyNirfRank = nirfRank,
        _legacyAvgPackage = avgPackage,
        _legacyHighestPackage = highestPackage,
        _legacyWebsiteUrl = websiteUrl;

  final int? _legacyNirfRank;
  final String? _legacyAvgPackage;
  final String? _legacyHighestPackage;
  final String? _legacyWebsiteUrl;

  static String _extractShortName(String full) {
    final match = RegExp(r'\(([^)]+)\)').firstMatch(full);
    if (match != null) return match.group(1)!;
    return full;
  }

  // Backward compatibility getters
  List<String> get branches => engineeringBranches;
  String get websiteUrl => officialWebsite.isNotEmpty ? officialWebsite : (_legacyWebsiteUrl ?? '');
  int get nirfRank {
    if (rankingSources.isNotEmpty) {
      final nirf = rankingSources.firstWhere((r) => r.rankingSource == 'NIRF', orElse: () => rankingSources.first);
      return nirf.rank;
    }
    return _legacyNirfRank ?? 1;
  }

  String get avgPackage => placementInfo?.avgPackage ?? (_legacyAvgPackage ?? 'Data not available');
  String get highestPackage => placementInfo?.highestPackage ?? (_legacyHighestPackage ?? 'Data not available');

  factory CollegeModel.fromMap(Map<String, dynamic> map, [String? docId]) {
    final id = docId ?? map['id'] ?? '';
    return CollegeModel(
      id: id,
      name: map['name'] ?? '',
      shortName: map['shortName'],
      state: map['state'] ?? '',
      city: map['city'] ?? '',
      district: map['district'] ?? '',
      instituteType: map['instituteType'] ?? 'Autonomous Institute',
      ownership: map['ownership'] ?? 'Government / Public',
      establishedYear: map['establishedYear'],
      officialWebsite: map['officialWebsite'] ?? map['websiteUrl'] ?? '',
      description: map['description'] ?? '',
      campus: map['campus'],
      engineeringBranches: List<String>.from(map['engineeringBranches'] ?? map['branches'] ?? []),
      entranceExams: List<String>.from(map['entranceExams'] ?? []),
      admissionProcess: map['admissionProcess'] ?? '',
      accreditations: List<String>.from(map['accreditations'] ?? []),
      rankingSources: (map['rankingSources'] as List<dynamic>?)
              ?.map((r) => CollegeRankingModel.fromMap(r))
              .toList() ??
          [],
      tierClassification: map['tierClassification'] ?? 'Tier 1',
      tierReason: map['tierReason'] ?? 'Classified by ENGIGUIDE based on institute category and configured ranking signals.',
      facilities: List<String>.from(map['facilities'] ?? []),
      hostelInfo: map['hostelInfo'],
      placementInfo: map['placementInfo'] != null ? CollegePlacementModel.fromMap(map['placementInfo']) : null,
      feeInfo: map['feeInfo'] != null ? CollegeFeeModel.fromMap(map['feeInfo']) : null,
      scholarships: List<String>.from(map['scholarships'] ?? []),
      contactEmail: map['contactEmail'],
      contactPhone: map['contactPhone'],
      latitude: (map['latitude'] as num?)?.toDouble(),
      longitude: (map['longitude'] as num?)?.toDouble(),
      sourceReferences: (map['sourceReferences'] as List<dynamic>?)
              ?.map((s) => DataSourceReferenceModel.fromMap(s))
              .toList() ??
          [],
      lastUpdated: map['lastUpdated'] ?? '2026-08-27',
      rating: (map['rating'] as num?)?.toDouble() ?? 4.7,
      isVerified: map['isVerified'] ?? true,
      courses: List<String>.from(map['courses'] ?? ['B.Tech', 'M.Tech']),
      eligibility: map['eligibility'],
      cutoffInfo: map['cutoffInfo'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'shortName': shortName,
      'state': state,
      'city': city,
      'district': district,
      'instituteType': instituteType,
      'ownership': ownership,
      'establishedYear': establishedYear,
      'officialWebsite': officialWebsite,
      'description': description,
      'campus': campus,
      'engineeringBranches': engineeringBranches,
      'entranceExams': entranceExams,
      'admissionProcess': admissionProcess,
      'accreditations': accreditations,
      'rankingSources': rankingSources.map((r) => r.toMap()).toList(),
      'tierClassification': tierClassification,
      'tierReason': tierReason,
      'facilities': facilities,
      'hostelInfo': hostelInfo,
      'placementInfo': placementInfo?.toMap(),
      'feeInfo': feeInfo?.toMap(),
      'scholarships': scholarships,
      'contactEmail': contactEmail,
      'contactPhone': contactPhone,
      'latitude': latitude,
      'longitude': longitude,
      'sourceReferences': sourceReferences.map((s) => s.toMap()).toList(),
      'lastUpdated': lastUpdated,
      'rating': rating,
      'isVerified': isVerified,
      'courses': courses,
      'branches': engineeringBranches,
      'websiteUrl': websiteUrl,
      'nirfRank': nirfRank,
      'avgPackage': avgPackage,
      'highestPackage': highestPackage,
      'eligibility': eligibility,
      'cutoffInfo': cutoffInfo,
    };
  }
}
