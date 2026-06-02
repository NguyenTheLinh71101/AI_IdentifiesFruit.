// lib/models/nutrition.dart
class NutritionData {
  final double calories;
  final double fat;
  final double sugar;
  final double carbs;
  final double protein;

  NutritionData({
    required this.calories,
    required this.fat,
    required this.sugar,
    required this.carbs,
    required this.protein,
  });

  factory NutritionData.fromMap(Map<String, dynamic> map) {
    return NutritionData(
      calories: (map['calories'] ?? 0).toDouble(),
      fat: (map['fat'] ?? 0).toDouble(),
      sugar: (map['sugar'] ?? 0).toDouble(),
      carbs: (map['carbohydrates'] ?? 0).toDouble(),
      protein: (map['protein'] ?? 0).toDouble(),
    );
  }
}