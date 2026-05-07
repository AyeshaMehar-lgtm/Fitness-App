import 'package:flutter/material.dart';

import '../../models/meal_model.dart';
import '../../services/meal_service.dart';
import 'add_new_meal.dart';

class MealTrackingScreen extends StatefulWidget {
  const MealTrackingScreen({super.key});

  @override
  State<MealTrackingScreen> createState() => _MealTrackingScreenState();
}

class _MealTrackingScreenState extends State<MealTrackingScreen> {
  final MealService _mealService = MealService();
  Map<String, dynamic> _todayNutrition = {};
  List<MealModel> _todayMeals = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
    });

    _todayNutrition = await _mealService.getTodayNutrition();
    _todayMeals = await _mealService.getMealsForDate(DateTime.now());

    setState(() {
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Meal Tracking'),
        backgroundColor: Colors.orange,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AddNewMeal()),
              );
              _loadData(); // Refresh the data after adding a new meal
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadData,
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Today's Summary Card
                    Card(
                      elevation: 4,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            const Text(
                              "Today's Nutrition",
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                _nutritionColumn(
                                  "Protein",
                                  "${_todayNutrition['protein']?.toInt() ?? 0}g",
                                  Colors.red,
                                ),
                                _nutritionColumn(
                                  "Carbs",
                                  "${_todayNutrition['carbs']?.toInt() ?? 0}g",
                                  Colors.blue,
                                ),
                                _nutritionColumn(
                                  "Fats",
                                  "${_todayNutrition['fats']?.toInt() ?? 0}g",
                                  Colors.green,
                                ),
                              ],
                            ),
                            const Divider(height: 32),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  "Total Calories",
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  "${_todayNutrition['calories'] ?? 0} kcal",
                                  style: const TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.orange,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              "${_todayNutrition['mealCount'] ?? 0} meals logged today",
                              style: const TextStyle(color: Colors.grey),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Today's Meals List
                    const Text(
                      "Today's Meals",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),

                    if (_todayMeals.isEmpty)
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(32),
                          child: Column(
                            children: [
                              const Icon(
                                Icons.restaurant,
                                size: 64,
                                color: Colors.grey,
                              ),
                              const SizedBox(height: 16),
                              const Text(
                                "No meals logged today",
                                style: TextStyle(color: Colors.grey),
                              ),
                              const SizedBox(height: 16),
                              ElevatedButton(
                                onPressed: () async {
                                  await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => const AddNewMeal(),
                                    ),
                                  );
                                  _loadData();
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.orange,
                                ),
                                child: const Text("Add Your First Meal"),
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _todayMeals.length,
                        itemBuilder: (context, index) {
                          MealModel meal = _todayMeals[index];
                          return Card(
                            margin: const EdgeInsets.only(bottom: 10),
                            child: ExpansionTile(
                              leading: CircleAvatar(
                                backgroundColor: Colors.orange.shade100,
                                child: _getMealIcon(meal.mealType),
                              ),
                              title: Text(meal.mealName),
                              subtitle: Text(meal.mealType),
                              trailing: Text("${meal.calories} kcal"),
                              children: [
                                Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Column(
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceAround,
                                        children: [
                                          _macroChip("Protein", meal.protein),
                                          _macroChip("Carbs", meal.carbs),
                                          _macroChip("Fats", meal.fats),
                                        ],
                                      ),
                                      if (meal.notes != null)
                                        Padding(
                                          padding: const EdgeInsets.only(
                                            top: 12,
                                          ),
                                          child: Align(
                                            alignment: Alignment.centerLeft,
                                            child: Text(
                                              "Notes: ${meal.notes}",
                                              style: const TextStyle(
                                                color: Colors.grey,
                                              ),
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _nutritionColumn(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(color: Colors.grey)),
      ],
    );
  }

  Widget _macroChip(String label, double value) {
    return Chip(
      label: Text("$label: ${value.toInt()}g"),
      backgroundColor: Colors.grey.shade200,
    );
  }

  Widget _getMealIcon(String mealType) {
    switch (mealType) {
      case "Breakfast":
        return const Icon(Icons.bedtime, color: Colors.orange);
      case "Dinner":
        return const Icon(Icons.dinner_dining, color: Colors.orange);
      case "Snack":
        return const Icon(Icons.cookie, color: Colors.orange);
      default:
        return const Icon(Icons.restaurant, color: Colors.orange);
    }
  }
}
