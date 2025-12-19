import 'package:flutter/material.dart';
import '../services/firestore_service.dart';

class ProgressDetailPage extends StatefulWidget {
  const ProgressDetailPage({Key? key}) : super(key: key);

  @override
  State<ProgressDetailPage> createState() => _ProgressDetailPageState();
}

class _ProgressDetailPageState extends State<ProgressDetailPage> {
  final FirestoreService _firestoreService = FirestoreService();
  Map<String, dynamic> progressData = {};
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProgressData();
  }

  Future<void> _loadProgressData() async {
    setState(() => isLoading = true);
    try {
      final data = await _firestoreService.getProgressData();
      setState(() {
        progressData = data;
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('My Progress'),
          backgroundColor: Colors.blue,
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final weight = progressData['weight'] ?? 0;
    final streak = progressData['streak'] ?? 0;
    final totalCalories = progressData['totalCalories'] ?? 0;
    final activeMinutes = progressData['activeMinutes'] ?? 0;
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Progress'),
        backgroundColor: Colors.blue,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.blue.shade50, Colors.white],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildStatCard(
                'Weight Progress',
                weight > 0 ? '$weight kg' : 'Not set',
                'Current weight',
                Icons.trending_down,
                Colors.green,
                0.75,
              ),
              _buildStatCard(
                'Workout Streak',
                '$streak days',
                'Keep it up!',
                Icons.local_fire_department,
                Colors.orange,
                (streak / 30).clamp(0.0, 1.0),
              ),
              _buildStatCard(
                'Calories Burned',
                totalCalories.toString(),
                'This week',
                Icons.whatshot,
                Colors.red,
                (totalCalories / 10000).clamp(0.0, 1.0),
              ),
              _buildStatCard(
                'Active Minutes',
                '$activeMinutes mins',
                'This week',
                Icons.timer,
                Colors.purple,
                (activeMinutes / 500).clamp(0.0, 1.0),
              ),
              const SizedBox(height: 20),
              const Text(
                'Weekly Activity',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      _buildDayProgress('Mon', 0.8),
                      _buildDayProgress('Tue', 0.6),
                      _buildDayProgress('Wed', 0.9),
                      _buildDayProgress('Thu', 0.5),
                      _buildDayProgress('Fri', 0.7),
                      _buildDayProgress('Sat', 0.4),
                      _buildDayProgress('Sun', 0.3),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Achievements',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildAchievement('🔥', 'Week Streak', Colors.orange),
                  _buildAchievement('💪', 'Strong', Colors.blue),
                  _buildAchievement('🏃', 'Runner', Colors.green),
                  _buildAchievement('⭐', 'Star', Colors.amber),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard(
      String title,
      String value,
      String subtitle,
      IconData icon,
      Color color,
      double progress,
      ) {
    return Card(
      elevation: 4,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: color, size: 28),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      Text(
                        value,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 8,
                backgroundColor: Colors.grey.shade200,
                valueColor: AlwaysStoppedAnimation<Color>(color),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDayProgress(String day, double progress) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          SizedBox(
            width: 40,
            child: Text(
              day,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 20,
                backgroundColor: Colors.grey.shade200,
                valueColor: const AlwaysStoppedAnimation<Color>(Colors.blue),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Text(
            '${(progress * 100).toInt()}%',
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  Widget _buildAchievement(String emoji, String title, Color color) {
    return Column(
      children: [
        Container(
          width: 70,
          height: 70,
          decoration: BoxDecoration(
            color: color.withOpacity(0.2),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              emoji,
              style: const TextStyle(fontSize: 32),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}