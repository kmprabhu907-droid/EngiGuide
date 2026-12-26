import 'package:flutter/foundation.dart';
import '../models/career_model.dart';
import '../services/career_service.dart';

class CareerOSProvider extends ChangeNotifier {
  String? _primaryCareerId = 'data_scientist';
  final List<String> _completedSkills = ['python', 'dsa', 'git', 'sql', 'statistics'];

  String? get primaryCareerId => _primaryCareerId;
  CareerModel? get primaryCareer => CareerService.getCareerById(_primaryCareerId ?? '');
  List<String> get completedSkills => List.unmodifiable(_completedSkills);

  void setPrimaryCareer(String id) {
    _primaryCareerId = id;
    notifyListeners();
  }

  double get careerReadinessScore {
    final career = primaryCareer;
    if (career == null || career.requiredSkills.isEmpty) return 0.65;
    final matched = career.requiredSkills.where((s) => _completedSkills.contains(s.toLowerCase())).length;
    return (matched / career.requiredSkills.length).clamp(0.1, 1.0);
  }

  void recalculateAll() {
    notifyListeners();
  }

  void markSkillCompleted(String skillId) {
    if (!_completedSkills.contains(skillId)) {
      _completedSkills.add(skillId);
      notifyListeners();
    }
  }
}
