import 'package:flutter/material.dart';

// Challenges Detail Page
class ChallengesDetailPage extends StatelessWidget {
  const ChallengesDetailPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final challenges = [
      {'name': '30-Day Plank', 'days': '15/30', 'icon': Icons.fitness_center},
      {'name': '10K Steps Daily', 'days': '20/30', 'icon': Icons.directions_walk},
      {'name': 'Water Challenge', 'days': '25/30', 'icon': Icons.water_drop},
      {'name': 'No Sugar Week', 'days': '3/7', 'icon': Icons.cancel},
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Fitness Challenges'),
        backgroundColor: Colors.red,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: challenges.length,
        itemBuilder: (context, index) {
          final challenge = challenges[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 16),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: Colors.red.shade100,
                child: Icon(challenge['icon'] as IconData, color: Colors.red),
              ),
              title: Text(challenge['name'] as String),
              subtitle: Text('Progress: ${challenge['days']}'),
              trailing: const Icon(Icons.arrow_forward_ios),
            ),
          );
        },
      ),
    );
  }
}

// Yoga Detail Page
class YogaDetailPage extends StatelessWidget {
  const YogaDetailPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final poses = [
      {'name': 'Mountain Pose', 'duration': '2 min', 'difficulty': 'Beginner'},
      {'name': 'Downward Dog', 'duration': '3 min', 'difficulty': 'Beginner'},
      {'name': 'Warrior I', 'duration': '4 min', 'difficulty': 'Intermediate'},
      {'name': 'Tree Pose', 'duration': '3 min', 'difficulty': 'Intermediate'},
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Yoga & Meditation'),
        backgroundColor: Colors.purple,
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            color: Colors.purple.shade50,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildMeditationStat('Sessions', '45'),
                _buildMeditationStat('Minutes', '380'),
                _buildMeditationStat('Streak', '12'),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: poses.length,
              itemBuilder: (context, index) {
                final pose = poses[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: const Icon(Icons.self_improvement, color: Colors.purple),
                    title: Text(pose['name'] as String),
                    subtitle: Text('${pose['duration']} • ${pose['difficulty']}'),
                    trailing: IconButton(
                      icon: const Icon(Icons.play_circle_filled),
                      onPressed: () {},
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMeditationStat(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.purple,
          ),
        ),
        Text(label, style: const TextStyle(color: Colors.grey)),
      ],
    );
  }
}

// Sleep Detail Page
class SleepDetailPage extends StatefulWidget {
  const SleepDetailPage({Key? key}) : super(key: key);

  @override
  State<SleepDetailPage> createState() => _SleepDetailPageState();
}

class _SleepDetailPageState extends State<SleepDetailPage> {
  TimeOfDay? bedTime = const TimeOfDay(hour: 23, minute: 0);
  TimeOfDay? wakeTime = const TimeOfDay(hour: 7, minute: 0);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sleep Tracker'),
        backgroundColor: Colors.indigo,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    const Text(
                      'Average Sleep',
                      style: TextStyle(fontSize: 18, color: Colors.grey),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      '7h 32m',
                      style: TextStyle(
                        fontSize: 48,
                        fontWeight: FontWeight.bold,
                        color: Colors.indigo,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildSleepTime('Bed Time', bedTime, () async {
                          final time = await showTimePicker(
                            context: context,
                            initialTime: bedTime!,
                          );
                          if (time != null) setState(() => bedTime = time);
                        }),
                        _buildSleepTime('Wake Time', wakeTime, () async {
                          final time = await showTimePicker(
                            context: context,
                            initialTime: wakeTime!,
                          );
                          if (time != null) setState(() => wakeTime = time);
                        }),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Sleep Quality This Week',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            ...['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'].map((day) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  children: [
                    SizedBox(width: 40, child: Text(day)),
                    Expanded(
                      child: LinearProgressIndicator(
                        value: 0.7 + (day.hashCode % 30) / 100,
                        minHeight: 20,
                        backgroundColor: Colors.grey.shade200,
                        valueColor: const AlwaysStoppedAnimation(Colors.indigo),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildSleepTime(String label, TimeOfDay? time, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.indigo.shade50,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              time?.format(context) ?? '--:--',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.indigo,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Water Detail Page
class WaterDetailPage extends StatefulWidget {
  const WaterDetailPage({Key? key}) : super(key: key);

  @override
  State<WaterDetailPage> createState() => _WaterDetailPageState();
}

class _WaterDetailPageState extends State<WaterDetailPage> {
  int glassesConsumed = 5;
  final int dailyGoal = 8;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Water Intake'),
        backgroundColor: Colors.cyan,
      ),
      body: Center(
        child: Padding(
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
                child: LinearProgressIndicator(
                  value: glassesConsumed / dailyGoal,
                  minHeight: 20,
                  backgroundColor: Colors.grey.shade200,
                  valueColor: const AlwaysStoppedAnimation(Colors.cyan),
                ),
              ),
              const SizedBox(height: 40),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  FloatingActionButton(
                    heroTag: 'remove',
                    onPressed: () {
                      if (glassesConsumed > 0) {
                        setState(() => glassesConsumed--);
                      }
                    },
                    backgroundColor: Colors.red,
                    child: const Icon(Icons.remove),
                  ),
                  const SizedBox(width: 30),
                  FloatingActionButton(
                    heroTag: 'add',
                    onPressed: () {
                      setState(() => glassesConsumed++);
                    },
                    backgroundColor: Colors.cyan,
                    child: const Icon(Icons.add),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// BMI Calculator Page
class BMIDetailPage extends StatefulWidget {
  const BMIDetailPage({Key? key}) : super(key: key);

  @override
  State<BMIDetailPage> createState() => _BMIDetailPageState();
}

class _BMIDetailPageState extends State<BMIDetailPage> {
  final _heightController = TextEditingController();
  final _weightController = TextEditingController();
  double? bmi;
  String category = '';

  void calculateBMI() {
    final height = double.tryParse(_heightController.text);
    final weight = double.tryParse(_weightController.text);

    if (height != null && weight != null && height > 0) {
      setState(() {
        bmi = weight / ((height / 100) * (height / 100));
        if (bmi! < 18.5) category = 'Underweight';
        else if (bmi! < 25) category = 'Normal';
        else if (bmi! < 30) category = 'Overweight';
        else category = 'Obese';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('BMI Calculator'),
        backgroundColor: Colors.teal,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: _heightController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Height (cm)',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.height),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _weightController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Weight (kg)',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.monitor_weight),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: calculateBMI,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.teal,
                  padding: const EdgeInsets.all(16),
                ),
                child: const Text('Calculate', style: TextStyle(fontSize: 18, color: Colors.white)),
              ),
            ),
            if (bmi != null) ...[
              const SizedBox(height: 40),
              const Text('Your BMI', style: TextStyle(fontSize: 20)),
              Text(
                bmi!.toStringAsFixed(1),
                style: const TextStyle(
                  fontSize: 60,
                  fontWeight: FontWeight.bold,
                  color: Colors.teal,
                ),
              ),
              Text(
                category,
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w600),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _heightController.dispose();
    _weightController.dispose();
    super.dispose();
  }
}

// Heart Rate Page
class HeartRateDetailPage extends StatelessWidget {
  const HeartRateDetailPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Heart Rate Monitor'),
        backgroundColor: Colors.pink,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.favorite, size: 100, color: Colors.pink),
            const SizedBox(height: 20),
            const Text(
              '72',
              style: TextStyle(fontSize: 72, fontWeight: FontWeight.bold, color: Colors.pink),
            ),
            const Text('BPM', style: TextStyle(fontSize: 24, color: Colors.grey)),
            const SizedBox(height: 40),
            ElevatedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.play_arrow, color: Colors.white),
              label: const Text('Measure Now', style: TextStyle(color: Colors.white)),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.pink,
                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Step Counter Page
class StepDetailPage extends StatelessWidget {
  const StepDetailPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Step Counter'),
        backgroundColor: Colors.brown,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.directions_walk, size: 100, color: Colors.brown),
            const SizedBox(height: 20),
            const Text(
              '7,542',
              style: TextStyle(fontSize: 72, fontWeight: FontWeight.bold, color: Colors.brown),
            ),
            const Text('Steps Today', style: TextStyle(fontSize: 24, color: Colors.grey)),
            const SizedBox(height: 20),
            const Text('Goal: 10,000 steps', style: TextStyle(fontSize: 16)),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: LinearProgressIndicator(
                value: 0.75,
                minHeight: 10,
                backgroundColor: Colors.grey.shade200,
                valueColor: const AlwaysStoppedAnimation(Colors.brown),
              ),
            ),
          ],
        ),
      ),
    );
  }
}