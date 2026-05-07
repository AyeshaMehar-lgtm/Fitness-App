class WorkoutModel {
  String? id;
  String userId;
  DateTime date;
  String exerciseName;
  int sets;
  int reps;
  double weight;
  int duration; // in minutes
  int caloriesBurned;
  String? notes;

  WorkoutModel({
    this.id,
    required this.userId,
    required this.date,
    required this.exerciseName,
    required this.sets,
    required this.reps,
    required this.weight,
    required this.duration,
    required this.caloriesBurned,
    this.notes,
  });

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'date': date,
      'exerciseName': exerciseName,
      'sets': sets,
      'reps': reps,
      'weight': weight,
      'duration': duration,
      'caloriesBurned': caloriesBurned,
      'notes': notes ?? '',
    };
  }

  factory WorkoutModel.fromMap(String id, Map<String, dynamic> map) {
    return WorkoutModel(
      id: id,
      userId: map['userId'] ?? '',
      date: (map['date'] as dynamic).toDate(),
      exerciseName: map['exerciseName'] ?? '',
      sets: map['sets'] ?? 0,
      reps: map['reps'] ?? 0,
      weight: (map['weight'] ?? 0).toDouble(),
      duration: map['duration'] ?? 0,
      caloriesBurned: map['caloriesBurned'] ?? 0,
      notes: map['notes'] ?? '',
    );
  }
}
