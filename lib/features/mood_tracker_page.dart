import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/firestore_service.dart';

class MoodTrackerPage extends StatefulWidget {
  const MoodTrackerPage({Key? key}) : super(key: key);

  @override
  State<MoodTrackerPage> createState() => _MoodTrackerPageState();
}

class _MoodTrackerPageState extends State<MoodTrackerPage> {
  final FirestoreService _firestoreService = FirestoreService();
  String? selectedMood;
  final List<Map<String, dynamic>> moods = [
    {'emoji': '😄', 'label': 'Great', 'color': Colors.green},
    {'emoji': '😊', 'label': 'Good', 'color': Colors.lightGreen},
    {'emoji': '😐', 'label': 'Okay', 'color': Colors.amber},
    {'emoji': '😟', 'label': 'Bad', 'color': Colors.orange},
    {'emoji': '😢', 'label': 'Terrible', 'color': Colors.red},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mood Tracker'),
        backgroundColor: Colors.amber,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.amber.shade200, Colors.amber.shade400],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                children: [
                  const Text(
                    'How are you feeling today?',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Wrap(
                    spacing: 16,
                    runSpacing: 16,
                    alignment: WrapAlignment.center,
                    children: moods.map((mood) {
                      final isSelected = selectedMood == mood['label'];
                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            selectedMood = mood['label'] as String;
                          });
                          _showNoteDialog(context, mood['label'] as String);
                        },
                        child: Container(
                          width: 60,
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? Colors.white
                                : Colors.white.withOpacity(0.3),
                            shape: BoxShape.circle,
                            boxShadow: isSelected
                                ? [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.2),
                                blurRadius: 8,
                                offset: const Offset(0, 4),
                              )
                            ]
                                : [],
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                mood['emoji'] as String,
                                style: TextStyle(
                                  fontSize: isSelected ? 32 : 28,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 16,
                    alignment: WrapAlignment.center,
                    children: moods.map((mood) {
                      return Text(
                        mood['label'] as String,
                        style: TextStyle(
                          fontSize: 12,
                          color: selectedMood == mood['label']
                              ? Colors.white
                              : Colors.white70,
                          fontWeight: selectedMood == mood['label']
                              ? FontWeight.bold
                              : FontWeight.normal,
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const Padding(
              padding: EdgeInsets.all(16),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Mood History',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            StreamBuilder<List<Map<String, dynamic>>>(
              stream: _firestoreService.getMoodHistory(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Text('Error: ${snapshot.error}'),
                  );
                }

                final moodHistory = snapshot.data ?? [];

                if (moodHistory.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.all(32.0),
                    child: Column(
                      children: [
                        Icon(Icons.sentiment_neutral, size: 64, color: Colors.grey.shade400),
                        const SizedBox(height: 16),
                        Text(
                          'No mood history yet',
                          style: TextStyle(color: Colors.grey.shade600),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: moodHistory.length,
                  itemBuilder: (context, index) {
                    final entry = moodHistory[index];
                    final date = entry['date'] as String? ?? '';
                    final mood = entry['mood'] as String? ?? '😐';
                    final note = entry['note'] as String? ?? '';
                    
                    // Format date for display
                    String displayDate = date;
                    try {
                      final parsedDate = DateFormat('yyyy-MM-dd').parse(date);
                      final now = DateTime.now();
                      final today = DateTime(now.year, now.month, now.day);
                      final entryDay = DateTime(parsedDate.year, parsedDate.month, parsedDate.day);
                      final difference = today.difference(entryDay).inDays;
                      
                      if (difference == 0) {
                        displayDate = 'Today';
                      } else if (difference == 1) {
                        displayDate = 'Yesterday';
                      } else if (difference < 7) {
                        displayDate = '$difference days ago';
                      } else {
                        displayDate = DateFormat('MMM dd, yyyy').format(parsedDate);
                      }
                    } catch (e) {
                      // Keep original date if parsing fails
                    }

                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.amber.shade100,
                          child: Text(
                            mood,
                            style: const TextStyle(fontSize: 24),
                          ),
                        ),
                        title: Text(displayDate),
                        subtitle: Text(note.isEmpty ? 'No note' : note),
                      ),
                    );
                  },
                );
              },
            ),
            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }

  void _showNoteDialog(BuildContext context, String mood) {
    final noteController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Feeling $mood'),
        content: TextField(
          controller: noteController,
          maxLines: 3,
          decoration: const InputDecoration(
            labelText: 'Add a note (optional)',
            border: OutlineInputBorder(),
            hintText: 'What made you feel this way?',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                await _firestoreService.saveMoodEntry(
                  mood: mood,
                  note: noteController.text.trim(),
                );
                Navigator.pop(context);
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Mood logged: $mood'),
                      backgroundColor: Colors.green,
                    ),
                  );
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Error saving mood: $e'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.amber),
            child: const Text('Save', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}