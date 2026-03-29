import 'dart:convert';

import 'package:google_generative_ai/google_generative_ai.dart';

class NutritionResult {
  NutritionResult({
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fats,
    this.fromFallback = false,
  });

  final double calories;
  final double protein;
  final double carbs;
  final double fats;
  final bool fromFallback;

  Map<String, dynamic> toJson() => {
        'calories': calories,
        'protein': protein,
        'carbs': carbs,
        'fats': fats,
      };
}

class GeminiService {
  GeminiService({String? apiKey})
      : _apiKey = apiKey ??
            const String.fromEnvironment(
              'GEMINI_API_KEY',
              defaultValue: '',
            );

  final String _apiKey;

  static const String _modelName = 'gemini-1.5-flash';

  static NutritionResult dummyFor(String foodName) {
    final h = foodName.hashCode.abs();
    return NutritionResult(
      calories: 120 + (h % 180).toDouble(),
      protein: 4 + (h % 12).toDouble(),
      carbs: 10 + (h % 25).toDouble(),
      fats: 3 + (h % 10).toDouble(),
      fromFallback: true,
    );
  }

  Future<NutritionResult> getNutritionFromGemini(String foodName) async {
    final trimmed = foodName.trim();
    if (trimmed.isEmpty) {
      return dummyFor('unknown');
    }
    if (_apiKey.isEmpty) {
      return dummyFor(trimmed);
    }

    try {
      final model = GenerativeModel(
        model: _modelName,
        apiKey: _apiKey,
      );
      const prompt =
          'Give accurate calories and macronutrients for 100g of the following food. '
          'Respond with ONLY valid JSON, no markdown, no explanation: '
          '{"calories": number, "protein": number, "carbs": number, "fats": number}. '
          'Food: ';
      final response = await model.generateContent([
        Content.text('$prompt"$trimmed"'),
      ]);
      final text = response.text?.trim() ?? '';
      final parsed = _parseNutritionJson(text);
      if (parsed != null) {
        return NutritionResult(
          calories: parsed['calories']!,
          protein: parsed['protein']!,
          carbs: parsed['carbs']!,
          fats: parsed['fats']!,
          fromFallback: false,
        );
      }
      return dummyFor(trimmed);
    } catch (_) {
      return dummyFor(trimmed);
    }
  }

  Map<String, double>? _parseNutritionJson(String raw) {
    var s = raw;
    final fence = RegExp(r'```(?:json)?\s*([\s\S]*?)```');
    final m = fence.firstMatch(s);
    if (m != null) {
      s = m.group(1)!.trim();
    }
    final start = s.indexOf('{');
    final end = s.lastIndexOf('}');
    if (start < 0 || end <= start) return null;
    s = s.substring(start, end + 1);
    try {
      final map = jsonDecode(s) as Map<String, dynamic>;
      return {
        'calories': _num(map['calories']),
        'protein': _num(map['protein']),
        'carbs': _num(map['carbs']),
        'fats': _num(map['fats']),
      };
    } catch (_) {
      return null;
    }
  }

  double _num(dynamic v) {
    if (v == null) return 0;
    if (v is num) return v.toDouble();
    return double.tryParse(v.toString()) ?? 0;
  }
}
