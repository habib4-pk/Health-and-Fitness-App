import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/firestore_service.dart';

class StepDetailPage extends StatefulWidget {
  const StepDetailPage({Key? key}) : super(key: key);

  @override
  State<StepDetailPage> createState() => _StepDetailPageState();
}

class _StepDetailPageState extends State<StepDetailPage> {
  final FirestoreService _firestoreService = FirestoreService();
  int currentSteps = 0;
  final int dailyGoal = 10000;
  bool isLoading = true;
  Map<String, int> weeklySteps = {};
  String today = '';

  @override
  void initState() {
    super.initState();
    today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    _loadSteps();
  }

  Future<void> _loadSteps() async {
    setState(() => isLoading = true);
    try {
      final steps = await _firestoreService.getSteps(today);
      final weekly = await _firestoreService.getWeeklySteps();
      setState(() {
        currentSteps = steps;
        weeklySteps = weekly;
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
    }
  }

  Future<void> _updateSteps(int newSteps) async {
    try {
      await _firestoreService.saveSteps(steps: newSteps);
      await _loadSteps();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error saving steps: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final percentage = dailyGoal > 0 ? (currentSteps / dailyGoal * 100).toInt() : 0;
    final remaining = dailyGoal - currentSteps;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Step Counter'),
        backgroundColor: Colors.brown,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showAddStepsDialog(),
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.brown.shade50, Colors.white],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(30),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.directions_walk,
                  size: 100,
                  color: Colors.brown,
                ),
                const SizedBox(height: 20),
                Text(
                  currentSteps.toString(),
                  style: const TextStyle(
                    fontSize: 72,
                    fontWeight: FontWeight.bold,
                    color: Colors.brown,
                  ),
                ),
                const Text(
                  'Steps Today',
                  style: TextStyle(fontSize: 24, color: Colors.grey),
                ),
                const SizedBox(height: 20),
                Text(
                  'Goal: ${dailyGoal.toString()} steps',
                  style: const TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 20),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: currentSteps / dailyGoal,
                      minHeight: 20,
                      backgroundColor: Colors.grey.shade200,
                      valueColor: const AlwaysStoppedAnimation(Colors.brown),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  '$percentage% Complete',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 40),
                if (remaining > 0)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.brown.shade50,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '$remaining more steps to reach your goal!',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  )
                else
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.green.shade50,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.emoji_events, color: Colors.green),
                        SizedBox(width: 8),
                        Text(
                          'Goal Achieved! 🎉',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.green,
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 40),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildStatCard(
                      'Distance',
                      '${(currentSteps * 0.000762).toStringAsFixed(2)} km',
                      Icons.straighten,
                    ),
                    _buildStatCard(
                      'Calories',
                      '${(currentSteps * 0.04).toInt()} cal',
                      Icons.local_fire_department,
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'This Week',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _buildWeekDay('Mon', weeklySteps.values.length > 0 ? weeklySteps.values.elementAt(0) : 0),
                        _buildWeekDay('Tue', weeklySteps.values.length > 1 ? weeklySteps.values.elementAt(1) : 0),
                        _buildWeekDay('Wed', weeklySteps.values.length > 2 ? weeklySteps.values.elementAt(2) : 0),
                        _buildWeekDay('Thu', weeklySteps.values.length > 3 ? weeklySteps.values.elementAt(3) : 0),
                        _buildWeekDay('Fri', weeklySteps.values.length > 4 ? weeklySteps.values.elementAt(4) : 0),
                        _buildWeekDay('Sat', weeklySteps.values.length > 5 ? weeklySteps.values.elementAt(5) : 0),
                        _buildWeekDay('Sun', weeklySteps.values.length > 6 ? weeklySteps.values.elementAt(6) : 0),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Container(
        width: 150,
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, color: Colors.brown, size: 32),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.brown,
              ),
            ),
            Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWeekDay(String day, int steps) {
    final progress = dailyGoal > 0 ? (steps / dailyGoal).clamp(0.0, 1.0) : 0.0;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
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
                minHeight: 16,
                backgroundColor: Colors.grey.shade200,
                valueColor: AlwaysStoppedAnimation<Color>(
                  progress >= 1.0 ? Colors.green : Colors.brown,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          SizedBox(
            width: 50,
            child: Text(
              steps.toString(),
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showAddStepsDialog() {
    final stepsController = TextEditingController(text: currentSteps.toString());
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Update Steps'),
        content: TextField(
          controller: stepsController,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Steps',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final steps = int.tryParse(stepsController.text) ?? 0;
              if (steps >= 0) {
                Navigator.pop(context);
                await _updateSteps(steps);
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Steps updated'),
                      backgroundColor: Colors.green,
                    ),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.brown),
            child: const Text('Update', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}