import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/nutrition_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/app_card.dart';
import '../widgets/macro_progress_group.dart';

class InsightsScreen extends StatelessWidget {
  const InsightsScreen({super.key});

  String _feedback(double consumed, int goal) {
    if (goal <= 0) return 'Set a calorie goal to track your progress.';
    final r = consumed / goal;
    if (r >= 0.9 && r <= 1.1) {
      return 'Nice balance today — you are right on target.';
    }
    if (r < 0.75) {
      return 'You have room left in your budget for a mindful snack.';
    }
    if (r > 1.15) {
      return 'You went a bit over — tomorrow is a fresh start.';
    }
    return 'Steady progress — small choices add up.';
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<NutritionProvider>();
    if (!p.isReady || p.today == null) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
      );
    }
    final log = p.today!;
    final goal = log.calorieGoal;
    final consumed = log.consumedCalories;
    final rem = log.remainingCalories;
    final pct = goal > 0 ? (consumed / goal * 100).clamp(0, 999) : 0.0;

    final pGoal = goal * 0.25 / 4;
    final cGoal = goal * 0.45 / 4;
    final fGoal = goal * 0.30 / 9;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Insights'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Daily summary',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                Text(
                  _feedback(consumed, goal),
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 16),
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: LinearProgressIndicator(
                    value: goal > 0 ? (consumed / goal).clamp(0.0, 1.0) : 0,
                    minHeight: 14,
                    backgroundColor: AppColors.divider,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${consumed.round()} kcal eaten',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    Text(
                      '${pct.toStringAsFixed(0)}% of budget',
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  '${rem.round()} kcal remaining',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          AppCard(
            child: MacroProgressGroup(
              protein: log.totalProtein,
              carbs: log.totalCarbs,
              fats: log.totalFats,
              proteinGoal: pGoal,
              carbsGoal: cGoal,
              fatsGoal: fGoal,
            ),
          ),
          const SizedBox(height: 16),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Calorie budget',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  'Goal: $goal kcal · Logged: ${consumed.round()} kcal',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _BudgetBar(
                        label: 'Used',
                        value: consumed,
                        max: goal.toDouble(),
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _BudgetBar(
                        label: 'Left',
                        value: rem.clamp(0, goal.toDouble()),
                        max: goal.toDouble(),
                        color: AppColors.carbs,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BudgetBar extends StatelessWidget {
  const _BudgetBar({
    required this.label,
    required this.value,
    required this.max,
    required this.color,
  });

  final String label;
  final double value;
  final double max;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final p = max > 0 ? (value / max).clamp(0.0, 1.0) : 0.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: p,
            minHeight: 10,
            backgroundColor: AppColors.divider,
            color: color,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '${value.round()} kcal',
          style: Theme.of(context).textTheme.titleSmall,
        ),
      ],
    );
  }
}
