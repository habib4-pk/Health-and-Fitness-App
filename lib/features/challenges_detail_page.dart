import 'package:flutter/material.dart';

class ChallengesDetailPage extends StatelessWidget {
  const ChallengesDetailPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final challenges = [
      {'name': '30-Day Plank Challenge', 'days': '15/30', 'icon': Icons.fitness_center, 'progress': 0.5},
      {'name': '10K Steps Daily', 'days': '20/30', 'icon': Icons.directions_walk, 'progress': 0.67},
      {'name': 'Water Challenge', 'days': '25/30', 'icon': Icons.water_drop, 'progress': 0.83},
      {'name': 'No Sugar Week', 'days': '3/7', 'icon': Icons.cancel, 'progress': 0.43},
      {'name': '100 Push-ups', 'days': '8/30', 'icon': Icons.fitness_center, 'progress': 0.27},
      {'name': 'Meditation Streak', 'days': '12/21', 'icon': Icons.self_improvement, 'progress': 0.57},
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Fitness Challenges'),
        backgroundColor: Colors.red,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.red.shade50, Colors.white],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: challenges.length,
          itemBuilder: (context, index) {
            final challenge = challenges[index];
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
                        CircleAvatar(
                          radius: 30,
                          backgroundColor: Colors.red.shade100,
                          child: Icon(
                            challenge['icon'] as IconData,
                            color: Colors.red,
                            size: 30,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                challenge['name'] as String,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Progress: ${challenge['days']}',
                                style: TextStyle(
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.arrow_forward_ios, size: 16),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: LinearProgressIndicator(
                        value: challenge['progress'] as double,
                        minHeight: 8,
                        backgroundColor: Colors.grey.shade200,
                        valueColor: const AlwaysStoppedAnimation<Color>(Colors.red),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Join new challenge coming soon!')),
          );
        },
        backgroundColor: Colors.red,
        icon: const Icon(Icons.add),
        label: const Text('Join Challenge'),
      ),
    );
  }
}