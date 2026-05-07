class UserModel {
  String? id;
  String name;
  String email;
  String gender;
  int age;
  double weight;
  DateTime? createdAt;
  DateTime? updatedAt;

  UserModel({
    this.id,
    required this.name,
    required this.email,
    required this.gender,
    required this.age,
    required this.weight,
    this.createdAt,
    this.updatedAt,
  });

  // Convert UserModel to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'gender': gender,
      'age': age,
      'weight': weight,
      'createdAt': createdAt ?? DateTime.now(),
      'updatedAt': DateTime.now(),
    };
  }

  // Create UserModel from Firestore document
  factory UserModel.fromMap(String id, Map<String, dynamic> map) {
    return UserModel(
      id: id,
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      gender: map['gender'] ?? '',
      age: map['age'] ?? 0,
      weight: (map['weight'] ?? 0).toDouble(),
      createdAt: (map['createdAt'] as dynamic).toDate(),
      updatedAt: (map['updatedAt'] as dynamic).toDate(),
    );
  }

  // Copy with method for updating
  UserModel copyWith({
    String? name,
    String? email,
    String? gender,
    int? age,
    double? weight,
    String? profileImageUrl,
  }) {
    return UserModel(
      id: id,
      name: name ?? this.name,
      email: email ?? this.email,
      gender: gender ?? this.gender,
      age: age ?? this.age,
      weight: weight ?? this.weight,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}
