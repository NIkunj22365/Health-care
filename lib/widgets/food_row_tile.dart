import 'package:flutter/material.dart';

import '../models/food_model.dart';
import '../theme/app_theme.dart';

class FoodRowTile extends StatelessWidget {
  const FoodRowTile({
    super.key,
    required this.food,
    required this.onRemove,
    required this.onQuantityChanged,
  });

  final FoodModel food;
  final VoidCallback onRemove;
  final void Function(double quantity, String unit) onQuantityChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  food.name,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 4),
                Text(
                  'P ${food.totalProtein.round()}g · '
                  'C ${food.totalCarbs.round()}g · '
                  'F ${food.totalFats.round()}g',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${food.totalCalories.round()} kcal',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _QtyChip(
                    label: '${food.quantity % 1 == 0 ? food.quantity.toInt() : food.quantity} ${food.unit}',
                    onTap: () => _openEditor(context),
                  ),
                  IconButton(
                    onPressed: onRemove,
                    icon: const Icon(Icons.close_rounded, size: 20),
                    color: AppColors.textSecondary,
                    tooltip: 'Remove',
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _openEditor(BuildContext context) async {
    final ctrl = TextEditingController(
      text: food.quantity % 1 == 0
          ? food.quantity.toInt().toString()
          : food.quantity.toStringAsFixed(1),
    );
    String unit = food.unit;
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Quantity',
                    style: Theme.of(ctx).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: ctrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Amount',
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text('Unit', style: Theme.of(ctx).textTheme.labelLarge),
                  const SizedBox(height: 6),
                  DropdownButton<String>(
                    value: unit,
                    isExpanded: true,
                    items: const [
                      DropdownMenuItem(value: 'g', child: Text('grams (g)')),
                      DropdownMenuItem(
                        value: 'ml',
                        child: Text('milliliters (ml)'),
                      ),
                      DropdownMenuItem(
                        value: 'serving',
                        child: Text('serving'),
                      ),
                      DropdownMenuItem(
                        value: 'portion',
                        child: Text('portion'),
                      ),
                    ],
                    onChanged: (v) {
                      if (v != null) setModalState(() => unit = v);
                    },
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: () {
                      final q =
                          double.tryParse(ctrl.text.trim()) ?? food.quantity;
                      onQuantityChanged(q <= 0 ? food.quantity : q, unit);
                      Navigator.pop(ctx);
                    },
                    child: const Text('Apply'),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class _QtyChip extends StatelessWidget {
  const _QtyChip({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.primarySoft,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          child: Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 12,
              color: AppColors.primary,
            ),
          ),
        ),
      ),
    );
  }
}
