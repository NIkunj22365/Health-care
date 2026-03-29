import 'meal_model.dart';
import 'meal_type.dart';

class DailyLogModel {
  DailyLogModel({
    required this.dateKey,
    required this.calorieGoal,
    required this.meals,
  });

  final String dateKey;
  final int calorieGoal;
  final Map<MealType, MealModel> meals;

  double get consumedCalories {
    double t = 0;
    for (final m in meals.values) {
      t += m.totalCalories;
    }
    return t;
  }

  double get remainingCalories =>
      calorieGoal - consumedCalories;

  double get totalProtein =>
      meals.values.fold(0.0, (s, m) => s + m.totalProtein);
  double get totalCarbs =>
      meals.values.fold(0.0, (s, m) => s + m.totalCarbs);
  double get totalFats =>
      meals.values.fold(0.0, (s, m) => s + m.totalFats);

  Map<String, dynamic> toJson() => {
        'dateKey': dateKey,
        'calorieGoal': calorieGoal,
        'meals': {
          for (final e in meals.entries)
            e.key.index.toString(): e.value.toJson(),
        },
      };

  factory DailyLogModel.fromJson(Map<String, dynamic> json) {
    final raw = json['meals'] as Map<String, dynamic>? ?? {};
    final meals = <MealType, MealModel>{};
    for (final e in MealType.values) {
      final key = e.index.toString();
      if (raw.containsKey(key)) {
        meals[e] = MealModel.fromJson(raw[key] as Map<String, dynamic>);
      } else {
        meals[e] = MealModel(type: e, foods: []);
      }
    }
    return DailyLogModel(
      dateKey: json['dateKey'] as String,
      calorieGoal: json['calorieGoal'] as int? ?? 2000,
      meals: meals,
    );
  }

  static DailyLogModel empty(String dateKey, int goal) {
    return DailyLogModel(
      dateKey: dateKey,
      calorieGoal: goal,
      meals: {
        for (final t in MealType.values)
          t: MealModel(type: t, foods: []),
      },
    );
  }
}
