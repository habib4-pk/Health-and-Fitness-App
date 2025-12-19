import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../features/workout_detail_page.dart';
import '../features/nutrition_detail_page.dart';
import '../features/progress_detail_page.dart';
import '../features/challenges_detail_page.dart';
import '../features/yoga_detail_page.dart';
import '../features/sleep_detail_page.dart';
import '../features/water_detail_page.dart';
import '../features/bmi_detail_page.dart';
import '../features/heart_rate_detail_page.dart';
import '../features/step_detail_page.dart';
import '../features/calorie_tracker_page.dart';
import '../features/mood_tracker_page.dart';

class HomeContent extends StatelessWidget {
  const HomeContent({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final userName = user?.displayName?.split(' ').first ?? 'User';

    final List<Map<String, dynamic>> features = [
      {
        'title': 'Workout Plans',
        'icon': Icons.fitness_center,
        'color': Colors.orange,
        'page': const WorkoutDetailPage()
      },
      {
        'title': 'Nutrition',
        'icon': Icons.restaurant_menu,
        'color': Colors.green,
        'page': const NutritionDetailPage()
      },
      {
        'title': 'Progress',
        'icon': Icons.trending_up,
        'color': Colors.blue,
        'page': const ProgressDetailPage()
      },
      {
        'title': 'Challenges',
        'icon': Icons.emoji_events,
        'color': Colors.red,
        'page': const ChallengesDetailPage()
      },
      {
        'title': 'Yoga & Meditation',
        'icon': Icons.self_improvement,
        'color': Colors.purple,
        'page': const YogaDetailPage()
      },
      {
        'title': 'Sleep Tracker',
        'icon': Icons.bedtime,
        'color': Colors.indigo,
        'page': const SleepDetailPage()
      },
      {
        'title': 'Water Intake',
        'icon': Icons.water_drop,
        'color': Colors.cyan,
        'page': const WaterDetailPage()
      },
      {
        'title': 'BMI Calculator',
        'icon': Icons.calculate,
        'color': Colors.teal,
        'page': const BMIDetailPage()
      },
      {
        'title': 'Heart Rate',
        'icon': Icons.favorite,
        'color': Colors.pink,
        'page': const HeartRateDetailPage()
      },
      {
        'title': 'Step Counter',
        'icon': Icons.directions_walk,
        'color': Colors.brown,
        'page': const StepDetailPage()
      },
      {
        'title': 'Calorie Tracker',
        'icon': Icons.local_fire_department,
        'color': Colors.deepOrange,
        'page': const CalorieTrackerPage()
      },
      {
        'title': 'Mood Tracker',
        'icon': Icons.sentiment_satisfied_alt,
        'color': Colors.amber,
        'page': const MoodTrackerPage()
      },
    ];

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFF3E5F5), Color(0xFFE3F2FD)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: SafeArea(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.purple, Colors.blue],
                ),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      const Icon(Icons.fitness_center,
                          color: Colors.white, size: 32),
                      const SizedBox(width: 10),
                      const Text(
                        'EverFit+',
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const Spacer(),
                      CircleAvatar(
                        backgroundColor: Colors.white.withOpacity(0.3),
                        child: Text(
                          userName[0].toUpperCase(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Welcome back, $userName!',
                      style: const TextStyle(
                        fontSize: 18,
                        color: Colors.white70,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.all(16),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 0.95,
                ),
                itemCount: features.length,
                itemBuilder: (ctx, i) {
                  final f = features[i];
                  return GestureDetector(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => f['page'] as Widget),
                    ),
                    child: Card(
                      elevation: 8,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          gradient: LinearGradient(
                            colors: [
                              (f['color'] as Color).withOpacity(0.1),
                              Colors.white,
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CircleAvatar(
                              radius: 40,
                              backgroundColor: f['color'] as Color,
                              child: Icon(
                                f['icon'] as IconData,
                                size: 44,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 8),
                              child: Text(
                                f['title'] as String,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}