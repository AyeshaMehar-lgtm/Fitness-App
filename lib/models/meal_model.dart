class MealModel {
  String? id;
  String userId;
  String mealName;
  String mealType; // Breakfast, Dinner, Snack
  DateTime date;
  double protein;
  double carbs;
  double fats;
  int calories;
  String? notes;

  MealModel({
    this.id,
    required this.userId,
    required this.mealName,
    required this.mealType,
    required this.date,
    required this.protein,
    required this.carbs,
    required this.fats,
    required this.calories,
    this.notes,
  });

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'mealName': mealName,
      'mealType': mealType,
      'date': date,
      'protein': protein,
      'carbs': carbs,
      'fats': fats,
      'calories': calories,
      'notes': notes ?? '',
    };
  }

  factory MealModel.fromMap(String id, Map<String, dynamic> map) {
    return MealModel(
      id: id,
      userId: map['userId'] ?? '',
      mealName: map['mealName'] ?? '',
      mealType: map['mealType'] ?? '',
      date: (map['date'] as dynamic).toDate(),
      protein: (map['protein'] ?? 0).toDouble(),
      carbs: (map['carbs'] ?? 0).toDouble(),
      fats: (map['fats'] ?? 0).toDouble(),
      calories: map['calories'] ?? 0,
      notes: map['notes'] ?? '',
    );
  }

  // Calculate total calories from macros
  int calculateCalories() {
    return ((protein * 4) + (carbs * 4) + (fats * 9)).round();
  }
}
