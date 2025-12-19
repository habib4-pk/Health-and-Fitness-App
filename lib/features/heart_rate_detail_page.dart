import 'package:flutter/material.dart';
import '../services/firestore_service.dart';

class HeartRateDetailPage extends StatefulWidget {
  const HeartRateDetailPage({Key? key}) : super(key: key);

  @override
  State<HeartRateDetailPage> createState() => _HeartRateDetailPageState();
}

class _HeartRateDetailPageState extends State<HeartRateDetailPage>
    with SingleTickerProviderStateMixin {
  final FirestoreService _firestoreService = FirestoreService();
  int heartRate = 72;
  bool isMonitoring = false;
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    _loadLatestHeartRate();
  }

  Future<void> _loadLatestHeartRate() async {
    try {
      final latest = await _firestoreService.getLatestHeartRate();
      if (latest != null) {
        setState(() => heartRate = latest);
      }
    } catch (e) {
      // Ignore errors on load
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _startMonitoring() {
    setState(() {
      isMonitoring = true;
    });
    _animationController.repeat();

    // Simulate heart rate measurement
    Future.delayed(const Duration(seconds: 3), () async {
      if (mounted) {
        final newHeartRate = 72 + (DateTime.now().second % 10);
        setState(() {
          heartRate = newHeartRate;
          isMonitoring = false;
        });
        _animationController.stop();
        
        try {
          await _firestoreService.saveHeartRate(heartRate: newHeartRate);
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Heart rate measured and saved successfully!'),
                backgroundColor: Colors.green,
              ),
            );
          }
        } catch (e) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Error saving heart rate: $e'),
                backgroundColor: Colors.orange,
              ),
            );
          }
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Heart Rate Monitor'),
        backgroundColor: Colors.pink,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.pink.shade50, Colors.white],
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
                ScaleTransition(
                  scale: Tween(begin: 1.0, end: 1.2).animate(
                    CurvedAnimation(
                      parent: _animationController,
                      curve: Curves.easeInOut,
                    ),
                  ),
                  child: const Icon(
                    Icons.favorite,
                    size: 100,
                    color: Colors.pink,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  '$heartRate',
                  style: const TextStyle(
                    fontSize: 72,
                    fontWeight: FontWeight.bold,
                    color: Colors.pink,
                  ),
                ),
                const Text(
                  'BPM',
                  style: TextStyle(fontSize: 24, color: Colors.grey),
                ),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  decoration: BoxDecoration(
                    color: _getHeartRateColor().withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    _getHeartRateStatus(),
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: _getHeartRateColor(),
                    ),
                  ),
                ),
                const SizedBox(height: 40),
                ElevatedButton.icon(
                  onPressed: isMonitoring ? null : _startMonitoring,
                  icon: Icon(
                    isMonitoring ? Icons.hourglass_empty : Icons.play_arrow,
                    color: Colors.white,
                  ),
                  label: Text(
                    isMonitoring ? 'Measuring...' : 'Measure Now',
                    style: const TextStyle(color: Colors.white),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.pink,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 40,
                      vertical: 16,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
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
                          'Heart Rate Zones',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _buildHeartRateZone('Resting', '60-100 BPM', Colors.blue),
                        _buildHeartRateZone('Light', '100-120 BPM', Colors.green),
                        _buildHeartRateZone('Moderate', '120-140 BPM', Colors.orange),
                        _buildHeartRateZone('Intense', '140-160 BPM', Colors.red),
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

  Color _getHeartRateColor() {
    if (heartRate < 60) return Colors.blue;
    if (heartRate <= 100) return Colors.green;
    if (heartRate <= 120) return Colors.orange;
    return Colors.red;
  }

  String _getHeartRateStatus() {
    if (heartRate < 60) return 'Low';
    if (heartRate <= 100) return 'Normal';
    if (heartRate <= 120) return 'Elevated';
    return 'High';
  }

  Widget _buildHeartRateZone(String label, String range, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
            ),
          ),
          Text(
            range,
            style: const TextStyle(fontSize: 14, color: Colors.grey),
          ),
        ],
      ),
    );
  }
}