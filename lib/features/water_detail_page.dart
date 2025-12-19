import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/firestore_service.dart';

class WaterDetailPage extends StatefulWidget {
  const WaterDetailPage({Key? key}) : super(key: key);

  @override
  State<WaterDetailPage> createState() => _WaterDetailPageState();
}

class _WaterDetailPageState extends State<WaterDetailPage> {
  final FirestoreService _firestoreService = FirestoreService();
  int glassesConsumed = 0;
  final int dailyGoal = 8;
  bool isLoading = true;
  String today = '';

  @override
  void initState() {
    super.initState();
    today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    _loadWaterIntake();
  }

  Future<void> _loadWaterIntake() async {
    setState(() => isLoading = true);
    try {
      final glasses = await _firestoreService.getWaterIntake(today);
      setState(() {
        glassesConsumed = glasses;
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
    }
  }

  Future<void> _updateWaterIntake(int glasses) async {
    try {
      await _firestoreService.saveWaterIntake(glasses: glasses);
      await _loadWaterIntake();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error saving water intake: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final percentage = dailyGoal > 0 ? (glassesConsumed / dailyGoal * 100).toInt() : 0;
    final remaining = dailyGoal - glassesConsumed;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Water Intake'),
        backgroundColor: Colors.cyan,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.cyan.shade50, Colors.white],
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
                const Icon(Icons.water_drop, size: 80, color: Colors.cyan),
                const SizedBox(height: 20),
                Text(
                  '$glassesConsumed / $dailyGoal',
                  style: const TextStyle(
                    fontSize: 48,
                    fontWeight: FontWeight.bold,
                    color: Colors.cyan,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Glasses Today',
                  style: TextStyle(fontSize: 18, color: Colors.grey),
                ),
                const SizedBox(height: 40),
                SizedBox(
                  width: double.infinity,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: glassesConsumed / dailyGoal,
                      minHeight: 20,
                      backgroundColor: Colors.grey.shade200,
                      valueColor: const AlwaysStoppedAnimation(Colors.cyan),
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
                      color: Colors.cyan.shade50,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'Drink $remaining more glass${remaining > 1 ? 'es' : ''} to reach your goal!',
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
                        Icon(Icons.check_circle, color: Colors.green),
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
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    FloatingActionButton(
                      heroTag: 'remove',
                      onPressed: () async {
                        if (glassesConsumed > 0) {
                          await _updateWaterIntake(glassesConsumed - 1);
                        }
                      },
                      backgroundColor: Colors.red,
                      child: const Icon(Icons.remove),
                    ),
                    const SizedBox(width: 30),
                    FloatingActionButton(
                      heroTag: 'add',
                      onPressed: () async {
                        await _updateWaterIntake(glassesConsumed + 1);
                        if (glassesConsumed + 1 == dailyGoal) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Congratulations! Daily goal achieved! 🎉'),
                              backgroundColor: Colors.green,
                            ),
                          );
                        }
                      },
                      backgroundColor: Colors.cyan,
                      child: const Icon(Icons.add),
                    ),
                  ],
                ),
                const SizedBox(height: 40),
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
                          'Benefits of Staying Hydrated',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _buildBenefit('💧', 'Improves energy levels'),
                        _buildBenefit('🧠', 'Boosts brain function'),
                        _buildBenefit('💪', 'Enhances physical performance'),
                        _buildBenefit('🌟', 'Promotes healthy skin'),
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

  Widget _buildBenefit(String emoji, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 20)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }
}