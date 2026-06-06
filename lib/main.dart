import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';
import 'core/utils/service_locator.dart';
import 'presentation/screens/recipes_list_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  setupDependencies();
  runApp(const RecipeApp());
}

class RecipeApp extends StatelessWidget {
  const RecipeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Recipe App',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const RecipesListScreen(),
    );
  }
}
