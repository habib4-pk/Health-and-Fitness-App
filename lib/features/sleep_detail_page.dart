import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/firestore_service.dart';

class SleepDetailPage extends StatefulWidget {
  const SleepDetailPage({Key? key}) : super(key: key);

  @override
  State<SleepDetailPage> createState() => _SleepDetailPageState();
}

class _SleepDetailPageState extends State<SleepDetailPage> {
  final FirestoreService _firestoreService = FirestoreService();
  TimeOfDay? bedTime = const TimeOfDay(hour: 23, minute: 0);
  TimeOfDay? wakeTime = const TimeOfDay(hour: 7, minute: 0);
  Map<String, Map<String, dynamic>> weeklySleep = {};
  bool isLoading = true;
  String today = '';

  @override
  void initState() {
    super.initState();
    today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    _loadSleepData();
  }

  Future<void> _loadSleepData() async {
    setState(() => isLoading = true);
    try {
      final weekly = await _firestoreService.getWeeklySleep();
      final todayData = await _firestoreService.getSleepData(today);
      
      if (todayData != null) {
        try {
          final bedTimeStr = todayData['bedTime'] as String? ?? '';
          final wakeTimeStr = todayData['wakeTime'] as String? ?? '';
          if (bedTimeStr.isNotEmpty) {
            final bedParts = bedTimeStr.split(':');
            bedTime = TimeOfDay(hour: int.parse(bedParts[0]), minute: int.parse(bedParts[1]));
          }
          if (wakeTimeStr.isNotEmpty) {
            final wakeParts = wakeTimeStr.split(':');
            wakeTime = TimeOfDay(hour: int.parse(wakeParts[0]), minute: int.parse(wakeParts[1]));
          }
        } catch (e) {
          // Keep default times if parsing fails
        }
      }
      
      setState(() {
        weeklySleep = weekly;
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
    }
  }

  Future<void> _saveSleepData() async {
    if (bedTime == null || wakeTime == null) return;

    try {
      final bedTimeStr = '${bedTime!.hour.toString().padLeft(2, '0')}:${bedTime!.minute.toString().padLeft(2, '0')}';
      final wakeTimeStr = '${wakeTime!.hour.toString().padLeft(2, '0')}:${wakeTime!.minute.toString().padLeft(2, '0')}';
      
      // Calculate duration
      final bedDateTime = DateTime(2024, 1, 1, bedTime!.hour, bedTime!.minute);
      final wakeDateTime = DateTime(2024, 1, 1, wakeTime!.hour, wakeTime!.minute);
      var duration = wakeDateTime.difference(bedDateTime).inHours.toDouble();
      if (duration < 0) duration += 24; // Handle overnight sleep
      duration += (wakeDateTime.difference(bedDateTime).inMinutes % 60) / 60;

      await _firestoreService.saveSleepData(
        bedTime: bedTimeStr,
        wakeTime: wakeTimeStr,
        duration: duration,
      );
      
      await _loadSleepData();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Sleep data saved'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error saving sleep data: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sleep Tracker'),
        backgroundColor: Colors.indigo,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.indigo.shade50, Colors.white],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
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
                            if (time != null) {
                              setState(() => bedTime = time);
                              _saveSleepData();
                            }
                          }),
                          _buildSleepTime('Wake Time', wakeTime, () async {
                            final time = await showTimePicker(
                              context: context,
                              initialTime: wakeTime!,
                            );
                            if (time != null) {
                              setState(() => wakeTime = time);
                              _saveSleepData();
                            }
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
              Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      _buildDayProgress('Mon', weeklySleep.values.length > 0 ? (weeklySleep.values.elementAt(0)['duration'] ?? 0.0) / 8.0 : 0.0, weeklySleep.values.length > 0 ? '${(weeklySleep.values.elementAt(0)['duration'] ?? 0.0).toStringAsFixed(1)}h' : '0h'),
                      _buildDayProgress('Tue', weeklySleep.values.length > 1 ? (weeklySleep.values.elementAt(1)['duration'] ?? 0.0) / 8.0 : 0.0, weeklySleep.values.length > 1 ? '${(weeklySleep.values.elementAt(1)['duration'] ?? 0.0).toStringAsFixed(1)}h' : '0h'),
                      _buildDayProgress('Wed', weeklySleep.values.length > 2 ? (weeklySleep.values.elementAt(2)['duration'] ?? 0.0) / 8.0 : 0.0, weeklySleep.values.length > 2 ? '${(weeklySleep.values.elementAt(2)['duration'] ?? 0.0).toStringAsFixed(1)}h' : '0h'),
                      _buildDayProgress('Thu', weeklySleep.values.length > 3 ? (weeklySleep.values.elementAt(3)['duration'] ?? 0.0) / 8.0 : 0.0, weeklySleep.values.length > 3 ? '${(weeklySleep.values.elementAt(3)['duration'] ?? 0.0).toStringAsFixed(1)}h' : '0h'),
                      _buildDayProgress('Fri', weeklySleep.values.length > 4 ? (weeklySleep.values.elementAt(4)['duration'] ?? 0.0) / 8.0 : 0.0, weeklySleep.values.length > 4 ? '${(weeklySleep.values.elementAt(4)['duration'] ?? 0.0).toStringAsFixed(1)}h' : '0h'),
                      _buildDayProgress('Sat', weeklySleep.values.length > 5 ? (weeklySleep.values.elementAt(5)['duration'] ?? 0.0) / 8.0 : 0.0, weeklySleep.values.length > 5 ? '${(weeklySleep.values.elementAt(5)['duration'] ?? 0.0).toStringAsFixed(1)}h' : '0h'),
                      _buildDayProgress('Sun', weeklySleep.values.length > 6 ? (weeklySleep.values.elementAt(6)['duration'] ?? 0.0) / 8.0 : 0.0, weeklySleep.values.length > 6 ? '${(weeklySleep.values.elementAt(6)['duration'] ?? 0.0).toStringAsFixed(1)}h' : '0h'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Sleep Tips',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _buildTip('🌙', 'Keep a consistent sleep schedule'),
                      _buildTip('📱', 'Avoid screens 1 hour before bed'),
                      _buildTip('☕', 'Limit caffeine after 2 PM'),
                      _buildTip('🧘', 'Practice relaxation techniques'),
                    ],
                  ),
                ),
              ),
            ],
          ),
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

  Widget _buildDayProgress(String day, double progress, String duration) {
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
                valueColor: const AlwaysStoppedAnimation(Colors.indigo),
              ),
            ),
          ),
          const SizedBox(width: 10),
          SizedBox(
            width: 60,
            child: Text(
              duration,
              textAlign: TextAlign.right,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTip(String emoji, String text) {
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