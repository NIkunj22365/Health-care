import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../models/daily_log_model.dart';
import '../models/food_model.dart';
import '../models/meal_model.dart';
import '../models/meal_type.dart';
import '../services/storage_service.dart';

class NutritionProvider extends ChangeNotifier {
  NutritionProvider(this._storage);

  final StorageService _storage;
  final _uuid = const Uuid();

  DailyLogModel? _today;
  bool _ready = false;

  bool get isReady => _ready;
  DailyLogModel? get today => _today;

  int get calorieGoal => _today?.calorieGoal ?? _storage.getCalorieGoal();

  Future<void> init() async {
    await _storage.init();
    _today = _storage.loadDay(DateTime.now());
    if (_today!.calorieGoal != _storage.getCalorieGoal()) {
      _today = DailyLogModel(
        dateKey: _today!.dateKey,
        calorieGoal: _storage.getCalorieGoal(),
        meals: _today!.meals,
      );
    }
    _ready = true;
    notifyListeners();
  }

  Future<void> setCalorieGoal(int goal) async {
    await _storage.setCalorieGoal(goal);
    if (_today != null) {
      _today = DailyLogModel(
        dateKey: _today!.dateKey,
        calorieGoal: goal,
        meals: _today!.meals,
      );
      await _storage.saveDay(_today!);
    }
    notifyListeners();
  }

  MealModel meal(MealType type) {
    return _today?.meals[type] ?? MealModel(type: type, foods: []);
  }

  Future<void> addFood(MealType type, FoodModel food) async {
    if (_today == null) return;
    final list = List<FoodModel>.from(meal(type).foods)..add(food);
    final newMeal = MealModel(type: type, foods: list);
    final meals = Map<MealType, MealModel>.from(_today!.meals);
    meals[type] = newMeal;
    _today = DailyLogModel(
      dateKey: _today!.dateKey,
      calorieGoal: _today!.calorieGoal,
      meals: meals,
    );
    await _storage.saveDay(_today!);
    await _storage.recordFoodUsage(food.name);
    notifyListeners();
  }

  Future<void> removeFood(MealType type, String foodId) async {
    if (_today == null) return;
    final list =
        meal(type).foods.where((f) => f.id != foodId).toList();
    final newMeal = MealModel(type: type, foods: list);
    final meals = Map<MealType, MealModel>.from(_today!.meals);
    meals[type] = newMeal;
    _today = DailyLogModel(
      dateKey: _today!.dateKey,
      calorieGoal: _today!.calorieGoal,
      meals: meals,
    );
    await _storage.saveDay(_today!);
    notifyListeners();
  }

  Future<void> updateFoodQuantity(
    MealType type,
    String foodId,
    double quantity,
    String unit,
  ) async {
    if (_today == null) return;
    final list = meal(type).foods.map((f) {
      if (f.id != foodId) return f;
      return f.copyWith(quantity: quantity, unit: unit);
    }).toList();
    final newMeal = MealModel(type: type, foods: list);
    final meals = Map<MealType, MealModel>.from(_today!.meals);
    meals[type] = newMeal;
    _today = DailyLogModel(
      dateKey: _today!.dateKey,
      calorieGoal: _today!.calorieGoal,
      meals: meals,
    );
    await _storage.saveDay(_today!);
    notifyListeners();
  }

  String newId() => _uuid.v4();

  List<String> frequentFoodNames() => _storage.getFrequentFoodNames();
}
