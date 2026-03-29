import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class MacroProgressGroup extends StatelessWidget {
  const MacroProgressGroup({
    super.key,
    required this.protein,
    required this.carbs,
    required this.fats,
    this.proteinGoal = 120,
    this.carbsGoal = 200,
    this.fatsGoal = 60,
  });

  final double protein;
  final double carbs;
  final double fats;
  final double proteinGoal;
  final double carbsGoal;
  final double fatsGoal;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Macronutrients',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 12),
        _bar(
          context,
          'Protein',
          protein,
          proteinGoal,
          AppColors.protein,
        ),
        const SizedBox(height: 10),
        _bar(
          context,
          'Carbs',
          carbs,
          carbsGoal,
          AppColors.carbs,
        ),
        const SizedBox(height: 10),
        _bar(
          context,
          'Fats',
          fats,
          fatsGoal,
          AppColors.fats,
        ),
      ],
    );
  }

  Widget _bar(
    BuildContext context,
    String label,
    double value,
    double goal,
    Color color,
  ) {
    final p = goal > 0 ? (value / goal).clamp(0.0, 1.0) : 0.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: Theme.of(context).textTheme.bodyLarge),
            Text(
              '${value.round()} / ${goal.round()} g',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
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
      ],
    );
  }
}
