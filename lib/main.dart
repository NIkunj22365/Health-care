import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/nutrition_provider.dart';
import 'screens/home_shell.dart';
import 'services/gemini_service.dart';
import 'services/storage_service.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MealLogApp());
}

class MealLogApp extends StatelessWidget {
  const MealLogApp({super.key});

  @override
  Widget build(BuildContext context) {
    final storage = StorageService();
    return MultiProvider(
      providers: [
        Provider<GeminiService>(
          create: (_) => GeminiService(),
        ),
        ChangeNotifierProvider<NutritionProvider>(
          create: (_) => NutritionProvider(storage)..init(),
        ),
      ],
      child: MaterialApp(
        title: 'Meal Log',
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(),
        home: const _Bootstrap(),
      ),
    );
  }
}

class _Bootstrap extends StatelessWidget {
  const _Bootstrap();

  @override
  Widget build(BuildContext context) {
    return Consumer<NutritionProvider>(
      builder: (context, p, _) {
        if (!p.isReady) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            ),
          );
        }
        return const HomeShell();
      },
    );
  }
}
