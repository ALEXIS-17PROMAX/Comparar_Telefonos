import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'viewmodels/comparison_viewmodel.dart';
import 'views/search_screen.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const ComparadorApp());
}

class ComparadorApp extends StatelessWidget {
  const ComparadorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ComparisonViewModel(),
      child: MaterialApp(
        title: 'Comparador de Teléfonos',
         theme: AppTheme.theme,
        home: const SearchScreen(),
      ),
    );
  }
}
