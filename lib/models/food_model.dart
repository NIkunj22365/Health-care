class FoodModel {
  FoodModel({
    required this.id,
    required this.name,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fats,
    required this.quantity,
    this.unit = 'g',
  });

  final String id;
  final String name;
  final double calories;
  final double protein;
  final double carbs;
  final double fats;
  final double quantity;
  final String unit;

  double get scaleFactor {
    if (quantity <= 0) return 1;
    if (unit == 'serving' || unit == 'portion') return quantity;
    return quantity / 100;
  }

  double get totalCalories => calories * scaleFactor;
  double get totalProtein => protein * scaleFactor;
  double get totalCarbs => carbs * scaleFactor;
  double get totalFats => fats * scaleFactor;

  FoodModel copyWith({
    String? id,
    String? name,
    double? calories,
    double? protein,
    double? carbs,
    double? fats,
    double? quantity,
    String? unit,
  }) {
    return FoodModel(
      id: id ?? this.id,
      name: name ?? this.name,
      calories: calories ?? this.calories,
      protein: protein ?? this.protein,
      carbs: carbs ?? this.carbs,
      fats: fats ?? this.fats,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'calories': calories,
        'protein': protein,
        'carbs': carbs,
        'fats': fats,
        'quantity': quantity,
        'unit': unit,
      };

  factory FoodModel.fromJson(Map<String, dynamic> json) {
    return FoodModel(
      id: json['id'] as String,
      name: json['name'] as String,
      calories: (json['calories'] as num).toDouble(),
      protein: (json['protein'] as num).toDouble(),
      carbs: (json['carbs'] as num).toDouble(),
      fats: (json['fats'] as num).toDouble(),
      quantity: (json['quantity'] as num).toDouble(),
      unit: json['unit'] as String? ?? 'g',
    );
  }
}
