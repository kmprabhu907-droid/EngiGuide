class CareerScenario {
  final String id;
  final String name;
  final String createdAt;
  final String baseCareerId;
  final String targetCareerId;
  final String selectedDomain;
  final String status; // 'DRAFT', 'SAVED', 'APPLIED'

  CareerScenario({
    required this.id,
    required this.name,
    required this.createdAt,
    required this.baseCareerId,
    required this.targetCareerId,
    this.selectedDomain = '',
    this.status = 'SAVED',
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'createdAt': createdAt,
      'baseCareerId': baseCareerId,
      'targetCareerId': targetCareerId,
      'selectedDomain': selectedDomain,
      'status': status,
    };
  }

  factory CareerScenario.fromMap(Map<String, dynamic> map) {
    return CareerScenario(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      createdAt: map['createdAt'] ?? '',
      baseCareerId: map['baseCareerId'] ?? '',
      targetCareerId: map['targetCareerId'] ?? '',
      selectedDomain: map['selectedDomain'] ?? '',
      status: map['status'] ?? 'SAVED',
    );
  }

  CareerScenario copyWith({
    String? name,
    String? status,
  }) {
    return CareerScenario(
      id: id,
      name: name ?? this.name,
      createdAt: createdAt,
      baseCareerId: baseCareerId,
      targetCareerId: targetCareerId,
      selectedDomain: selectedDomain,
      status: status ?? this.status,
    );
  }
}
