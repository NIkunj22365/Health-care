import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/food_model.dart';
import '../models/meal_type.dart';
import '../providers/nutrition_provider.dart';
import '../services/gemini_service.dart';
import '../theme/app_theme.dart';

class AddFoodScreen extends StatefulWidget {
  const AddFoodScreen({
    super.key,
    required this.mealType,
    this.initialName,
  });

  final MealType mealType;
  final String? initialName;

  @override
  State<AddFoodScreen> createState() => _AddFoodScreenState();
}

class _AddFoodScreenState extends State<AddFoodScreen> {
  final _nameCtrl = TextEditingController();
  final _calCtrl = TextEditingController();
  final _pCtrl = TextEditingController();
  final _cCtrl = TextEditingController();
  final _fCtrl = TextEditingController();
  final _qtyCtrl = TextEditingController(text: '100');

  String _unit = 'g';
  bool _loading = false;
  NutritionResult? _ai;

  @override
  void initState() {
    super.initState();
    final n = widget.initialName?.trim();
    if (n != null && n.isNotEmpty) {
      _nameCtrl.text = n;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _calCtrl.dispose();
    _pCtrl.dispose();
    _cCtrl.dispose();
    _fCtrl.dispose();
    _qtyCtrl.dispose();
    super.dispose();
  }

  Future<void> _runAi() async {
    final gemini = context.read<GeminiService>();
    setState(() => _loading = true);
    final r = await gemini.getNutritionFromGemini(_nameCtrl.text);
    if (!mounted) return;
    setState(() {
      _loading = false;
      _ai = r;
      _calCtrl.text = r.calories.toStringAsFixed(0);
      _pCtrl.text = r.protein.toStringAsFixed(1);
      _cCtrl.text = r.carbs.toStringAsFixed(1);
      _fCtrl.text = r.fats.toStringAsFixed(1);
    });
    final msg = r.fromFallback
        ? 'Using estimate (offline / fallback)'
        : 'Nutrition loaded';
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), behavior: SnackBarBehavior.floating),
    );
  }

  Future<void> _save() async {
    final prov = context.read<NutritionProvider>();
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a food name')),
      );
      return;
    }
    final qty = double.tryParse(_qtyCtrl.text.trim()) ?? 100;
    final unit = _unit;

    final cal = double.tryParse(_calCtrl.text) ?? (_ai?.calories ?? 0);
    final p = double.tryParse(_pCtrl.text) ?? (_ai?.protein ?? 0);
    final cb = double.tryParse(_cCtrl.text) ?? (_ai?.carbs ?? 0);
    final f = double.tryParse(_fCtrl.text) ?? (_ai?.fats ?? 0);

    final food = FoodModel(
      id: prov.newId(),
      name: name,
      calories: cal,
      protein: p,
      carbs: cb,
      fats: f,
      quantity: qty <= 0 ? 100 : qty,
      unit: unit,
    );
    await prov.addFood(widget.mealType, food);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Added to ${widget.mealType.shortLabel}'),
        behavior: SnackBarBehavior.floating,
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Scaffold(
          appBar: AppBar(
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_rounded),
              onPressed: () => Navigator.of(context).maybePop(),
            ),
            title: Text('Add · ${widget.mealType.shortLabel}'),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            children: [
              Text(
                'AI food detection',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Container(
                height: 120,
                decoration: BoxDecoration(
                  color: AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.divider),
                ),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.image_outlined,
                        size: 36,
                        color: AppColors.textSecondary.withValues(alpha: 0.6),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Photo (optional — placeholder)',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Food name',
                  hintText: 'e.g. grilled chicken breast',
                ),
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: _loading ? null : _runAi,
                icon: _loading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.auto_awesome_rounded),
                label: Text(_loading ? 'Analyzing…' : 'Analyze with AI'),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () {
                  setState(() {
                    _calCtrl.clear();
                    _pCtrl.clear();
                    _cCtrl.clear();
                    _fCtrl.clear();
                    _ai = null;
                  });
                },
                child: const Text('Clear nutrition fields'),
              ),
              const SizedBox(height: 20),
              Text(
                'Nutrition (per 100g or ml; per 1 unit for serving/portion)',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _calCtrl,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(labelText: 'Calories (kcal)'),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _pCtrl,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(labelText: 'Protein (g)'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _cCtrl,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(labelText: 'Carbs (g)'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _fCtrl,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(labelText: 'Fats (g)'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                'Quantity',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: TextField(
                      controller: _qtyCtrl,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Amount',
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Unit',
                          style: Theme.of(context).textTheme.labelLarge,
                        ),
                        const SizedBox(height: 6),
                        DropdownButton<String>(
                          value: _unit,
                          isExpanded: true,
                          items: const [
                            DropdownMenuItem(value: 'g', child: Text('g')),
                            DropdownMenuItem(value: 'ml', child: Text('ml')),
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
                            if (v != null) setState(() => _unit = v);
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _save,
                child: const Text('Save to meal'),
              ),
            ],
          ),
        ),
        if (_loading) ...[
          const ModalBarrier(
            dismissible: false,
            color: Color(0x33000000),
          ),
          const Center(
            child: Card(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(color: AppColors.primary),
                    SizedBox(height: 12),
                    Text('Fetching AI nutrition…'),
                  ],
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
