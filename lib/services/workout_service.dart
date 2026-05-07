import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/workout_model.dart';

class WorkoutService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String? getCurrentUserId() {
    return _auth.currentUser?.uid;
  }

  // Add a workout
  Future<void> addWorkout(WorkoutModel workout) async {
    try {
      String userId = getCurrentUserId()!;
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('workouts')
          .add(workout.toMap());
    } catch (e) {
      throw Exception('Failed to add workout: $e');
    }
  }

  // Get workouts for a specific date range
  Future<List<WorkoutModel>> getWorkoutsForDateRange(
    DateTime startDate,
    DateTime endDate,
  ) async {
    try {
      String userId = getCurrentUserId()!;
      QuerySnapshot snapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('workouts')
          .where('date', isGreaterThanOrEqualTo: startDate)
          .where('date', isLessThanOrEqualTo: endDate)
          .orderBy('date', descending: true)
          .get();

      return snapshot.docs.map((doc) {
        return WorkoutModel.fromMap(doc.id, doc.data() as Map<String, dynamic>);
      }).toList();
    } catch (e) {
      throw Exception('Failed to get workouts: $e');
    }
  }

  // Get weekly workout data (for the graph)
  Future<List<double>> getWeeklyWorkoutData() async {
    List<double> weeklyData = List.filled(7, 0.0);

    DateTime now = DateTime.now();
    DateTime startOfWeek = now.subtract(Duration(days: now.weekday - 1));

    for (int i = 0; i < 7; i++) {
      DateTime day = startOfWeek.add(Duration(days: i));
      DateTime dayStart = DateTime(day.year, day.month, day.day);
      DateTime dayEnd = dayStart.add(const Duration(days: 1));

      List<WorkoutModel> workouts = await getWorkoutsForDateRange(
        dayStart,
        dayEnd,
      );

      // Calculate total calories burned or workout intensity
      double dayScore = workouts.fold(
        0.0,
        (sum, workout) => sum + workout.caloriesBurned,
      );
      weeklyData[i] = dayScore > 0
          ? dayScore / 10
          : 20; // Scale for display (min 20)
    }

    return weeklyData;
  }

  // Get user's total stats
  Future<Map<String, dynamic>> getUserStats() async {
    try {
      String userId = getCurrentUserId()!;

      // Get all workouts
      QuerySnapshot snapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('workouts')
          .get();

      int totalWorkouts = snapshot.docs.length;
      int totalCalories = 0;
      int totalDuration = 0;

      for (var doc in snapshot.docs) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        totalCalories += data['caloriesBurned'] as int;
        totalDuration += data['duration'] as int;
      }

      return {
        'totalWorkouts': totalWorkouts,
        'totalCalories': totalCalories,
        'totalDuration': totalDuration,
      };
    } catch (e) {
      return {'totalWorkouts': 0, 'totalCalories': 0, 'totalDuration': 0};
    }
  }
}
