import 'package:fitness_app/models/user_model.dart';
import 'package:fitness_app/models/workout_model.dart';
import 'package:fitness_app/screens/activity/add_new_workout.dart';
import 'package:fitness_app/services/user_service.dart';
import 'package:fitness_app/services/workout_service.dart';
import 'package:flutter/material.dart';

class ActivityScreen extends StatefulWidget {
  const ActivityScreen({super.key});

  @override
  State<ActivityScreen> createState() => _ActivityScreenState();
}

class _ActivityScreenState extends State<ActivityScreen> {
  final WorkoutService _workoutService = WorkoutService();
  final UserService _userService = UserService();

  bool isWeekly = true;
  int selectedIndex = -1;
  bool isLoading = true;

  List<double> weeklyData = [70, 95, 85, 65, 75, 90, 70];
  List<double> monthlyData = [80, 88, 92, 70, 85, 95, 78];
  List<String> days = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"];

  UserModel? userProfile;
  Map<String, dynamic> userStats = {};

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      isLoading = true;
    });

    try {
      userProfile = await _userService.getUserProfile();

      userStats = await _workoutService.getUserStats();

      // Load actual workout data for the graph
      List<double> realWeeklyData = await _workoutService
          .getWeeklyWorkoutData();

      setState(() {
        weeklyData = realWeeklyData;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
      });
    }
  }

  void _showAddWorkoutSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.9,
        maxChildSize: 0.95,
        minChildSize: 0.5,
        builder: (_, controller) => AddWorkoutScreen(
          onWorkoutAdded: () {
            _loadData(); // Refresh data when workout is added
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    List<double> currentData = isWeekly ? weeklyData : monthlyData;

    return Scaffold(
      backgroundColor: const Color(0xfff5f5f5),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddWorkoutSheet,
        backgroundColor: Colors.orange,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  height: 220,
                  decoration: const BoxDecoration(
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(30),
                      bottomRight: Radius.circular(30),
                    ),
                    image: DecorationImage(
                      image: AssetImage("assets/images/profile_img.png"),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                Positioned(
                  bottom: -40,
                  left: 0,
                  right: 0,
                  child: CircleAvatar(
                    radius: 45,
                    backgroundColor: Colors.white,
                    child: const CircleAvatar(
                      radius: 40,
                      backgroundImage: AssetImage("assets/images/profile2.png"),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 50),

            Text(
              userProfile?.name ?? "Fitness User",
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 6),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  userProfile?.gender ?? "Member",
                  style: const TextStyle(color: Colors.grey),
                ),
                const SizedBox(width: 15),
                const Text(
                  "Active Member",
                  style: TextStyle(color: Colors.grey),
                ),
              ],
            ),

            const SizedBox(height: 25),

            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                boxShadow: const [
                  BoxShadow(color: Colors.black12, blurRadius: 10),
                ],
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: const [
                          Icon(
                            Icons.local_fire_department,
                            color: Colors.orange,
                          ),
                          SizedBox(width: 8),
                          Text(
                            "Weekly Activity",
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            isWeekly = !isWeekly;
                          });
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade200,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(isWeekly ? "Weekly" : "Monthly"),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: List.generate(
                      currentData.length,
                      (index) => _bar(currentData[index], days[index], index),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Expanded(
                    child: _infoCard(
                      Icons.fitness_center,
                      "${userStats['totalWorkouts'] ?? 0}",
                      "Workouts",
                      Colors.orange,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _infoCard(
                      Icons.local_fire_department,
                      "${userStats['totalCalories'] ?? 0}",
                      "Calories",
                      Colors.red,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _infoCard(
                      Icons.timer,
                      "${userStats['totalDuration'] ?? 0}min",
                      "Duration",
                      Colors.blue,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            // Add a recent workouts section
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Recent Workouts",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  _buildRecentWorkouts(),
                ],
              ),
            ),

            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentWorkouts() {
    return FutureBuilder<List<WorkoutModel>>(
      future: _workoutService.getWorkoutsForDateRange(
        DateTime.now().subtract(const Duration(days: 7)),
        DateTime.now(),
      ),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  const Icon(
                    Icons.fitness_center,
                    size: 50,
                    color: Colors.grey,
                  ),
                  const SizedBox(height: 10),
                  const Text("No workouts yet"),
                  const SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: _showAddWorkoutSheet,
                    child: const Text("Add Your First Workout"),
                  ),
                ],
              ),
            ),
          );
        }

        List<WorkoutModel> workouts = snapshot.data!.take(3).toList();

        return Column(
          children: workouts.map((workout) {
            return Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                leading: const Icon(Icons.fitness_center, color: Colors.orange),
                title: Text(workout.exerciseName),
                subtitle: Text(
                  "${workout.sets} sets × ${workout.reps} reps • ${workout.weight}kg",
                ),
                trailing: Text("${workout.caloriesBurned} cal"),
              ),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _bar(double value, String day, int index) {
    bool highlight = selectedIndex == index;

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedIndex = index;
        });
      },
      child: Column(
        children: [
          if (highlight)
            Container(
              padding: const EdgeInsets.all(4),
              decoration: const BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.all(Radius.circular(6)),
              ),
              child: Text(
                value.toInt().toString(),
                style: const TextStyle(color: Colors.white, fontSize: 10),
              ),
            ),
          const SizedBox(height: 6),
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            width: 10,
            height: value.clamp(20.0, 150.0),
            decoration: BoxDecoration(
              color: highlight ? Colors.black : Colors.grey.shade300,
              borderRadius: BorderRadius.circular(6),
            ),
          ),
          const SizedBox(height: 6),
          Text(day, style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
  }

  Widget _infoCard(IconData icon, String title, String subtitle, Color color) {
    return GestureDetector(
      onTap: () {},
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 8)],
        ),

        child: Column(
          children: [
            Icon(icon, color: color),

            const SizedBox(height: 10),

            Text(
              title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 4),

            Text(
              subtitle,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}
