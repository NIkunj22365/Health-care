import 'package:flutter/material.dart';

import '../models/food_model.dart';
import '../models/meal_type.dart';
import '../theme/app_theme.dart';
import 'app_card.dart';
import 'food_row_tile.dart';

class MealSectionTile extends StatelessWidget {
  const MealSectionTile({
    super.key,
    required this.type,
    required this.totalCalories,
    required this.foods,
    required this.onAdd,
    required this.onRemove,
    required this.onQuantityChanged,
  });

  final MealType type;
  final double totalCalories;
  final List<FoodModel> foods;
  final VoidCallback onAdd;
  final void Function(String id) onRemove;
  final void Function(String id, double qty, String unit) onQuantityChanged;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  type.label,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              Text(
                '${totalCalories.round()} kcal',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
              ),
              const SizedBox(width: 8),
              FilledButton.tonalIcon(
                onPressed: onAdd,
                icon: const Icon(Icons.add_rounded, size: 20),
                label: const Text('Add'),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primarySoft,
                  foregroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (foods.isEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                'No foods logged yet',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: foods.length,
              separatorBuilder: (context, index) => const Divider(
                height: 1,
                color: AppColors.divider,
              ),
              itemBuilder: (context, i) {
                final f = foods[i];
                return FoodRowTile(
                  food: f,
                  onRemove: () => onRemove(f.id),
                  onQuantityChanged: (q, u) =>
                      onQuantityChanged(f.id, q, u),
                );
              },
            ),
        ],
      ),
    );
  }
}
