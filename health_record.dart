class HealthRecord {
  final String? id;
  final String animalId;
  final String earTag;
  final DateTime visitDate;
  final String healthStatus;
  final String diagnosis;
  final String vaccine;
  final String treatmentNotes;
  final String? vetName;
  final DateTime createdAt;

  HealthRecord({
    this.id,
    required this.animalId,
    required this.earTag,
    required this.visitDate,
    required this.healthStatus,
    required this.diagnosis,
    required this.vaccine,
    required this.treatmentNotes,
    this.vetName,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'animal_id': animalId,
      'ear_tag': earTag,
      'visit_date': visitDate.toIso8601String(),
      'health_status': healthStatus,
      'diagnosis': diagnosis,
      'vaccine': vaccine,
      'treatment_notes': treatmentNotes,
      'vet_name': vetName,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory HealthRecord.fromMap(Map<String, dynamic> map) {
    return HealthRecord(
      id: map['id'],
      animalId: map['animal_id'] ?? '',
      earTag: map['ear_tag'] ?? '',
      visitDate: DateTime.parse(map['visit_date'] ?? DateTime.now().toIso8601String()),
      healthStatus: map['health_status'] ?? '',
      diagnosis: map['diagnosis'] ?? '',
      vaccine: map['vaccine'] ?? '',
      treatmentNotes: map['treatment_notes'] ?? '',
      vetName: map['vet_name'],
      createdAt: DateTime.parse(map['created_at'] ?? DateTime.now().toIso8601String()),
    );
  }
}
