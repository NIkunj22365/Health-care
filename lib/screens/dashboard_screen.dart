import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/meal_type.dart';
import '../providers/nutrition_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/calorie_summary_header.dart';
import '../widgets/meal_section_tile.dart';
import 'add_food_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<NutritionProvider>();
    if (!p.isReady || p.today == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(color: AppColors.primary)),
      );
    }
    final log = p.today!;
    final consumed = log.consumedCalories;
    final goal = log.calorieGoal;
    final remaining = log.remainingCalories;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Meal Log'),
        actions: [
          IconButton(
            tooltip: 'Calorie goal',
            onPressed: () => _editGoal(context, p),
            icon: const Icon(Icons.tune_rounded),
          ),
        ],
      ),
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () async {
          await p.init();
        },
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
          children: [
            CalorieSummaryHeader(
              goal: goal,
              consumed: consumed,
              remaining: remaining,
              protein: log.totalProtein,
              carbs: log.totalCarbs,
              fats: log.totalFats,
            ),
            const SizedBox(height: 20),
            for (final t in MealType.values) ...[
              MealSectionTile(
                type: t,
                totalCalories: p.meal(t).totalCalories,
                foods: p.meal(t).foods,
                onAdd: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => AddFoodScreen(mealType: t),
                    ),
                  );
                },
                onRemove: (id) async {
                  await p.removeFood(t, id);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Food removed'),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  }
                },
                onQuantityChanged: (id, q, u) =>
                    p.updateFoodQuantity(t, id, q, u),
              ),
              const SizedBox(height: 14),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _editGoal(BuildContext context, NutritionProvider p) async {
    final ctrl = TextEditingController(text: p.calorieGoal.toString());
    await showDialog<void>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('Daily calorie goal'),
          content: TextField(
            controller: ctrl,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'kcal',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () async {
                final v = int.tryParse(ctrl.text.trim()) ?? p.calorieGoal;
                await p.setCalorieGoal(v.clamp(800, 6000));
                if (context.mounted) Navigator.pop(ctx);
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }
}
