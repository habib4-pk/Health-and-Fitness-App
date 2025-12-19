import 'package:flutter/material.dart';

class YogaDetailPage extends StatelessWidget {
  const YogaDetailPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final poses = [
      {'name': 'Mountain Pose', 'duration': '2 min', 'difficulty': 'Beginner', 'icon': Icons.terrain},
      {'name': 'Downward Dog', 'duration': '3 min', 'difficulty': 'Beginner', 'icon': Icons.pets},
      {'name': 'Warrior I', 'duration': '4 min', 'difficulty': 'Intermediate', 'icon': Icons.sports_martial_arts},
      {'name': 'Tree Pose', 'duration': '3 min', 'difficulty': 'Intermediate', 'icon': Icons.park},
      {'name': 'Child\'s Pose', 'duration': '2 min', 'difficulty': 'Beginner', 'icon': Icons.bedtime},
      {'name': 'Cobra Pose', 'duration': '3 min', 'difficulty': 'Intermediate', 'icon': Icons.water},
    ];

    final meditations = [
      {'name': 'Morning Meditation', 'duration': '10 min'},
      {'name': 'Breathing Exercise', 'duration': '5 min'},
      {'name': 'Body Scan', 'duration': '15 min'},
      {'name': 'Sleep Meditation', 'duration': '20 min'},
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Yoga & Meditation'),
        backgroundColor: Colors.purple,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.purple.shade50, Colors.white],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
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
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'Yoga Poses',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: poses.length,
                itemBuilder: (context, index) {
                  final pose = poses[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: Colors.purple.shade100,
                        child: Icon(
                          pose['icon'] as IconData,
                          color: Colors.purple,
                        ),
                      ),
                      title: Text(pose['name'] as String),
                      subtitle: Text('${pose['duration']} • ${pose['difficulty']}'),
                      trailing: IconButton(
                        icon: const Icon(Icons.play_circle_filled, color: Colors.purple),
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Starting ${pose['name']}...')),
                          );
                        },
                      ),
                    ),
                  );
                },
              ),
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'Guided Meditations',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: meditations.length,
                itemBuilder: (context, index) {
                  final meditation = meditations[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ListTile(
                      leading: const CircleAvatar(
                        backgroundColor: Colors.purple,
                        child: Icon(Icons.spa, color: Colors.white),
                      ),
                      title: Text(meditation['name'] as String),
                      subtitle: Text(meditation['duration'] as String),
                      trailing: IconButton(
                        icon: const Icon(Icons.play_arrow, color: Colors.purple),
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Starting ${meditation['name']}...')),
                          );
                        },
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 80),
            ],
          ),
        ),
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