import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/meal_model.dart';

class MealService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String? getCurrentUserId() {
    return _auth.currentUser?.uid;
  }

  // Add a meal
  Future<void> addMeal(MealModel meal) async {
    try {
      String userId = getCurrentUserId()!;
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('meals')
          .add(meal.toMap());
    } catch (e) {
      throw Exception('Failed to add meal: $e');
    }
  }

  // Get meals for a specific date
  Future<List<MealModel>> getMealsForDate(DateTime date) async {
    try {
      String userId = getCurrentUserId()!;
      DateTime startOfDay = DateTime(date.year, date.month, date.day);
      DateTime endOfDay = startOfDay.add(const Duration(days: 1));

      QuerySnapshot snapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('meals')
          .where('date', isGreaterThanOrEqualTo: startOfDay)
          .where('date', isLessThan: endOfDay)
          .orderBy('date', descending: true)
          .get();

      return snapshot.docs.map((doc) {
        return MealModel.fromMap(doc.id, doc.data() as Map<String, dynamic>);
      }).toList();
    } catch (e) {
      throw Exception('Failed to get meals: $e');
    }
  }

  // Get today's total nutrition
  Future<Map<String, dynamic>> getTodayNutrition() async {
    try {
      List<MealModel> meals = await getMealsForDate(DateTime.now());

      double totalProtein = 0;
      double totalCarbs = 0;
      double totalFats = 0;
      int totalCalories = 0;

      for (var meal in meals) {
        totalProtein += meal.protein;
        totalCarbs += meal.carbs;
        totalFats += meal.fats;
        totalCalories += meal.calories;
      }

      return {
        'protein': totalProtein,
        'carbs': totalCarbs,
        'fats': totalFats,
        'calories': totalCalories,
        'mealCount': meals.length,
      };
    } catch (e) {
      return {
        'protein': 0.0,
        'carbs': 0.0,
        'fats': 0.0,
        'calories': 0,
        'mealCount': 0,
      };
    }
  }

  // Delete a meal
  Future<void> deleteMeal(String mealId) async {
    try {
      String userId = getCurrentUserId()!;
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('meals')
          .doc(mealId)
          .delete();
    } catch (e) {
      throw Exception('Failed to delete meal: $e');
    }
  }
}
