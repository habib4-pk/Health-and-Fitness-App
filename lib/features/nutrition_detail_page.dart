import 'package:flutter/material.dart';

class NutritionDetailPage extends StatefulWidget {
  const NutritionDetailPage({Key? key}) : super(key: key);

  @override
  State<NutritionDetailPage> createState() => _NutritionDetailPageState();
}

class _NutritionDetailPageState extends State<NutritionDetailPage> {
  final List<Map<String, dynamic>> mealPlans = [
    {
      'name': 'Balanced Diet Plan',
      'calories': '2000',
      'protein': '150g',
      'carbs': '200g',
      'fat': '65g',
      'meals': ['Oatmeal with fruits', 'Grilled chicken salad', 'Quinoa bowl', 'Greek yogurt'],
    },
    {
      'name': 'High Protein',
      'calories': '2200',
      'protein': '200g',
      'carbs': '150g',
      'fat': '70g',
      'meals': ['Egg white omelet', 'Tuna wrap', 'Steak with veggies', 'Protein shake'],
    },
    {
      'name': 'Low Carb',
      'calories': '1800',
      'protein': '140g',
      'carbs': '100g',
      'fat': '90g',
      'meals': ['Avocado toast', 'Caesar salad', 'Salmon with asparagus', 'Nuts'],
    },
    {
      'name': 'Vegetarian',
      'calories': '1900',
      'protein': '120g',
      'carbs': '220g',
      'fat': '60g',
      'meals': ['Smoothie bowl', 'Chickpea curry', 'Tofu stir-fry', 'Hummus with veggies'],
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nutrition Plans'),
        backgroundColor: Colors.green,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.green.shade50, Colors.white],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: mealPlans.length,
          itemBuilder: (context, index) {
            final plan = mealPlans[index];
            return Card(
              elevation: 4,
              margin: const EdgeInsets.only(bottom: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: InkWell(
                onTap: () => _showMealDetails(context, plan),
                borderRadius: BorderRadius.circular(16),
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
                              color: Colors.green.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.restaurant_menu,
                              color: Colors.green,
                              size: 32,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  plan['name'],
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${plan['calories']} calories/day',
                                  style: TextStyle(
                                    color: Colors.grey.shade600,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildNutrientCard('Protein', plan['protein'], Colors.red),
                          _buildNutrientCard('Carbs', plan['carbs'], Colors.blue),
                          _buildNutrientCard('Fat', plan['fat'], Colors.orange),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Logging meal...')),
          );
        },
        backgroundColor: Colors.green,
        icon: const Icon(Icons.add),
        label: const Text('Add Meal'),
      ),
    );
  }

  Widget _buildNutrientCard(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey.shade600,
          ),
        ),
      ],
    );
  }

  void _showMealDetails(BuildContext context, Map<String, dynamic> plan) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        maxChildSize: 0.9,
        minChildSize: 0.4,
        expand: false,
        builder: (context, scrollController) => Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                plan['name'],
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Daily Meals:',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: ListView.builder(
                  controller: scrollController,
                  itemCount: (plan['meals'] as List).length,
                  itemBuilder: (context, index) {
                    final mealTimes = ['Breakfast', 'Lunch', 'Dinner', 'Snack'];
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor: Colors.green.shade100,
                        child: Icon(
                          _getMealIcon(index),
                          color: Colors.green,
                        ),
                      ),
                      title: Text(mealTimes[index]),
                      subtitle: Text(plan['meals'][index]),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _getMealIcon(int index) {
    switch (index) {
      case 0:
        return Icons.breakfast_dining;
      case 1:
        return Icons.lunch_dining;
      case 2:
        return Icons.dinner_dining;
      case 3:
        return Icons.cookie;
      default:
        return Icons.restaurant;
    }
  }
}