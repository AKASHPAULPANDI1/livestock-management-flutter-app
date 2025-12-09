class Animal {
  final String? id;
  final String earTag;
  final String name;
  final String category;
  final String sex;
  final DateTime dateOfBirth;
  final DateTime dataEntryDate;
  final DateTime taggingDate;
  final int ageYears;
  final int ageMonths;
  final String ownerId;
  final DateTime createdAt;

  Animal({
    this.id,
    required this.earTag,
    required this.name,
    required this.category,
    required this.sex,
    required this.dateOfBirth,
    required this.dataEntryDate,
    required this.taggingDate,
    required this.ageYears,
    required this.ageMonths,
    required this.ownerId,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'ear_tag': earTag,
      'name': name,
      'category': category,
      'sex': sex,
      'date_of_birth': dateOfBirth.toIso8601String(),
      'data_entry_date': dataEntryDate.toIso8601String(),
      'tagging_date': taggingDate.toIso8601String(),
      'age_years': ageYears,
      'age_months': ageMonths,
      'owner_id': ownerId,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory Animal.fromMap(Map<String, dynamic> map) {
    return Animal(
      id: map['id'],
      earTag: map['ear_tag'] ?? '',
      name: map['name'] ?? '',
      category: map['category'] ?? '',
      sex: map['sex'] ?? '',
      dateOfBirth: DateTime.parse(map['date_of_birth'] ?? DateTime.now().toIso8601String()),
      dataEntryDate: DateTime.parse(map['data_entry_date'] ?? DateTime.now().toIso8601String()),
      taggingDate: DateTime.parse(map['tagging_date'] ?? DateTime.now().toIso8601String()),
      ageYears: map['age_years'] ?? 0,
      ageMonths: map['age_months'] ?? 0,
      ownerId: map['owner_id'] ?? '',
      createdAt: DateTime.parse(map['created_at'] ?? DateTime.now().toIso8601String()),
    );
  }
}
