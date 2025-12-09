class BreedingRecord {
  final String? id;
  final String damEarTag;
  final String sireEarTag;
  final String breedingMethod;
  final String? bullId;
  final DateTime breedingDate;
  final DateTime expectedCalvingDate;
  final String breedType;
  final String status;
  final DateTime createdAt;

  BreedingRecord({
    this.id,
    required this.damEarTag,
    required this.sireEarTag,
    required this.breedingMethod,
    this.bullId,
    required this.breedingDate,
    required this.expectedCalvingDate,
    required this.breedType,
    required this.status,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'dam_ear_tag': damEarTag,
      'sire_ear_tag': sireEarTag,
      'breeding_method': breedingMethod,
      'bull_id': bullId,
      'breeding_date': breedingDate.toIso8601String(),
      'expected_calving_date': expectedCalvingDate.toIso8601String(),
      'breed_type': breedType,
      'status': status,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory BreedingRecord.fromMap(Map<String, dynamic> map) {
    return BreedingRecord(
      id: map['id'],
      damEarTag: map['dam_ear_tag'] ?? '',
      sireEarTag: map['sire_ear_tag'] ?? '',
      breedingMethod: map['breeding_method'] ?? '',
      bullId: map['bull_id'],
      breedingDate: DateTime.parse(map['breeding_date'] ?? DateTime.now().toIso8601String()),
      expectedCalvingDate: DateTime.parse(map['expected_calving_date'] ?? DateTime.now().toIso8601String()),
      breedType: map['breed_type'] ?? '',
      status: map['status'] ?? '',
      createdAt: DateTime.parse(map['created_at'] ?? DateTime.now().toIso8601String()),
    );
  }
}
