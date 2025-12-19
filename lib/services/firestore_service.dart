import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Get current user ID
  String? get userId => _auth.currentUser?.uid;

  // Helper to get date string in YYYY-MM-DD format
  String _getDateString(DateTime date) {
    return DateFormat('yyyy-MM-dd').format(date);
  }

  // ========== CALORIE TRACKER ==========
  Future<void> saveCalorieEntry({
    required String mealName,
    required int calories,
    String? time,
  }) async {
    if (userId == null) return;

    final today = _getDateString(DateTime.now());
    final entry = {
      'mealName': mealName,
      'calories': calories,
      'time': time ?? DateFormat('h:mm a').format(DateTime.now()),
      'timestamp': FieldValue.serverTimestamp(),
    };

    await _firestore
        .collection('users')
        .doc(userId)
        .collection('calories')
        .doc(today)
        .set({
      'date': today,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    await _firestore
        .collection('users')
        .doc(userId)
        .collection('calories')
        .doc(today)
        .collection('meals')
        .add(entry);
  }

  Future<Map<String, dynamic>> getCalorieData(String date) async {
    if (userId == null) return {'consumed': 0, 'meals': []};

    final doc = await _firestore
        .collection('users')
        .doc(userId)
        .collection('calories')
        .doc(date)
        .get();

    if (!doc.exists) {
      return {'consumed': 0, 'meals': []};
    }

    final mealsSnapshot = await _firestore
        .collection('users')
        .doc(userId)
        .collection('calories')
        .doc(date)
        .collection('meals')
        .orderBy('timestamp', descending: true)
        .get();

    final meals = mealsSnapshot.docs.map((doc) => {
      'id': doc.id,
      ...doc.data(),
    }).toList();

    final consumed = meals.fold<int>(
      0,
      (sum, meal) => sum + (meal['calories'] as int? ?? 0),
    );

    return {'consumed': consumed, 'meals': meals};
  }

  // ========== MOOD TRACKER ==========
  Future<void> saveMoodEntry({
    required String mood,
    String? note,
  }) async {
    if (userId == null) return;

    final entry = {
      'mood': mood,
      'note': note ?? '',
      'date': _getDateString(DateTime.now()),
      'timestamp': FieldValue.serverTimestamp(),
    };

    await _firestore
        .collection('users')
        .doc(userId)
        .collection('moods')
        .add(entry);
  }

  Stream<List<Map<String, dynamic>>> getMoodHistory() {
    if (userId == null) return Stream.value([]);

    return _firestore
        .collection('users')
        .doc(userId)
        .collection('moods')
        .orderBy('timestamp', descending: true)
        .limit(30)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            final data = doc.data();
            return {
              'id': doc.id,
              'mood': data['mood'] ?? '',
              'note': data['note'] ?? '',
              'date': data['date'] ?? '',
              'timestamp': data['timestamp'],
            };
          }).toList();
        });
  }

  // ========== STEP TRACKER ==========
  Future<void> saveSteps({
    required int steps,
    String? date,
  }) async {
    if (userId == null) return;

    final dateStr = date ?? _getDateString(DateTime.now());
    await _firestore
        .collection('users')
        .doc(userId)
        .collection('steps')
        .doc(dateStr)
        .set({
      'steps': steps,
      'date': dateStr,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<int> getSteps(String date) async {
    if (userId == null) return 0;

    final doc = await _firestore
        .collection('users')
        .doc(userId)
        .collection('steps')
        .doc(date)
        .get();

    return doc.data()?['steps'] ?? 0;
  }

  Future<Map<String, int>> getWeeklySteps() async {
    if (userId == null) return {};

    final now = DateTime.now();
    final weekData = <String, int>{};

    for (int i = 6; i >= 0; i--) {
      final date = now.subtract(Duration(days: i));
      final dateStr = _getDateString(date);
      final steps = await getSteps(dateStr);
      weekData[dateStr] = steps;
    }

    return weekData;
  }

  // ========== WATER TRACKER ==========
  Future<void> saveWaterIntake({
    required int glasses,
    String? date,
  }) async {
    if (userId == null) return;

    final dateStr = date ?? _getDateString(DateTime.now());
    await _firestore
        .collection('users')
        .doc(userId)
        .collection('water')
        .doc(dateStr)
        .set({
      'glasses': glasses,
      'date': dateStr,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<int> getWaterIntake(String date) async {
    if (userId == null) return 0;

    final doc = await _firestore
        .collection('users')
        .doc(userId)
        .collection('water')
        .doc(date)
        .get();

    return doc.data()?['glasses'] ?? 0;
  }

  // ========== SLEEP TRACKER ==========
  Future<void> saveSleepData({
    required String bedTime,
    required String wakeTime,
    required double duration,
    String? date,
  }) async {
    if (userId == null) return;

    final dateStr = date ?? _getDateString(DateTime.now());
    await _firestore
        .collection('users')
        .doc(userId)
        .collection('sleep')
        .doc(dateStr)
        .set({
      'bedTime': bedTime,
      'wakeTime': wakeTime,
      'duration': duration,
      'date': dateStr,
      'timestamp': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<Map<String, dynamic>?> getSleepData(String date) async {
    if (userId == null) return null;

    final doc = await _firestore
        .collection('users')
        .doc(userId)
        .collection('sleep')
        .doc(date)
        .get();

    if (!doc.exists) return null;
    return doc.data();
  }

  Future<Map<String, Map<String, dynamic>>> getWeeklySleep() async {
    if (userId == null) return {};

    final now = DateTime.now();
    final weekData = <String, Map<String, dynamic>>{};

    for (int i = 6; i >= 0; i--) {
      final date = now.subtract(Duration(days: i));
      final dateStr = _getDateString(date);
      final sleepData = await getSleepData(dateStr);
      if (sleepData != null) {
        weekData[dateStr] = sleepData;
      }
    }

    return weekData;
  }

  // ========== BMI TRACKER ==========
  Future<void> saveBMIData({
    required double height,
    required double weight,
    required double bmi,
    required String category,
  }) async {
    if (userId == null) return;

    final entry = {
      'height': height,
      'weight': weight,
      'bmi': bmi,
      'category': category,
      'date': _getDateString(DateTime.now()),
      'timestamp': FieldValue.serverTimestamp(),
    };

    await _firestore
        .collection('users')
        .doc(userId)
        .collection('bmi')
        .add(entry);

    // Also update user profile
    await _firestore.collection('users').doc(userId).update({
      'height': height,
      'weight': weight,
      'bmi': bmi,
      'bmiCategory': category,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<Map<String, dynamic>?> getLatestBMI() async {
    if (userId == null) return null;

    final snapshot = await _firestore
        .collection('users')
        .doc(userId)
        .collection('bmi')
        .orderBy('timestamp', descending: true)
        .limit(1)
        .get();

    if (snapshot.docs.isEmpty) return null;
    return snapshot.docs.first.data();
  }

  // ========== HEART RATE TRACKER ==========
  Future<void> saveHeartRate({
    required int heartRate,
    String? date,
  }) async {
    if (userId == null) return;

    final dateStr = date ?? _getDateString(DateTime.now());
    final entry = {
      'heartRate': heartRate,
      'date': dateStr,
      'timestamp': FieldValue.serverTimestamp(),
    };

    await _firestore
        .collection('users')
        .doc(userId)
        .collection('heartRate')
        .add(entry);
  }

  Future<int?> getLatestHeartRate() async {
    if (userId == null) return null;

    final snapshot = await _firestore
        .collection('users')
        .doc(userId)
        .collection('heartRate')
        .orderBy('timestamp', descending: true)
        .limit(1)
        .get();

    if (snapshot.docs.isEmpty) return null;
    return snapshot.docs.first.data()['heartRate'] as int?;
  }

  // ========== WORKOUT TRACKER ==========
  Future<void> saveWorkout({
    required String workoutName,
    required String duration,
    required int calories,
    required List<String> exercises,
    String? difficulty,
  }) async {
    if (userId == null) return;

    final entry = {
      'workoutName': workoutName,
      'duration': duration,
      'calories': calories,
      'exercises': exercises,
      'difficulty': difficulty ?? 'Intermediate',
      'date': _getDateString(DateTime.now()),
      'timestamp': FieldValue.serverTimestamp(),
    };

    await _firestore
        .collection('users')
        .doc(userId)
        .collection('workouts')
        .add(entry);
  }

  Stream<List<Map<String, dynamic>>> getWorkoutHistory() {
    if (userId == null) return Stream.value([]);

    return _firestore
        .collection('users')
        .doc(userId)
        .collection('workouts')
        .orderBy('timestamp', descending: true)
        .limit(30)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            final data = doc.data();
            return {
              'id': doc.id,
              'workoutName': data['workoutName'] ?? '',
              'duration': data['duration'] ?? '',
              'calories': data['calories'] ?? 0,
              'exercises': List<String>.from(data['exercises'] ?? []),
              'difficulty': data['difficulty'] ?? 'Intermediate',
              'date': data['date'] ?? '',
              'timestamp': data['timestamp'],
            };
          }).toList();
        });
  }

  // ========== PROGRESS TRACKER ==========
  Future<Map<String, dynamic>> getProgressData() async {
    if (userId == null) return {};

    final userDoc = await _firestore.collection('users').doc(userId).get();
    final userData = userDoc.data() ?? {};

    // Get workout streak
    final workoutsSnapshot = await _firestore
        .collection('users')
        .doc(userId)
        .collection('workouts')
        .orderBy('timestamp', descending: true)
        .get();

    int streak = 0;
    DateTime? lastDate;
    for (var doc in workoutsSnapshot.docs) {
      final data = doc.data();
      final timestamp = data['timestamp'] as Timestamp?;
      if (timestamp != null) {
        final date = timestamp.toDate();
        final dateStr = _getDateString(date);
        if (lastDate == null) {
          lastDate = date;
          streak = 1;
        } else {
          final lastDateStr = _getDateString(lastDate);
          final daysDiff = date.difference(lastDate).inDays;
          if (daysDiff == 1 || (daysDiff == 0 && dateStr != lastDateStr)) {
            streak++;
            lastDate = date;
          } else {
            break;
          }
        }
      }
    }

    // Calculate total calories burned this week
    final now = DateTime.now();
    final weekStart = now.subtract(Duration(days: now.weekday - 1));
    int totalCalories = 0;

    for (var doc in workoutsSnapshot.docs) {
      final data = doc.data();
      final timestamp = data['timestamp'] as Timestamp?;
      if (timestamp != null) {
        final date = timestamp.toDate();
        if (date.isAfter(weekStart)) {
          final calories = data['calories'];
          if (calories != null) {
            totalCalories += (calories is int ? calories : (calories as num).toInt());
          }
        }
      }
    }

    return {
      'weight': userData['weight'] ?? 0,
      'streak': streak,
      'totalCalories': totalCalories,
      'activeMinutes': userData['activeMinutes'] ?? 0,
    };
  }

  // ========== DELETE OPERATIONS ==========
  Future<void> deleteMeal(String date, String mealId) async {
    if (userId == null) return;

    await _firestore
        .collection('users')
        .doc(userId)
        .collection('calories')
        .doc(date)
        .collection('meals')
        .doc(mealId)
        .delete();
  }
}

