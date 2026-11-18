import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'models/rotor_controller.dart';
import 'viewmodels/comparison_viewmodel.dart';
import 'views/login_screen.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ComparisonViewModel()),
        ChangeNotifierProvider(create: (_) => RotorController()..cargar()),
      ],
      child: const ComparadorApp(),
    ),
  );
}

class ComparadorApp extends StatelessWidget {
  const ComparadorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Comparador de Teléfonos',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: Colors.white,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1B2A4A)),
      ),
      home: const LoginScreen(),
    );
  }
}