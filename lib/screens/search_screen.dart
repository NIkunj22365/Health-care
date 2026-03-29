import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/meal_type.dart';
import '../providers/nutrition_provider.dart';
import '../theme/app_theme.dart';
import 'add_food_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _searchCtrl = TextEditingController();
  String _query = '';

  static const _suggested = [
    'Oatmeal',
    'Greek yogurt',
    'Banana',
    'Salmon',
    'Brown rice',
    'Egg whites',
    'Almonds',
  ];

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickMealAndOpen(String foodName) async {
    final type = await showDialog<MealType>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('Add to meal'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: MealType.values
                .map(
                  (t) => ListTile(
                    title: Text(t.label),
                    onTap: () => Navigator.pop(ctx, t),
                  ),
                )
                .toList(),
          ),
        );
      },
    );
    if (!mounted || type == null) return;
    _searchCtrl.text = foodName;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AddFoodScreen(
          mealType: type,
          initialName: foodName,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<NutritionProvider>();
    final frequent = prov.frequentFoodNames();
    final filtered = _query.isEmpty
        ? _suggested
        : _suggested
            .where(
              (s) => s.toLowerCase().contains(_query.toLowerCase()),
            )
            .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Search foods'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
        children: [
          TextField(
            controller: _searchCtrl,
            onChanged: (v) => setState(() => _query = v),
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search_rounded),
              hintText: 'Search manually',
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Suggested',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 10),
          ...filtered.map((name) => _FoodRow(
                name: name,
                onAdd: () => _pickMealAndOpen(name),
              )),
          if (frequent.isNotEmpty) ...[
            const SizedBox(height: 24),
            Text(
              'Frequently used',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 10),
            ...frequent.map(
              (n) => _FoodRow(
                name: n,
                onAdd: () => _pickMealAndOpen(n),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _FoodRow extends StatelessWidget {
  const _FoodRow({required this.name, required this.onAdd});

  final String name;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.card,
      child: InkWell(
        onTap: () {},
        child: Container(
          decoration: const BoxDecoration(
            border: Border(
              bottom: BorderSide(color: AppColors.divider),
            ),
          ),
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Row(
            children: [
              const Icon(Icons.restaurant_rounded, color: AppColors.primary),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  name,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
              FilledButton.tonal(
                onPressed: onAdd,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primarySoft,
                  foregroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('Add'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
