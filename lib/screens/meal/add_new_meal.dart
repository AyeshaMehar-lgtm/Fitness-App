import 'package:fitness_app/models/meal_model.dart';
import 'package:fitness_app/screens/auth/home_screen.dart';
import 'package:fitness_app/screens/meal/meal_tracking_screen.dart';
import 'package:fitness_app/services/meal_service.dart';
import 'package:fitness_app/widgets/custom_textfield.dart';
import 'package:fitness_app/widgets/meal_card.dart';
import 'package:flutter/material.dart';

class AddNewMeal extends StatefulWidget {
  const AddNewMeal({super.key});

  @override
  State<AddNewMeal> createState() => _AddNewMealState();
}

class _AddNewMealState extends State<AddNewMeal> {
  final MealService _mealService = MealService();
  final TextEditingController _mealNameController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();

  int selectedMeal = 1;
  double protein = 20;
  double carbs = 22;
  double fats = 15;
  int selectedInputOption = 0;
  bool isLoading = false;

  void updateMacrosByMeal(int mealIndex) {
    setState(() {
      selectedMeal = mealIndex;

      if (mealIndex == 0) {
        protein = 25;
        carbs = 20;
        fats = 10;
      } else if (mealIndex == 1) {
        protein = 30;
        carbs = 15;
        fats = 20;
      } else {
        protein = 15;
        carbs = 25;
        fats = 12;
      }
    });
  }

  String getMealType() {
    switch (selectedMeal) {
      case 0:
        return "Breakfast";
      case 1:
        return "Dinner";
      case 2:
        return "Snack";
      default:
        return "Dinner";
    }
  }

  Future<void> _saveMeal() async {
    String mealName = _mealNameController.text.trim();

    if (mealName.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Please enter meal name")));
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      MealModel meal = MealModel(
        userId: _mealService.getCurrentUserId()!,
        mealName: mealName,
        mealType: getMealType(),
        date: DateTime.now(),
        protein: protein,
        carbs: carbs,
        fats: fats,
        calories: ((protein * 4) + (carbs * 4) + (fats * 9)).round(),
        notes: _notesController.text.isEmpty ? null : _notesController.text,
      );

      await _mealService.addMeal(meal);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Meal added successfully!"),
            backgroundColor: Colors.green,
          ),
        );

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const MealTrackingScreen()),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Error: $e")));
      }
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isKeyboardOpen = MediaQuery.of(context).viewInsets.bottom > 0;

    return Scaffold(
      backgroundColor: Colors.white,
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: const BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.vertical(
                    bottom: Radius.circular(30),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        GestureDetector(
                          onTap: () {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const HomeScreen(),
                              ),
                            );
                          },
                          child: const Icon(
                            Icons.arrow_back_ios,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Text(
                          "Add New Meal",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () =>
                                setState(() => selectedInputOption = 0),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 15),
                              decoration: BoxDecoration(
                                color: selectedInputOption == 0
                                    ? Colors.white70
                                    : Colors.grey[800],
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Center(
                                child: Text(
                                  "Manual",
                                  style: TextStyle(
                                    color: selectedInputOption == 0
                                        ? Colors.black
                                        : Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: GestureDetector(
                            onTap: () {
                              // Show info that AI scan is coming soon
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text("AI Scan feature coming soon!"),
                                ),
                              );
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 15),
                              decoration: BoxDecoration(
                                color: selectedInputOption == 1
                                    ? Colors.white70
                                    : Colors.grey[800],
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Center(
                                child: Text(
                                  "AI Scan",
                                  style: TextStyle(
                                    color: selectedInputOption == 1
                                        ? Colors.black
                                        : Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Meal Name",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(height: 5),
                    CustomTextField(
                      controller: _mealNameController,
                      hintText: "Enter your meal name...",
                      icon: Icons.restaurant,
                    ),

                    const SizedBox(height: 15),

                    const Text(
                      "Meal Type",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(height: 8),

                    Row(
                      children: [
                        Expanded(
                          child: MealCard(
                            title: "Breakfast",
                            selected: selectedMeal == 0,
                            onTap: () => updateMacrosByMeal(0),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: MealCard(
                            title: "Dinner",
                            selected: selectedMeal == 1,
                            onTap: () => updateMacrosByMeal(1),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: MealCard(
                            title: "Snack",
                            selected: selectedMeal == 2,
                            onTap: () => updateMacrosByMeal(2),
                          ),
                        ),
                      ],
                    ),

                    if (!isKeyboardOpen) ...[
                      const SizedBox(height: 10),
                      buildSlider(
                        "Total Protein",
                        protein,
                        (value) => setState(() => protein = value),
                      ),
                      buildSlider(
                        "Total Carbs",
                        carbs,
                        (value) => setState(() => carbs = value),
                      ),
                      buildSlider(
                        "Total Fats",
                        fats,
                        (value) => setState(() => fats = value),
                      ),
                      const SizedBox(height: 10),

                      // Show total calories
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.orange.shade50,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.orange.shade200),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              "Total Calories",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            Text(
                              "${((protein * 4) + (carbs * 4) + (fats * 9)).round()} kcal",
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                                color: Colors.orange,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 10),

                      // Optional notes
                      const Text(
                        "Notes (Optional)",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                      const SizedBox(height: 10),
                      CustomTextField(
                        controller: _notesController,
                        hintText: "Add any notes...",
                        icon: Icons.note,
                      ),
                      const SizedBox(height: 15),

                      SizedBox(
                        height: 55,
                        width: .infinity,
                        child: ElevatedButton(
                          onPressed: isLoading ? null : _saveMeal,
                          style: ButtonStyle(
                            backgroundColor: WidgetStatePropertyAll(
                              Colors.black,
                            ),
                            foregroundColor: WidgetStatePropertyAll(
                              Colors.white,
                            ),
                          ),
                          child: Text(isLoading ? "Saving..." : "Continue"),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildSlider(String title, double value, Function(double) onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "$title (${value.toInt()}g)",
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        const SizedBox(height: 5),
        Slider(
          value: value,
          min: 0,
          max: 50,
          divisions: 50,
          activeColor: Colors.orange,
          onChanged: onChanged,
        ),
        Row(
          children: const [
            Expanded(
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "0g",
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ),
            ),
            Expanded(
              child: Align(
                alignment: Alignment.center,
                child: Text(
                  "25g",
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ),
            ),
            Expanded(
              child: Align(
                alignment: Alignment.centerRight,
                child: Text(
                  "50g",
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
      ],
    );
  }
}
