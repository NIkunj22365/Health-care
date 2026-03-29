import 'food_model.dart';
import 'meal_type.dart';

class MealModel {
  MealModel({
    required this.type,
    required this.foods,
  });

  final MealType type;
  final List<FoodModel> foods;

  double get totalCalories =>
      foods.fold(0.0, (s, f) => s + f.totalCalories);
  double get totalProtein =>
      foods.fold(0.0, (s, f) => s + f.totalProtein);
  double get totalCarbs =>
      foods.fold(0.0, (s, f) => s + f.totalCarbs);
  double get totalFats =>
      foods.fold(0.0, (s, f) => s + f.totalFats);

  MealModel copyWith({
    MealType? type,
    List<FoodModel>? foods,
  }) {
    return MealModel(
      type: type ?? this.type,
      foods: foods ?? this.foods,
    );
  }

  Map<String, dynamic> toJson() => {
        'type': type.index,
        'foods': foods.map((f) => f.toJson()).toList(),
      };

  factory MealModel.fromJson(Map<String, dynamic> json) {
    return MealModel(
      type: MealType.values[json['type'] as int],
      foods: (json['foods'] as List<dynamic>)
          .map((e) => FoodModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
